use std::f32::consts::PI;

use crate::trace::skeleton::{dist, quantize_32, InkRenderer, Stroke};

struct TileInfo {
    left: usize,
    top: usize,
    tile_w: usize,
    tile_h: usize,
    origin: (f32, f32),
    shape: Vec<u8>,
}

fn compute_stroke_tile(
    stroke: &Stroke,
    width: usize,
    height: usize,
    scale: f32,
) -> (usize, usize, usize, usize, (f32, f32)) {
    let mut min_x = f32::INFINITY;
    let mut max_x = f32::NEG_INFINITY;
    let mut min_y = f32::INFINITY;
    let mut max_y = f32::NEG_INFINITY;
    let mut max_w = 0.0_f32;
    for (&(x, y), &w) in stroke.points.iter().zip(&stroke.widths) {
        min_x = min_x.min(x);
        max_x = max_x.max(x);
        min_y = min_y.min(y);
        max_y = max_y.max(y);
        max_w = max_w.max(w);
    }
    let padding = ((max_w * 0.5 + 0.75) * scale).ceil() as isize + 2;
    let left = ((min_x * scale).floor() as isize - padding).clamp(0, width as isize) as usize;
    let right = ((max_x * scale).ceil() as isize + padding).clamp(0, width as isize) as usize;
    let top = ((min_y * scale).floor() as isize - padding).clamp(0, height as isize) as usize;
    let bottom = ((max_y * scale).ceil() as isize + padding).clamp(0, height as isize) as usize;
    let tile_w = right.saturating_sub(left).max(1);
    let tile_h = bottom.saturating_sub(top).max(1);
    (
        left,
        top,
        tile_w,
        tile_h,
        (left as f32 / scale, top as f32 / scale),
    )
}

