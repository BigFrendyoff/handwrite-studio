use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};
use std::sync::atomic::{AtomicBool, Ordering};

use rayon::prelude::*;
use tiny_skia::{FillRule, Paint, PathBuilder, Pixmap, Transform};

use crate::error::{HandwriteError, HandwriteResult};

/// A single variable-width polyline stroke in page points (Y-down).
#[derive(Debug, Clone, PartialEq)]
pub struct Stroke {
    pub points: Vec<(f32, f32)>,
    pub widths: Vec<f32>,
}

impl Stroke {
    pub fn new(points: Vec<(f32, f32)>, widths: Vec<f32>) -> Self {
        debug_assert_eq!(points.len(), widths.len());
        Self { points, widths }
    }

    pub fn is_closed(&self) -> bool {
        self.points.len() > 3 && self.points.first() == self.points.last()
    }

    pub fn length(&self) -> f32 {
        self.points
            .windows(2)
            .map(|w| dist(w[0], w[1]))
            .sum()
    }
}

#[inline]
pub fn dist(a: (f32, f32), b: (f32, f32)) -> f32 {
    (b.0 - a.0).hypot(b.1 - a.1)
}

#[inline]
pub fn quantize_32(v: f32) -> f32 {
    (v * 32.0).round() / 32.0
}

/// Keep one pixel when a thinning pass would erase a detached 2x2 mark.
/// Direct port of `retain_isolated_marks` from `ink_geometry.py`.
fn retain_isolated_marks(
    pixels: &[bool],
    pad_w: usize,
    mask_w: usize,
    mask_h: usize,
    removable: &mut [bool],
) {
    if mask_w < 2 || mask_h < 2 {
        return;
    }
    let mut keep_positions: Vec<(usize, usize)> = Vec::new();
    for r in 0..(mask_h - 1) {
        for c in 0..(mask_w - 1) {
            let tl = removable[r * mask_w + c];
            let tr = removable[r * mask_w + c + 1];
            let bl = removable[(r + 1) * mask_w + c];
            let br = removable[(r + 1) * mask_w + c + 1];
            let candidate = (tl && br && (tr || bl)) || (tr && bl && (tl || br));
            if !candidate {
                continue;
            }
            let mut isolated = true;
            'ring: for dy in 0..4 {
                for dx in 0..4 {
                    let mut present = pixels[(r + dy) * pad_w + (c + dx)];
                    if (dy == 1 || dy == 2) && (dx == 1 || dx == 2) {
                        present = present && !removable[(r + dy - 1) * mask_w + (c + dx - 1)];
                    }
                    if present {
                        isolated = false;
                        break 'ring;
                    }
                }
            }
            if isolated {
                let keep_col = if !tl { c + 1 } else { c };
                keep_positions.push((r, keep_col));
            }
        }
    }
    for (r, c) in keep_positions {
        removable[r * mask_w + c] = false;
    }
}

