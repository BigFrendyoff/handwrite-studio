use std::collections::HashSet;
use std::sync::atomic::{AtomicBool, Ordering};

use rayon::prelude::*;

use crate::error::{HandwriteError, HandwriteResult};
use crate::trace::skeleton::{quantize_32, Stroke};

/// Leave small detached marks alone and omit short branches at ink junctions.
/// Direct port of `remove_short_branches` from `smooth_strokes.py`.
pub fn remove_short_branches(strokes: Vec<Stroke>) -> Vec<Stroke> {
    #[derive(Hash, PartialEq, Eq, Clone, Copy)]
    struct PointKey(u32, u32);
    fn key(p: (f32, f32)) -> PointKey {
        PointKey(p.0.to_bits(), p.1.to_bits())
    }

    let lengths: Vec<f32> = strokes.iter().map(Stroke::length).collect();
    let mut main_vertices: HashSet<PointKey> = HashSet::new();
    for (stroke, &len) in strokes.iter().zip(&lengths) {
        if len >= 0.75 {
            for &p in &stroke.points {
                main_vertices.insert(key(p));
            }
        }
    }

    strokes
        .into_iter()
        .zip(lengths)
        .filter(|(stroke, len)| {
            if *len >= 0.75 {
                return true;
            }
            let Some(&first) = stroke.points.first() else {
                return false;
            };
            let Some(&last) = stroke.points.last() else {
                return false;
            };
            !main_vertices.contains(&key(first)) && !main_vertices.contains(&key(last))
        })
        .map(|(stroke, _)| stroke)
        .collect()
}

fn smooth_series(series: &[f32], weights: &[f32], closed: bool) -> Vec<f32> {
    let n = series.len();
    if n == 0 {
        return Vec::new();
    }
    let radius = weights.len() / 2;
    let mut result = vec![0.0_f32; n];

    if closed && n > 1 {
        let m = n - 1;
        for i in 0..m {
            let mut acc = 0.0_f32;
            for (k, &w) in weights.iter().enumerate() {
                let offset = k as isize - radius as isize;
                let idx = ((i as isize + offset).rem_euclid(m as isize)) as usize;
                acc += series[idx] * w;
            }
            result[i] = acc;
        }
        result[n - 1] = result[0];
        return result;
    }

    for i in 0..n {
        let mut acc = 0.0_f32;
        for (k, &w) in weights.iter().enumerate() {
            let offset = k as isize - radius as isize;
            let idx = (i as isize + offset).clamp(0, (n - 1) as isize) as usize;
            acc += series[idx] * w;
        }
        result[i] = acc;
    }
    result[0] = series[0];
    result[n - 1] = series[n - 1];
    result
}

#[inline]
fn sample_ink(ink: &[f32], width: usize, height: usize, x: f32, y: f32) -> f32 {
    if width < 2 || height < 2 {
        return 0.0;
    }
    let cx = x.clamp(0.0, width as f32 - 1.001);
    let cy = y.clamp(0.0, height as f32 - 1.001);
    let left = cx as usize;
    let top = cy as usize;
    let fx = cx - left as f32;
    let fy = cy - top as f32;
    let row0 = top * width;
    let row1 = (top + 1) * width;
    let above = (1.0 - fx) * ink[row0 + left] + fx * ink[row0 + left + 1];
    let below = (1.0 - fx) * ink[row1 + left] + fx * ink[row1 + left + 1];
    (1.0 - fy) * above + fy * below
}

fn measure_side_point(
    ink: &[f32],
    width: usize,
    height: usize,
    px: f32,
    py: f32,
    nx: f32,
    ny: f32,
    reach: f32,
) -> f32 {
    const THRESHOLD: f32 = 110.0;
    let mut prev_dist = 0.0_f32;
    let mut prev_val = sample_ink(ink, width, height, px, py);
    let mut distance = 0.5_f32;
    while distance <= reach + 1e-4 {
        let val = sample_ink(ink, width, height, px + nx * distance, py + ny * distance);
        if val < THRESHOLD {
            let interval = (prev_val - val).max(0.001);
            let frac = ((prev_val - THRESHOLD) / interval).clamp(0.0, 1.0);
            return prev_dist + (distance - prev_dist) * frac;
        }
        prev_dist = distance;
        prev_val = val;
        distance += 0.5;
    }
    f32::NAN
}

