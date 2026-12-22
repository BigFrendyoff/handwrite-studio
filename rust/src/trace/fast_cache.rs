use std::collections::{HashMap, HashSet};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, RwLock};

use rayon::prelude::*;
use tiny_skia::{FillRule, Paint, PathBuilder, Pixmap, Transform};
use ttf_parser::{Face as TtfFace, GlyphId, OutlineBuilder};

use crate::error::{HandwriteError, HandwriteResult};
use crate::layout::{LaidOutDocument, LaidOutPage};
use crate::trace::skeleton::{
    extract_strokes, join_at_junctions, quantize_32, remove_immediate_returns, simplify, Stroke,
};
use crate::trace::smooth::{fit_strokes, remove_short_branches};

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
struct GlyphCacheKey {
    glyph_id: u16,
    size_half_pt: u32,
}

/// Thread-safe cache of glyph-local vector strokes used by `TraceMode::Fast`.
/// Traces each unique `(glyph_id, size_bucket)` once, then applies each glyph's
/// 2D `Affine2D` transform and `pressure_scale` directly to the vector stroke points.
#[derive(Default, Clone)]
pub struct FastGlyphStrokeCache {
    inner: Arc<RwLock<HashMap<GlyphCacheKey, Vec<Stroke>>>>,
}

impl FastGlyphStrokeCache {
    pub fn new() -> Self {
        Self::default()
    }

    /// Pre-trace all unique `(glyph_id, size_bucket)` pairs used across `doc` in parallel,
    /// eliminating duplicate glyph tracing and lock contention during per-page stroke assembly.
    pub fn prewarm_document(
        &self,
        doc: &LaidOutDocument,
        font_bytes: &[u8],
        cancel_flag: &AtomicBool,
    ) -> HandwriteResult<()> {
        if cancel_flag.load(Ordering::Relaxed) {
            return Err(HandwriteError::Cancelled);
        }
        // Validate font upfront once.
        let _ = TtfFace::parse(font_bytes, 0).map_err(|err| {
            HandwriteError::FontParse(format!("Invalid font for fast trace: {err}"))
        })?;

        let mut unique_keys: HashSet<GlyphCacheKey> = HashSet::new();
        for page in &doc.pages {
            for line in &page.lines {
                for glyph in &line.glyphs {
                    if glyph.is_whitespace {
                        continue;
                    }
                    let size_half_pt = (glyph.font_size_pt * 2.0).round().max(2.0) as u32;
                    unique_keys.insert(GlyphCacheKey {
                        glyph_id: glyph.glyph_id,
                        size_half_pt,
                    });
                }
            }
        }

        let missing: Vec<GlyphCacheKey> = {
            let guard = self.inner.read().ok();
            unique_keys
                .into_iter()
                .filter(|k| guard.as_ref().map(|m| !m.contains_key(k)).unwrap_or(true))
                .collect()
        };

        if missing.is_empty() {
            return Ok(());
        }

        let traced_entries: HandwriteResult<Vec<(GlyphCacheKey, Vec<Stroke>)>> = missing
            .par_iter()
            .map_init(
                || {
                    let face = TtfFace::parse(font_bytes, 0).ok();
                    let upem = face
                        .as_ref()
                        .map(|f| f32::from(f.units_per_em()).max(1.0))
                        .unwrap_or(1000.0);
                    (face, upem)
                },
                |(face_opt, upem), &key| {
                    if cancel_flag.load(Ordering::Relaxed) {
                        return Err(HandwriteError::Cancelled);
                    }
                    let ttf_face = face_opt.as_ref().ok_or_else(|| {
                        HandwriteError::FontParse("Invalid font for fast trace".to_string())
                    })?;
                    let bucket_size_pt = (key.size_half_pt as f32) * 0.5;
                    let strokes =
                        trace_single_glyph(ttf_face, *upem, key.glyph_id, bucket_size_pt)?;
                    Ok((key, strokes))
                },
            )
            .collect();

        let entries = traced_entries?;
        if let Ok(mut map) = self.inner.write() {
            for (key, strokes) in entries {
                map.insert(key, strokes);
            }
        }
        Ok(())
    }

