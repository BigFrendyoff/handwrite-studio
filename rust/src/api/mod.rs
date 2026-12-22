use flutter_rust_bridge::frb;

use crate::error::HandwriteError;
use crate::font::{inspect_font_bytes, FontReport};
use crate::frb_generated::StreamSink;
use crate::model::{
    DocumentModel, ExportConfig, ExportOutput, ExportProgress, HumanizeConfig, LayoutConfig,
    PaperConfig,
};
use crate::pipeline::{
    render_cached_preview, request_cancel_export, reset_cancel_export, run_export_pipeline,
    PreviewBlockBounds as PipelineBlockBounds,
};

/// Visual bounding box (in page points, Y-down) of a document block on a preview page.
#[derive(Debug, Clone, PartialEq)]
pub struct PreviewBlockBounds {
    pub block_index: u32,
    pub x_pt: f32,
    pub y_pt: f32,
    pub width_pt: f32,
    pub height_pt: f32,
}

/// Rendered single-page preview frame returned over FFI to Flutter.
#[derive(Debug, Clone)]
pub struct PreviewFrame {
    pub page_index: u32,
    pub total_pages: u32,
    pub width: u32,
    pub height: u32,
    pub page_width_pt: f32,
    pub page_height_pt: f32,
    pub rgba: Vec<u8>,
    pub blocks: Vec<PreviewBlockBounds>,
}

#[frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

#[frb(sync)]
pub fn ping() -> String {
    "pong from handwrite_core".to_string()
}

/// Request cooperative cancellation of an in-flight `export_document` job.
#[frb(sync)]
pub fn cancel_export() {
    request_cancel_export();
}

/// Inspect an `OTF`/`TTF` binary for Cyrillic/`Ёё` coverage, OpenType features,
/// safe character replacements, and recommended grid/ruled body sizes.
pub fn inspect_font(font_bytes: Vec<u8>) -> Result<FontReport, String> {
    inspect_font_bytes(&font_bytes).map_err(|err| err.to_string())
}

/// Render a single visible page to RGBA pixels (`tiny-skia`), caching both the structural layout
/// and pre-scaled paper/glyph paths so visual handwriting sliders update in < 20 ms.
pub fn render_preview_page(
    document: DocumentModel,
    font_bytes: Vec<u8>,
    paper: PaperConfig,
    layout: LayoutConfig,
    humanize: HumanizeConfig,
    page_index: u32,
    scale: f32,
) -> Result<PreviewFrame, String> {
    let frame = render_cached_preview(
        &document,
        &font_bytes,
        &paper,
        &layout,
        &humanize,
        page_index,
        scale,
    )
    .map_err(|err| err.to_string())?;
    Ok(PreviewFrame {
        page_index: frame.page_index,
        total_pages: frame.total_pages,
        width: frame.width,
        height: frame.height,
        page_width_pt: frame.page_width_pt,
        page_height_pt: frame.page_height_pt,
        rgba: frame.rgba,
        blocks: frame
            .blocks
            .into_iter()
            .map(|b: PipelineBlockBounds| PreviewBlockBounds {
                block_index: b.block_index,
                x_pt: b.x_pt,
                y_pt: b.y_pt,
                width_pt: b.width_pt,
                height_pt: b.height_pt,
            })
            .collect(),
    })
}

/// Export the document into one or more formats (`Pdf`, `Sdocx`, `Hinote`) with live
/// per-page progress updates streamed over `sink` and cancellation via `cancel_export()`.
#[allow(clippy::too_many_arguments)]
pub fn export_document(
    document: DocumentModel,
    font_bytes: Vec<u8>,
    paper: PaperConfig,
    layout: LayoutConfig,
    humanize: HumanizeConfig,
    export_config: ExportConfig,
    sink: StreamSink<ExportProgress>,
) -> Result<ExportOutput, String> {
    reset_cancel_export();
    match run_export_pipeline(
        &document,
        &font_bytes,
        &paper,
        &layout,
        &humanize,
        &export_config,
        |progress| {
            let _ = sink.add(progress);
        },
    ) {
        Ok(output) => Ok(output),
        Err(HandwriteError::Cancelled) => {
            let _ = sink.add(ExportProgress {
                stage: "cancelled".to_string(),
                current_page: 0,
                total_pages: 0,
                fraction: 0.0,
                message: "Export cancelled".to_string(),
                output: None,
            });
            Ok(ExportOutput {
                pdf_path: None,
                sdocx_path: None,
                sdocx_parts_zip_path: None,
                hinote_path: None,
                page_count: 0,
            })
        }
        Err(err) => {
            let _ = sink.add(ExportProgress {
                stage: "error".to_string(),
                current_page: 0,
                total_pages: 0,
                fraction: 0.0,
                message: err.to_string(),
                output: None,
            });
            Ok(ExportOutput {
                pdf_path: None,
                sdocx_path: None,
                sdocx_parts_zip_path: None,
                hinote_path: None,
                page_count: 0,
            })
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ping_returns_expected_message() {
        assert_eq!(ping(), "pong from handwrite_core");
    }
}
