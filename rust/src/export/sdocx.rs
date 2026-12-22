use std::io::Write;
use std::path::Path;
use std::time::{SystemTime, UNIX_EPOCH};

use flate2::write::DeflateEncoder;
use flate2::{Compression, Crc};
use sha2::{Digest, Sha256};
use uuid::Uuid;

use crate::error::{HandwriteError, HandwriteResult};
use crate::trace::skeleton::dist;
use crate::trace::windows_pen::ColoredSamsungStroke;

const PAGE_FOOTER: &[u8] = b"Page for SAMSUNG S-Pen SDK";
const END_TAG_FOOTER: &[u8] = b"Document for S-Pen SDK";
const DEFAULT_BACKGROUND_COLOR: u32 = 0xFFFC_FCFC;
const DEFAULT_PAGE_WIDTH: u32 = 720;
const DEFAULT_PAGE_HEIGHT: u32 = 1018;
const NOTE_PROPERTY_FLAGS: u32 = 0x000C_8E80;
const NOTE_HEADER_FLAGS: u32 = 0x0000_0008;
const DEFAULT_NOTE_VERTICAL_PADDING: u32 = 8;
const DEFAULT_PEN_NAME: &str = "com.samsung.android.sdk.pen.pen.preload.FountainPen";
const DEFAULT_ADVANCED_SETTING: &str = "18;0;100;";
const OBJECT_BASE_PAGE_DIMENSION_SCALE: u32 = 256;
const ZIP_GENERAL_PURPOSE_FLAG: u16 = 0x0806;
const ZIP_DOS_DATE_1980_JAN_ZERO: u16 = 0x0020;
const ZIP_DEFLATED: u16 = 8;

const EMPTY_BODY_OBJECT_TEMPLATE: &[u8] = &[
    0x71, 0x00, 0x00, 0x00, 0x00, 0x00, 0x69, 0x00, 0x00, 0x00, 0x02, 0xBF, 0x01, 0x04, 0x00,
    0x40, 0x00, 0x00, 0xA0, 0x0F, 0x00, 0x00, 0x24, 0x00, 0x34, 0x30, 0x38, 0x37, 0x63, 0x63,
    0x38, 0x65, 0x2D, 0x31, 0x66, 0x32, 0x66, 0x2D, 0x31, 0x31, 0x66, 0x31, 0x2D, 0x39, 0x36,
    0x35, 0x30, 0x2D, 0x33, 0x37, 0x31, 0x31, 0x63, 0x37, 0x62, 0x61, 0x38, 0x32, 0x61, 0x31,
    0x33, 0x1F, 0x1B, 0xBA, 0xEF, 0x4C, 0x06, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0xD0, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x42, 0x00, 0x00, 0x00, 0x06, 0x00, 0x1B,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x13, 0x00, 0x00, 0x00, 0x01, 0x00, 0x02, 0x00, 0x00, 0x00,
    0xFF, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x6A,
    0x00, 0x00, 0x00, 0x07, 0x00, 0x3E, 0x00, 0x00, 0x00, 0x01, 0x04, 0x04, 0x01, 0x20, 0x00,
    0x00, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x27, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x80, 0x41, 0x00, 0x00, 0x20, 0x41, 0x00, 0x00, 0x80, 0x41, 0x00,
    0x00, 0x20, 0x41, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02,
    0x0F, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x02, 0x00, 0x00,
];

const TITLE_OBJECT_PREFIX: &[u8] = &[
    0x71, 0x00, 0x00, 0x00, 0x00, 0x00, 0x69, 0x00, 0x00, 0x00, 0x02, 0xBF, 0x01, 0x04, 0x00,
    0x40, 0x00, 0x00, 0xA0, 0x0F, 0x00, 0x00, 0x24, 0x00, 0x34, 0x30, 0x38, 0x37, 0x63, 0x37,
    0x64, 0x34, 0x2D, 0x31, 0x66, 0x32, 0x66, 0x2D, 0x31, 0x31, 0x66, 0x31, 0x2D, 0x38, 0x35,
    0x62, 0x39, 0x2D, 0x62, 0x62, 0x32, 0x65, 0x64, 0x35, 0x39, 0x33, 0x37, 0x39, 0x32, 0x66,
    0x59, 0x1E, 0x1B, 0xBA, 0xEF, 0x4C, 0x06, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0xD0, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x42, 0x00, 0x00, 0x00, 0x06, 0x00, 0x1B,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x13, 0x00, 0x00, 0x00, 0x01, 0x00, 0x02, 0x00, 0x00, 0x00,
    0xFF, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0C, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x91,
    0x00, 0x00, 0x00, 0x07, 0x00, 0x3E, 0x00, 0x00, 0x00, 0x01, 0x04, 0x04, 0x01, 0x00, 0x00,
    0x00, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00,
];

const TITLE_OBJECT_TRAILER: &[u8] = &[
    0x0F, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x02, 0x00, 0x00,
];

const CURRENT_PEN_INFO_TEMPLATE: &[u8] = &[
    0x9E, 0x00, 0x00, 0x00, 0x33, 0x00, 0x63, 0x00, 0x6F, 0x00, 0x6D, 0x00, 0x2E, 0x00, 0x73,
    0x00, 0x61, 0x00, 0x6D, 0x00, 0x73, 0x00, 0x75, 0x00, 0x6E, 0x00, 0x67, 0x00, 0x2E, 0x00,
    0x61, 0x00, 0x6E, 0x00, 0x64, 0x00, 0x72, 0x00, 0x6F, 0x00, 0x69, 0x00, 0x64, 0x00, 0x2E,
    0x00, 0x73, 0x00, 0x64, 0x00, 0x6B, 0x00, 0x2E, 0x00, 0x70, 0x00, 0x65, 0x00, 0x6E, 0x00,
    0x2E, 0x00, 0x70, 0x00, 0x65, 0x00, 0x6E, 0x00, 0x2E, 0x00, 0x70, 0x00, 0x72, 0x00, 0x65,
    0x00, 0x6C, 0x00, 0x6F, 0x00, 0x61, 0x00, 0x64, 0x00, 0x2E, 0x00, 0x46, 0x00, 0x6F, 0x00,
    0x75, 0x00, 0x6E, 0x00, 0x74, 0x00, 0x61, 0x00, 0x69, 0x00, 0x6E, 0x00, 0x50, 0x00, 0x65,
    0x00, 0x6E, 0x00, 0x33, 0x33, 0xA3, 0x40, 0xD2, 0xEB, 0x2F, 0xFF, 0x01, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x1E, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x73, 0x05, 0x2C, 0x43, 0xCD, 0xCC, 0x4C, 0x3F,
    0xEC, 0xEB, 0x6B, 0x3F, 0x00, 0x00, 0x00, 0x00,
];

