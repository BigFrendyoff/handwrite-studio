use std::f32::consts::TAU;

use serde::{Deserialize, Serialize};

use crate::model::HumanizeConfig;

/// 2D affine matrix in Y-down page coordinates:
/// `x' = a * x + c * y + tx`
/// `y' = b * x + d * y + ty`
#[derive(Debug, Clone, Copy, PartialEq, Serialize, Deserialize)]
pub struct Affine2D {
    pub a: f32,
    pub b: f32,
    pub c: f32,
    pub d: f32,
    pub tx: f32,
    pub ty: f32,
}

impl Affine2D {
    pub const IDENTITY: Self = Self {
        a: 1.0,
        b: 0.0,
        c: 0.0,
        d: 1.0,
        tx: 0.0,
        ty: 0.0,
    };

    /// Build a glyph-local transform centered at `(origin_x, origin_y)` (baseline origin)
    /// applying scale, horizontal shear (`slant_deg`), micro-rotation (`rotation_deg`),
    /// and translation to `(tx, ty)`.
    pub fn for_glyph(
        tx: f32,
        ty: f32,
        scale: f32,
        slant_deg: f32,
        rotation_deg: f32,
    ) -> Self {
        let theta = rotation_deg.to_radians();
        let (sin_t, cos_t) = theta.sin_cos();
        // In Y-down coordinates, positive slant tilts tops (negative y) to the right (+x),
        // so `x' = x - tan(slant) * y`.
        let skew = -slant_deg.to_radians().tan();

        // Matrix = Rotate(theta) * ShearX(skew) * Scale(scale)
        let a = cos_t * scale;
        let b = sin_t * scale;
        let c = (cos_t * skew - sin_t) * scale;
        let d = (sin_t * skew + cos_t) * scale;

        Self { a, b, c, d, tx, ty }
    }

    pub fn transform_point(self, x: f32, y: f32) -> (f32, f32) {
        (
            self.a * x + self.c * y + self.tx,
            self.b * x + self.d * y + self.ty,
        )
    }
}

/// Deterministic 32-bit LCG matching `layout-handwritten-pdf.cjs`:
/// `state = (state * 1664525 + 1013904223) mod 2^32`.
#[derive(Debug, Clone, Copy)]
pub struct LcgRng {
    state: u32,
}

impl LcgRng {
    pub fn new(seed: u32) -> Self {
        Self { state: seed }
    }

    /// Derive an independent sub-stream deterministically from `(seed, salt_a, salt_b)`.
    pub fn derived(seed: u32, salt_a: u32, salt_b: u32) -> Self {
        let mut mixed = seed ^ salt_a.wrapping_mul(0x9E37_79B9);
        mixed = mixed.wrapping_mul(0x85EB_CA6B) ^ salt_b.wrapping_mul(0xC2B2_AE35);
        mixed ^= mixed >> 16;
        Self { state: mixed }
    }

    #[inline]
    pub fn next_u32(&mut self) -> u32 {
        self.state = self.state.wrapping_mul(1664525).wrapping_add(1013904223);
        self.state
    }

    /// Uniform float in `[0.0, 1.0)`.
    #[inline]
    pub fn next_f32(&mut self) -> f32 {
        (self.next_u32() as f64 / 4_294_967_296.0) as f32
    }

    /// Uniform float in `[-1.0, 1.0)`.
    #[inline]
    pub fn next_signed(&mut self) -> f32 {
        self.next_f32() * 2.0 - 1.0
    }

    /// Approximate normal-like value in `[-1.0, 1.0]` (average of two uniforms).
    #[inline]
    pub fn next_triangular(&mut self) -> f32 {
        (self.next_signed() + self.next_signed()) * 0.5
    }
}

/// Compute structural left start X for a body line, matching `lineStart()` in `layout-handwritten-pdf.cjs`
/// with configurable `[indent_min_pt, indent_max_pt]`.
pub fn sample_line_indent(rng: &mut LcgRng, cfg: &HumanizeConfig) -> f32 {
    let rate = cfg.indent_rate.clamp(0.0, 1.0);
    if rate <= 0.0 || rng.next_f32() >= rate {
        return 0.0;
    }
    let lo = cfg.indent_min_pt.min(cfg.indent_max_pt).max(0.0);
    let hi = cfg.indent_max_pt.max(lo);
    let span = (hi - lo) + 1.0;
    lo + (rng.next_f32() * span).floor().min(hi - lo)
}

/// Sample inward pull of the right wrap boundary for a line.
pub fn sample_right_raggedness(rng: &mut LcgRng, cfg: &HumanizeConfig) -> f32 {
    let rag = cfg.right_edge_raggedness_pt.max(0.0);
    if rag <= 0.0 {
        return 0.0;
    }
    rng.next_f32() * rag
}

