use std::path::PathBuf;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Mutex, OnceLock};

use rayon::prelude::*;
use sha2::{Digest, Sha256};

use crate::error::HandwriteError;
use crate::export::{
    export_hinote, export_sdocx_with_parts, HiNoteStroke, SdocxMediaAsset, SdocxPageInput,
};
use crate::font::{inspect_font_bytes, FontReport, FontShapingCache};
use crate::layout::{
    apply_offsets_to_page, layout_document_with_cache, reapply_visual_humanization_page,
    LaidOutDocument, LaidOutPage,
};
use crate::model::{
    DocumentModel, ExportConfig, ExportFormat, ExportOutput, ExportProgress, HumanizeConfig,
    LayoutConfig, PaperConfig, SamsungPenProfile,
};
use crate::parallel::compute_pool;
use crate::pdf::write_vector_pdf;
use crate::preview::{render_page_rgba_with_bg, PreviewCache};
use crate::trace::{highlight_strokes, prepare_samsung_strokes, trace_document_pages};

static EXPORT_CANCELLED: AtomicBool = AtomicBool::new(false);
static LATEST_PREVIEW_TICK: AtomicU64 = AtomicU64::new(0);

const CACHE_FONT_MAGIC: &[u8; 4] = b"HWCF";
const CACHE_BG_MAGIC: &[u8; 4] = b"HWCB";

struct PreviewSession {
    structural_hash: [u8; 32],
    font_hash: [u8; 32],
    font_fast_sig: Option<(u32, u32)>,
    font_bytes: Vec<u8>,
    font_report: Option<FontReport>,
    shaping_cache: FontShapingCache,
    bg_fast_sig: Option<(u32, u32)>,
    bg_bytes: Option<Vec<u8>>,
    laid_out: Option<LaidOutDocument>,
    render_cache: PreviewCache,
}

impl Default for PreviewSession {
    fn default() -> Self {
        Self {
            structural_hash: [0u8; 32],
            font_hash: [0u8; 32],
            font_fast_sig: None,
            font_bytes: Vec::new(),
            font_report: None,
            shaping_cache: FontShapingCache::new(false),
            bg_fast_sig: None,
            bg_bytes: None,
            laid_out: None,
            render_cache: PreviewCache::new(),
        }
    }
}

static PREVIEW_SESSION: OnceLock<Mutex<PreviewSession>> = OnceLock::new();

fn preview_session() -> &'static Mutex<PreviewSession> {
    PREVIEW_SESSION.get_or_init(|| Mutex::new(PreviewSession::default()))
}

/// Request cooperative cancellation of an in-flight export job.
pub fn request_cancel_export() {
    EXPORT_CANCELLED.store(true, Ordering::Relaxed);
}

/// Reset cancellation flag before starting a new export job.
pub fn reset_cancel_export() {
    EXPORT_CANCELLED.store(false, Ordering::Relaxed);
}

/// Visual bounding box (in page points, Y-down) of a document block on a preview page.
#[derive(Debug, Clone, PartialEq)]
pub struct PreviewBlockBounds {
    pub block_index: u32,
    pub x_pt: f32,
    pub y_pt: f32,
    pub width_pt: f32,
    pub height_pt: f32,
}

/// Rendered preview page frame produced by the cached preview session.
pub struct CachedPreviewResult {
    pub page_index: u32,
    pub total_pages: u32,
    pub width: u32,
    pub height: u32,
    pub page_width_pt: f32,
    pub page_height_pt: f32,
    pub rgba: Vec<u8>,
    pub blocks: Vec<PreviewBlockBounds>,
}