/// Zhang–Suen thinning with two alternating deletion passes and isolated 2x2 mark preservation.
pub fn thin(mask: &[bool], width: usize, height: usize) -> Vec<bool> {
    if width == 0 || height == 0 {
        return Vec::new();
    }
    let pad_w = width + 2;
    let pad_h = height + 2;
    let mut pixels = vec![false; pad_w * pad_h];
    for y in 0..height {
        let src_row = &mask[y * width..(y + 1) * width];
        let dst_row = &mut pixels[(y + 1) * pad_w + 1..(y + 1) * pad_w + 1 + width];
        dst_row.copy_from_slice(src_row);
    }

    let mut removable = vec![false; width * height];
    loop {
        let mut changed = false;
        for second_pass in [false, true] {
            let mut any_remove = false;
            removable.fill(false);

            for y in 0..height {
                let py = y + 1;
                let row_up = (py - 1) * pad_w;
                let row_mid = py * pad_w;
                let row_dn = (py + 1) * pad_w;
                for x in 0..width {
                    let px = x + 1;
                    if !pixels[row_mid + px] {
                        continue;
                    }
                    let n = pixels[row_up + px];
                    let ne = pixels[row_up + px + 1];
                    let e = pixels[row_mid + px + 1];
                    let se = pixels[row_dn + px + 1];
                    let s = pixels[row_dn + px];
                    let sw = pixels[row_dn + px - 1];
                    let w = pixels[row_mid + px - 1];
                    let nw = pixels[row_up + px - 1];

                    let count = u8::from(n)
                        + u8::from(ne)
                        + u8::from(e)
                        + u8::from(se)
                        + u8::from(s)
                        + u8::from(sw)
                        + u8::from(w)
                        + u8::from(nw);
                    if !(2..=6).contains(&count) {
                        continue;
                    }

                    let transitions = u8::from(!n && ne)
                        + u8::from(!ne && e)
                        + u8::from(!e && se)
                        + u8::from(!se && s)
                        + u8::from(!s && sw)
                        + u8::from(!sw && w)
                        + u8::from(!w && nw)
                        + u8::from(!nw && n);
                    if transitions != 1 {
                        continue;
                    }

                    let corner = if second_pass {
                        (n && e && w) || (n && s && w)
                    } else {
                        (n && e && s) || (e && s && w)
                    };
                    if !corner {
                        removable[y * width + x] = true;
                        any_remove = true;
                    }
                }
            }

            if any_remove {
                retain_isolated_marks(&pixels, pad_w, width, height, &mut removable);
                for y in 0..height {
                    for x in 0..width {
                        if removable[y * width + x] {
                            pixels[(y + 1) * pad_w + (x + 1)] = false;
                            changed = true;
                        }
                    }
                }
            }
        }
        if !changed {
            break;
        }
    }

    let mut out = vec![false; width * height];
    for y in 0..height {
        let src = &pixels[(y + 1) * pad_w + 1..(y + 1) * pad_w + 1 + width];
        out[y * width..(y + 1) * width].copy_from_slice(src);
    }
    out
}

/// Trace pixel-skeleton polylines with deterministic ordering (non-degree-2 starts first).
pub fn trace_skeleton(skeleton: &[bool], width: usize, height: usize) -> Vec<Vec<(usize, usize)>> {
    let mut points: BTreeSet<(usize, usize)> = BTreeSet::new();
    for y in 0..height {
        for x in 0..width {
            if skeleton[y * width + x] {
                points.insert((y, x));
            }
        }
    }
    if points.is_empty() {
        return Vec::new();
    }

    const OFFSETS: [(isize, isize); 8] = [
        (-1, 0),
        (0, -1),
        (0, 1),
        (1, 0),
        (-1, -1),
        (-1, 1),
        (1, -1),
        (1, 1),
    ];

    let mut adjacency: BTreeMap<(usize, usize), Vec<(usize, usize)>> = BTreeMap::new();
    for &(y, x) in &points {
        let mut adjacent = Vec::new();
        for (dy, dx) in OFFSETS {
            let ny = y as isize + dy;
            let nx = x as isize + dx;
            if ny < 0 || nx < 0 || ny >= height as isize || nx >= width as isize {
                continue;
            }
            let nxt = (ny as usize, nx as usize);
            if !points.contains(&nxt) {
                continue;
            }
            if dx != 0 && dy != 0 {
                let ortho_a = (y, nx as usize);
                let ortho_b = (ny as usize, x);
                if points.contains(&ortho_a) || points.contains(&ortho_b) {
                    continue;
                }
            }
            adjacent.push(nxt);
        }
        adjacency.insert((y, x), adjacent);
    }

    let mut starts: Vec<(usize, usize)> = adjacency.keys().copied().collect();
    starts.sort_by_key(|p| (adjacency[p].len() == 2, *p));

    let mut walked: HashSet<((usize, usize), (usize, usize))> = HashSet::new();
    let mut paths = Vec::new();

    for start in starts {
        let nbrs = &adjacency[&start];
        if nbrs.is_empty() {
            paths.push(vec![start]);
            continue;
        }
        for &first_nxt in nbrs {
            if walked.contains(&(start, first_nxt)) {
                continue;
            }
            let mut path = vec![start];
            let mut previous = start;
            let mut nxt = first_nxt;
            while !walked.contains(&(previous, nxt)) {
                walked.insert((previous, nxt));
                walked.insert((nxt, previous));
                path.push(nxt);
                let nxt_nbrs = &adjacency[&nxt];
                if nxt_nbrs.len() != 2 {
                    break;
                }
                let next_step = if nxt_nbrs[0] == previous {
                    nxt_nbrs[1]
                } else {
                    nxt_nbrs[0]
                };
                previous = nxt;
                nxt = next_step;
            }
            paths.push(path);
        }
    }
    paths
}

