use std::collections::HashMap;
use std::io::Write;

use flate2::write::ZlibEncoder;
use flate2::Compression;
use image::GenericImageView;
use pdf_writer::types::LineCapStyle;
use pdf_writer::{Content, Filter, Finish, Name, Pdf, Rect, Ref, Str};
use ttf_parser::{Face as TtfFace, GlyphId, OutlineBuilder};

use crate::error::{HandwriteError, HandwriteResult};
use crate::layout::LaidOutDocument;
use crate::model::{PaperConfig, PaperPreset};

const MAX_CODES_PER_TYPE3_FONT: usize = 250;

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
struct GlyphKey {
    glyph_id: u16,
    text: String,
}

#[derive(Debug, Clone)]
struct Type3Entry {
    code: u8,
    glyph_id: u16,
    text: String,
    advance_units: f32,
}

#[derive(Debug, Clone)]
struct Type3Shard {
    font_name: String,
    entries: Vec<Type3Entry>,
}

struct ExactPdfOutlineBuilder {
    content: Content,
    has_ops: bool,
    cur_x: f32,
    cur_y: f32,
    start_x: f32,
    start_y: f32,
}

impl ExactPdfOutlineBuilder {
    fn new(advance_units: f32, bbox: Option<ttf_parser::Rect>) -> Self {
        let mut content = Content::new();
        if let Some(rect) = bbox {
            content.start_shape_glyph(
                advance_units,
                f32::from(rect.x_min),
                f32::from(rect.y_min),
                f32::from(rect.x_max),
                f32::from(rect.y_max),
            );
        } else {
            content.start_color_glyph(advance_units);
        }
        Self {
            content,
            has_ops: false,
            cur_x: 0.0,
            cur_y: 0.0,
            start_x: 0.0,
            start_y: 0.0,
        }
    }

    fn finish(mut self) -> Vec<u8> {
        if self.has_ops {
            self.content.fill_nonzero();
        }
        self.content.finish()
    }
}

impl OutlineBuilder for ExactPdfOutlineBuilder {
    fn move_to(&mut self, x: f32, y: f32) {
        self.content.move_to(x, y);
        self.cur_x = x;
        self.cur_y = y;
        self.start_x = x;
        self.start_y = y;
        self.has_ops = true;
    }

    fn line_to(&mut self, x: f32, y: f32) {
        self.content.line_to(x, y);
        self.cur_x = x;
        self.cur_y = y;
        self.has_ops = true;
    }

    fn quad_to(&mut self, x1: f32, y1: f32, x: f32, y: f32) {
        let c1x = self.cur_x + (2.0 / 3.0) * (x1 - self.cur_x);
        let c1y = self.cur_y + (2.0 / 3.0) * (y1 - self.cur_y);
        let c2x = x + (2.0 / 3.0) * (x1 - x);
        let c2y = y + (2.0 / 3.0) * (y1 - y);
        self.content.cubic_to(c1x, c1y, c2x, c2y, x, y);
        self.cur_x = x;
        self.cur_y = y;
        self.has_ops = true;
    }

    fn curve_to(&mut self, x1: f32, y1: f32, x2: f32, y2: f32, x: f32, y: f32) {
        self.content.cubic_to(x1, y1, x2, y2, x, y);
        self.cur_x = x;
        self.cur_y = y;
        self.has_ops = true;
    }

    fn close(&mut self) {
        self.content.close_path();
        self.cur_x = self.start_x;
        self.cur_y = self.start_y;
    }
}

enum PreparedBg {
    None,
    Jpeg {
        data: Vec<u8>,
        width: u32,
        height: u32,
    },
    FlateRgb {
        compressed: Vec<u8>,
        width: u32,
        height: u32,
    },
}