/// Render a single visible page using the cached layout, unscaled word shaping cache,
/// and pre-scaled background/glyph cache.
///
/// Automatically supersedes stale queued requests via `LATEST_PREVIEW_TICK`, and supports
/// 12-byte cache tokens (`HWCF` / `HWCB`) so Flutter does not resend multi-megabyte font/paper
/// buffers on every frame.
pub fn render_cached_preview(
    document: &DocumentModel,
    font_bytes: &[u8],
    paper: &PaperConfig,
    layout: &LayoutConfig,
    humanize: &HumanizeConfig,
    page_index: u32,
    scale: f32,
) -> Result<CachedPreviewResult, HandwriteError> {
    let my_ticket = LATEST_PREVIEW_TICK.fetch_add(1, Ordering::AcqRel) + 1;

    let mut session = preview_session()
        .lock()
        .map_err(|_| HandwriteError::Render("Preview cache lock poisoned".to_string()))?;

    if LATEST_PREVIEW_TICK.load(Ordering::Acquire) != my_ticket {
        return Err(HandwriteError::Cancelled);
    }

    // 1. Resolve font bytes (accept either a 12-byte cache token or full font bytes).
    if let Some(sig) = parse_cache_token(font_bytes, CACHE_FONT_MAGIC) {
        if session.font_fast_sig != Some(sig) || session.font_bytes.is_empty() {
            return Err(HandwriteError::Render("CACHE_MISS_FONT".to_string()));
        }
    } else {
        let sig = fast_asset_sig(font_bytes);
        let unchanged =
            session.font_fast_sig == Some(sig) && session.font_bytes.as_slice() == font_bytes;
        if !unchanged {
            let report = inspect_font_bytes(font_bytes)?;
            let font_hash = hash_bytes(font_bytes);
            let has_calt = report.has_calt;
            session.font_bytes.clear();
            session.font_bytes.extend_from_slice(font_bytes);
            session.font_fast_sig = Some(sig);
            session.font_hash = font_hash;
            session.font_report = Some(report);
            session.shaping_cache.clear(has_calt);
            session.render_cache.clear_glyphs();
            session.laid_out = None;
        }
    }

    // 2. Resolve background image bytes (accept either a 12-byte cache token or full image bytes).
    let use_session_bg = match paper.background_image.as_deref() {
        Some(bytes) => {
            if let Some(sig) = parse_cache_token(bytes, CACHE_BG_MAGIC) {
                if session.bg_fast_sig != Some(sig) || session.bg_bytes.is_none() {
                    return Err(HandwriteError::Render("CACHE_MISS_BG".to_string()));
                }
                true
            } else {
                let sig = fast_asset_sig(bytes);
                let unchanged =
                    session.bg_fast_sig == Some(sig) && session.bg_bytes.as_deref() == Some(bytes);
                if !unchanged {
                    session.bg_bytes = Some(bytes.to_vec());
                    session.bg_fast_sig = Some(sig);
                }
                true
            }
        }
        None => false,
    };

    let structural_hash =
        compute_structural_hash(document, &session.font_hash, paper, layout, humanize);

    if session.laid_out.is_none() || session.structural_hash != structural_hash {
        let PreviewSession {
            font_bytes: cached_font,
            font_report,
            shaping_cache,
            laid_out,
            structural_hash: stored_hash,
            ..
        } = &mut *session;

        let report = font_report
            .as_ref()
            .ok_or_else(|| HandwriteError::Render("Cached font report missing".to_string()))?;

        let laid = layout_document_with_cache(
            document,
            cached_font,
            report,
            shaping_cache,
            paper,
            layout,
            humanize,
            true,
            || LATEST_PREVIEW_TICK.load(Ordering::Acquire) != my_ticket,
        )?;
        *laid_out = Some(laid);
        *stored_hash = structural_hash;
    }

    if LATEST_PREVIEW_TICK.load(Ordering::Acquire) != my_ticket {
        return Err(HandwriteError::Cancelled);
    }

    let PreviewSession {
        font_bytes: cached_font,
        bg_bytes,
        laid_out,
        render_cache,
        ..
    } = &mut *session;

    let doc = laid_out
        .as_ref()
        .ok_or_else(|| HandwriteError::Render("Laid out document unavailable".to_string()))?;
    let total_pages = doc.pages.len().max(1) as u32;
    let clamped_index = (page_index as usize).min(doc.pages.len().saturating_sub(1));

    // Apply live text offsets and visual humanization ONLY to a fast clone of the single visible page.
    let mut page = doc.pages[clamped_index].clone();
    apply_offsets_to_page(&mut page, document, paper, layout, doc.right_margin_pt);
    reapply_visual_humanization_page(&mut page, humanize);

    let active_bg = if use_session_bg {
        bg_bytes.as_deref()
    } else {
        None
    };

    let rendered = render_page_rgba_with_bg(
        &page,
        cached_font,
        paper,
        active_bg,
        layout.ink_color,
        scale,
        Some(render_cache),
    )?;

    let blocks = compute_page_block_bounds(&page, paper);

    Ok(CachedPreviewResult {
        page_index: clamped_index as u32,
        total_pages,
        width: rendered.width,
        height: rendered.height,
        page_width_pt: page.width_pt,
        page_height_pt: page.height_pt,
        rgba: rendered.rgba,
        blocks,
    })
}

