use std::io::Write;
use std::path::Path;
use std::time::{SystemTime, UNIX_EPOCH};

use flate2::write::GzEncoder;
use flate2::{Compression, GzBuilder};
use serde_json::json;
use sha2::{Digest, Sha256};
use uuid::Uuid;
use zip::write::SimpleFileOptions;
use zip::{CompressionMethod, ZipWriter};

use crate::error::{HandwriteError, HandwriteResult};
use crate::layout::LaidOutDocument;
use crate::model::PaperConfig;
use crate::pdf::write_background_only_pdf;
use crate::preview::{encode_rgba_to_jpeg, render_page_rgba, PreviewCache};
use crate::trace::skeleton::{dist, Stroke};

const CANVAS: u32 = 1000;
const FILES_ROOT: &str = "/data/data/com.huawei.hinote/files";

/// A colored variable-width stroke for Huawei HiNote `PENCILENGINE`.
#[derive(Debug, Clone)]
pub struct HiNoteStroke {
    pub stroke: Stroke,
    pub color: [u8; 3],
    pub opacity: f32,
}

struct EncodedPage {
    ratio: f32,
    pencil: Vec<u8>,
    thumbnail: Vec<u8>,
}

/// Encode variable-width strokes into the Huawei Notes 1.0.5 `PENCILENGINE` binary stream,
/// supporting arbitrary RGB ink colors at stroke header offsets `0x7C, 0x80, 0x84`.
pub fn encode_pencil_engine(
    strokes: &[HiNoteStroke],
    coordinate_scale: f32,
    mut now_ms: u64,
) -> Vec<u8> {
    let mut header = vec![0u8; 0x88];
    header[0..12].copy_from_slice(b"PENCILENGINE");
    write_be_u32(&mut header, 0x0C, 0x4C);
    write_be_u32(&mut header, 0x10, 0x0001_0001);
    write_be_u32(&mut header, 0x14, 0);
    write_be_u32(&mut header, 0x18, 1);

    let mut records = Vec::new();
    let mut valid_count = 0_u32;

    for item in strokes {
        let pts = &item.stroke.points;
        let ws = &item.stroke.widths;
        if pts.is_empty() || pts.len() != ws.len() {
            continue;
        }
        valid_count += 1;

        let scaled: Vec<(f32, f32)> = pts
            .iter()
            .map(|&(x, y)| (x * coordinate_scale, y * coordinate_scale))
            .collect();
        let max_width = ws
            .iter()
            .copied()
            .fold(0.0_f32, f32::max)
            .max(0.05);
        // Reference Huawei fountain pen renders at `0.8 * nominal * pressure`.
        let nominal = max_width * coordinate_scale / 0.8;

        let mut elapsed = Vec::with_capacity(scaled.len());
        elapsed.push(0_u32);
        for w in scaled.windows(2) {
            let step = (dist(w[0], w[1]) * 2.0).round().max(1.0) as u32;
            elapsed.push(elapsed.last().unwrap().saturating_add(step));
        }
        let total_elapsed = *elapsed.last().unwrap();

        let points_size = (36 * scaled.len()) as u32;
        let offset = records.len();
        records.resize(offset + 0xB8, 0u8);

        // Stroke header (big-endian), matching `encode.py` and `huawei_notes_exporter/pencil.py`.
        write_be_u32(&mut records, offset, 0x30);
        write_be_u32(&mut records, offset + 0x04, 0);
        write_be_u32(&mut records, offset + 0x08, 0x0001_0002);
        write_be_u32(&mut records, offset + 0x0C, 0x88 + points_size);
        records[offset + 0x10..offset + 0x20].copy_from_slice(Uuid::new_v4().as_bytes());
        write_be_u32(&mut records, offset + 0x20, 0x44);
        write_be_u32(&mut records, offset + 0x24, 0x30);
        write_be_u32(&mut records, offset + 0x28, 0x74);
        write_be_u32(&mut records, offset + 0x2C, points_size + 0x14);

        write_be_u64(&mut records, offset + 0x30, now_ms);
        write_be_u32(&mut records, offset + 0x38, 0);
        write_be_f32(&mut records, offset + 0x3C, 54.0);
        write_be_u32(&mut records, offset + 0x40, 0x0100_0000);
        write_be_u32(&mut records, offset + 0x44, 0xFFFF_FFFF);
        write_be_u64(&mut records, offset + 0x48, now_ms);
        write_be_u64(&mut records, offset + 0x50, now_ms + u64::from(total_elapsed));

        // Pen tool ID = 1 (fountain pen).
        write_be_u32(&mut records, offset + 0x74, 1);

        // Arbitrary RGB color floats at offsets 0x7C, 0x80, 0x84.
        write_be_f32(&mut records, offset + 0x7C, f32::from(item.color[0]) / 255.0);
        write_be_f32(&mut records, offset + 0x80, f32::from(item.color[1]) / 255.0);
        write_be_f32(&mut records, offset + 0x84, f32::from(item.color[2]) / 255.0);

        // Alpha (opacity), scale=1.0, nominal width.
        write_be_f32(&mut records, offset + 0x88, item.opacity.clamp(0.05, 1.0));
        write_be_f32(&mut records, offset + 0x8C, 1.0);
        write_be_f32(&mut records, offset + 0x90, nominal);

        // Point count & stride (36 bytes).
        write_be_u32(&mut records, offset + 0xA8, scaled.len() as u32);
        write_be_u32(&mut records, offset + 0xAC, 36);

        for (idx, ((&(x, y), &width), &ms)) in scaled
            .iter()
            .zip(ws.iter())
            .zip(elapsed.iter())
            .enumerate()
        {
            let state: u32 = if idx == 0 {
                4
            } else if idx + 1 == scaled.len() {
                5
            } else {
                6
            };
            let pressure = (width / max_width).clamp(0.01, 1.0);
            records.extend_from_slice(&x.to_be_bytes());
            records.extend_from_slice(&y.to_be_bytes());
            records.extend_from_slice(&ms.to_be_bytes());
            records.extend_from_slice(&pressure.to_be_bytes());
            records.extend_from_slice(&0.0_f32.to_be_bytes());
            records.extend_from_slice(&0.0_f32.to_be_bytes());
            records.extend_from_slice(&0.0_f32.to_be_bytes());
            records.extend_from_slice(&state.to_be_bytes());
            records.extend_from_slice(&(idx as f32).to_be_bytes());
        }

        now_ms += u64::from(total_elapsed) + 1;
    }

    let mut footer = Vec::with_capacity(40);
    footer.extend_from_slice(&0x28_u32.to_be_bytes());
    footer.extend_from_slice(&3_u32.to_be_bytes());
    footer.extend_from_slice(&0x0001_0000_u32.to_be_bytes());
    footer.extend_from_slice(&0_u32.to_be_bytes());
    footer.extend_from_slice(Uuid::new_v4().as_bytes());
    footer.extend_from_slice(&0_u64.to_be_bytes());

    let body_size = (records.len() + footer.len()) as u32;
    write_be_u32(&mut header, 0x4C, 0x30);
    write_be_u32(&mut header, 0x50, 2);
    write_be_u32(&mut header, 0x54, 0x0001_0000);
    write_be_u32(&mut header, 0x58, 12 + body_size);
    header[0x5C..0x6C].copy_from_slice(Uuid::new_v4().as_bytes());
    write_be_u32(&mut header, 0x6C, 12);
    write_be_u32(&mut header, 0x70, valid_count);
    write_be_u32(&mut header, 0x74, body_size);
    write_be_u32(&mut header, 0x78, 1);
    write_be_u32(&mut header, 0x7C, 0);
    write_be_u32(&mut header, 0x80, CANVAS);
    write_be_u32(&mut header, 0x84, CANVAS);

    let mut out = Vec::with_capacity(header.len() + records.len() + footer.len());
    out.extend_from_slice(&header);
    out.extend_from_slice(&records);
    out.extend_from_slice(&footer);
    out
}