/// Background raster image asset embedded into Samsung Notes `media/`.
#[derive(Debug, Clone)]
pub struct SdocxMediaAsset {
    pub filename: String,
    pub bytes: Vec<u8>,
}

/// A single page input for `.sdocx` export.
#[derive(Debug, Clone)]
pub struct SdocxPageInput {
    pub width: u32,
    pub height: u32,
    pub background_color: u32,
    pub include_background_image: bool,
    pub strokes: Vec<ColoredSamsungStroke>,
}

/// Built `.sdocx` archive bytes together with per-page compressed sizes (for part splitting).
#[derive(Debug, Clone)]
pub struct BuiltSdocx {
    pub bytes: Vec<u8>,
    pub page_compressed_sizes: Vec<usize>,
    pub stroke_count: usize,
}

struct PagePayload {
    page_id: String,
    data: Vec<u8>,
    page_hash: [u8; 32],
    width: u32,
    height: u32,
    stroke_count: usize,
}

struct ZipEntry {
    name: String,
    data: Vec<u8>,
}

/// Build a complete Samsung Notes `.sdocx` archive in memory, compatible with both Samsung Notes
/// and `Dietrich`'s `SamsungNotesImporter`.
pub fn build_sdocx_bytes(
    title: &str,
    pages: &[SdocxPageInput],
    background_asset: Option<&SdocxMediaAsset>,
) -> HandwriteResult<BuiltSdocx> {
    let now_us = current_time_us();

    let mut media_zip_entries: Vec<ZipEntry> = Vec::new();
    let mut media_info_entries: Vec<(u32, String, Vec<u8>, u64)> = Vec::new();
    let bind_id_opt = if let Some(asset) = background_asset {
        if pages.iter().any(|p| p.include_background_image) {
            let bind_id = 0_u32;
            let filename = format!("{bind_id}@{}", sanitize_filename(&asset.filename));
            media_zip_entries.push(ZipEntry {
                name: format!("media/{filename}"),
                data: asset.bytes.clone(),
            });
            media_info_entries.push((bind_id, filename, asset.bytes.clone(), now_us));
            Some(bind_id)
        } else {
            None
        }
    } else {
        None
    };

    let media_info = build_media_info(&media_info_entries);

    let mut page_payloads: Vec<PagePayload> = Vec::with_capacity(pages.len() + 1);
    for page in pages {
        let page_id = samsung_uuid();
        let bg_bind = if page.include_background_image {
            bind_id_opt
        } else {
            None
        };
        let payload = build_page_file(
            &page_id,
            page.width.max(1),
            page.height.max(1),
            page.background_color,
            &page.strokes,
            bg_bind,
            now_us,
        )?;
        page_payloads.push(payload);
    }

    if page_payloads.is_empty() {
        page_payloads.push(build_page_file(
            &samsung_uuid(),
            DEFAULT_PAGE_WIDTH,
            DEFAULT_PAGE_HEIGHT,
            DEFAULT_BACKGROUND_COLOR,
            &[],
            None,
            now_us,
        )?);
    }

    // Samsung Notes requires a trailing blank page for clean import compatibility.
    page_payloads.push(build_page_file(
        &samsung_uuid(),
        DEFAULT_PAGE_WIDTH,
        DEFAULT_PAGE_HEIGHT,
        DEFAULT_BACKGROUND_COLOR,
        &[],
        None,
        now_us,
    )?);

    let (note_data, note_hash) = build_note_file(title, &page_payloads, now_us);
    let page_id_info = build_page_id_info(&note_hash, &page_payloads);
    let end_tag = build_end_tag(&page_payloads, now_us);

    let mut entries: Vec<ZipEntry> = Vec::with_capacity(media_zip_entries.len() + page_payloads.len() + 4);
    entries.push(ZipEntry {
        name: "media/mediaInfo.dat".to_string(),
        data: media_info,
    });
    entries.extend(media_zip_entries);
    for pp in &page_payloads {
        entries.push(ZipEntry {
            name: format!("{}.page", pp.page_id),
            data: pp.data.clone(),
        });
    }
    entries.push(ZipEntry {
        name: "pageIdInfo.dat".to_string(),
        data: page_id_info,
    });
    entries.push(ZipEntry {
        name: "note.note".to_string(),
        data: note_data,
    });
    entries.push(ZipEntry {
        name: "end_tag.bin".to_string(),
        data: end_tag,
    });

    let (bytes, compressed_by_name) = write_samsung_zip(&entries)?;
    let page_compressed_sizes: Vec<usize> = page_payloads
        .iter()
        .take(pages.len())
        .map(|pp| {
            let name = format!("{}.page", pp.page_id);
            compressed_by_name
                .iter()
                .find(|(n, _)| n == &name)
                .map(|(_, sz)| *sz)
                .unwrap_or(0)
        })
        .collect();
    let stroke_count = page_payloads.iter().map(|p| p.stroke_count).sum();

    Ok(BuiltSdocx {
        bytes,
        page_compressed_sizes,
        stroke_count,
    })
}

/// Write a single `.sdocx` file to `destination`.
pub fn export_sdocx_file(
    destination: &Path,
    title: &str,
    pages: &[SdocxPageInput],
    background_asset: Option<&SdocxMediaAsset>,
) -> HandwriteResult<BuiltSdocx> {
    if let Some(parent) = destination.parent() {
        std::fs::create_dir_all(parent)?;
    }
    let built = build_sdocx_bytes(title, pages, background_asset)?;
    std::fs::write(destination, &built.bytes)?;
    Ok(built)
}

