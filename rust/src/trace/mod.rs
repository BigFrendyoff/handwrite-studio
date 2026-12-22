pub mod fast_cache;
pub mod skeleton;
pub mod smooth;
pub mod tune;
pub mod windows_pen;

use std::sync::atomic::{AtomicBool, AtomicU32, AtomicUsize, Ordering};
use std::sync::Mutex;

use rayon::prelude::*;

use crate::error::{HandwriteError, HandwriteResult};
use crate::layout::{HighlightLine, LaidOutDocument, LaidOutPage};
use crate::model::TraceMode;
use crate::parallel::{compute_pool, high_accuracy_page_concurrency};
use crate::preview::render_page_ink_alpha;

pub use fast_cache::FastGlyphStrokeCache;
pub use skeleton::{
    extract_strokes, extract_strokes_cancellable, ink_widths, join_at_junctions, quantize_32,
    remove_immediate_returns, simplify, thin, trace_skeleton, InkRenderer, Stroke,
};
pub use smooth::{fit_strokes, fit_strokes_cancellable, remove_short_branches};
pub use tune::{tune_strokes, tune_strokes_cancellable};
pub use windows_pen::{
    fit_windows_pen, pen_for_width, prepare_samsung_strokes, CalibratedRun, ColoredSamsungStroke,
    SAMSUNG_LAYER_STROKE_LIMIT,
};

/// Convert vector heading highlights into subdivided strokes matching `notebook_pdf.py`.
pub fn highlight_strokes(highlights: &[HighlightLine]) -> Vec<(Stroke, [u8; 3])> {
    let mut out = Vec::with_capacity(highlights.len());
    for hl in highlights {
        let d = (hl.x2_pt - hl.x1_pt).hypot(hl.y2_pt - hl.y1_pt);
        let segments = (d / 4.0).ceil().max(1.0) as usize;
        let mut pts = Vec::with_capacity(segments + 1);
        for i in 0..=segments {
            let t = i as f32 / segments as f32;
            let x = quantize_32(hl.x1_pt + (hl.x2_pt - hl.x1_pt) * t);
            let y = quantize_32(hl.y1_pt + (hl.y2_pt - hl.y1_pt) * t);
            pts.push((x, y));
        }
        let widths = vec![hl.width_pt; pts.len()];
        out.push((Stroke::new(pts, widths), hl.color));
    }
    out
}