/// Export a laid-out document and its per-page traced strokes into a Huawei Notes `.hinote` file.
pub fn export_hinote(
    destination: &Path,
    doc: &LaidOutDocument,
    page_strokes: &[Vec<HiNoteStroke>],
    font_bytes: &[u8],
    paper: &PaperConfig,
) -> HandwriteResult<()> {
    if doc.pages.is_empty() || doc.pages.len() != page_strokes.len() {
        return Err(HandwriteError::Export(
            "HiNote export requires matching non-empty pages and traced stroke lists".to_string(),
        ));
    }

    let page_sizes: Vec<(f32, f32)> = doc
        .pages
        .iter()
        .map(|p| (p.width_pt, p.height_pt))
        .collect();
    let background_pdf = write_background_only_pdf(&page_sizes, paper)?;

    let now_ms = current_time_ms();
    let mut preview_cache = PreviewCache::new();
    let mut encoded_pages = Vec::with_capacity(doc.pages.len());

    for (page, strokes) in doc.pages.iter().zip(page_strokes.iter()) {
        let coordinate_scale = (CANVAS as f32) / page.width_pt;
        let pencil = encode_pencil_engine(strokes, coordinate_scale, now_ms);

        let thumb_scale = (600.0 / page.width_pt).min(1.0);
        let rendered = render_page_rgba(
            page,
            font_bytes,
            paper,
            doc.ink_color,
            thumb_scale,
            Some(&mut preview_cache),
        )?;
        let thumbnail = encode_rgba_to_jpeg(&rendered, 600, 960, 88)?;

        encoded_pages.push(EncodedPage {
            ratio: page.width_pt / page.height_pt,
            pencil,
            thumbnail,
        });
    }

    write_hinote_archive(destination, &doc.title, &background_pdf, &encoded_pages, now_ms)
}