/// Convenience alias for exporting a single `.sdocx` file.
pub fn export_sdocx(
    destination: &Path,
    title: &str,
    pages: &[SdocxPageInput],
    background_asset: Option<&SdocxMediaAsset>,
) -> HandwriteResult<BuiltSdocx> {
    export_sdocx_file(destination, title, pages, background_asset)
}

fn build_page_file(
    page_id: &str,
    width: u32,
    height: u32,
    background_color: u32,
    strokes: &[ColoredSamsungStroke],
    bg_bind_id: Option<u32>,
    now_us: u64,
) -> HandwriteResult<PagePayload> {
    let property_offset: usize = 0x80;

    let mut drawn_rect: Option<(f64, f64, f64, f64)> = None;
    if bg_bind_id.is_some() {
        drawn_rect = union_rect(drawn_rect, (0.0, 0.0, f64::from(width), f64::from(height)));
    }
    for stroke in strokes {
        for &(x, y) in &stroke.points {
            let xf = f64::from(x);
            let yf = f64::from(y);
            drawn_rect = union_rect(drawn_rect, (xf, yf, xf, yf));
        }
    }
    let property_mask: u32 = 0x70 | if drawn_rect.is_some() { 0x01 } else { 0x00 };

    let mut page = Vec::with_capacity(1024);
    page.resize(18, 0u8);
    push_u32(&mut page, 0);
    push_u32(&mut page, width);
    push_u32(&mut page, height);
    push_u32(&mut page, 0);
    push_u32(&mut page, 0);
    push_utf16_u16(&mut page, page_id);
    push_u64(&mut page, now_us);
    push_u32(&mut page, 4000);
    push_u32(&mut page, 4000);

    if page.len() > property_offset {
        return Err(HandwriteError::Export(format!(
            "Page metadata exceeded fixed property offset: {} bytes",
            page.len()
        )));
    }
    page.resize(property_offset, 0u8);

    if let Some((l, t, r, b)) = drawn_rect {
        push_f64(&mut page, l);
        push_f64(&mut page, t);
        push_f64(&mut page, r);
        push_f64(&mut page, b);
    }
    push_u32(&mut page, 2);
    push_u32(&mut page, background_color);
    push_u32(&mut page, width);

    let layer_offset = page.len() as u32;
    let (layer_section, layer_hash, stroke_count) =
        build_layer_section(strokes, bg_bind_id, layer_offset, width, height, now_us);
    page.extend_from_slice(&layer_section);

    page[0x00..0x04].copy_from_slice(&layer_offset.to_le_bytes());
    page[0x04..0x08].copy_from_slice(&(property_offset as u32).to_le_bytes());
    page[0x08] = 0x04;
    page[0x09..0x0D].copy_from_slice(&0_u32.to_le_bytes());
    page[0x0D] = 0x04;
    page[0x0E..0x12].copy_from_slice(&property_mask.to_le_bytes());

    let mut hasher = Sha256::new();
    hasher.update(layer_hash);
    hasher.update(identity_hash(page_id, now_us));
    let page_hash: [u8; 32] = hasher.finalize().into();

    page.extend_from_slice(&page_hash);
    page.extend_from_slice(PAGE_FOOTER);

    Ok(PagePayload {
        page_id: page_id.to_string(),
        data: page,
        page_hash,
        width,
        height,
        stroke_count,
    })
}

fn build_layer_section(
    strokes: &[ColoredSamsungStroke],
    bg_bind_id: Option<u32>,
    layer_offset: u32,
    page_width: u32,
    page_height: u32,
    now_us: u64,
) -> (Vec<u8>, [u8; 32], usize) {
    let mut objects: Vec<(Vec<u8>, [u8; 32])> = Vec::with_capacity(strokes.len() + 1);

    // Background image sits first (z_index = 0) behind all strokes.
    if let Some(bind_id) = bg_bind_id {
        objects.push(pack_image_object(
            bind_id,
            (0.0, 0.0, f64::from(page_width), f64::from(page_height)),
            page_width,
            page_height,
            now_us,
        ));
    }

    let mut stroke_count = 0_usize;
    for stroke in strokes {
        if stroke.points.len() < 2 || stroke.points.len() != stroke.widths.len() {
            continue;
        }
        objects.push(pack_stroke_object(stroke, page_width, page_height, now_us));
        stroke_count += 1;
    }

    let mut section = Vec::new();
    push_u16(&mut section, 1);
    push_u16(&mut section, 0);

    let layer_id = samsung_uuid();
    let mut layer_extra = Vec::new();
    push_utf16_u16(&mut layer_extra, &layer_id);
    push_u64(&mut layer_extra, now_us);

    let layer_start = section.len() as u32;
    let header_size = 16 + layer_extra.len() as u32;
    let metadata_offset_abs = layer_offset + layer_start + 16;

    let mut layer = Vec::new();
    push_u32(&mut layer, header_size);
    push_u32(&mut layer, metadata_offset_abs);
    layer.push(0x01);
    layer.push(0x02);
    layer.push(0x01);
    layer.push(0x18);
    push_u32(&mut layer, 0);
    layer.extend_from_slice(&layer_extra);
    push_u32(&mut layer, objects.len() as u32);

    let mut hash_input = Vec::with_capacity((objects.len() + 1) * 32);
    for (obj_bytes, obj_hash) in objects {
        layer.extend_from_slice(&obj_bytes);
        hash_input.extend_from_slice(&obj_hash);
    }
    hash_input.extend_from_slice(&identity_hash(&layer_id, now_us));
    let layer_hash: [u8; 32] = Sha256::digest(&hash_input).into();
    layer.extend_from_slice(&layer_hash);

    section.extend_from_slice(&layer);
    (section, layer_hash, stroke_count)
}

