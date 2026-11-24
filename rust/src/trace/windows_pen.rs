use crate::error::{HandwriteError, HandwriteResult};
use crate::trace::skeleton::{dist, Stroke};

/// Maximum number of stroke elements per Samsung Notes single layer (4096 minus 1 paper image).
pub const SAMSUNG_LAYER_STROKE_LIMIT: usize = 4095;

/// Visible stroke widths measured from Samsung Notes Windows PDF export.
const VISIBLE_WIDTHS: [f32; 24] = [
    0.20, 0.27, 0.40, 0.49, 0.58, 0.68, 0.80, 0.93, 1.04, 1.13, 1.23, 1.40, 1.47, 1.55, 1.75,
    2.02, 2.31, 2.79, 3.48, 4.81, 5.85, 7.67, 9.71, 12.66,
];

/// Corresponding Samsung Notes pen sizes calibrated for Windows.
const PEN_SIZES: [f32; 24] = [
    0.50, 0.65, 1.0, 1.2, 1.4, 1.6, 1.8, 2.0, 2.23, 2.43, 2.55, 2.85, 3.2, 3.53, 3.7, 4.0, 5.0,
    6.0, 7.0, 10.0, 12.0, 16.0, 20.0, 26.0,
];

/// Interpolate calibrated Samsung Notes Windows pen size for a target visible stroke width.
pub fn pen_for_width(width: f32) -> f32 {
    let last = VISIBLE_WIDTHS.len() - 1;
    if width <= VISIBLE_WIDTHS[0] {
        return PEN_SIZES[0];
    }
    if width >= VISIBLE_WIDTHS[last] {
        return PEN_SIZES[last] * width / VISIBLE_WIDTHS[last];
    }
    for i in 0..last {
        if width <= VISIBLE_WIDTHS[i + 1] {
            let t = (width - VISIBLE_WIDTHS[i]) / (VISIBLE_WIDTHS[i + 1] - VISIBLE_WIDTHS[i]);
            return PEN_SIZES[i] + t * (PEN_SIZES[i + 1] - PEN_SIZES[i]);
        }
    }
    PEN_SIZES[last]
}

/// A calibrated pen run produced by `fit_windows_pen`.
#[derive(Debug, Clone, PartialEq)]
pub struct CalibratedRun {
    pub points: Vec<(f32, f32)>,
    pub widths: Vec<f32>,
    pub pen_size: f32,
}

/// Approximate variable pressure with editable runs of calibrated fixed widths using DP.
/// Direct port of `fit_windows_pen` from `windows_pen.py`.
pub fn fit_windows_pen(
    points: &[(f32, f32)],
    widths: &[f32],
    split_cost: f32,
    width_scale: f32,
) -> Vec<CalibratedRun> {
    let n = points.len();
    if n == 0 {
        return Vec::new();
    }
    let min_w = widths.iter().copied().fold(f32::INFINITY, f32::min);
    let max_w = widths.iter().copied().fold(f32::NEG_INFINITY, f32::max);
    if max_w - min_w <= 0.12 || n < 2 {
        let mean = widths.iter().sum::<f32>() / widths.len() as f32;
        return vec![CalibratedRun {
            points: points.to_vec(),
            widths: widths.to_vec(),
            pen_size: pen_for_width(mean * width_scale),
        }];
    }

    let mut length = vec![0.0_f64; n];
    let mut ink = vec![0.0_f64; n];
    let mut ink_sq = vec![0.0_f64; n];
    for i in 1..n {
        let seg_len = f64::from(dist(points[i - 1], points[i]));
        let mid_w = 0.5 * (f64::from(widths[i - 1]) + f64::from(widths[i]));
        length[i] = length[i - 1] + seg_len;
        ink[i] = ink[i - 1] + seg_len * mid_w;
        ink_sq[i] = ink_sq[i - 1] + seg_len * mid_w * mid_w;
    }

    let mut cost = vec![f64::INFINITY; n];
    let mut cut = vec![0_usize; n];
    cost[0] = 0.0;

    let split_cost_f64 = f64::from(split_cost);
    for end in 1..n {
        let mut best_score = f64::INFINITY;
        let mut best_start = 0_usize;
        for start in 0..end {
            let span = length[end] - length[start];
            let too_short = span < 0.75 && !(end == n - 1 && start == 0);
            if too_short {
                continue;
            }
            let covered = ink[end] - ink[start];
            let residual = (ink_sq[end] - ink_sq[start]) - (covered * covered) / span.max(1e-9);
            let score = cost[start] + residual + split_cost_f64;
            if score < best_score {
                best_score = score;
                best_start = start;
            }
        }
        cut[end] = best_start;
        cost[end] = best_score;
    }

    let mut sections = Vec::new();
    let mut end = n - 1;
    while end > 0 {
        let start = cut[end];
        let average = ((ink[end] - ink[start]) / (length[end] - length[start]).max(1e-9)) as f32;
        sections.push(CalibratedRun {
            points: points[start..=end].to_vec(),
            widths: widths[start..=end].to_vec(),
            pen_size: pen_for_width(average * width_scale),
        });
        end = start;
    }
    sections.reverse();
    sections
}

/// Colored stroke ready for Samsung Notes `.page` encoding.
#[derive(Debug, Clone)]
pub struct ColoredSamsungStroke {
    pub points: Vec<(f32, f32)>,
    pub widths: Vec<f32>,
    pub color: [u8; 3],
    pub pen_size: Option<f32>,
}

/// Convert heading highlight strokes + ink strokes into Samsung Notes runs while respecting
/// the 4095 object per layer limit (progressively raising `split_cost *= 1.3` when needed).
pub fn prepare_samsung_strokes(
    strokes: &[(Stroke, [u8; 3])],
    heading_count: usize,
    windows_pen: bool,
) -> HandwriteResult<Vec<ColoredSamsungStroke>> {
    if !windows_pen {
        if strokes.len() > SAMSUNG_LAYER_STROKE_LIMIT {
            return Err(HandwriteError::Export(format!(
                "Page has {} strokes, exceeding Samsung Notes layer limit ({SAMSUNG_LAYER_STROKE_LIMIT})",
                strokes.len()
            )));
        }
        return Ok(strokes
            .iter()
            .map(|(s, c)| ColoredSamsungStroke {
                points: s.points.clone(),
                widths: s.widths.clone(),
                color: *c,
                pen_size: None,
            })
            .collect());
    }

    if strokes.len() > SAMSUNG_LAYER_STROKE_LIMIT {
        return Err(HandwriteError::Export(format!(
            "Page already has {} strokes, exceeding Samsung Notes layer limit ({SAMSUNG_LAYER_STROKE_LIMIT})",
            strokes.len()
        )));
    }

    let mut split_cost = 0.11_f32;
    loop {
        let mut out = Vec::with_capacity(strokes.len());
        for (idx, (stroke, color)) in strokes.iter().enumerate() {
            let width_scale = if idx < heading_count { 1.0 } else { 0.8 };
            for run in fit_windows_pen(&stroke.points, &stroke.widths, split_cost, width_scale) {
                out.push(ColoredSamsungStroke {
                    points: run.points,
                    widths: run.widths,
                    color: *color,
                    pen_size: Some(run.pen_size),
                });
            }
        }
        if out.len() <= SAMSUNG_LAYER_STROKE_LIMIT {
            return Ok(out);
        }
        split_cost *= 1.3;
        if split_cost > 1e6 {
            return Err(HandwriteError::Export(
                "Unable to fit strokes under Samsung Notes 4095-object layer limit".to_string(),
            ));
        }
    }
}