fn compute_page_block_bounds(page: &LaidOutPage, paper: &PaperConfig) -> Vec<PreviewBlockBounds> {
    let mut order: Vec<usize> = Vec::new();
    let mut bounds: std::collections::HashMap<usize, (f32, f32, f32, f32)> =
        std::collections::HashMap::new();

    let ascent = (paper.pitch_pt * 0.72).max(10.0);
    let descent = (paper.pitch_pt * 0.24).max(4.0);

    for line in &page.lines {
        let mut min_x = f32::INFINITY;
        let mut max_x = f32::NEG_INFINITY;
        for glyph in &line.glyphs {
            if glyph.is_whitespace {
                continue;
            }
            let gx0 = glyph.transform.tx;
            let gx1 = gx0 + glyph.advance_pt.max(4.0);
            min_x = min_x.min(gx0);
            max_x = max_x.max(gx1);
        }
        if !min_x.is_finite() {
            min_x = line.x_pt;
            max_x = line.x_pt + 24.0;
        }
        let pad_x = 4.0_f32;
        let lx0 = (min_x - pad_x).clamp(0.0, page.width_pt);
        let lx1 = (max_x + pad_x).clamp(lx0 + 12.0, page.width_pt);
        let ly0 = (line.y_pt - ascent).clamp(0.0, page.height_pt);
        let ly1 = (line.y_pt + descent).clamp(ly0 + 10.0, page.height_pt);

        match bounds.get_mut(&line.block_index) {
            Some(entry) => {
                entry.0 = entry.0.min(lx0);
                entry.1 = entry.1.min(ly0);
                entry.2 = entry.2.max(lx1);
                entry.3 = entry.3.max(ly1);
            }
            None => {
                order.push(line.block_index);
                bounds.insert(line.block_index, (lx0, ly0, lx1, ly1));
            }
        }
    }

    order
        .into_iter()
        .filter_map(|block_index| {
            let (x0, y0, x1, y1) = bounds.get(&block_index).copied()?;
            Some(PreviewBlockBounds {
                block_index: block_index as u32,
                x_pt: x0,
                y_pt: y0,
                width_pt: (x1 - x0).max(12.0),
                height_pt: (y1 - y0).max(10.0),
            })
        })
        .collect()
}