fn pack_stroke_object(
    stroke: &ColoredSamsungStroke,
    page_width: u32,
    page_height: u32,
    now_us: u64,
) -> (Vec<u8>, [u8; 32]) {
    let object_id = samsung_uuid();

    let max_width = stroke
        .widths
        .iter()
        .copied()
        .fold(0.0_f32, f32::max);
    let pen_size = match stroke.pen_size {
        Some(explicit) => explicit.max(max_width * 0.5).max(0.5),
        None => {
            let p70 = percentile_70(&stroke.widths);
            p70.max(0.65).max(max_width * 0.5)
        }
    };

    let pressures: Vec<f32> = stroke
        .widths
        .iter()
        .map(|&w| {
            let p = ((w / (2.0 * pen_size)) * 4096.0).round() / 4096.0;
            p.clamp(0.0, 1.0)
        })
        .collect();

    let mut timestamps: Vec<i32> = Vec::with_capacity(stroke.points.len());
    timestamps.push(0);
    for pair in stroke.points.windows(2) {
        let step = (32.0 * dist(pair[0], pair[1])).round().max(1.0) as i32;
        timestamps.push(timestamps.last().unwrap().saturating_add(step));
    }

    let color_int: u32 = 0xFF00_0000
        | (u32::from(stroke.color[0]) << 16)
        | (u32::from(stroke.color[1]) << 8)
        | u32::from(stroke.color[2]);

    let compact = build_compact_stroke_geometry(&stroke.points, &pressures, &timestamps);
    let (property_mask1, geometry) = match compact {
        Some(g) => (0x0425_u16, g),
        None => (
            0x0000_u16,
            build_raw_stroke_geometry(&stroke.points, &pressures, &timestamps),
        ),
    };
    let property_mask2: u32 = 0x258E;

    let mut body_prefix = Vec::with_capacity(16 + geometry.len());
    body_prefix.push(2);
    push_u16(&mut body_prefix, property_mask1);
    body_prefix.push(4);
    push_u32(&mut body_prefix, property_mask2);
    push_u16(&mut body_prefix, stroke.points.len() as u16);
    body_prefix.extend_from_slice(&geometry);

    let mut flexible = Vec::with_capacity(28);
    push_u32(&mut flexible, 1);
    push_u32(&mut flexible, color_int);
    push_f32(&mut flexible, pen_size);
    push_u32(&mut flexible, 0);
    push_f32(&mut flexible, pen_size);
    push_u32(&mut flexible, 1);
    push_f32(&mut flexible, (pen_size - 2.5).max(0.1));

    let flexible_offset = (6 + 4 + body_prefix.len()) as u32;
    let mut body = Vec::with_capacity(4 + body_prefix.len() + flexible.len());
    push_u32(&mut body, flexible_offset);
    body.extend_from_slice(&body_prefix);
    body.extend_from_slice(&flexible);

    let mut stroke_subrecord = Vec::with_capacity(6 + body.len());
    push_u32(&mut stroke_subrecord, (body.len() + 6) as u32);
    push_u16(&mut stroke_subrecord, 1);
    stroke_subrecord.extend_from_slice(&body);

    let pad = f64::from(pen_size.max(1.0));
    let mut min_x = f64::INFINITY;
    let mut max_x = f64::NEG_INFINITY;
    let mut min_y = f64::INFINITY;
    let mut max_y = f64::NEG_INFINITY;
    for &(x, y) in &stroke.points {
        min_x = min_x.min(f64::from(x));
        max_x = max_x.max(f64::from(x));
        min_y = min_y.min(f64::from(y));
        max_y = max_y.max(f64::from(y));
    }
    let rect = (min_x - pad, min_y - pad, max_x + pad, max_y + pad);
    let base_subrecord = pack_object_base_record(&object_id, rect, page_width, page_height, now_us);

    let payload_len = base_subrecord.len() + stroke_subrecord.len();
    let object_hash = identity_hash(&object_id, now_us);

    let mut out = Vec::with_capacity(7 + payload_len + 32);
    out.push(1);
    push_u16(&mut out, 0);
    push_u32(&mut out, (payload_len + 32) as u32);
    out.extend_from_slice(&base_subrecord);
    out.extend_from_slice(&stroke_subrecord);
    out.extend_from_slice(&object_hash);
    (out, object_hash)
}

fn pack_compact_delta(delta: f64) -> Option<u16> {
    let value = delta.abs();
    if !value.is_finite() || value >= 1024.0 {
        return None;
    }
    let mut integer = value.floor() as u32;
    let mut fraction = ((value - f64::from(integer)) * 32.0).round() as u32;
    if fraction >= 32 {
        integer += 1;
        fraction = 0;
    }
    if integer >= 1024 {
        return None;
    }
    let sign = if delta < 0.0 { 0x8000_u16 } else { 0 };
    Some(sign | ((integer as u16) << 5) | (fraction as u16))
}

fn pack_compact_float_series(values: &[f32], scale: f64) -> Option<Vec<u8>> {
    if values.is_empty() {
        return Some(Vec::new());
    }
    let mut data = Vec::with_capacity(4 + (values.len() - 1) * 2);
    push_f32(&mut data, values[0]);
    let mut current = f64::from(values[0]);
    for &v in &values[1..] {
        let vf = f64::from(v);
        let enc = pack_compact_delta((vf - current) * scale)?;
        push_u16(&mut data, enc);
        current = vf;
    }
    Some(data)
}

fn pack_compact_timestamp_series(values: &[i32]) -> Option<Vec<u8>> {
    if values.is_empty() {
        return Some(Vec::new());
    }
    let mut data = Vec::with_capacity(4 + (values.len() - 1) * 2);
    push_i32(&mut data, values[0]);
    let mut current = values[0];
    for &v in &values[1..] {
        let delta = i64::from(v) - i64::from(current);
        if !(0..=0xFFFF).contains(&delta) {
            return None;
        }
        push_u16(&mut data, delta as u16);
        current = v;
    }
    Some(data)
}