    pub fn trace_page(
        &self,
        page: &LaidOutPage,
        font_bytes: &[u8],
    ) -> HandwriteResult<Vec<Stroke>> {
        // Fast lock-free read path when `prewarm_document` has already populated the cache.
        if let Ok(read_guard) = self.inner.read() {
            let all_cached = page.lines.iter().all(|line| {
                line.glyphs.iter().all(|glyph| {
                    if glyph.is_whitespace {
                        return true;
                    }
                    let size_half_pt = (glyph.font_size_pt * 2.0).round().max(2.0) as u32;
                    read_guard.contains_key(&GlyphCacheKey {
                        glyph_id: glyph.glyph_id,
                        size_half_pt,
                    })
                })
            });
            if all_cached {
                return Ok(assemble_page_strokes(page, &read_guard));
            }
        }

        let ttf_face = TtfFace::parse(font_bytes, 0)
            .map_err(|err| HandwriteError::FontParse(format!("Invalid font for fast trace: {err}")))?;
        let upem = f32::from(ttf_face.units_per_em()).max(1.0);

        let mut page_strokes = Vec::new();

        for line in &page.lines {
            for glyph in &line.glyphs {
                if glyph.is_whitespace {
                    continue;
                }
                let size_half_pt = (glyph.font_size_pt * 2.0).round().max(2.0) as u32;
                let key = GlyphCacheKey {
                    glyph_id: glyph.glyph_id,
                    size_half_pt,
                };
                let bucket_size_pt = (size_half_pt as f32) * 0.5;

                let local_strokes = {
                    let cached = self
                        .inner
                        .read()
                        .ok()
                        .and_then(|map| map.get(&key).cloned());
                    if let Some(strokes) = cached {
                        strokes
                    } else {
                        let traced = trace_single_glyph(&ttf_face, upem, glyph.glyph_id, bucket_size_pt)?;
                        if let Ok(mut map) = self.inner.write() {
                            map.insert(key, traced.clone());
                        }
                        traced
                    }
                };

                append_transformed_glyph(&mut page_strokes, glyph, &local_strokes, bucket_size_pt);
            }
        }

        Ok(page_strokes)
    }
}

fn assemble_page_strokes(
    page: &LaidOutPage,
    cache: &HashMap<GlyphCacheKey, Vec<Stroke>>,
) -> Vec<Stroke> {
    let mut page_strokes = Vec::new();
    for line in &page.lines {
        for glyph in &line.glyphs {
            if glyph.is_whitespace {
                continue;
            }
            let size_half_pt = (glyph.font_size_pt * 2.0).round().max(2.0) as u32;
            let key = GlyphCacheKey {
                glyph_id: glyph.glyph_id,
                size_half_pt,
            };
            let bucket_size_pt = (size_half_pt as f32) * 0.5;
            if let Some(local_strokes) = cache.get(&key) {
                append_transformed_glyph(&mut page_strokes, glyph, local_strokes, bucket_size_pt);
            }
        }
    }
    page_strokes
}

fn append_transformed_glyph(
    page_strokes: &mut Vec<Stroke>,
    glyph: &crate::layout::LaidOutGlyph,
    local_strokes: &[Stroke],
    bucket_size_pt: f32,
) {
    let size_ratio = glyph.font_size_pt / bucket_size_pt;
    let t = glyph.transform;
    let linear_scale = 0.5 * (t.a.hypot(t.b) + t.c.hypot(t.d));
    let width_factor = linear_scale * size_ratio * glyph.pressure_scale;

    for local in local_strokes {
        let mut pts = Vec::with_capacity(local.points.len());
        let mut ws = Vec::with_capacity(local.widths.len());
        for (&(lx, ly), &lw) in local.points.iter().zip(&local.widths) {
            let (px, py) = t.transform_point(lx * size_ratio, ly * size_ratio);
            let q = (quantize_32(px), quantize_32(py));
            let w = (lw * width_factor).max(0.12);
            if pts.last().copied() == Some(q) {
                if let Some(last_w) = ws.last_mut() {
                    *last_w = (*last_w + w) * 0.5;
                }
                continue;
            }
            pts.push(q);
            ws.push(w);
        }
        if pts.len() == 1 {
            let (x, y) = pts[0];
            pts.push((quantize_32(x + 1.0 / 32.0), y));
            ws.push(ws[0]);
        }
        if pts.len() >= 2 {
            let candidate = Stroke::new(pts, ws);
            page_strokes.extend(remove_immediate_returns(&candidate));
        }
    }
}

struct LocalSkiaOutline {
    pb: PathBuilder,
}