/// Generate a true vector PDF with paper background, vector heading highlights,
/// embedded Type 3 glyph outlines (preserving all OpenType `liga`/`calt`/`salt` forms
/// and 2D humanization transforms), and `/ToUnicode` CMaps for exact text extraction.
pub fn write_vector_pdf(
    doc: &LaidOutDocument,
    font_bytes: &[u8],
    paper: &PaperConfig,
) -> HandwriteResult<Vec<u8>> {
    let ttf_face = TtfFace::parse(font_bytes, 0)
        .map_err(|err| HandwriteError::FontParse(format!("Invalid font for PDF: {err}")))?;
    let upem = f32::from(ttf_face.units_per_em()).max(1.0);
    let global_bbox = ttf_face.global_bounding_box();

    // 1. Collect unique (glyph_id, unicode_text) entries across all pages and shard into Type 3 fonts.
    let mut glyph_map: HashMap<GlyphKey, (usize, u8)> = HashMap::new();
    let mut shards: Vec<Type3Shard> = Vec::new();

    for page in &doc.pages {
        for line in &page.lines {
            for glyph in &line.glyphs {
                let text = if glyph.is_whitespace {
                    " ".to_string()
                } else {
                    glyph.text.clone()
                };
                let key = GlyphKey {
                    glyph_id: glyph.glyph_id,
                    text: text.clone(),
                };
                if glyph_map.contains_key(&key) {
                    continue;
                }
                if shards
                    .last()
                    .map(|s| s.entries.len() >= MAX_CODES_PER_TYPE3_FONT)
                    .unwrap_or(true)
                {
                    let shard_num = shards.len() + 1;
                    shards.push(Type3Shard {
                        font_name: format!("F{shard_num}"),
                        entries: Vec::new(),
                    });
                }
                let shard_idx = shards.len() - 1;
                let code = (shards[shard_idx].entries.len() + 1) as u8;
                let advance_units = ttf_face
                    .glyph_hor_advance(GlyphId(glyph.glyph_id))
                    .map(f32::from)
                    .unwrap_or(upem * 0.5);
                shards[shard_idx].entries.push(Type3Entry {
                    code,
                    glyph_id: glyph.glyph_id,
                    text,
                    advance_units,
                });
                glyph_map.insert(key, (shard_idx, code));
            }
        }
    }

    // 2. Prepare optional background raster XObject.
    let bg = prepare_background(&paper.background_image)?;

    let mut pdf = Pdf::new();
    let mut next_id: i32 = 1;
    let mut alloc = || {
        let r = Ref::new(next_id);
        next_id += 1;
        r
    };

    let catalog_id = alloc();
    let pages_id = alloc();
    let info_id = alloc();

    let bg_xobj_id = match &bg {
        PreparedBg::None => None,
        _ => Some(alloc()),
    };

    // Allocate refs for every Type 3 font shard.
    struct ShardRefs {
        font_id: Ref,
        tounicode_id: Ref,
        charproc_ids: Vec<(String, Ref)>,
    }

    let mut shard_refs = Vec::with_capacity(shards.len());
    for shard in &shards {
        let font_id = alloc();
        let tounicode_id = alloc();
        let charproc_ids = shard
            .entries
            .iter()
            .map(|entry| (format!("g{}", entry.code), alloc()))
            .collect();
        shard_refs.push(ShardRefs {
            font_id,
            tounicode_id,
            charproc_ids,
        });
    }

    // Allocate opacity ExtGState buckets (100 steps 0.65..=1.00 -> e.g. quantized to 2% steps).
    let mut opacity_gs: HashMap<u8, (String, Ref)> = HashMap::new();
    for page in &doc.pages {
        for line in &page.lines {
            for glyph in &line.glyphs {
                let bucket = ((glyph.opacity.clamp(0.0, 1.0) * 50.0).round() as u8).min(50);
                if bucket < 50 && !opacity_gs.contains_key(&bucket) {
                    let name = format!("GS{bucket}");
                    opacity_gs.insert(bucket, (name, alloc()));
                }
            }
        }
    }
    let full_opacity_gs_ref = alloc();

    let page_ids: Vec<Ref> = (0..doc.pages.len()).map(|_| alloc()).collect();
    let content_ids: Vec<Ref> = (0..doc.pages.len()).map(|_| alloc()).collect();

    // Write Catalog, Info, Pages tree.
    pdf.catalog(catalog_id).pages(pages_id);
    pdf.document_info(info_id)
        .title(pdf_writer::TextStr(&doc.title))
        .producer(pdf_writer::TextStr("Handwrite Core (Rust pdf-writer)"));
    pdf.pages(pages_id)
        .kids(page_ids.iter().copied())
        .count(page_ids.len() as i32);

    // Write background XObject if present.
    if let Some(img_ref) = bg_xobj_id {
        match &bg {
            PreparedBg::Jpeg {
                data,
                width,
                height,
            } => {
                let mut image = pdf.image_xobject(img_ref, data);
                image.filter(Filter::DctDecode);
                image.width(*width as i32);
                image.height(*height as i32);
                image.color_space().device_rgb();
                image.bits_per_component(8);
            }
            PreparedBg::FlateRgb {
                compressed,
                width,
                height,
            } => {
                let mut image = pdf.image_xobject(img_ref, compressed);
                image.filter(Filter::FlateDecode);
                image.width(*width as i32);
                image.height(*height as i32);
                image.color_space().device_rgb();
                image.bits_per_component(8);
            }
            PreparedBg::None => {}
        }
    }

    // Write ExtGState objects for subtle ink opacity variations.
    pdf.ext_graphics(full_opacity_gs_ref)
        .non_stroking_alpha(1.0)
        .stroking_alpha(1.0);
    for (&bucket, (_, gs_ref)) in &opacity_gs {
        let alpha = f32::from(bucket) / 50.0;
        pdf.ext_graphics(*gs_ref)
            .non_stroking_alpha(alpha)
            .stroking_alpha(alpha);
    }

    // Write Type 3 fonts, CharProcs, inline Encodings, and ToUnicode CMaps.
    let inv_upem = 1.0 / upem;
    for (shard, refs) in shards.iter().zip(shard_refs.iter()) {
        // CharProc streams.
        for (entry, (_, cp_ref)) in shard.entries.iter().zip(refs.charproc_ids.iter()) {
            let bbox = if entry.text != " " {
                ttf_face.glyph_bounding_box(GlyphId(entry.glyph_id))
            } else {
                None
            };
            let mut builder = ExactPdfOutlineBuilder::new(entry.advance_units, bbox);
            if entry.text != " " {
                let _ = ttf_face.outline_glyph(GlyphId(entry.glyph_id), &mut builder);
            }
            let raw_stream = builder.finish();
            let compressed = zlib_compress(&raw_stream)?;
            pdf.stream(*cp_ref, &compressed).filter(Filter::FlateDecode);
        }

        // ToUnicode CMap stream.
        let cmap_bytes = build_tounicode_cmap(&shard.entries);
        let cmap_compressed = zlib_compress(&cmap_bytes)?;
        pdf.stream(refs.tounicode_id, &cmap_compressed)
            .filter(Filter::FlateDecode);

        // Type 3 font dictionary.
        let mut font = pdf.type3_font(refs.font_id);
        font.bbox(Rect::new(
            f32::from(global_bbox.x_min),
            f32::from(global_bbox.y_min),
            f32::from(global_bbox.x_max),
            f32::from(global_bbox.y_max),
        ));
        font.matrix([inv_upem, 0.0, 0.0, inv_upem, 0.0, 0.0]);
        let mut cp_dict = font.char_procs();
        for (name, cp_ref) in &refs.charproc_ids {
            cp_dict.pair(Name(name.as_bytes()), *cp_ref);
        }
        cp_dict.finish();
        {
            let mut encoding = font.encoding_custom();
            let mut diffs = encoding.differences();
            let glyph_names: Vec<Name<'_>> = refs
                .charproc_ids
                .iter()
                .map(|(name, _)| Name(name.as_bytes()))
                .collect();
            diffs.consecutive(1, glyph_names);
            diffs.finish();
            encoding.finish();
        }
        font.first_char(1);
        font.last_char(shard.entries.len() as u8);
        font.widths(shard.entries.iter().map(|e| e.advance_units));
        font.to_unicode(refs.tounicode_id);
        font.finish();
    }

    // Write pages & content streams.
    let ink_r = f32::from(doc.ink_color[0]) / 255.0;
    let ink_g = f32::from(doc.ink_color[1]) / 255.0;
    let ink_b = f32::from(doc.ink_color[2]) / 255.0;

    for (page_idx, page) in doc.pages.iter().enumerate() {
        let mut content = Content::new();
        let w = page.width_pt;
        let h = page.height_pt;

        // Paper background.
        content.save_state();
        content.set_fill_rgb(
            f32::from(paper.paper_color[0]) / 255.0,
            f32::from(paper.paper_color[1]) / 255.0,
            f32::from(paper.paper_color[2]) / 255.0,
        );
        content.rect(0.0, 0.0, w, h);
        content.fill_nonzero();
        content.restore_state();

        if bg_xobj_id.is_some() {
            content.save_state();
            content.transform([w, 0.0, 0.0, h, 0.0, 0.0]);
            content.x_object(Name(b"Bg"));
            content.restore_state();
        } else if paper.preset == PaperPreset::Ruled {
            write_procedural_ruled_lines_pdf(&mut content, paper);
        }

        // Heading highlight vector strokes.
        for hl in &page.highlights {
            content.save_state();
            content.set_stroke_rgb(
                f32::from(hl.color[0]) / 255.0,
                f32::from(hl.color[1]) / 255.0,
                f32::from(hl.color[2]) / 255.0,
            );
            content.set_line_width(hl.width_pt);
            content.set_line_cap(LineCapStyle::RoundCap);
            content.move_to(hl.x1_pt, h - hl.y1_pt);
            content.line_to(hl.x2_pt, h - hl.y2_pt);
            content.stroke();
            content.restore_state();
        }

        // Vector glyph text with per-glyph 2D humanization transforms.
        content.save_state();
        content.set_fill_rgb(ink_r, ink_g, ink_b);
        content.set_parameters(Name(b"GSFull"));
        content.begin_text();

        let mut active_font: Option<(usize, f32)> = None;
        let mut active_bucket: u8 = 50;

        for line in &page.lines {
            for glyph in &line.glyphs {
                let text = if glyph.is_whitespace {
                    " ".to_string()
                } else {
                    glyph.text.clone()
                };
                let key = GlyphKey {
                    glyph_id: glyph.glyph_id,
                    text,
                };
                let Some(&(shard_idx, code)) = glyph_map.get(&key) else {
                    continue;
                };

                let bucket = ((glyph.opacity.clamp(0.0, 1.0) * 50.0).round() as u8).min(50);
                if bucket != active_bucket {
                    if bucket >= 50 {
                        content.set_parameters(Name(b"GSFull"));
                    } else if let Some((gs_name, _)) = opacity_gs.get(&bucket) {
                        content.set_parameters(Name(gs_name.as_bytes()));
                    }
                    active_bucket = bucket;
                }

                let need_font = match active_font {
                    Some((prev_shard, prev_size)) => {
                        prev_shard != shard_idx || (prev_size - glyph.font_size_pt).abs() > 1e-3
                    }
                    None => true,
                };
                if need_font {
                    let fname = &shards[shard_idx].font_name;
                    content.set_font(Name(fname.as_bytes()), glyph.font_size_pt);
                    active_font = Some((shard_idx, glyph.font_size_pt));
                }

                let t = glyph.transform;
                content.set_text_matrix([t.a, -t.b, -t.c, t.d, t.tx, h - t.ty]);
                content.show(Str(&[code]));
            }
        }

        content.end_text();
        content.restore_state();

        let raw_content = content.finish();
        let compressed_content = zlib_compress(&raw_content)?;
        pdf.stream(content_ids[page_idx], &compressed_content)
            .filter(Filter::FlateDecode);

        let mut page_writer = pdf.page(page_ids[page_idx]);
        page_writer.parent(pages_id);
        page_writer.media_box(Rect::new(0.0, 0.0, w, h));
        page_writer.contents(content_ids[page_idx]);
        let mut resources = page_writer.resources();
        if let Some(img_ref) = bg_xobj_id {
            resources.x_objects().pair(Name(b"Bg"), img_ref);
        }
        {
            let mut fonts = resources.fonts();
            for (shard, refs) in shards.iter().zip(shard_refs.iter()) {
                fonts.pair(Name(shard.font_name.as_bytes()), refs.font_id);
            }
        }
        {
            let mut ext_gs = resources.ext_g_states();
            ext_gs.pair(Name(b"GSFull"), full_opacity_gs_ref);
            for (gs_name, gs_ref) in opacity_gs.values() {
                ext_gs.pair(Name(gs_name.as_bytes()), *gs_ref);
            }
        }
        resources.finish();
        page_writer.finish();
    }

    Ok(pdf.finish())
}