/// Trace all ink strokes on a single page in `HighAccuracy` mode:
/// - Standard pages (`width <= 900 pt`): 576 dpi (`8 px/pt`, `1 unit = 1 pt`).
/// - Large Huawei pages (`width > 900 pt`): 144 dpi (`2 px/pt`, `1 unit = 4 pt`, matching `pdf-to-hinote/scripts/convert.py`).
/// Splits occupied ink bands so peak RAM stays modest and checks `cancel_flag` throughout.
pub fn trace_page_high_accuracy(
    page: &LaidOutPage,
    font_bytes: &[u8],
    cancel_flag: &AtomicBool,
) -> HandwriteResult<Vec<Stroke>> {
    if cancel_flag.load(Ordering::Relaxed) {
        return Err(HandwriteError::Cancelled);
    }

    let raster_scale = if page.width_pt > 900.0 { 2.0_f32 } else { 8.0_f32 };
    let pixels_per_unit = 8.0_f32;
    let pt_per_unit = pixels_per_unit / raster_scale;

    let full_height = ((page.height_pt * raster_scale).round() as u32).max(1);
    let rendered = render_page_ink_alpha(page, font_bytes, raster_scale, 0, full_height)?;
    let w = rendered.width as usize;
    let h = rendered.height as usize;

    // Find tight bounding box of ink on the page (matching `pdf-to-hinote/scripts/convert.py`).
    let mut min_x = w;
    let mut max_x = 0;
    let mut min_y = h;
    let mut max_y = 0;
    for y in 0..h {
        let row = &rendered.alpha[y * w..(y + 1) * w];
        for (x, &a) in row.iter().enumerate() {
            if a >= 128 {
                if x < min_x {
                    min_x = x;
                }
                if x + 1 > max_x {
                    max_x = x + 1;
                }
                if y < min_y {
                    min_y = y;
                }
                if y + 1 > max_y {
                    max_y = y + 1;
                }
            }
        }
    }

    if min_x >= max_x || min_y >= max_y {
        return Ok(Vec::new());
    }

    let pad = 12_usize;
    let crop_left = min_x.saturating_sub(pad);
    let crop_top = min_y.saturating_sub(pad);
    let crop_right = (max_x + pad).min(w);
    let crop_bottom = (max_y + pad).min(h);
    let crop_w = crop_right - crop_left;
    let crop_h = crop_bottom - crop_top;

    let mut mask = vec![false; crop_w * crop_h];
    let mut strength = vec![0.0_f32; crop_w * crop_h];
    for cy in 0..crop_h {
        let src_row = &rendered.alpha[(crop_top + cy) * w + crop_left..(crop_top + cy) * w + crop_right];
        let m_row = &mut mask[cy * crop_w..(cy + 1) * crop_w];
        let s_row = &mut strength[cy * crop_w..(cy + 1) * crop_w];
        for i in 0..crop_w {
            let a = src_row[i];
            m_row[i] = a >= 128;
            s_row[i] = f32::from(a) * (235.0 / 255.0);
        }
    }
    drop(rendered);

    if cancel_flag.load(Ordering::Relaxed) {
        return Err(HandwriteError::Cancelled);
    }

    let raw = extract_strokes_cancellable(&mask, crop_w, crop_h, pixels_per_unit, cancel_flag)?;
    drop(mask);
    if raw.is_empty() {
        return Ok(Vec::new());
    }
    if cancel_flag.load(Ordering::Relaxed) {
        return Err(HandwriteError::Cancelled);
    }

    let joined = remove_short_branches(join_at_junctions(&raw));
    let fitted = fit_strokes_cancellable(&joined, &strength, crop_w, crop_h, pixels_per_unit, cancel_flag)?;
    let mut curves = Vec::new();
    for stroke in fitted {
        let simp = simplify(&stroke, 0.045);
        curves.extend(remove_immediate_returns(&simp));
    }

    if cancel_flag.load(Ordering::Relaxed) {
        return Err(HandwriteError::Cancelled);
    }

    let tuned = tune_strokes_cancellable(&curves, &strength, crop_w, crop_h, pixels_per_unit, cancel_flag)?;

    let offset_x_pt = crop_left as f32 / raster_scale;
    let offset_y_pt = crop_top as f32 / raster_scale;

    let mut final_strokes = Vec::with_capacity(tuned.len());
    for stroke in tuned {
        let pts: Vec<(f32, f32)> = stroke
            .points
            .into_iter()
            .map(|(ux, uy)| {
                (
                    quantize_32(offset_x_pt + ux * pt_per_unit),
                    quantize_32(offset_y_pt + uy * pt_per_unit),
                )
            })
            .collect();
        let ws: Vec<f32> = stroke.widths.into_iter().map(|uw| uw * pt_per_unit).collect();
        final_strokes.extend(remove_immediate_returns(&Stroke::new(pts, ws)));
    }

    Ok(final_strokes)
}