fn neighbor_offsets(radius: i32) -> Vec<(i32, i32, i32)> {
    let r2 = radius * radius;
    let mut offsets = Vec::new();
    for dy in -radius..=radius {
        for dx in -radius..=radius {
            let d2 = dy * dy + dx * dx;
            if d2 > 0 && d2 < r2 {
                offsets.push((d2, dy, dx));
            }
        }
    }
    offsets.sort_unstable();
    offsets
}

/// Estimate stroke diameter at every skeleton pixel from the nearest background pixel.
pub fn ink_widths(
    mask: &[bool],
    skeleton: &[bool],
    width: usize,
    height: usize,
    radius: usize,
) -> Vec<f32> {
    let mut diameters = vec![0.0_f32; width * height];
    let offsets = neighbor_offsets(radius as i32);
    let r = radius as isize;
    let max_d2 = (radius * radius) as i32;

    for y in 0..height {
        for x in 0..width {
            let idx = y * width + x;
            if !skeleton[idx] {
                continue;
            }
            let mut found_d2 = max_d2;
            for &(d2, dy, dx) in &offsets {
                let ny = y as isize + dy as isize;
                let nx = x as isize + dx as isize;
                let outside = ny < 0
                    || nx < 0
                    || ny >= height as isize
                    || nx >= width as isize
                    || !mask[ny as usize * width + nx as usize];
                if outside {
                    found_d2 = d2;
                    break;
                }
            }
            let _ = r;
            diameters[idx] = (2.0 * (found_d2 as f32).sqrt() - 1.0).max(1.0);
        }
    }
    diameters
}

/// Extract raw skeleton strokes by splitting the binary ink mask into horizontal occupied bands.
pub fn extract_strokes(
    mask: &[bool],
    width: usize,
    height: usize,
    pixels_per_point: f32,
) -> Vec<Stroke> {
    let never = AtomicBool::new(false);
    extract_strokes_cancellable(mask, width, height, pixels_per_point, &never).unwrap_or_default()
}