/// Fit positions and widths against antialiased ink using tile-based occupancy and
/// subpixel coordinate descent. Direct port of `tune_strokes` from `smooth_strokes.py`.
pub fn tune_strokes(
    strokes: &[Stroke],
    strength: &[f32],
    width: usize,
    height: usize,
    scale: f32,
) -> Vec<Stroke> {
    if strokes.is_empty() || width == 0 || height == 0 {
        return Vec::new();
    }

    let mut occupancy = vec![0_u32; width * height];
    let mut tiles = Vec::with_capacity(strokes.len());

    for stroke in strokes {
        let (left, top, tile_w, tile_h, origin) = compute_stroke_tile(stroke, width, height, scale);
        let mut renderer = InkRenderer::new(tile_w as u32, tile_h as u32, scale)
            .expect("tile renderer allocation");
        let shape = renderer.draw(std::slice::from_ref(stroke), origin);
        for ty in 0..tile_h {
            let gy = top + ty;
            if gy >= height {
                break;
            }
            let occ_row = &mut occupancy[gy * width + left..(gy * width + left + tile_w).min((gy + 1) * width)];
            let shp_row = &shape[ty * tile_w..ty * tile_w + occ_row.len()];
            for (o, &s) in occ_row.iter_mut().zip(shp_row) {
                *o = o.saturating_add(u32::from(s));
            }
        }
        tiles.push(TileInfo {
            left,
            top,
            tile_w,
            tile_h,
            origin,
            shape,
        });
    }

    let mut out = Vec::with_capacity(strokes.len());

    for (stroke, tile) in strokes.iter().zip(tiles.into_iter()) {
        let n = stroke.points.len();
        if n < 2 {
            out.push(stroke.clone());
            continue;
        }

        // Remove this stroke from occupancy and precompute per-tile target/available/remainder.
        let tile_pixels = tile.tile_w * tile.tile_h;
        let mut available = vec![0.0_f32; tile_pixels];
        let mut remainder = vec![0.0_f32; tile_pixels];

        for ty in 0..tile.tile_h {
            let gy = tile.top + ty;
            if gy >= height {
                break;
            }
            let row_len = (tile.left + tile.tile_w).min(width) - tile.left;
            for tx in 0..row_len {
                let g_idx = gy * width + tile.left + tx;
                let t_idx = ty * tile.tile_w + tx;
                occupancy[g_idx] = occupancy[g_idx].saturating_sub(u32::from(tile.shape[t_idx]));
                let target = (strength[g_idx] / 235.0).clamp(0.0, 1.0);
                let other = (occupancy[g_idx].min(255) as f32) / 255.0;
                available[t_idx] = (1.0 - other) / 255.0;
                remainder[t_idx] = target - other;
            }
        }

        let error_of = |shape: &[u8]| -> f32 {
            shape
                .iter()
                .zip(available.iter().zip(remainder.iter()))
                .map(|(&s, (&av, &rem))| {
                    let d = f32::from(s) * av - rem;
                    d * d
                })
                .sum()
        };

        let mut renderer = InkRenderer::new(tile.tile_w as u32, tile.tile_h as u32, scale)
            .expect("tile renderer allocation");
        let mut best_points = stroke.points.clone();
        let mut best_widths = stroke.widths.clone();
        let mut best_shape = tile.shape;
        let mut best_error = error_of(&best_shape);

        let minimum: Vec<f32> = stroke
            .widths
            .iter()
            .map(|&w| (w - 0.45).max(0.12))
            .collect();
        let maximum: Vec<f32> = stroke.widths.iter().map(|&w| w + 0.45).collect();

        let mut lengths = vec![0.0_f32; n];
        for i in 1..n {
            lengths[i] = lengths[i - 1] + dist(stroke.points[i - 1], stroke.points[i]);
        }
        let total_len = lengths[n - 1];

        let closed = stroke.is_closed();
        let mut tangents = Vec::with_capacity(n);
        for i in 0..n {
            let (prev, next) = if closed && n > 1 {
                let m = n - 1;
                let base = i % m;
                (
                    stroke.points[(base + m - 1) % m],
                    stroke.points[(base + 1) % m],
                )
            } else {
                (
                    stroke.points[i.saturating_sub(1)],
                    stroke.points[(i + 1).min(n - 1)],
                )
            };
            let tx = next.0 - prev.0;
            let ty = next.1 - prev.1;
            let len = tx.hypot(ty).max(0.001);
            tangents.push((tx / len, ty / len));
        }
        let normals: Vec<(f32, f32)> = tangents.iter().map(|&(tx, ty)| (-ty, tx)).collect();

        macro_rules! try_fit {
            ($cand_pts:expr, $cand_ws:expr) => {{
                let cand_stroke = Stroke::new($cand_pts, $cand_ws);
                let shp = renderer.draw(std::slice::from_ref(&cand_stroke), tile.origin);
                let val = error_of(&shp);
                if val < best_error - 0.001 {
                    best_points = cand_stroke.points;
                    best_widths = cand_stroke.widths;
                    best_shape = shp;
                    best_error = val;
                }
            }};
        }

        let validate_move = |cand: &[(f32, f32)]| -> bool {
            // Reject immediate double-backs, excessive displacement (> 0.375 pt), or zero-length steps.
            for i in 0..cand.len().saturating_sub(2) {
                if cand[i] == cand[i + 2] {
                    return false;
                }
            }
            for i in 0..cand.len().saturating_sub(1) {
                if cand[i] == cand[i + 1] {
                    return false;
                }
            }
            for (&c, &orig) in cand.iter().zip(stroke.points.iter()) {
                if dist(c, orig) > 0.375 {
                    return false;
                }
            }
            true
        };

        // 1. Global width shifts.
        for correction in [-0.25_f32, 0.25, -0.125, 0.125, -0.0625, 0.0625] {
            let cand_w: Vec<f32> = stroke
                .widths
                .iter()
                .enumerate()
                .map(|(i, &w)| (w + correction).clamp(minimum[i], maximum[i]))
                .collect();
            try_fit!(stroke.points.clone(), cand_w);
        }

        // 2. Local refitting for short marks vs longer strokes.
        if total_len < 0.4 {
            for axis in [(1.0_f32, 0.0_f32), (0.0_f32, 1.0_f32)] {
                let anchor = best_points.clone();
                for offset in [-0.125_f32, 0.125] {
                    let cand: Vec<(f32, f32)> = anchor
                        .iter()
                        .map(|&(x, y)| (quantize_32(x + axis.0 * offset), quantize_32(y + axis.1 * offset)))
                        .collect();
                    if validate_move(&cand) {
                        try_fit!(cand, best_widths.clone());
                    }
                }
            }
        } else {
            let count = ((total_len / 1.8).round() as usize).max(1);
            let center_count = if closed { count } else { count + 1 };
            let centers: Vec<f32> = (0..center_count)
                .map(|k| {
                    if count == 0 {
                        0.0
                    } else {
                        total_len * (k as f32) / (count as f32)
                    }
                })
                .collect();

            for (width_step, shift) in [(0.15_f32, 0.125_f32), (0.075, 0.0625)] {
                for &middle in &centers {
                    let taper: Vec<f32> = lengths
                        .iter()
                        .map(|&l| {
                            let mut delta = (l - middle).abs();
                            if closed {
                                delta = delta.min(total_len - delta);
                            }
                            0.5 * (1.0 + (PI * (delta / 1.65).min(1.0)).cos())
                        })
                        .collect();

                    let anchor_w = best_widths.clone();
                    for correction in [-width_step, width_step] {
                        let cand_w: Vec<f32> = anchor_w
                            .iter()
                            .enumerate()
                            .map(|(i, &w)| (w + correction * taper[i]).clamp(minimum[i], maximum[i]))
                            .collect();
                        try_fit!(best_points.clone(), cand_w);
                    }

                    let anchor_p = best_points.clone();
                    for offset in [-shift, shift] {
                        let cand_p: Vec<(f32, f32)> = anchor_p
                            .iter()
                            .enumerate()
                            .map(|(i, &(x, y))| {
                                let d = offset * taper[i];
                                (
                                    quantize_32(x + normals[i].0 * d),
                                    quantize_32(y + normals[i].1 * d),
                                )
                            })
                            .collect();
                        if validate_move(&cand_p) {
                            try_fit!(cand_p, best_widths.clone());
                        }
                    }
                }
            }

            if !closed {
                for endpoint in [0_usize, n - 1] {
                    let anchor_p = best_points.clone();
                    for offset in [-0.125_f32, 0.125] {
                        let mut cand_p = anchor_p.clone();
                        cand_p[endpoint] = (
                            quantize_32(cand_p[endpoint].0 + tangents[endpoint].0 * offset),
                            quantize_32(cand_p[endpoint].1 + tangents[endpoint].1 * offset),
                        );
                        if validate_move(&cand_p) {
                            try_fit!(cand_p, best_widths.clone());
                        }
                    }
                }
            }
        }

        // Write tuned stroke back into global occupancy.
        for ty in 0..tile.tile_h {
            let gy = tile.top + ty;
            if gy >= height {
                break;
            }
            let row_len = (tile.left + tile.tile_w).min(width) - tile.left;
            for tx in 0..row_len {
                let g_idx = gy * width + tile.left + tx;
                let t_idx = ty * tile.tile_w + tx;
                occupancy[g_idx] = occupancy[g_idx].saturating_add(u32::from(best_shape[t_idx]));
            }
        }

        out.push(Stroke::new(best_points, best_widths));
    }

    out
}