fn build_compact_stroke_geometry(
    points: &[(f32, f32)],
    pressures: &[f32],
    timestamps: &[i32],
) -> Option<Vec<u8>> {
    if points.is_empty() {
        return Some(vec![0x03, 0x00]);
    }
    let mut data = Vec::with_capacity(16 + points.len() * 12);
    let mut cur_x = f64::from(points[0].0);
    let mut cur_y = f64::from(points[0].1);
    push_f64(&mut data, cur_x);
    push_f64(&mut data, cur_y);

    for &(x, y) in &points[1..] {
        let xf = f64::from(x);
        let yf = f64::from(y);
        let dx = pack_compact_delta(xf - cur_x)?;
        let dy = pack_compact_delta(yf - cur_y)?;
        push_u16(&mut data, dx);
        push_u16(&mut data, dy);
        cur_x = xf;
        cur_y = yf;
    }

    let zeros = vec![0.0_f32; points.len()];
    let p_bytes = pack_compact_float_series(pressures, 128.0)?;
    let t_bytes = pack_compact_timestamp_series(timestamps)?;
    let tilt_bytes = pack_compact_float_series(&zeros, 32.0)?;
    let orient_bytes = pack_compact_float_series(&zeros, 32.0)?;

    data.extend_from_slice(&p_bytes);
    data.extend_from_slice(&t_bytes);
    data.extend_from_slice(&tilt_bytes);
    data.extend_from_slice(&orient_bytes);
    push_u16(&mut data, 3);
    Some(data)
}

fn build_raw_stroke_geometry(
    points: &[(f32, f32)],
    pressures: &[f32],
    timestamps: &[i32],
) -> Vec<u8> {
    let mut geometry = Vec::with_capacity(points.len() * 16 + 2);
    for &(x, y) in points {
        push_f32(&mut geometry, x);
        push_f32(&mut geometry, y);
    }
    for &p in pressures {
        push_f32(&mut geometry, p);
    }
    for &t in timestamps {
        push_i32(&mut geometry, t);
    }
    push_u16(&mut geometry, 3);
    geometry
}

fn pack_object_base_record(
    object_id: &str,
    rect: (f64, f64, f64, f64),
    page_width: u32,
    page_height: u32,
    now_us: u64,
) -> Vec<u8> {
    let mut record = Vec::with_capacity(121);
    push_u32(&mut record, 121);
    push_u16(&mut record, 0);
    push_u32(&mut record, 105);
    record.extend_from_slice(&[0x02, 0xBF, 0x01, 0x04, 0x00, 0x60, 0x00, 0x00]);
    push_u32(&mut record, 4000);
    push_u16(&mut record, 36);
    push_ascii_fixed(&mut record, object_id, 36);
    push_u64(&mut record, now_us);
    push_f64(&mut record, rect.0);
    push_f64(&mut record, rect.1);
    push_f64(&mut record, rect.2);
    push_f64(&mut record, rect.3);
    push_u32(&mut record, 0);
    push_u64(&mut record, now_us);
    push_u32(&mut record, page_width.max(1) * OBJECT_BASE_PAGE_DIMENSION_SCALE);
    push_u32(&mut record, page_height.max(1) * OBJECT_BASE_PAGE_DIMENSION_SCALE);
    record.push(0x00);
    record
}

fn pack_image_object(
    bind_id: u32,
    rect: (f64, f64, f64, f64),
    page_width: u32,
    page_height: u32,
    now_us: u64,
) -> (Vec<u8>, [u8; 32]) {
    let object_id = samsung_uuid();
    let (left, top, right, bottom) = (
        rect.0.min(rect.2),
        rect.1.min(rect.3),
        rect.0.max(rect.2),
        rect.1.max(rect.3),
    );
    let mid_x = (left + right) * 0.5;
    let mid_y = (top + bottom) * 0.5;

    // Image base record (122 bytes).
    let mut base = Vec::with_capacity(122);
    push_u32(&mut base, 122);
    push_u16(&mut base, 0);
    push_u32(&mut base, 105);
    base.extend_from_slice(&[0x02, 0xBF, 0x01, 0x04, 0x00, 0xE0, 0x00, 0x00]);
    push_u32(&mut base, 4000);
    push_u16(&mut base, 36);
    push_ascii_fixed(&mut base, &object_id, 36);
    push_u64(&mut base, now_us);
    for v in [left, top, right, bottom] {
        push_f64(&mut base, v);
    }
    push_u32(&mut base, 0);
    push_u64(&mut base, now_us);
    push_u32(&mut base, page_width.max(1) * OBJECT_BASE_PAGE_DIMENSION_SCALE);
    push_u32(&mut base, page_height.max(1) * OBJECT_BASE_PAGE_DIMENSION_SCALE);
    base.extend_from_slice(&[0x00, 0x02]);

    // Image layout record (130 bytes).
    let mut layout = Vec::with_capacity(130);
    push_u32(&mut layout, 130);
    push_u16(&mut layout, 6);
    push_u32(&mut layout, 91);
    layout.extend_from_slice(&[0x01, 0x00, 0x01, 0x0C]);
    push_u32(&mut layout, 4);
    for v in [mid_x, top, right, mid_y, mid_x, bottom, left, mid_y] {
        push_f64(&mut layout, v);
    }
    push_u32(&mut layout, 4);
    layout.extend_from_slice(&[0u8; 5]);
    layout.extend_from_slice(&[
        0x13, 0x00, 0x00, 0x00, 0x01, 0x00, 0x02, 0x00, 0x00, 0x00, 0xFF, 0x00, 0x00, 0x00,
    ]);
    layout.extend_from_slice(&[0u8; 9]);
    push_u32(&mut layout, 12);
    layout.extend_from_slice(&[0u8; 12]);

    // Image shape record (203 bytes).
    let mut path_block = Vec::with_capacity(78);
    push_u32(&mut path_block, 73);
    push_u32(&mut path_block, 5);
    for (cmd, x, y) in [
        (1u8, left, top),
        (2u8, right, top),
        (2u8, right, bottom),
        (2u8, left, bottom),
    ] {
        path_block.push(cmd);
        push_f64(&mut path_block, x);
        push_f64(&mut path_block, y);
    }
    push_u16(&mut path_block, 6);

    let mut fill_effect = Vec::with_capacity(67);
    push_u32(&mut fill_effect, 62);
    fill_effect.push(0x02);
    fill_effect.push(0x00);
    push_u32(&mut fill_effect, bind_id);
    fill_effect.extend_from_slice(&[0u8; 24]);
    push_f32(&mut fill_effect, 100.0);
    push_f32(&mut fill_effect, 100.0);
    push_f32(&mut fill_effect, 0.0);
    fill_effect.push(0x00);
    fill_effect.extend_from_slice(&[0u8; 16]);
    push_u32(&mut fill_effect, page_width.max(1));
    fill_effect.push(0x02);

    let mut shape = Vec::with_capacity(203);
    push_u32(&mut shape, 203);
    push_u16(&mut shape, 7);
    push_u32(&mut shape, 135);
    shape.extend_from_slice(&[0x01, 0x00, 0x04, 0x20, 0x10, 0x00, 0x00]);
    push_u32(&mut shape, 4);
    for v in [left, top, right, bottom] {
        push_f64(&mut shape, v);
    }
    push_u32(&mut shape, 0);
    shape.extend_from_slice(&path_block);
    shape.extend_from_slice(&fill_effect);

    let trailer: &[u8] = &[
        0x11, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x04, 0x00, 0x00,
        0x00, 0x00,
    ];

    let payload_len = base.len() + layout.len() + shape.len() + trailer.len();
    let object_hash = identity_hash(&object_id, now_us);

    let mut out = Vec::with_capacity(7 + payload_len + 32);
    out.push(3);
    push_u16(&mut out, 0);
    push_u32(&mut out, (payload_len + 32) as u32);
    out.extend_from_slice(&base);
    out.extend_from_slice(&layout);
    out.extend_from_slice(&shape);
    out.extend_from_slice(trailer);
    out.extend_from_slice(&object_hash);
    (out, object_hash)
}