/// Smooth left-margin drift across the vertical extent of a page (`row / rows_per_page`).
pub fn compute_left_margin_drift(
    seed: u32,
    page_index: usize,
    row: u32,
    rows_per_page: u32,
    cfg: &HumanizeConfig,
) -> f32 {
    let max_drift = cfg.left_margin_drift_pt;
    if max_drift.abs() <= 1e-4 || rows_per_page <= 1 {
        return 0.0;
    }
    let mut page_rng = LcgRng::derived(seed, 0x101, page_index as u32);
    let slope = page_rng.next_signed() * max_drift;
    let phase = page_rng.next_f32() * TAU;
    let t = (row as f32) / ((rows_per_page - 1) as f32);
    let wave = (t * std::f32::consts::PI + phase).sin() * (max_drift * 0.25);
    (slope * t + wave).clamp(-max_drift.abs(), max_drift.abs())
}

/// Visual per-line parameters derived deterministically from `(seed, page_index, line_index)`.
#[derive(Debug, Clone, Copy)]
pub struct LineVisualParams {
    pub y_jitter_pt: f32,
    pub wave_phase: f32,
    pub wave_amp_pt: f32,
    pub wave_period_pt: f32,
}

pub fn sample_line_visual(
    cfg: &HumanizeConfig,
    page_index: usize,
    line_index: usize,
) -> LineVisualParams {
    let mut rng = LcgRng::derived(cfg.seed, page_index as u32 + 1, line_index as u32 + 17);
    let y_jitter_pt = if cfg.line_spacing_jitter_pt.abs() > 1e-4 {
        rng.next_triangular() * cfg.line_spacing_jitter_pt
    } else {
        0.0
    };
    let wave_phase = rng.next_f32() * TAU;
    let wave_amp_pt = cfg.baseline_wave_amp_pt;
    let wave_period_pt = cfg.baseline_wave_period_pt.max(40.0);

    LineVisualParams {
        y_jitter_pt,
        wave_phase,
        wave_amp_pt,
        wave_period_pt,
    }
}

/// Visual per-glyph parameters computed cleanly for the fast preview/export transform pass.
#[derive(Debug, Clone, Copy)]
pub struct GlyphVisualParams {
    pub transform: Affine2D,
    pub pressure_scale: f32,
    pub opacity: f32,
}

pub fn compute_glyph_visual(
    cfg: &HumanizeConfig,
    line_visual: LineVisualParams,
    page_index: usize,
    line_index: usize,
    word_index: usize,
    glyph_index: usize,
    base_x_pt: f32,
    base_y_pt: f32,
) -> GlyphVisualParams {
    let mut word_rng = LcgRng::derived(
        cfg.seed,
        ((page_index as u32) << 12) ^ (line_index as u32),
        word_index as u32 + 101,
    );
    let mut glyph_rng = LcgRng::derived(
        cfg.seed,
        ((page_index as u32) << 12) ^ (line_index as u32),
        ((word_index as u32) << 10) ^ (glyph_index as u32 + 7919),
    );

    let wave_y = if line_visual.wave_amp_pt.abs() > 1e-4 {
        ((base_x_pt / line_visual.wave_period_pt) * TAU + line_visual.wave_phase).sin()
            * line_visual.wave_amp_pt
    } else {
        0.0
    };

    let char_dy = if cfg.char_vertical_jitter_pt.abs() > 1e-4 {
        glyph_rng.next_triangular() * cfg.char_vertical_jitter_pt
    } else {
        0.0
    };

    let word_slant = if cfg.slant_jitter_deg.abs() > 1e-4 {
        word_rng.next_triangular() * cfg.slant_jitter_deg * 0.65
    } else {
        0.0
    };
    let glyph_slant = if cfg.slant_jitter_deg.abs() > 1e-4 {
        glyph_rng.next_triangular() * cfg.slant_jitter_deg * 0.35
    } else {
        0.0
    };
    let slant_deg = cfg.base_slant_deg + word_slant + glyph_slant;

    let rotation_deg = if cfg.char_rotation_deg.abs() > 1e-4 {
        glyph_rng.next_triangular() * cfg.char_rotation_deg
    } else {
        0.0
    };

    let scale_jitter = cfg.char_scale_jitter.clamp(0.0, 0.35);
    let scale = if scale_jitter > 1e-4 {
        1.0 + glyph_rng.next_triangular() * scale_jitter
    } else {
        1.0
    };

    let pressure_jitter = cfg.stroke_pressure_jitter.clamp(0.0, 0.5);
    let pressure_scale = if pressure_jitter > 1e-4 {
        (1.0 + word_rng.next_triangular() * pressure_jitter * 0.5
            + glyph_rng.next_triangular() * pressure_jitter * 0.5)
            .clamp(0.5, 1.5)
    } else {
        1.0
    };

    let opacity_jitter = cfg.ink_opacity_jitter.clamp(0.0, 0.35);
    let opacity = if opacity_jitter > 1e-4 {
        let delta = word_rng.next_f32() * opacity_jitter * 0.6
            + glyph_rng.next_f32() * opacity_jitter * 0.4;
        (1.0 - delta).clamp(0.65, 1.0)
    } else {
        1.0
    };

    let tx = base_x_pt;
    let ty = base_y_pt + line_visual.y_jitter_pt + wave_y + char_dy;
    let transform = Affine2D::for_glyph(tx, ty, scale, slant_deg, rotation_deg);

    GlyphVisualParams {
        transform,
        pressure_scale,
        opacity,
    }
}