fn write_hinote_archive(
    destination: &Path,
    title: &str,
    background_pdf: &[u8],
    pages: &[EncodedPage],
    now_ms: u64,
) -> HandwriteResult<()> {
    if let Some(parent) = destination.parent() {
        std::fs::create_dir_all(parent)?;
    }

    let file = std::fs::File::create(destination)?;
    let mut zip = ZipWriter::new(file);
    let options = SimpleFileOptions::default().compression_method(CompressionMethod::Deflated);

    let note_id = uuid_hex();
    let pdf_name = format!("{}_pdf.pdf", uuid_hex());
    let pdf_attachment = build_attachment(3, &format!("importfiles/{pdf_name}"), &note_id, now_ms, None);

    let mut checksums: Vec<serde_json::Value> = Vec::new();
    let pdf_asset = add_hinote_asset(&mut zip, options, &mut checksums, &pdf_name, background_pdf)?;

    let note = json!({
        "id": note_id,
        "noteTitle": title,
        "noteType": 100,
        "background": "base3",
        "pageColor": -1,
        "pageRatio": pages[0].ratio,
        "pageOrientation": 0,
        "createTime": now_ms,
        "modifiedTime": now_ms,
        "extendFields": "hinote_1.0.5",
        "attachment": [pdf_attachment],
        "outLineAttachment": [],
        "recordItemEntities": [],
        "data1": "{\"originDeviceType\":\"tablet\",\"isContentCover\":\"0\"}",
        "cloudSyncState": 0,
        "deleteTag": 0,
        "deleteTime": 0,
        "hasCover": 0,
        "isFavorite": 0,
        "isTop": 0,
        "noteIcon": "explore_3",
    });

    let note_gz = gzip_json(&json!({
        "customNoteContent": note,
        "fileList": [pdf_asset],
    }))?;
    zip.start_file(format!("{note_id}.jhinote"), options)
        .map_err(|err| HandwriteError::Export(format!("HiNote zip write failed: {err}")))?;
    zip.write_all(&note_gz)?;

    let pdf_attach_id = pdf_attachment["id"].as_str().unwrap_or_default().to_string();

    for (index, page) in pages.iter().enumerate() {
        let page_id = uuid_hex();
        let stroke_name = format!("{page_id}.bin");
        let preview_name = format!("{page_id}.jpg");
        let stroke_asset =
            add_hinote_asset(&mut zip, options, &mut checksums, &stroke_name, &page.pencil)?;
        let preview_asset =
            add_hinote_asset(&mut zip, options, &mut checksums, &preview_name, &page.thumbnail)?;
        let pen_attachment = build_attachment(
            0,
            &format!("hwFile/{stroke_name}"),
            &note_id,
            now_ms,
            Some(&page_id),
        );

        let content = json!({
            "id": page_id,
            "notesId": note_id,
            "pageNumber": index + 1,
            "pageRatio": page.ratio,
            "pageOrientation": 0,
            "pageColor": -1,
            "background": "base3",
            "pageType": 1,
            "bkgAttachmentId": pdf_attach_id,
            "bkgAttachmentIndex": index,
            "lastPageTag": i32::from(index + 1 == pages.len()),
            "pageBookMarks": [],
            "attachment": [pen_attachment],
            "pageElement": [],
            "thumbnail": format!("{FILES_ROOT}/thumbnail/{preview_name}"),
            "cloudSyncState": 1,
            "isDelete": 0,
            "createTime": now_ms,
            "modifiedTime": now_ms,
        });

        let page_gz = gzip_json(&json!({
            "customNotePageContent": content,
            "fileList": [preview_asset, stroke_asset],
        }))?;
        zip.start_file(format!("pages/{page_id}.jhinote"), options)
            .map_err(|err| HandwriteError::Export(format!("HiNote zip write failed: {err}")))?;
        zip.write_all(&page_gz)?;
    }

    let md_gz = gzip_json(&json!({
        "customMdContents": checksums,
    }))?;
    zip.start_file("custom_md.jhinote", options)
        .map_err(|err| HandwriteError::Export(format!("HiNote zip write failed: {err}")))?;
    zip.write_all(&md_gz)?;

    zip.finish()
        .map_err(|err| HandwriteError::Export(format!("HiNote zip finish failed: {err}")))?;
    Ok(())
}