fn build_media_info(entries: &[(u32, String, Vec<u8>, u64)]) -> Vec<u8> {
    let mut data = Vec::new();
    push_u32(&mut data, 5304);
    push_u16(&mut data, entries.len() as u16);
    for (bind_id, filename, content, modified_time) in entries {
        let mut body = Vec::new();
        push_u32(&mut body, *bind_id);
        push_utf16_u16(&mut body, filename);
        let hex = sha256_hex(content);
        body.extend_from_slice(hex.as_bytes());
        push_u16(&mut body, 1);
        push_u64(&mut body, *modified_time);
        body.push(0x01);
        push_u32(&mut data, body.len() as u32);
        data.extend_from_slice(&body);
    }
    data.extend_from_slice(b"EOFX");
    data
}

fn build_note_file(title: &str, pages: &[PagePayload], now_us: u64) -> (Vec<u8>, [u8; 32]) {
    let width = pages
        .iter()
        .map(|p| p.width)
        .max()
        .unwrap_or(DEFAULT_PAGE_WIDTH);
    let height: u32 = pages.iter().map(|p| p.height).sum::<u32>() + DEFAULT_NOTE_VERTICAL_PADDING;
    let title_object = build_title_object(title, &samsung_uuid(), now_us);
    let body_object = patch_text_object_base(EMPTY_BODY_OBJECT_TEMPLATE, &samsung_uuid(), now_us);

    let mut data = Vec::new();
    data.extend_from_slice(&[0u8; 4]);
    data.push(0x04);
    push_u32(&mut data, NOTE_HEADER_FLAGS);
    data.push(0x04);
    push_u32(&mut data, NOTE_PROPERTY_FLAGS);
    push_u32(&mut data, 4000);
    push_utf16_u16(&mut data, "");
    push_u32(&mut data, 5);
    push_u64(&mut data, now_us);
    push_u64(&mut data, now_us);
    push_u32(&mut data, width);
    push_u32(&mut data, height);
    push_u32(&mut data, 0);
    push_u32(&mut data, DEFAULT_NOTE_VERTICAL_PADDING);
    push_u32(&mut data, 4000);
    push_u32(&mut data, title_object.len() as u32);
    data.extend_from_slice(&title_object);
    push_u32(&mut data, body_object.len() as u32);
    data.extend_from_slice(&body_object);

    let optional_offset = data.len() as u32;
    data[0..4].copy_from_slice(&optional_offset.to_le_bytes());

    push_i32(&mut data, 0);
    push_i32(&mut data, -1);
    push_u64(&mut data, 0);
    data.extend_from_slice(&build_string_id_block(&[
        (0, DEFAULT_PEN_NAME),
        (1, DEFAULT_ADVANCED_SETTING),
    ]));
    push_i32(&mut data, 0);
    data.extend_from_slice(CURRENT_PEN_INFO_TEMPLATE);
    push_i32(&mut data, 2);
    push_i32(&mut data, 2);

    let note_hash: [u8; 32] = Sha256::digest(&data).into();
    data.extend_from_slice(&note_hash);
    (data, note_hash)
}

fn build_page_id_info(note_hash: &[u8; 32], pages: &[PagePayload]) -> Vec<u8> {
    let mut data = Vec::new();
    data.extend_from_slice(note_hash);
    push_u16(&mut data, pages.len() as u16);
    for page in pages {
        push_utf16_u16(&mut data, &page.page_id);
        data.extend_from_slice(&page.page_hash);
    }
    data
}