/// Generate a clean multi-page background-only PDF (no text layer, matching page sizes and background),
/// used as the PDF paper attachment inside Huawei `.hinote` bundles.
pub fn write_background_only_pdf(
    page_sizes: &[(f32, f32)],
    paper: &PaperConfig,
) -> HandwriteResult<Vec<u8>> {
    let bg = prepare_background(&paper.background_image)?;

    let mut pdf = Pdf::new();
    let mut next_id: i32 = 1;
    let mut alloc = || {
        let r = Ref::new(next_id);
        next_id += 1;
        r
    };

    let catalog_id = alloc();
    let pages_id = alloc();
    let bg_xobj_id = match &bg {
        PreparedBg::None => None,
        _ => Some(alloc()),
    };

    let page_ids: Vec<Ref> = (0..page_sizes.len()).map(|_| alloc()).collect();
    let content_ids: Vec<Ref> = (0..page_sizes.len()).map(|_| alloc()).collect();

    pdf.catalog(catalog_id).pages(pages_id);
    pdf.pages(pages_id)
        .kids(page_ids.iter().copied())
        .count(page_ids.len() as i32);

    if let Some(img_ref) = bg_xobj_id {
        match &bg {
            PreparedBg::Jpeg {
                data,
                width,
                height,
            } => {
                let mut image = pdf.image_xobject(img_ref, data);
                image.filter(Filter::DctDecode);
                image.width(*width as i32);
                image.height(*height as i32);
                image.color_space().device_rgb();
                image.bits_per_component(8);
            }
            PreparedBg::FlateRgb {
                compressed,
                width,
                height,
            } => {
                let mut image = pdf.image_xobject(img_ref, compressed);
                image.filter(Filter::FlateDecode);
                image.width(*width as i32);
                image.height(*height as i32);
                image.color_space().device_rgb();
                image.bits_per_component(8);
            }
            PreparedBg::None => {}
        }
    }

    for (idx, &(w, h)) in page_sizes.iter().enumerate() {
        let mut content = Content::new();
        content.save_state();
        content.set_fill_rgb(
            f32::from(paper.paper_color[0]) / 255.0,
            f32::from(paper.paper_color[1]) / 255.0,
            f32::from(paper.paper_color[2]) / 255.0,
        );
        content.rect(0.0, 0.0, w, h);
        content.fill_nonzero();
        content.restore_state();

        if bg_xobj_id.is_some() {
            content.save_state();
            content.transform([w, 0.0, 0.0, h, 0.0, 0.0]);
            content.x_object(Name(b"Bg"));
            content.restore_state();
        } else if paper.preset == PaperPreset::Ruled {
            write_procedural_ruled_lines_pdf(&mut content, paper);
        }

        let compressed = zlib_compress(&content.finish())?;
        pdf.stream(content_ids[idx], &compressed)
            .filter(Filter::FlateDecode);

        let mut page_writer = pdf.page(page_ids[idx]);
        page_writer.parent(pages_id);
        page_writer.media_box(Rect::new(0.0, 0.0, w, h));
        page_writer.contents(content_ids[idx]);
        if let Some(img_ref) = bg_xobj_id {
            let mut resources = page_writer.resources();
            resources.x_objects().pair(Name(b"Bg"), img_ref);
            resources.finish();
        }
        page_writer.finish();
    }

    Ok(pdf.finish())
}