/// Smooth pixel stair-steps, then fit widths and centerlines across the ink signal.
/// Direct port of `fit_strokes` from `smooth_strokes.py`.
pub fn fit_strokes(
    strokes: &[Stroke],
    ink_strength: &[f32],
    width: usize,
    height: usize,
    pixels_per_point: f32,
) -> Vec<Stroke> {
    let never = AtomicBool::new(false);
    fit_strokes_cancellable(strokes, ink_strength, width, height, pixels_per_point, &never)
        .unwrap_or_default()
}

/// Cooperatively cancellable parallel version of `fit_strokes`.
pub fn fit_strokes_cancellable(
    strokes: &[Stroke],
    ink_strength: &[f32],
    width: usize,
    height: usize,
    pixels_per_point: f32,
    cancel_flag: &AtomicBool,
) -> HandwriteResult<Vec<Stroke>> {
    const POS_W: [f32; 5] = [1.0 / 16.0, 4.0 / 16.0, 6.0 / 16.0, 4.0 / 16.0, 1.0 / 16.0];
    const PRES_W: [f32; 3] = [0.25, 0.5, 0.25];

    let reach = 4.5 * pixels_per_point;

    let results: HandwriteResult<Vec<Option<Stroke>>> = strokes
        .par_iter()
        .map(|stroke| {
            if cancel_flag.load(Ordering::Relaxed) {
                return Err(HandwriteError::Cancelled);
            }
            let n = stroke.points.len();
            if n == 0 {
                return Ok(None);
            }
            let closed = stroke.is_closed();
            let xs: Vec<f32> = stroke.points.iter().map(|p| p.0).collect();
            let ys: Vec<f32> = stroke.points.iter().map(|p| p.1).collect();
            let mut sx = smooth_series(&xs, &POS_W, closed);
            let mut sy = smooth_series(&ys, &POS_W, closed);

            // Compute normals using 2-step symmetric differences matching `padded[4:] - padded[:-4]`.
            let mut normals = Vec::with_capacity(n);
            for i in 0..n {
                let (prev_idx, next_idx) = if closed && n > 1 {
                    let m = (n - 1) as isize;
                    let base = (i % (n - 1)) as isize;
                    (
                        (base - 2).rem_euclid(m) as usize,
                        (base + 2).rem_euclid(m) as usize,
                    )
                } else {
                    (i.saturating_sub(2), (i + 2).min(n - 1))
                };
                let tx = sx[next_idx] - sx[prev_idx];
                let ty = sy[next_idx] - sy[prev_idx];
                let nx = -ty;
                let ny = tx;
                let len = nx.hypot(ny).max(0.001);
                normals.push((nx / len, ny / len));
            }

            let mut offsets = vec![0.0_f32; n];
            let mut new_widths = stroke.widths.clone();

            for i in 0..n {
                let cx = sx[i] * pixels_per_point - 0.5;
                let cy = sy[i] * pixels_per_point - 0.5;
                let (nx, ny) = normals[i];
                let a = measure_side_point(ink_strength, width, height, cx, cy, nx, ny, reach)
                    / pixels_per_point;
                let b = measure_side_point(ink_strength, width, height, cx, cy, -nx, -ny, reach)
                    / pixels_per_point;
                let cross = a + b;
                let w0 = stroke.widths[i];
                let valid = cross.is_finite() && cross <= w0 * 1.45 + 0.15 && cross >= w0 * 0.68;
                if valid {
                    offsets[i] = ((a - b) * 0.5).clamp(-0.38, 0.38);
                    new_widths[i] = w0 + 0.8 * (cross - w0);
                }
            }

            let mut smoothed_off = smooth_series(&offsets, &PRES_W, closed);
            if !closed && n >= 1 {
                smoothed_off[0] = 0.0;
                smoothed_off[n - 1] = 0.0;
            }
            for i in 0..n {
                sx[i] += 0.9 * smoothed_off[i] * normals[i].0;
                sy[i] += 0.9 * smoothed_off[i] * normals[i].1;
            }

            let smoothed_w: Vec<f32> = smooth_series(&new_widths, &PRES_W, closed)
                .into_iter()
                .map(|w| w.max(0.12))
                .collect();

            let q_points: Vec<(f32, f32)> = sx
                .into_iter()
                .zip(sy)
                .map(|(x, y)| (quantize_32(x), quantize_32(y)))
                .collect();
            Ok(Some(Stroke::new(q_points, smoothed_w)))
        })
        .collect();

    Ok(results?.into_iter().flatten().collect())
}