fn build_end_tag(pages: &[PagePayload], now_us: u64) -> Vec<u8> {
    let width = pages
        .iter()
        .map(|p| p.width)
        .max()
        .unwrap_or(DEFAULT_PAGE_WIDTH);
    let height = (pages.iter().map(|p| p.height).sum::<u32>() + DEFAULT_NOTE_VERTICAL_PADDING) as f32;

    let mut payload = Vec::new();
    push_i32(&mut payload, 4000);
    push_utf16_u16(&mut payload, "");
    push_u64(&mut payload, now_us);
    push_i32(&mut payload, 0);
    push_utf16_u16(&mut payload, "");
    push_i32(&mut payload, width as i32);
    push_f32(&mut payload, height);
    push_utf16_u16(&mut payload, "");
    push_i32(&mut payload, -1);
    push_i32(&mut payload, -1);
    push_utf16_u16(&mut payload, "");
    push_i32(&mut payload, 4000);
    push_u64(&mut payload, now_us);
    push_i32(&mut payload, 0);
    push_u16(&mut payload, 0);
    push_u16(&mut payload, 0);
    push_utf16_u16(&mut payload, "");
    push_i32(&mut payload, 0);
    push_i32(&mut payload, 0);
    push_u64(&mut payload, now_us);
    push_u64(&mut payload, now_us / 1000);
    push_u64(&mut payload, 0);
    push_utf16_u16(&mut payload, "");
    push_i32(&mut payload, 2);
    push_i32(&mut payload, 2);
    push_i64(&mut payload, -1);
    push_i32(&mut payload, 0);
    push_i32(&mut payload, 0);
    // _utf16_u32_nullable("") -> length 0 u32
    push_u32(&mut payload, 0);
    payload.extend_from_slice(END_TAG_FOOTER);

    let mut out = Vec::with_capacity(2 + payload.len());
    push_u16(&mut out, payload.len() as u16);
    out.extend_from_slice(&payload);
    out
}

fn build_title_object(title: &str, object_id: &str, now_us: u64) -> Vec<u8> {
    let mut data = patch_text_object_base(TITLE_OBJECT_PREFIX, object_id, now_us);
    let text_common = build_title_text_common(title);
    let shape_text_start = 113 + 66;
    let total_size = (66 + text_common.len()) as u32;
    data[shape_text_start..shape_text_start + 4].copy_from_slice(&total_size.to_le_bytes());
    push_u32(&mut data, text_common.len() as u32);
    data.extend_from_slice(&text_common);
    data.extend_from_slice(TITLE_OBJECT_TRAILER);
    data
}

fn patch_text_object_base(template: &[u8], object_id: &str, now_us: u64) -> Vec<u8> {
    let mut data = template.to_vec();
    let mut fixed = [b'0'; 36];
    for (dst, src) in fixed.iter_mut().zip(object_id.as_bytes().iter()) {
        *dst = *src;
    }
    data[24..60].copy_from_slice(&fixed);
    data[60..68].copy_from_slice(&now_us.to_le_bytes());
    data
}

fn build_title_text_common(title: &str) -> Vec<u8> {
    let trimmed: String = title.trim().chars().take(240).collect();
    let utf16: Vec<u16> = trimmed.encode_utf16().collect();
    let mut payload = Vec::new();
    push_u32(&mut payload, utf16.len() as u32);
    for unit in &utf16 {
        push_u16(&mut payload, *unit);
    }
    push_u32(&mut payload, 0);
    if !utf16.is_empty() {
        push_u32(&mut payload, 1);
        push_u16(&mut payload, 20);
        push_u32(&mut payload, 6);
        push_u32(&mut payload, 0);
        push_u32(&mut payload, 1);
        push_u32(&mut payload, 0);
        push_u32(&mut payload, 0);
    } else {
        push_u32(&mut payload, 0);
    }
    for v in [15.0_f32, 0.0, 15.0, 0.0] {
        push_f32(&mut payload, v);
    }
    payload.push(0x00);
    push_u16(&mut payload, 0);
    push_u32(&mut payload, 0);
    push_u32(&mut payload, 0);
    payload
}

fn build_string_id_block(entries: &[(i32, &str)]) -> Vec<u8> {
    let mut body = Vec::new();
    push_u16(&mut body, entries.len() as u16);
    for &(id, value) in entries {
        push_i32(&mut body, id);
        push_utf16_u16(&mut body, value);
    }
    let mut out = Vec::with_capacity(4 + body.len());
    push_u32(&mut out, body.len() as u32);
    out.extend_from_slice(&body);
    out
}

/// Write a Samsung Notes-compatible ZIP with raw-deflated entries and `end_tag.bin` appended
/// after the ZIP End-of-Central-Directory record.
fn write_samsung_zip(entries: &[ZipEntry]) -> HandwriteResult<(Vec<u8>, Vec<(String, usize)>)> {
    let mut out = Vec::new();
    let mut central_dir = Vec::new();
    let mut compressed_sizes = Vec::with_capacity(entries.len());
    let mut raw_end_tag: Option<&[u8]> = None;

    for entry in entries {
        if entry.name == "end_tag.bin" {
            raw_end_tag = Some(&entry.data);
        }
        let name_bytes = entry.name.as_bytes();
        let compressed = deflate_raw(&entry.data)?;
        let crc = crc32(&entry.data);
        let local_offset = out.len() as u32;
        compressed_sizes.push((entry.name.clone(), compressed.len()));

        // Local file header.
        push_u32(&mut out, 0x0403_4B50);
        push_u16(&mut out, 20);
        push_u16(&mut out, ZIP_GENERAL_PURPOSE_FLAG);
        push_u16(&mut out, ZIP_DEFLATED);
        push_u16(&mut out, 0);
        push_u16(&mut out, ZIP_DOS_DATE_1980_JAN_ZERO);
        push_u32(&mut out, crc);
        push_u32(&mut out, compressed.len() as u32);
        push_u32(&mut out, entry.data.len() as u32);
        push_u16(&mut out, name_bytes.len() as u16);
        push_u16(&mut out, 0);
        out.extend_from_slice(name_bytes);
        out.extend_from_slice(&compressed);

        // Central directory record.
        push_u32(&mut central_dir, 0x0201_4B50);
        push_u16(&mut central_dir, 0);
        push_u16(&mut central_dir, 20);
        push_u16(&mut central_dir, ZIP_GENERAL_PURPOSE_FLAG);
        push_u16(&mut central_dir, ZIP_DEFLATED);
        push_u16(&mut central_dir, 0);
        push_u16(&mut central_dir, ZIP_DOS_DATE_1980_JAN_ZERO);
        push_u32(&mut central_dir, crc);
        push_u32(&mut central_dir, compressed.len() as u32);
        push_u32(&mut central_dir, entry.data.len() as u32);
        push_u16(&mut central_dir, name_bytes.len() as u16);
        push_u16(&mut central_dir, 0);
        push_u16(&mut central_dir, 0);
        push_u16(&mut central_dir, 0);
        push_u16(&mut central_dir, 0);
        push_u32(&mut central_dir, 0);
        push_u32(&mut central_dir, local_offset);
        central_dir.extend_from_slice(name_bytes);
    }

    let central_offset = out.len() as u32;
    out.extend_from_slice(&central_dir);

    // End of central directory.
    push_u32(&mut out, 0x0605_4B50);
    push_u16(&mut out, 0);
    push_u16(&mut out, 0);
    push_u16(&mut out, entries.len() as u16);
    push_u16(&mut out, entries.len() as u16);
    push_u32(&mut out, central_dir.len() as u32);
    push_u32(&mut out, central_offset);
    push_u16(&mut out, 0);

    // Append raw `end_tag.bin` after the official ZIP EOCD record.
    if let Some(tag) = raw_end_tag {
        out.extend_from_slice(tag);
    }

    Ok((out, compressed_sizes))
}