/// Trace every page of a laid-out document in parallel via the dynamic `compute_pool()`,
/// supporting both `Fast` and `HighAccuracy` modes, cancellation via `AtomicBool`,
/// and per-page progress callbacks.
pub fn trace_document_pages<F>(
    doc: &LaidOutDocument,
    font_bytes: &[u8],
    mode: TraceMode,
    cancel_flag: &AtomicBool,
    on_page_done: F,
) -> HandwriteResult<Vec<Vec<Stroke>>>
where
    F: Fn(u32, u32) + Sync,
{
    if doc.pages.is_empty() {
        return Ok(Vec::new());
    }

    let total = doc.pages.len() as u32;
    let completed = AtomicU32::new(0);

    compute_pool().install(|| match mode {
        TraceMode::Fast => {
            if cancel_flag.load(Ordering::Relaxed) {
                return Err(HandwriteError::Cancelled);
            }
            let fast_cache = FastGlyphStrokeCache::new();
            fast_cache.prewarm_document(doc, font_bytes, cancel_flag)?;

            let results: Vec<HandwriteResult<Vec<Stroke>>> = doc
                .pages
                .par_iter()
                .map(|page| {
                    if cancel_flag.load(Ordering::Relaxed) {
                        return Err(HandwriteError::Cancelled);
                    }
                    let strokes = fast_cache.trace_page(page, font_bytes)?;
                    let done = completed.fetch_add(1, Ordering::Relaxed) + 1;
                    on_page_done(done, total);
                    Ok(strokes)
                })
                .collect();
            results.into_iter().collect()
        }
        TraceMode::HighAccuracy => {
            // Dynamically bound simultaneous full-page rasters by cores + RAM budget,
            // without lockstep chunk barriers. Idle threads in `compute_pool()` automatically
            // assist inner per-page `fit_strokes` and `tune_strokes` stages.
            let first_page = &doc.pages[0];
            let max_concurrent =
                high_accuracy_page_concurrency(first_page.width_pt, first_page.height_pt)
                    .min(doc.pages.len())
                    .max(1);
            let next_idx = AtomicUsize::new(0);
            let slots: Vec<Mutex<Option<HandwriteResult<Vec<Stroke>>>>> = (0..doc.pages.len())
                .map(|_| Mutex::new(None))
                .collect();

            (0..max_concurrent).into_par_iter().for_each(|_| loop {
                let idx = next_idx.fetch_add(1, Ordering::Relaxed);
                if idx >= doc.pages.len() {
                    break;
                }
                let result = if cancel_flag.load(Ordering::Relaxed) {
                    Err(HandwriteError::Cancelled)
                } else {
                    match trace_page_high_accuracy(&doc.pages[idx], font_bytes, cancel_flag) {
                        Ok(strokes) => {
                            let done = completed.fetch_add(1, Ordering::Relaxed) + 1;
                            on_page_done(done, total);
                            Ok(strokes)
                        }
                        Err(err) => Err(err),
                    }
                };
                if let Ok(mut slot) = slots[idx].lock() {
                    *slot = Some(result);
                }
            });

            slots
                .into_iter()
                .map(|slot| {
                    slot.into_inner()
                        .map_err(|_| HandwriteError::Trace("Trace slot lock poisoned".to_string()))?
                        .unwrap_or(Err(HandwriteError::Cancelled))
                })
                .collect()
        }
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Port of `test_straight_width_is_independent_of_pixel_phase` from `test_ink_geometry.py`.
    #[test]
    fn straight_width_is_independent_of_pixel_phase() {
        let scale = 8.0_f32;
        let mut renderer = InkRenderer::new(160, 80, scale).unwrap();
        for width in [0.5_f32, 0.75, 1.0, 1.5] {
            for phase in [0.0_f32, 0.03125, 0.0625, 0.09375] {
                let y = 5.0 + phase;
                let stroke = Stroke::new(vec![(1.0, y), (19.0, y)], vec![width, width]);
                let alpha = renderer.draw(&[stroke], (0.0, 0.0));
                let mut profile = vec![0.0_f64; 80];
                for row in 0..80 {
                    let mut sum = 0.0_f64;
                    for col in 32..128 {
                        sum += f64::from(alpha[row * 160 + col]) / 255.0;
                    }
                    profile[row] = sum / 96.0;
                }
                let profile_sum: f64 = profile.iter().sum();
                let measured_width = profile_sum / f64::from(scale);
                assert!(
                    (measured_width - f64::from(width)).abs() < 0.01,
                    "width={width}, phase={phase}: got {measured_width}"
                );
                let centroid: f64 = profile
                    .iter()
                    .enumerate()
                    .map(|(row, &v)| v * (row as f64 + 0.5) / f64::from(scale))
                    .sum::<f64>()
                    / profile_sum;
                assert!(
                    (centroid - f64::from(y)).abs() < 0.01,
                    "width={width}, phase={phase}: centroid got {centroid}, expected {y}"
                );
            }
        }
    }

    /// Port of `test_fit_recovers_width_and_position` from `test_ink_geometry.py`.
    #[test]
    fn fit_recovers_width_and_position() {
        let scale = 8.0_f32;
        let w = 160_usize;
        let h = 80_usize;
        let mut renderer = InkRenderer::new(w as u32, h as u32, scale).unwrap();
        let points = vec![
            (2.0, 5.0),
            (5.0, 5.0),
            (8.0, 5.0),
            (11.0, 5.0),
            (14.0, 5.0),
            (17.0, 5.0),
        ];
        let target_stroke = Stroke::new(points.clone(), vec![0.75; points.len()]);
        let target_u8 = renderer.draw(&[target_stroke], (0.0, 0.0));
        let target: Vec<f32> = target_u8.iter().map(|&v| f32::from(v) / 255.0).collect();
        let strength: Vec<f32> = target.iter().map(|&v| v * 235.0).collect();

        let guess = Stroke::new(
            points.iter().map(|&(x, y)| (x, y + 0.125)).collect(),
            vec![0.5; points.len()],
        );
        let orig_u8 = renderer.draw(std::slice::from_ref(&guess), (0.0, 0.0));
        let orig_err: f32 = orig_u8
            .iter()
            .zip(&target)
            .map(|(&a, &t)| (f32::from(a) / 255.0 - t).abs())
            .sum();

        let tuned = tune_strokes(&[guess], &strength, w, h, scale);
        let tuned_u8 = renderer.draw(&tuned, (0.0, 0.0));
        let tuned_err: f32 = tuned_u8
            .iter()
            .zip(&target)
            .map(|(&a, &t)| (f32::from(a) / 255.0 - t).abs())
            .sum();

        assert!(
            tuned_err < orig_err * 0.3,
            "tuned_err={tuned_err}, orig_err={orig_err}"
        );
        let mut profile_sum = 0.0_f64;
        for row in 0..h {
            let mut row_mean = 0.0_f64;
            for col in 32..128 {
                row_mean += f64::from(tuned_u8[row * w + col]) / 255.0;
            }
            profile_sum += row_mean / 96.0;
        }
        let recovered_width = profile_sum / f64::from(scale);
        assert!(
            (recovered_width - 0.75).abs() < 0.05,
            "recovered_width={recovered_width}"
        );
    }

    /// Port of `test_thinning_keeps_detached_dots` from `test_ink_geometry.py`.
    #[test]
    fn thinning_keeps_detached_dots() {
        let mut mask = vec![false; 32 * 32];
        for y in 3..5 {
            for x in 3..5 {
                mask[y * 32 + x] = true;
            }
        }
        for y in 12..28 {
            for x in 12..16 {
                mask[y * 32 + x] = true;
            }
        }
        let paths = extract_strokes(&mask, 32, 32, 8.0);
        assert!(
            paths.iter().any(|s| s.points.iter().all(|&(_, y)| y < 1.0)),
            "Detached 2x2 dot must survive Zhang-Suen thinning"
        );
        assert!(
            paths.iter().any(|s| s.points.iter().all(|&(_, y)| y > 1.0)),
            "Main stroke body must survive thinning"
        );
    }

    /// Port of `test_windows_pen_runs_share_endpoints_and_keep_width_changes` from `test_ink_geometry.py`.
    #[test]
    fn windows_pen_runs_share_endpoints_and_keep_width_changes() {
        let points: Vec<(f32, f32)> = (0..9).map(|x| (x as f32, 4.0)).collect();
        let widths = vec![0.5, 0.5, 0.5, 0.5, 1.5, 1.5, 1.5, 1.5, 1.5];
        let runs = fit_windows_pen(&points, &widths, 0.11, 0.8);
        assert!(runs.len() >= 2);
        let mut rebuilt = vec![runs[0].points[0]];
        for run in &runs {
            rebuilt.extend_from_slice(&run.points[1..]);
        }
        assert_eq!(rebuilt, points);
        for pair in runs.windows(2) {
            assert_eq!(pair[0].points.last(), pair[1].points.first());
        }
        assert!(runs.first().unwrap().pen_size < runs.last().unwrap().pen_size);
    }
}