fn add_hinote_asset<W: Write + std::io::Seek>(
    zip: &mut ZipWriter<W>,
    options: SimpleFileOptions,
    checksums: &mut Vec<serde_json::Value>,
    name: &str,
    data: &[u8],
) -> HandwriteResult<serde_json::Value> {
    zip.start_file(format!("files/{name}"), options)
        .map_err(|err| HandwriteError::Export(format!("HiNote zip write failed: {err}")))?;
    zip.write_all(data)?;
    let digest = sha256_hex(data);
    let name_digest = sha256_hex(name.as_bytes());
    checksums.push(json!({
        "fileMdStr": digest,
        "fileNameMdStr": name_digest,
    }));
    Ok(json!({
        "name": name,
        "hash": digest,
    }))
}

fn build_attachment(
    kind: i32,
    path: &str,
    note_id: &str,
    now_ms: u64,
    page_id: Option<&str>,
) -> serde_json::Value {
    let data1 = if page_id.is_some() {
        "{\"synDataTpye\":\"memopage\"}"
    } else {
        "{\"synDataTpye\":\"memonote\"}"
    };
    let mut obj = json!({
        "attachType": kind,
        "cloudSyncState": 1,
        "createTime": now_ms,
        "data1": data1,
        "filePath": format!("{FILES_ROOT}/{path}"),
        "id": uuid_hex(),
        "isDelete": 0,
        "modifiedTime": now_ms,
        "notesId": note_id,
        "playbackProgress": 0,
    });
    if let Some(pid) = page_id {
        obj["notePageId"] = json!(pid);
    }
    obj
}

fn gzip_json(value: &serde_json::Value) -> HandwriteResult<Vec<u8>> {
    let raw = serde_json::to_vec(value)
        .map_err(|err| HandwriteError::Export(format!("JSON serialization failed: {err}")))?;
    let mut encoder: GzEncoder<Vec<u8>> = GzBuilder::new()
        .mtime(0)
        .write(Vec::new(), Compression::default());
    encoder.write_all(&raw)?;
    Ok(encoder.finish()?)
}

fn sha256_hex(data: &[u8]) -> String {
    let digest = Sha256::digest(data);
    let mut out = String::with_capacity(64);
    for b in digest {
        out.push_str(&format!("{b:02x}"));
    }
    out
}

fn uuid_hex() -> String {
    Uuid::new_v4().simple().to_string()
}

fn current_time_ms() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_millis() as u64)
        .unwrap_or(1_700_000_000_000)
}

#[inline]
fn write_be_u32(buf: &mut [u8], offset: usize, value: u32) {
    buf[offset..offset + 4].copy_from_slice(&value.to_be_bytes());
}

#[inline]
fn write_be_u64(buf: &mut [u8], offset: usize, value: u64) {
    buf[offset..offset + 8].copy_from_slice(&value.to_be_bytes());
}

#[inline]
fn write_be_f32(buf: &mut [u8], offset: usize, value: f32) {
    buf[offset..offset + 4].copy_from_slice(&value.to_be_bytes());
}
