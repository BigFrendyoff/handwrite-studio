use std::collections::HashMap;
use std::io::Cursor;

use image::{DynamicImage, ImageFormat, RgbaImage};
use tiny_skia::{
    Color, FillRule, FilterQuality, LineCap, Paint, Path, PathBuilder, Pixmap, PixmapPaint,
    Stroke, Transform,
};
use ttf_parser::{Face as TtfFace, GlyphId, OutlineBuilder};

use crate::error::{HandwriteError, HandwriteResult};
use crate::layout::LaidOutPage;
use crate::model::{PaperConfig, PaperPreset};

/// RGBA8888 (unpremultiplied) rendered preview buffer ready for Flutter `ui.decodeImageFromPixels`
/// or PNG/JPEG encoding.
#[derive(Debug, Clone)]
pub struct RenderedPage {
    pub width: u32,
    pub height: u32,
    pub rgba: Vec<u8>,
}

/// Single-channel antialiased ink alpha mask (0..=255) for stroke tracing.
#[derive(Debug, Clone)]
pub struct RenderedAlphaMask {
    pub width: u32,
    pub height: u32,
    pub alpha: Vec<u8>,
}

/// Reusable glyph outline cache (in Y-down font units) keyed by `glyph_id`.
pub type GlyphPathCache = HashMap<u16, Option<Path>>;

/// Reusable preview cache keeping both the pre-scaled paper background `Pixmap`,
/// the decoded source background image, and parsed glyph outlines across slider updates.
#[derive(Default)]
pub struct PreviewCache {
    pub glyphs: GlyphPathCache,
    units_per_em: Option<f32>,
    decoded_bg_key: Option<u64>,
    decoded_bg_pixmap: Option<Pixmap>,
    bg_key: Option<(u64, u32, u32)>,
    bg_pixmap: Option<Pixmap>,
}

impl PreviewCache {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn clear_glyphs(&mut self) {
        self.glyphs.clear();
        self.units_per_em = None;
    }

    fn get_or_build_background(
        &mut self,
        paper: &PaperConfig,
        bg_bytes: Option<&[u8]>,
        width: u32,
        height: u32,
        scale: f32,
    ) -> HandwriteResult<&Pixmap> {
        let key = (background_fingerprint(paper, bg_bytes), width, height);
        if self.bg_key != Some(key) || self.bg_pixmap.is_none() {
            let mut pix = Pixmap::new(width, height).ok_or_else(|| {
                HandwriteError::Render(format!(
                    "Cannot allocate {width}x{height} cached background pixmap"
                ))
            })?;
            pix.fill(Color::from_rgba8(
                paper.paper_color[0],
                paper.paper_color[1],
                paper.paper_color[2],
                255,
            ));
            if let Some(bytes) = bg_bytes {
                let img_hash = bytes_fingerprint(bytes);
                if self.decoded_bg_key != Some(img_hash) || self.decoded_bg_pixmap.is_none() {
                    let src_pix = decode_background_pixmap(bytes)?;
                    self.decoded_bg_key = Some(img_hash);
                    self.decoded_bg_pixmap = Some(src_pix);
                }
                if let Some(src_pix) = self.decoded_bg_pixmap.as_ref() {
                    blit_background_pixmap(&mut pix, src_pix);
                }
            } else if paper.preset == PaperPreset::Ruled {
                draw_procedural_ruled_lines(&mut pix, paper, scale);
            }
            self.bg_key = Some(key);
            self.bg_pixmap = Some(pix);
        }
        Ok(self.bg_pixmap.as_ref().unwrap())
    }
}

fn bytes_fingerprint(bytes: &[u8]) -> u64 {
    let mut hash: u64 = 0xcbf2_9ce4_8422_2325;
    let mix = |h: &mut u64, byte: u8| {
        *h ^= u64::from(byte);
        *h = h.wrapping_mul(0x0000_0100_0000_01b3);
    };
    for b in (bytes.len() as u64).to_le_bytes() {
        mix(&mut hash, b);
    }
    let step = (bytes.len() / 64).max(1);
    for &b in bytes.iter().step_by(step) {
        mix(&mut hash, b);
    }
    hash
}