/// Core multi-format export pipeline (PDF, Samsung Notes `.sdocx` + `parts`, Huawei `.hinote`).
#[allow(clippy::too_many_arguments)]
pub fn run_export_pipeline<F>(
    document: &DocumentModel,
    font_bytes: &[u8],
    paper: &PaperConfig,
    layout: &LayoutConfig,
    humanize: &HumanizeConfig,
    export: &ExportConfig,
    on_progress: F,
) -> Result<ExportOutput, HandwriteError>
where
    F: Fn(ExportProgress) + Sync,
{
    if export.formats.is_empty() {
        return Err(HandwriteError::InvalidConfig(
            "Select at least one export format".to_string(),
        ));
    }

    on_progress(ExportProgress {
        stage: "layout".to_string(),
        current_page: 0,
        total_pages: 0,
        fraction: 0.05,
        message: "Вёрстка документа...".to_string(),
        output: None,
    });

    let font_report = inspect_font_bytes(font_bytes)?;
    let mut shaping_cache = FontShapingCache::new(font_report.has_calt);
    let laid = layout_document_with_cache(
        document,
        font_bytes,
        &font_report,
        &mut shaping_cache,
        paper,
        layout,
        humanize,
        false,
        || EXPORT_CANCELLED.load(Ordering::Relaxed),
    )?;
    let total_pages = laid.pages.len() as u32;
    let out_dir = PathBuf::from(&export.output_dir);
    std::fs::create_dir_all(&out_dir)?;

    let mut pdf_path = None;
    let mut sdocx_path = None;
    let mut sdocx_parts_zip_path = None;
    let mut hinote_path = None;

    if export.formats.contains(&ExportFormat::Pdf) {
        if EXPORT_CANCELLED.load(Ordering::Relaxed) {
            return Err(HandwriteError::Cancelled);
        }
        on_progress(ExportProgress {
            stage: "pdf".to_string(),
            current_page: 0,
            total_pages,
            fraction: 0.15,
            message: "Генерация векторного PDF...".to_string(),
            output: None,
        });
        let pdf_bytes = write_vector_pdf(&laid, font_bytes, paper)?;
        let target = out_dir.join(format!("{}.pdf", export.file_stem));
        std::fs::write(&target, pdf_bytes)?;
        pdf_path = Some(target.to_string_lossy().into_owned());
    }

    let wants_sdocx = export.formats.contains(&ExportFormat::Sdocx);
    let wants_hinote = export.formats.contains(&ExportFormat::Hinote);

    if wants_sdocx || wants_hinote {
        if EXPORT_CANCELLED.load(Ordering::Relaxed) {
            return Err(HandwriteError::Cancelled);
        }

        let traced_pages = trace_document_pages(
            &laid,
            font_bytes,
            export.trace_mode,
            &EXPORT_CANCELLED,
            |done, total| {
                let frac = 0.2 + 0.6 * (done as f32 / total.max(1) as f32);
                on_progress(ExportProgress {
                    stage: "trace".to_string(),
                    current_page: done,
                    total_pages: total,
                    fraction: frac,
                    message: format!("Трассировка штрихов: стр. {done}/{total}"),
                    output: None,
                });
            },
        )?;

        if wants_sdocx {
            if EXPORT_CANCELLED.load(Ordering::Relaxed) {
                return Err(HandwriteError::Cancelled);
            }
            on_progress(ExportProgress {
                stage: "sdocx".to_string(),
                current_page: total_pages,
                total_pages,
                fraction: 0.85,
                message: "Упаковка Samsung Notes (.sdocx)...".to_string(),
                output: None,
            });

            let windows_pen = export.samsung_pen_profile == SamsungPenProfile::WindowsCalibrated;
            let bg_asset = paper.background_image.as_ref().map(|bytes| {
                let is_jpeg =
                    bytes.len() >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
                SdocxMediaAsset {
                    filename: if is_jpeg {
                        "grid.jpg".to_string()
                    } else {
                        "paper.png".to_string()
                    },
                    bytes: bytes.clone(),
                }
            });
            let bg_argb: u32 = 0xFF00_0000
                | (u32::from(paper.paper_color[0]) << 16)
                | (u32::from(paper.paper_color[1]) << 8)
                | u32::from(paper.paper_color[2]);

            let sdocx_pages: Result<Vec<SdocxPageInput>, HandwriteError> =
                compute_pool().install(|| {
                    laid.pages
                        .par_iter()
                        .zip(traced_pages.par_iter())
                        .map(|(page, ink_strokes)| {
                            if EXPORT_CANCELLED.load(Ordering::Relaxed) {
                                return Err(HandwriteError::Cancelled);
                            }
                            let mut combined = highlight_strokes(&page.highlights);
                            let heading_count = combined.len();
                            for s in ink_strokes {
                                combined.push((s.clone(), laid.ink_color));
                            }
                            let prepared =
                                prepare_samsung_strokes(&combined, heading_count, windows_pen)?;
                            Ok(SdocxPageInput {
                                width: page.width_pt.round().max(1.0) as u32,
                                height: page.height_pt.round().max(1.0) as u32,
                                background_color: bg_argb,
                                include_background_image: bg_asset.is_some(),
                                strokes: prepared,
                            })
                        })
                        .collect()
                });
            let sdocx_pages = sdocx_pages?;

            let res = export_sdocx_with_parts(
                &out_dir,
                &export.file_stem,
                &laid.title,
                &sdocx_pages,
                bg_asset.as_ref(),
                export.sdocx_generate_parts,
                export.sdocx_pages_per_part,
                export.sdocx_part_max_kb,
            )?;
            sdocx_path = Some(res.full_path.to_string_lossy().into_owned());
            sdocx_parts_zip_path = res
                .parts_zip_path
                .map(|p| p.to_string_lossy().into_owned());
        }

        if wants_hinote {
            if EXPORT_CANCELLED.load(Ordering::Relaxed) {
                return Err(HandwriteError::Cancelled);
            }
            on_progress(ExportProgress {
                stage: "hinote".to_string(),
                current_page: total_pages,
                total_pages,
                fraction: 0.92,
                message: "Упаковка Huawei Notes (.hinote)...".to_string(),
                output: None,
            });

            let mut hinote_pages = Vec::with_capacity(laid.pages.len());
            for (page, ink_strokes) in laid.pages.iter().zip(traced_pages.iter()) {
                let mut strokes_out = Vec::new();
                for (hl_stroke, hl_color) in highlight_strokes(&page.highlights) {
                    strokes_out.push(HiNoteStroke {
                        stroke: hl_stroke,
                        color: hl_color,
                        opacity: 1.0,
                    });
                }
                for s in ink_strokes {
                    strokes_out.push(HiNoteStroke {
                        stroke: s.clone(),
                        color: laid.ink_color,
                        opacity: 1.0,
                    });
                }
                hinote_pages.push(strokes_out);
            }

            let target = out_dir.join(format!("{}.hinote", export.file_stem));
            export_hinote(&target, &laid, &hinote_pages, font_bytes, paper)?;
            hinote_path = Some(target.to_string_lossy().into_owned());
        }
    }

    let final_output = ExportOutput {
        pdf_path,
        sdocx_path,
        sdocx_parts_zip_path,
        hinote_path,
        page_count: total_pages,
    };

    on_progress(ExportProgress {
        stage: "done".to_string(),
        current_page: total_pages,
        total_pages,
        fraction: 1.0,
        message: "Экспорт завершён".to_string(),
        output: Some(final_output.clone()),
    });

    Ok(final_output)
}