impl OutlineBuilder for LocalSkiaOutline {
    fn move_to(&mut self, x: f32, y: f32) {
        self.pb.move_to(x, -y);
    }
    fn line_to(&mut self, x: f32, y: f32) {
        self.pb.line_to(x, -y);
    }
    fn quad_to(&mut self, x1: f32, y1: f32, x: f32, y: f32) {
        self.pb.quad_to(x1, -y1, x, -y);
    }
    fn curve_to(&mut self, x1: f32, y1: f32, x2: f32, y2: f32, x: f32, y: f32) {
        self.pb.cubic_to(x1, -y1, x2, -y2, x, -y);
    }
    fn close(&mut self) {
        self.pb.close();
    }
}

/// Trace a single glyph outline in glyph-local pt coordinates (Y-down, origin at baseline).
fn trace_single_glyph(
    ttf_face: &TtfFace<'_>,
    upem: f32,
    glyph_id: u16,
    font_size_pt: f32,
) -> HandwriteResult<Vec<Stroke>> {
    let gid = GlyphId(glyph_id);
    let Some(bbox) = ttf_face.glyph_bounding_box(gid) else {
        return Ok(Vec::new());
    };
    let mut builder = LocalSkiaOutline {
        pb: PathBuilder::new(),
    };
    if ttf_face.outline_glyph(gid, &mut builder).is_none() {
        return Ok(Vec::new());
    }
    let Some(path) = builder.pb.finish() else {
        return Ok(Vec::new());
    };

    // Keep glyph raster crisp (~2 to 8 px/pt depending on font size so stroke thickness is ~6-12 px).
    let raster_scale = (432.0 / font_size_pt).clamp(2.0, 8.0);
    let pixels_per_unit = 8.0_f32;
    let pt_per_unit = pixels_per_unit / raster_scale;

    let k = font_size_pt / upem;
    let min_x_pt = f32::from(bbox.x_min) * k;
    let max_x_pt = f32::from(bbox.x_max) * k;
    let min_y_pt = -f32::from(bbox.y_max) * k;
    let max_y_pt = -f32::from(bbox.y_min) * k;

    let pad_px = 8_i32;
    let left_px = (min_x_pt * raster_scale).floor() as i32 - pad_px;
    let top_px = (min_y_pt * raster_scale).floor() as i32 - pad_px;
    let right_px = (max_x_pt * raster_scale).ceil() as i32 + pad_px;
    let bottom_px = (max_y_pt * raster_scale).ceil() as i32 + pad_px;

    let w = (right_px - left_px).max(4) as u32;
    let h = (bottom_px - top_px).max(4) as u32;

    let mut pixmap = Pixmap::new(w, h)
        .ok_or_else(|| HandwriteError::Trace(format!("Failed to allocate {w}x{h} glyph pixmap")))?;
    let mut paint = Paint::default();
    paint.set_color_rgba8(0, 0, 0, 255);
    paint.anti_alias = true;

    let transform = Transform::from_row(
        raster_scale * k,
        0.0,
        0.0,
        raster_scale * k,
        -(left_px as f32),
        -(top_px as f32),
    );
    pixmap.fill_path(&path, &paint, FillRule::Winding, transform, None);

    let mask: Vec<bool> = pixmap.pixels().iter().map(|p| p.alpha() >= 128).collect();
    if !mask.iter().any(|&v| v) {
        return Ok(Vec::new());
    }
    let strength: Vec<f32> = pixmap
        .pixels()
        .iter()
        .map(|p| f32::from(p.alpha()) * (235.0 / 255.0))
        .collect();

    let raw = extract_strokes(&mask, w as usize, h as usize, pixels_per_unit);
    let joined = remove_short_branches(join_at_junctions(&raw));
    let fitted = fit_strokes(&joined, &strength, w as usize, h as usize, pixels_per_unit);

    let origin_x_pt = left_px as f32 / raster_scale;
    let origin_y_pt = top_px as f32 / raster_scale;

    let mut result = Vec::new();
    for stroke in fitted {
        let simp = simplify(&stroke, 0.045);
        for seg in remove_immediate_returns(&simp) {
            let pts: Vec<(f32, f32)> = seg
                .points
                .into_iter()
                .map(|(ux, uy)| (origin_x_pt + ux * pt_per_unit, origin_y_pt + uy * pt_per_unit))
                .collect();
            let ws: Vec<f32> = seg.widths.into_iter().map(|uw| uw * pt_per_unit).collect();
            result.push(Stroke::new(pts, ws));
        }
    }

    Ok(result)
}