fn background_fingerprint(paper: &PaperConfig, bg_bytes: Option<&[u8]>) -> u64 {
    let mut hash: u64 = 0xcbf2_9ce4_8422_2325;
    let mix = |h: &mut u64, byte: u8| {
        *h ^= u64::from(byte);
        *h = h.wrapping_mul(0x0000_0100_0000_01b3);
    };
    mix(&mut hash, paper.preset as u8);
    for b in paper.paper_color {
        mix(&mut hash, b);
    }
    for b in paper.baseline_pt.to_bits().to_le_bytes() {
        mix(&mut hash, b);
    }
    for b in paper.pitch_pt.to_bits().to_le_bytes() {
        mix(&mut hash, b);
    }
    if let Some(bytes) = bg_bytes {
        for b in bytes_fingerprint(bytes).to_le_bytes() {
            mix(&mut hash, b);
        }
    }
    hash
}

struct SkiaOutlineBuilder {
    pb: PathBuilder,
}

impl SkiaOutlineBuilder {
    fn new() -> Self {
        Self {
            pb: PathBuilder::new(),
        }
    }

    fn finish(self) -> Option<Path> {
        self.pb.finish()
    }
}

impl OutlineBuilder for SkiaOutlineBuilder {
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

/// Pre-extract `tiny-skia` outlines for all glyphs referenced by a page.
pub fn build_glyph_path_cache(
    ttf_face: &TtfFace<'_>,
    page: &LaidOutPage,
) -> GlyphPathCache {
    let mut cache = HashMap::new();
    for line in &page.lines {
        for glyph in &line.glyphs {
            if glyph.is_whitespace {
                continue;
            }
            cache.entry(glyph.glyph_id).or_insert_with(|| {
                let mut builder = SkiaOutlineBuilder::new();
                ttf_face.outline_glyph(GlyphId(glyph.glyph_id), &mut builder)?;
                builder.finish()
            });
        }
    }
    cache
}

/// Render a single laid-out page to an unpremultiplied RGBA buffer at `scale` pixels per pt.
/// Pass a reusable `PreviewCache` to keep pre-scaled paper backgrounds and parsed glyph paths
/// hot across slider ticks.
pub fn render_page_rgba(
    page: &LaidOutPage,
    font_bytes: &[u8],
    paper: &PaperConfig,
    ink_color: [u8; 3],
    scale: f32,
    preview_cache: Option<&mut PreviewCache>,
) -> HandwriteResult<RenderedPage> {
    render_page_rgba_with_bg(
        page,
        font_bytes,
        paper,
        paper.background_image.as_deref(),
        ink_color,
        scale,
        preview_cache,
    )
}

/// Same as `render_page_rgba`, but accepts an explicit borrowed background image slice
/// so callers with a cached paper background do not have to clone `paper.background_image`.
pub fn render_page_rgba_with_bg(
    page: &LaidOutPage,
    font_bytes: &[u8],
    paper: &PaperConfig,
    bg_bytes: Option<&[u8]>,
    ink_color: [u8; 3],
    scale: f32,
    preview_cache: Option<&mut PreviewCache>,
) -> HandwriteResult<RenderedPage> {
    let scale = scale.max(0.1);
    let width = ((page.width_pt * scale).round() as u32).max(1);
    let height = ((page.height_pt * scale).round() as u32).max(1);

    let mut local_cache = PreviewCache::new();
    let cache = preview_cache.unwrap_or(&mut local_cache);

    // 1. Copy pre-scaled opaque paper background pixmap (fast memcpy).
    let mut pixmap = cache
        .get_or_build_background(paper, bg_bytes, width, height, scale)?
        .clone();

    // 2. Vector heading highlights (behind ink).
    for highlight in &page.highlights {
        let mut pb = PathBuilder::new();
        pb.move_to(highlight.x1_pt * scale, highlight.y1_pt * scale);
        pb.line_to(highlight.x2_pt * scale, highlight.y2_pt * scale);
        if let Some(path) = pb.finish() {
            let mut paint = Paint::default();
            paint.set_color_rgba8(
                highlight.color[0],
                highlight.color[1],
                highlight.color[2],
                255,
            );
            paint.anti_alias = true;
            let stroke = Stroke {
                width: highlight.width_pt * scale,
                line_cap: LineCap::Round,
                ..Stroke::default()
            };
            pixmap.stroke_path(&path, &paint, &stroke, Transform::identity(), None);
        }
    }

    // 3. Transformed vector glyph outlines (parse TtfFace lazily only on glyph cache miss).
    let mut ttf_face_opt: Option<TtfFace<'_>> = None;
    let upem = match cache.units_per_em {
        Some(u) => u,
        None => {
            let face = TtfFace::parse(font_bytes, 0).map_err(|err| {
                HandwriteError::FontParse(format!("Invalid font for render: {err}"))
            })?;
            let u = f32::from(face.units_per_em()).max(1.0);
            cache.units_per_em = Some(u);
            ttf_face_opt = Some(face);
            u
        }
    };

    let mut paint = Paint::default();
    paint.anti_alias = true;
    let mut last_alpha: Option<u8> = None;

    for line in &page.lines {
        for glyph in &line.glyphs {
            if glyph.is_whitespace {
                continue;
            }
            if !cache.glyphs.contains_key(&glyph.glyph_id) {
                if ttf_face_opt.is_none() {
                    let face = TtfFace::parse(font_bytes, 0).map_err(|err| {
                        HandwriteError::FontParse(format!("Invalid font for render: {err}"))
                    })?;
                    ttf_face_opt = Some(face);
                }
                let face = ttf_face_opt.as_ref().unwrap();
                let built = {
                    let mut builder = SkiaOutlineBuilder::new();
                    face.outline_glyph(GlyphId(glyph.glyph_id), &mut builder)
                        .and_then(|_| builder.finish())
                };
                cache.glyphs.insert(glyph.glyph_id, built);
            }
            let Some(Some(path)) = cache.glyphs.get(&glyph.glyph_id) else {
                continue;
            };

            let alpha = (glyph.opacity.clamp(0.0, 1.0) * 255.0).round() as u8;
            if last_alpha != Some(alpha) {
                paint.set_color_rgba8(ink_color[0], ink_color[1], ink_color[2], alpha);
                last_alpha = Some(alpha);
            }

            let k = glyph.font_size_pt / upem;
            let t = glyph.transform;
            let skia_transform = Transform::from_row(
                scale * t.a * k,
                scale * t.b * k,
                scale * t.c * k,
                scale * t.d * k,
                scale * t.tx,
                scale * t.ty,
            );
            pixmap.fill_path(path, &paint, FillRule::Winding, skia_transform, None);
        }
    }

    // Background is filled with opaque alpha=255 and everything is composited with SourceOver,
    // so every resulting pixel has alpha=255 where premultiplied RGBA8888 == straight RGBA8888.
    debug_assert_eq!(pixmap.pixels().first().map(|p| p.alpha()), Some(255));
    let rgba = pixmap.take();

    Ok(RenderedPage {
        width,
        height,
        rgba,
    })
}

/// Render ONLY the ink layer (no background paper or heading highlights) into a single-channel
/// antialiased alpha mask at `pixels_per_point` (e.g., 8.0 for 576 dpi HighAccuracy tracing).
/// Supports rendering a vertical crop band `[band_top_px, band_bottom_px)` to keep peak RAM tiny.
pub fn render_page_ink_alpha(
    page: &LaidOutPage,
    font_bytes: &[u8],
    pixels_per_point: f32,
    band_top_px: u32,
    band_height_px: u32,
) -> HandwriteResult<RenderedAlphaMask> {
    let width = ((page.width_pt * pixels_per_point).round() as u32).max(1);
    let full_height = ((page.height_pt * pixels_per_point).round() as u32).max(1);
    let top = band_top_px.min(full_height);
    let height = band_height_px.min(full_height.saturating_sub(top)).max(1);

    let mut pixmap = Pixmap::new(width, height).ok_or_else(|| {
        HandwriteError::Render(format!("Cannot allocate {width}x{height} ink alpha pixmap"))
    })?;

    let ttf_face = TtfFace::parse(font_bytes, 0)
        .map_err(|err| HandwriteError::FontParse(format!("Invalid font for ink render: {err}")))?;
    let upem = f32::from(ttf_face.units_per_em()).max(1.0);
    let mut cache = build_glyph_path_cache(&ttf_face, page);

    let mut paint = Paint::default();
    paint.set_color_rgba8(0, 0, 0, 255);
    paint.anti_alias = true;

    let top_f = top as f32;
    let bottom_f = (top + height) as f32;

    for line in &page.lines {
        let approx_top_px = (line.y_pt - line.font_size_pt * 1.4) * pixels_per_point;
        let approx_bottom_px = (line.y_pt + line.font_size_pt * 0.8) * pixels_per_point;
        if approx_bottom_px < top_f || approx_top_px > bottom_f {
            continue;
        }
        for glyph in &line.glyphs {
            if glyph.is_whitespace {
                continue;
            }
            let Some(Some(path)) = cache.get_mut(&glyph.glyph_id) else {
                continue;
            };
            let k = glyph.font_size_pt / upem;
            let t = glyph.transform;
            let skia_transform = Transform::from_row(
                pixels_per_point * t.a * k,
                pixels_per_point * t.b * k,
                pixels_per_point * t.c * k,
                pixels_per_point * t.d * k,
                pixels_per_point * t.tx,
                pixels_per_point * t.ty - top_f,
            );
            pixmap.fill_path(path, &paint, FillRule::Winding, skia_transform, None);
        }
    }

    let alpha: Vec<u8> = pixmap.pixels().iter().map(|p| p.alpha()).collect();
    Ok(RenderedAlphaMask {
        width,
        height,
        alpha,
    })
}

/// Encode a `RenderedPage` to PNG bytes.
pub fn encode_rgba_to_png(rendered: &RenderedPage) -> HandwriteResult<Vec<u8>> {
    let img = RgbaImage::from_raw(rendered.width, rendered.height, rendered.rgba.clone())
        .ok_or_else(|| HandwriteError::Render("Invalid RGBA buffer size".to_string()))?;
    let mut out = Cursor::new(Vec::new());
    DynamicImage::ImageRgba8(img)
        .write_to(&mut out, ImageFormat::Png)
        .map_err(|err| HandwriteError::Render(format!("PNG encoding failed: {err}")))?;
    Ok(out.into_inner())
}

/// Encode a `RenderedPage` to JPEG bytes (e.g., for HiNote page thumbnails).
pub fn encode_rgba_to_jpeg(
    rendered: &RenderedPage,
    max_width: u32,
    max_height: u32,
    quality: u8,
) -> HandwriteResult<Vec<u8>> {
    let img = RgbaImage::from_raw(rendered.width, rendered.height, rendered.rgba.clone())
        .ok_or_else(|| HandwriteError::Render("Invalid RGBA buffer size".to_string()))?;
    let dyn_img = DynamicImage::ImageRgba8(img);
    let resized = if rendered.width > max_width || rendered.height > max_height {
        dyn_img.thumbnail(max_width, max_height)
    } else {
        dyn_img
    };
    let rgb = resized.to_rgb8();
    let mut out = Vec::new();
    let mut encoder = image::codecs::jpeg::JpegEncoder::new_with_quality(&mut out, quality);
    encoder
        .encode_image(&rgb)
        .map_err(|err| HandwriteError::Render(format!("JPEG encoding failed: {err}")))?;
    Ok(out)
}

fn decode_background_pixmap(bytes: &[u8]) -> HandwriteResult<Pixmap> {
    let decoded = image::load_from_memory(bytes)
        .map_err(|err| HandwriteError::Render(format!("Invalid paper background image: {err}")))?
        .to_rgba8();
    let (src_w, src_h) = decoded.dimensions();
    let mut bg_pix = Pixmap::new(src_w, src_h)
        .ok_or_else(|| HandwriteError::Render("Failed to allocate background pixmap".to_string()))?;
    for (dst, src) in bg_pix
        .pixels_mut()
        .iter_mut()
        .zip(decoded.as_raw().chunks_exact(4))
    {
        *dst = tiny_skia::ColorU8::from_rgba(src[0], src[1], src[2], src[3]).premultiply();
    }
    Ok(bg_pix)
}

fn blit_background_pixmap(pixmap: &mut Pixmap, bg_pix: &Pixmap) {
    let sx = pixmap.width() as f32 / bg_pix.width() as f32;
    let sy = pixmap.height() as f32 / bg_pix.height() as f32;
    let paint = PixmapPaint {
        opacity: 1.0,
        blend_mode: tiny_skia::BlendMode::SourceOver,
        quality: FilterQuality::Bilinear,
    };
    pixmap.draw_pixmap(
        0,
        0,
        bg_pix.as_ref(),
        &paint,
        Transform::from_scale(sx, sy),
        None,
    );
}

fn draw_procedural_ruled_lines(pixmap: &mut Pixmap, paper: &PaperConfig, scale: f32) {
    let mut paint = Paint::default();
    paint.set_color_rgba8(204, 212, 224, 255);
    paint.anti_alias = true;
    let stroke = Stroke {
        width: (1.5 * scale).max(1.0),
        ..Stroke::default()
    };
    let total_lines = paper.rows_per_page + 1;
    for row in 0..total_lines {
        let y = (paper.baseline_pt + (row as f32) * paper.pitch_pt) * scale;
        if y >= pixmap.height() as f32 {
            break;
        }
        let mut pb = PathBuilder::new();
        pb.move_to(0.0, y);
        pb.line_to(pixmap.width() as f32, y);
        if let Some(path) = pb.finish() {
            pixmap.stroke_path(&path, &paint, &stroke, Transform::identity(), None);
        }
    }
}