/// Parallel, cooperatively cancellable version of `extract_strokes`.
/// Processes independent horizontal ink bands in parallel and aborts promptly when `cancel_flag` is set.
pub fn extract_strokes_cancellable(
    mask: &[bool],
    width: usize,
    height: usize,
    pixels_per_point: f32,
    cancel_flag: &AtomicBool,
) -> HandwriteResult<Vec<Stroke>> {
    if width == 0 || height == 0 {
        return Ok(Vec::new());
    }
    if cancel_flag.load(Ordering::Relaxed) {
        return Err(HandwriteError::Cancelled);
    }
    let mut row_has_ink = vec![false; height];
    for y in 0..height {
        let row = &mask[y * width..(y + 1) * width];
        row_has_ink[y] = row.iter().any(|&v| v);
    }

    let mut bands = Vec::new();
    let mut y = 0;
    while y < height {
        if !row_has_ink[y] {
            y += 1;
            continue;
        }
        let top = y;
        while y < height && row_has_ink[y] {
            y += 1;
        }
        bands.push((top, y));
    }

    let radius = (7.0 * pixels_per_point).round().max(4.0) as usize;
    let band_results: HandwriteResult<Vec<Vec<Stroke>>> = bands
        .par_iter()
        .map(|&(top, bottom)| {
            if cancel_flag.load(Ordering::Relaxed) {
                return Err(HandwriteError::Cancelled);
            }
            let band_h = bottom - top;
            let mut left = width;
            let mut right = 0;
            for by in top..bottom {
                let row = &mask[by * width..(by + 1) * width];
                for (x, &v) in row.iter().enumerate() {
                    if v {
                        if x < left {
                            left = x;
                        }
                        if x + 1 > right {
                            right = x + 1;
                        }
                    }
                }
            }
            if left >= right {
                return Ok(Vec::new());
            }
            let crop_w = right - left;
            let mut crop = vec![false; crop_w * band_h];
            for cy in 0..band_h {
                let src = &mask[(top + cy) * width + left..(top + cy) * width + right];
                crop[cy * crop_w..(cy + 1) * crop_w].copy_from_slice(src);
            }

            if cancel_flag.load(Ordering::Relaxed) {
                return Err(HandwriteError::Cancelled);
            }
            let skel = thin(&crop, crop_w, band_h);
            if cancel_flag.load(Ordering::Relaxed) {
                return Err(HandwriteError::Cancelled);
            }
            let widths = ink_widths(&crop, &skel, crop_w, band_h, radius);
            let mut band_strokes = Vec::new();
            for path in trace_skeleton(&skel, crop_w, band_h) {
                let mut pts = Vec::with_capacity(path.len().max(2));
                let mut ws = Vec::with_capacity(path.len().max(2));
                for (py, px) in path {
                    pts.push((
                        (left as f32 + px as f32 + 0.5) / pixels_per_point,
                        (top as f32 + py as f32 + 0.5) / pixels_per_point,
                    ));
                    ws.push(widths[py * crop_w + px] / pixels_per_point);
                }
                if pts.len() == 1 {
                    let (x, y) = pts[0];
                    pts.push((x + 1.0 / 32.0, y));
                    ws.push(ws[0]);
                }
                band_strokes.push(Stroke::new(pts, ws));
            }
            Ok(band_strokes)
        })
        .collect();

    Ok(band_results?.into_iter().flatten().collect())
}

/// Continue through a skeleton junction along the best aligned branch (`dot <= -0.35`).
pub fn join_at_junctions(strokes: &[Stroke]) -> Vec<Stroke> {
    #[derive(Hash, PartialEq, Eq, Clone, Copy)]
    struct PointKey(u32, u32);

    fn key_of(p: (f32, f32)) -> PointKey {
        PointKey(p.0.to_bits(), p.1.to_bits())
    }

    let mut endpoints: HashMap<PointKey, Vec<((usize, usize), (f32, f32))>> = HashMap::new();
    for (index, stroke) in strokes.iter().enumerate() {
        if stroke.points.len() < 2 || stroke.points.first() == stroke.points.last() {
            continue;
        }
        for end in [0_usize, 1_usize] {
            let (anchor, sample) = if end == 0 {
                let idx = (stroke.points.len() - 1).min(3);
                (stroke.points[0], stroke.points[idx])
            } else {
                let last = stroke.points.len() - 1;
                let idx = last.saturating_sub(3);
                (stroke.points[last], stroke.points[idx])
            };
            let d = dist(anchor, sample);
            if d > 0.0 {
                let dir = ((sample.0 - anchor.0) / d, (sample.1 - anchor.1) / d);
                endpoints
                    .entry(key_of(anchor))
                    .or_default()
                    .push(((index, end), dir));
            }
        }
    }

    let mut links: HashMap<(usize, usize), (usize, usize)> = HashMap::new();
    for ends in endpoints.values() {
        let mut candidates: Vec<(f32, (usize, usize), (usize, usize))> = Vec::new();
        for i in 0..ends.len() {
            for j in (i + 1)..ends.len() {
                let (left, a) = ends[i];
                let (right, b) = ends[j];
                let alignment = a.0 * b.0 + a.1 * b.1;
                if alignment <= -0.35 {
                    candidates.push((alignment, left, right));
                }
            }
        }
        candidates.sort_by(|x, y| {
            x.0.total_cmp(&y.0)
                .then_with(|| x.1.cmp(&y.1))
                .then_with(|| x.2.cmp(&y.2))
        });
        for (_, left, right) in candidates {
            if !links.contains_key(&left) && !links.contains_key(&right) {
                links.insert(left, right);
                links.insert(right, left);
            }
        }
    }

    let mut used = vec![false; strokes.len()];
    let mut starts: Vec<(usize, usize)> = (0..strokes.len())
        .flat_map(|i| [(i, 0), (i, 1)])
        .collect();
    starts.sort_by_key(|s| (links.contains_key(s), *s));

    let mut result = Vec::new();
    for start in starts {
        if used[start.0] {
            continue;
        }
        let mut points: Vec<(f32, f32)> = Vec::new();
        let mut widths: Vec<f32> = Vec::new();
        let mut current = Some(start);
        while let Some((index, end)) = current {
            if used[index] {
                break;
            }
            used[index] = true;
            let branch = &strokes[index];
            let overlap = usize::from(!points.is_empty());
            if end == 0 {
                points.extend_from_slice(&branch.points[overlap..]);
                widths.extend_from_slice(&branch.widths[overlap..]);
            } else {
                let len = branch.points.len();
                for k in (0..(len - overlap)).rev() {
                    points.push(branch.points[k]);
                    widths.push(branch.widths[k]);
                }
            }
            current = links.get(&(index, 1 - end)).copied();
        }
        if !points.is_empty() {
            result.push(Stroke::new(points, widths));
        }
    }
    result
}