fn hash_bytes(bytes: &[u8]) -> [u8; 32] {
    Sha256::digest(bytes).into()
}

fn fast_asset_sig(bytes: &[u8]) -> (u32, u32) {
    let len = bytes.len() as u32;
    let mut hash: u32 = 0x811c_9dc5;
    let step = (bytes.len() / 64).max(1);
    let mut i = 0usize;
    while i < bytes.len() {
        hash ^= u32::from(bytes[i]);
        hash = hash.wrapping_mul(0x0100_0193);
        i += step;
    }
    if let Some(&last) = bytes.last() {
        hash ^= u32::from(last);
        hash = hash.wrapping_mul(0x0100_0193);
    }
    (len, hash)
}

fn parse_cache_token(bytes: &[u8], magic: &[u8; 4]) -> Option<(u32, u32)> {
    if bytes.len() != 12 || &bytes[0..4] != magic {
        return None;
    }
    let len = u32::from_le_bytes([bytes[4], bytes[5], bytes[6], bytes[7]]);
    let hash = u32::from_le_bytes([bytes[8], bytes[9], bytes[10], bytes[11]]);
    Some((len, hash))
}

fn compute_structural_hash(
    doc: &DocumentModel,
    font_hash: &[u8; 32],
    paper: &PaperConfig,
    layout: &LayoutConfig,
    humanize: &HumanizeConfig,
) -> [u8; 32] {
    let mut h = Sha256::new();
    h.update(font_hash);

    // Hash structural block fields only (exclude per-block X/Y offsets so moving blocks hits cache).
    h.update((doc.blocks.len() as u32).to_le_bytes());
    for block in &doc.blocks {
        h.update((block.text.len() as u32).to_le_bytes());
        h.update(block.text.as_bytes());
        h.update([block.level, u8::from(block.is_list_item)]);
    }

    // Hash structural layout fields only (exclude ink_color and global text_offset_x/y).
    for v in [layout.body_size_pt, layout.title_size_pt, layout.heading_size_pt] {
        h.update(v.to_le_bytes());
    }
    h.update([
        u8::from(layout.notebook_highlights),
        u8::from(layout.huawei_spacing),
        u8::from(layout.hyphenation_enabled),
        layout.margin_mark as u8,
        u8::from(layout.replace_dashes_with_hyphen),
    ]);
    match layout.right_margin_override_pt {
        Some(v) => {
            h.update([1u8]);
            h.update(v.to_le_bytes());
        }
        None => h.update([0u8]),
    }

    h.update([paper.preset as u8]);
    for v in [
        paper.width_pt,
        paper.height_pt,
        paper.left_pt,
        paper.top_pt,
        paper.baseline_pt,
        paper.pitch_pt,
    ] {
        h.update(v.to_le_bytes());
    }
    h.update(paper.rows_per_page.to_le_bytes());
    h.update(humanize.seed.to_le_bytes());
    for v in [
        humanize.indent_rate,
        humanize.indent_min_pt,
        humanize.indent_max_pt,
        humanize.left_margin_drift_pt,
        humanize.right_edge_raggedness_pt,
        humanize.word_spacing_jitter,
        humanize.letter_spacing_jitter_pt,
    ] {
        h.update(v.to_le_bytes());
    }
    h.update([u8::from(humanize.use_salt_alternation)]);
    h.finalize().into()
}