fn write_procedural_ruled_lines_pdf(content: &mut Content, paper: &PaperConfig) {
    content.save_state();
    content.set_stroke_rgb(204.0 / 255.0, 212.0 / 255.0, 224.0 / 255.0);
    content.set_line_width(1.5);
    let total_lines = paper.rows_per_page + 1;
    for row in 0..total_lines {
        let y_down = paper.baseline_pt + (row as f32) * paper.pitch_pt;
        if y_down >= paper.height_pt {
            break;
        }
        let y_pdf = paper.height_pt - y_down;
        content.move_to(0.0, y_pdf);
        content.line_to(paper.width_pt, y_pdf);
        content.stroke();
    }
    content.restore_state();
}

fn prepare_background(background_image: &Option<Vec<u8>>) -> HandwriteResult<PreparedBg> {
    let Some(bytes) = background_image else {
        return Ok(PreparedBg::None);
    };
    let is_jpeg = bytes.len() >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
    let decoded = image::load_from_memory(bytes)
        .map_err(|err| HandwriteError::Pdf(format!("Invalid paper background image: {err}")))?;
    let (width, height) = decoded.dimensions();
    if is_jpeg {
        Ok(PreparedBg::Jpeg {
            data: bytes.clone(),
            width,
            height,
        })
    } else {
        let rgb = decoded.to_rgb8();
        let compressed = zlib_compress(rgb.as_raw())?;
        Ok(PreparedBg::FlateRgb {
            compressed,
            width,
            height,
        })
    }
}