/// Ramer–Douglas–Peucker simplification keeping both geometric turns and pen width variations.
pub fn simplify(stroke: &Stroke, tolerance: f32) -> Stroke {
    let n = stroke.points.len();
    if n <= 2 {
        return stroke.clone();
    }
    let samples: Vec<[f32; 3]> = stroke
        .points
        .iter()
        .zip(&stroke.widths)
        .map(|(&(x, y), &w)| [x, y, w * 0.65])
        .collect();

    let mut keep = vec![false; n];
    keep[0] = true;
    keep[n - 1] = true;
    let tol_sq = tolerance * tolerance;
    let mut intervals = vec![(0_usize, n - 1)];

    while let Some((first, last)) = intervals.pop() {
        if last - first < 2 {
            continue;
        }
        let a = samples[first];
        let b = samples[last];
        let line = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
        let len_sq = line[0] * line[0] + line[1] * line[1] + line[2] * line[2];

        let mut worst_err = -1.0_f32;
        let mut worst_idx = first + 1;

        for (i, s) in samples.iter().enumerate().take(last).skip(first + 1) {
            let mut off = [s[0] - a[0], s[1] - a[1], s[2] - a[2]];
            if len_sq > 0.0 {
                let proj = ((off[0] * line[0] + off[1] * line[1] + off[2] * line[2]) / len_sq)
                    .clamp(0.0, 1.0);
                off[0] -= proj * line[0];
                off[1] -= proj * line[1];
                off[2] -= proj * line[2];
            }
            let err = off[0] * off[0] + off[1] * off[1] + off[2] * off[2];
            if err > worst_err {
                worst_err = err;
                worst_idx = i;
            }
        }

        if worst_err > tol_sq {
            keep[worst_idx] = true;
            intervals.push((first, worst_idx));
            intervals.push((worst_idx, last));
        }
    }

    let mut pts = Vec::new();
    let mut ws = Vec::new();
    for i in 0..n {
        if keep[i] {
            pts.push(stroke.points[i]);
            ws.push(stroke.widths[i]);
        }
    }
    Stroke::new(pts, ws)
}

/// Split strokes whenever three consecutive points immediately double back (`a -> b -> a`).
pub fn remove_immediate_returns(stroke: &Stroke) -> Vec<Stroke> {
    let n = stroke.points.len();
    if n < 2 {
        return Vec::new();
    }
    let mut out = Vec::new();
    let mut start = 0;
    for i in 1..(n - 1) {
        if stroke.points[i - 1] == stroke.points[i + 1] && stroke.points[i - 1] != stroke.points[i]
        {
            if i - start >= 1 {
                out.push(Stroke::new(
                    stroke.points[start..=i].to_vec(),
                    stroke.widths[start..=i].to_vec(),
                ));
            }
            start = i + 1;
        }
    }
    if n - start >= 2 {
        out.push(Stroke::new(
            stroke.points[start..].to_vec(),
            stroke.widths[start..].to_vec(),
        ));
    }
    out
}