fn deflate_raw(data: &[u8]) -> HandwriteResult<Vec<u8>> {
    let mut encoder = DeflateEncoder::new(Vec::new(), Compression::fast());
    encoder.write_all(data)?;
    Ok(encoder.finish()?)
}

fn crc32(data: &[u8]) -> u32 {
    let mut crc = Crc::new();
    crc.update(data);
    crc.sum()
}

fn percentile_70(values: &[f32]) -> f32 {
    if values.is_empty() {
        return 1.0;
    }
    let mut sorted = values.to_vec();
    sorted.sort_by(|a, b| a.total_cmp(b));
    let pos = 0.7 * (sorted.len() - 1) as f32;
    let lo = pos.floor() as usize;
    let hi = pos.ceil() as usize;
    let frac = pos - lo as f32;
    sorted[lo] * (1.0 - frac) + sorted[hi] * frac
}

fn union_rect(
    acc: Option<(f64, f64, f64, f64)>,
    rect: (f64, f64, f64, f64),
) -> Option<(f64, f64, f64, f64)> {
    Some(match acc {
        None => rect,
        Some((l, t, r, b)) => (l.min(rect.0), t.min(rect.1), r.max(rect.2), b.max(rect.3)),
    })
}

fn identity_hash(identifier: &str, modified_time_us: u64) -> [u8; 32] {
    Sha256::digest(format!("{identifier}{modified_time_us}").as_bytes()).into()
}

/// Generate a Samsung Notes-compatible RFC 4122 UUID v1 (time-based with random multicast node).
fn samsung_uuid() -> String {
    const GREGORIAN_EPOCH_OFFSET_100NS: u64 = 0x01B2_1DD2_1381_4000;
    let unix_100ns = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| (d.as_nanos() / 100) as u64)
        .unwrap_or(17_000_000_000_000_000);
    let ts = unix_100ns.wrapping_add(GREGORIAN_EPOCH_OFFSET_100NS);

    let rnd = *Uuid::new_v4().as_bytes();
    let mut bytes = [0u8; 16];
    bytes[0..4].copy_from_slice(&((ts & 0xFFFF_FFFF) as u32).to_be_bytes());
    bytes[4..6].copy_from_slice(&(((ts >> 32) & 0xFFFF) as u16).to_be_bytes());
    bytes[6..8].copy_from_slice(&((((ts >> 48) & 0x0FFF) as u16) | 0x1000).to_be_bytes());
    bytes[8] = (rnd[8] & 0x3F) | 0x80;
    bytes[9] = rnd[9];
    bytes[10..16].copy_from_slice(&rnd[10..16]);
    bytes[10] |= 0x01;
    Uuid::from_bytes(bytes).to_string()
}

fn sha256_hex(data: &[u8]) -> String {
    let digest = Sha256::digest(data);
    let mut out = String::with_capacity(64);
    for b in digest {
        out.push_str(&format!("{b:02x}"));
    }
    out
}

fn sanitize_filename(name: &str) -> String {
    let trimmed = name.trim();
    if trimmed.is_empty() {
        return "grid.jpg".to_string();
    }
    trimmed
        .chars()
        .map(|c| {
            if matches!(c, '<' | '>' | ':' | '"' | '/' | '\\' | '|' | '?' | '*') || (c as u32) < 32
            {
                '_'
            } else {
                c
            }
        })
        .collect()
}

fn current_time_us() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_micros() as u64)
        .unwrap_or(1_700_000_000_000_000)
}

#[inline]
fn push_u16(buf: &mut Vec<u8>, v: u16) {
    buf.extend_from_slice(&v.to_le_bytes());
}

#[inline]
fn push_u32(buf: &mut Vec<u8>, v: u32) {
    buf.extend_from_slice(&v.to_le_bytes());
}

#[inline]
fn push_i32(buf: &mut Vec<u8>, v: i32) {
    buf.extend_from_slice(&v.to_le_bytes());
}

#[inline]
fn push_u64(buf: &mut Vec<u8>, v: u64) {
    buf.extend_from_slice(&v.to_le_bytes());
}

#[inline]
fn push_i64(buf: &mut Vec<u8>, v: i64) {
    buf.extend_from_slice(&v.to_le_bytes());
}

#[inline]
fn push_f32(buf: &mut Vec<u8>, v: f32) {
    buf.extend_from_slice(&v.to_le_bytes());
}

#[inline]
fn push_f64(buf: &mut Vec<u8>, v: f64) {
    buf.extend_from_slice(&v.to_le_bytes());
}

fn push_utf16_u16(buf: &mut Vec<u8>, s: &str) {
    let units: Vec<u16> = s.encode_utf16().collect();
    push_u16(buf, units.len().min(u16::MAX as usize) as u16);
    for u in units.into_iter().take(u16::MAX as usize) {
        push_u16(buf, u);
    }
}

fn push_ascii_fixed(buf: &mut Vec<u8>, s: &str, len: usize) {
    let bytes = s.as_bytes();
    let copy_len = bytes.len().min(len);
    buf.extend_from_slice(&bytes[..copy_len]);
    for _ in copy_len..len {
        buf.push(b'0');
    }
}