fn build_tounicode_cmap(entries: &[Type3Entry]) -> Vec<u8> {
    let mut cmap = String::new();
    cmap.push_str("/CIDInit /ProcSet findresource begin\n");
    cmap.push_str("12 dict begin\n");
    cmap.push_str("begincmap\n");
    cmap.push_str("/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n");
    cmap.push_str("/CMapName /Adobe-Identity-UCS def\n");
    cmap.push_str("/CMapType 2 def\n");
    cmap.push_str("1 begincodespacerange\n<00> <FF>\nendcodespacerange\n");

    // Emit in chunks of at most 100 entries per `beginbfchar` block (PDF spec limit).
    for chunk in entries.chunks(100) {
        cmap.push_str(&format!("{} beginbfchar\n", chunk.len()));
        for entry in chunk {
            let mut hex_utf16 = String::new();
            for unit in entry.text.encode_utf16() {
                hex_utf16.push_str(&format!("{unit:04X}"));
            }
            if hex_utf16.is_empty() {
                hex_utf16.push_str("0020");
            }
            cmap.push_str(&format!("<{:02X}> <{hex_utf16}>\n", entry.code));
        }
        cmap.push_str("endbfchar\n");
    }

    cmap.push_str("endcmap\n");
    cmap.push_str("CMapName currentdict /CMap defineresource pop\n");
    cmap.push_str("end\nend\n");
    cmap.into_bytes()
}

fn zlib_compress(data: &[u8]) -> HandwriteResult<Vec<u8>> {
    let mut encoder = ZlibEncoder::new(Vec::new(), Compression::default());
    encoder
        .write_all(data)
        .map_err(|err| HandwriteError::Pdf(format!("Flate compression failed: {err}")))?;
    encoder
        .finish()
        .map_err(|err| HandwriteError::Pdf(format!("Flate finish failed: {err}")))
}