/// High-precision antialiased variable-width round-nib renderer built on `tiny-skia`,
/// matching `InkRenderer` in `ink_geometry.py` (exact circles + tangent quads).
pub struct InkRenderer {
    width: u32,
    height: u32,
    scale: f32,
    pixmap: Pixmap,
}

impl InkRenderer {
    pub fn new(width: u32, height: u32, pixels_per_point: f32) -> Option<Self> {
        let pixmap = Pixmap::new(width.max(1), height.max(1))?;
        Some(Self {
            width: width.max(1),
            height: height.max(1),
            scale: pixels_per_point,
            pixmap,
        })
    }

    pub fn width(&self) -> u32 {
        self.width
    }

    pub fn height(&self) -> u32 {
        self.height
    }

    /// Render `strokes` (offset by `origin`) and return single-channel alpha values `0..=255`.
    pub fn draw(&mut self, strokes: &[Stroke], origin: (f32, f32)) -> Vec<u8> {
        self.pixmap.data_mut().fill(0);
        let mut paint = Paint::default();
        paint.set_color_rgba8(0, 0, 0, 255);
        paint.anti_alias = true;

        for stroke in strokes {
            if let Some(path) = build_stroke_outline(stroke, origin, self.scale) {
                self.pixmap
                    .fill_path(&path, &paint, FillRule::Winding, Transform::identity(), None);
            }
        }

        self.pixmap.pixels().iter().map(|p| p.alpha()).collect()
    }
}

fn build_stroke_outline(
    stroke: &Stroke,
    origin: (f32, f32),
    scale: f32,
) -> Option<tiny_skia::Path> {
    if stroke.points.is_empty() {
        return None;
    }
    let mut pb = PathBuilder::new();
    let n = stroke.points.len();
    let scaled_pts: Vec<(f32, f32)> = stroke
        .points
        .iter()
        .map(|&(x, y)| ((x - origin.0) * scale, (y - origin.1) * scale))
        .collect();
    let radii: Vec<f32> = stroke
        .widths
        .iter()
        .map(|&w| (w * scale * 0.5).max(0.01))
        .collect();

    for i in 0..n {
        let (cx, cy) = scaled_pts[i];
        let r = radii[i];
        pb.push_circle(cx, cy, r);
    }

    for i in 0..n.saturating_sub(1) {
        let p0 = scaled_pts[i];
        let p1 = scaled_pts[i + 1];
        let dx = p1.0 - p0.0;
        let dy = p1.1 - p0.1;
        let len = dx.hypot(dy);
        let r0 = radii[i];
        let r1 = radii[i + 1];
        let dr = r1 - r0;
        if len <= dr.abs() + 1e-6 {
            continue;
        }
        let dir_x = dx / len;
        let dir_y = dy / len;
        let tangent = dr / len;
        let norm_x = -dir_y;
        let norm_y = dir_x;
        let base_x = -tangent * dir_x;
        let base_y = -tangent * dir_y;
        let ext = (1.0 - tangent * tangent).max(0.0).sqrt();
        let left_x = base_x + ext * norm_x;
        let left_y = base_y + ext * norm_y;
        let right_x = base_x - ext * norm_x;
        let right_y = base_y - ext * norm_y;

        let sr_x = p0.0 + r0 * right_x;
        let sr_y = p0.1 + r0 * right_y;
        let er_x = p1.0 + r1 * right_x;
        let er_y = p1.1 + r1 * right_y;
        let el_x = p1.0 + r1 * left_x;
        let el_y = p1.1 + r1 * left_y;
        let sl_x = p0.0 + r0 * left_x;
        let sl_y = p0.1 + r0 * left_y;

        pb.move_to(sr_x, sr_y);
        pb.line_to(er_x, er_y);
        pb.line_to(el_x, el_y);
        pb.line_to(sl_x, sl_y);
        pb.close();
    }

    pb.finish()
}
