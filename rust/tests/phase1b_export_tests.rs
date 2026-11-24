use std::fs;
use std::path::{Path, PathBuf};
use std::sync::{Arc, Mutex};
use std::time::Instant;

use handwrite_core::font::inspect_font_bytes;
use handwrite_core::model::{
    DocumentModel, ExportConfig, ExportFormat, HumanizeConfig, LayoutConfig, PaperConfig,
    SamsungPenProfile, TraceMode,
};
use handwrite_core::pipeline::{
    render_cached_preview, request_cancel_export, reset_cancel_export, run_export_pipeline,
};

// Serialize tests that touch the process-global export cancellation flag.
static EXPORT_TEST_LOCK: Mutex<()> = Mutex::new(());

fn app_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn fixture_markdown() -> String {
    fs::read_to_string(app_root().join("test_fixtures/sample.md"))
        .expect("sample.md fixture must exist")
}

fn load_system_cyrillic_font() -> Option<Vec<u8>> {
    let candidates = [
        r"C:\Windows\Fonts\segoesc.ttf",
        r"C:\Windows\Fonts\arial.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
        "/System/Library/Fonts/Supplemental/Arial.ttf",
    ];
    for candidate in candidates {
        let p = Path::new(candidate);
        if p.is_file() {
            if let Ok(bytes) = fs::read(p) {
                return Some(bytes);
            }
        }
    }
    None
}

#[test]
fn export_sdocx_fast_and_high_accuracy_with_parts() {
    let _guard = EXPORT_TEST_LOCK.lock().unwrap_or_else(|e| e.into_inner());
    let Some(font_bytes) = load_system_cyrillic_font() else {
        return;
    };
    let root = app_root();
    let out_dir = std::env::temp_dir().join("handwrite_studio_phase1b_verify/sdocx");
    if out_dir.exists() {
        let _ = fs::remove_dir_all(&out_dir);
    }
    fs::create_dir_all(&out_dir).unwrap();

    let grid_bytes = fs::read(root.join("assets/papers/grid.jpg")).unwrap();
    let paper = PaperConfig::grid(Some(grid_bytes));
    let doc = DocumentModel::from_markdown("Краткий конспект", &fixture_markdown(), true);
    let report = inspect_font_bytes(&font_bytes).unwrap();
    let layout_cfg =
        LayoutConfig::grid_default().with_scaled_body_size(report.recommended_grid_body_size_pt);
    let humanize = HumanizeConfig::neat(20261116);

    // 1. Fast mode + WindowsCalibrated + parts
    {
        reset_cancel_export();
        let dir = out_dir.join("fast_windows");
        let export_cfg = ExportConfig {
            formats: vec![ExportFormat::Pdf, ExportFormat::Sdocx],
            output_dir: dir.to_string_lossy().into_owned(),
            file_stem: "sample_fast".to_string(),
            trace_mode: TraceMode::Fast,
            samsung_pen_profile: SamsungPenProfile::WindowsCalibrated,
            sdocx_generate_parts: true,
            sdocx_pages_per_part: 1,
            sdocx_part_max_kb: 900,
        };
        let events = Arc::new(Mutex::new(Vec::new()));
        let ev_clone = Arc::clone(&events);
        let t0 = Instant::now();
        let output = run_export_pipeline(
            &doc,
            &font_bytes,
            &paper,
            &layout_cfg,
            &humanize,
            &export_cfg,
            move |p| {
                ev_clone.lock().unwrap().push(p);
            },
        )
        .unwrap();
        println!(
            "SDOCX Fast (WindowsCalibrated) took {:.2} ms, pages={}",
            t0.elapsed().as_secs_f64() * 1000.0,
            output.page_count
        );
        assert!(Path::new(output.pdf_path.as_ref().unwrap()).is_file());
        assert!(Path::new(output.sdocx_path.as_ref().unwrap()).is_file());
        assert!(Path::new(output.sdocx_parts_zip_path.as_ref().unwrap()).is_file());
        assert!(events.lock().unwrap().len() >= 4);
    }

    // 2. HighAccuracy mode + AndroidPressure
    {
        reset_cancel_export();
        let dir = out_dir.join("high_accuracy_android");
        let export_cfg = ExportConfig {
            formats: vec![ExportFormat::Pdf, ExportFormat::Sdocx],
            output_dir: dir.to_string_lossy().into_owned(),
            file_stem: "sample_high_acc".to_string(),
            trace_mode: TraceMode::HighAccuracy,
            samsung_pen_profile: SamsungPenProfile::AndroidPressure,
            sdocx_generate_parts: true,
            sdocx_pages_per_part: 2,
            sdocx_part_max_kb: 900,
        };
        let output = run_export_pipeline(
            &doc,
            &font_bytes,
            &paper,
            &layout_cfg,
            &humanize,
            &export_cfg,
            |_| {},
        )
        .unwrap();
        assert!(Path::new(output.sdocx_path.as_ref().unwrap()).is_file());
        assert!(Path::new(output.sdocx_parts_zip_path.as_ref().unwrap()).is_file());
    }
}

#[test]
fn export_hinote_high_accuracy_and_fast() {
    let _guard = EXPORT_TEST_LOCK.lock().unwrap_or_else(|e| e.into_inner());
    let Some(font_bytes) = load_system_cyrillic_font() else {
        return;
    };
    let root = app_root();
    let out_dir = std::env::temp_dir().join("handwrite_studio_phase1b_verify/hinote");
    if out_dir.exists() {
        let _ = fs::remove_dir_all(&out_dir);
    }
    fs::create_dir_all(&out_dir).unwrap();

    let paper = PaperConfig::plain_huawei();
    let doc = DocumentModel::from_markdown("Краткий конспект", &fixture_markdown(), true);
    let report = inspect_font_bytes(&font_bytes).unwrap();
    let layout_cfg = LayoutConfig::huawei_ruled_default()
        .with_scaled_body_size(report.recommended_ruled_body_size_pt);
    let humanize = HumanizeConfig::zero(20261116);

    // 1. HighAccuracy HiNote + reference PDF
    {
        reset_cancel_export();
        let dir = out_dir.join("high_accuracy");
        let export_cfg = ExportConfig {
            formats: vec![ExportFormat::Pdf, ExportFormat::Hinote],
            output_dir: dir.to_string_lossy().into_owned(),
            file_stem: "ruled_high_acc".to_string(),
            trace_mode: TraceMode::HighAccuracy,
            samsung_pen_profile: SamsungPenProfile::WindowsCalibrated,
            sdocx_generate_parts: false,
            sdocx_pages_per_part: 2,
            sdocx_part_max_kb: 900,
        };
        let output = run_export_pipeline(
            &doc,
            &font_bytes,
            &paper,
            &layout_cfg,
            &humanize,
            &export_cfg,
            |_| {},
        )
        .unwrap();
        assert!(Path::new(output.pdf_path.as_ref().unwrap()).is_file());
        assert!(Path::new(output.hinote_path.as_ref().unwrap()).is_file());
    }

    // 2. Fast HiNote + reference PDF
    {
        reset_cancel_export();
        let dir = out_dir.join("fast");
        let export_cfg = ExportConfig {
            formats: vec![ExportFormat::Pdf, ExportFormat::Hinote],
            output_dir: dir.to_string_lossy().into_owned(),
            file_stem: "ruled_fast".to_string(),
            trace_mode: TraceMode::Fast,
            samsung_pen_profile: SamsungPenProfile::WindowsCalibrated,
            sdocx_generate_parts: false,
            sdocx_pages_per_part: 2,
            sdocx_part_max_kb: 900,
        };
        let output = run_export_pipeline(
            &doc,
            &font_bytes,
            &paper,
            &layout_cfg,
            &humanize,
            &export_cfg,
            |_| {},
        )
        .unwrap();
        assert!(Path::new(output.hinote_path.as_ref().unwrap()).is_file());
    }

    // 3. Colored HiNote on squared grid
    {
        reset_cancel_export();
        let grid_bytes = fs::read(root.join("assets/papers/grid.jpg")).unwrap();
        let grid_paper = PaperConfig::grid(Some(grid_bytes));
        let grid_layout = LayoutConfig::grid_default()
            .with_scaled_body_size(report.recommended_grid_body_size_pt);
        let dir = out_dir.join("colored_grid");
        let export_cfg = ExportConfig {
            formats: vec![ExportFormat::Hinote],
            output_dir: dir.to_string_lossy().into_owned(),
            file_stem: "grid_colored".to_string(),
            trace_mode: TraceMode::Fast,
            samsung_pen_profile: SamsungPenProfile::WindowsCalibrated,
            sdocx_generate_parts: false,
            sdocx_pages_per_part: 2,
            sdocx_part_max_kb: 900,
        };
        let output = run_export_pipeline(
            &doc,
            &font_bytes,
            &grid_paper,
            &grid_layout,
            &HumanizeConfig::neat(1234),
            &export_cfg,
            |_| {},
        )
        .unwrap();
        assert!(Path::new(output.hinote_path.as_ref().unwrap()).is_file());
    }
}

#[test]
fn cached_preview_and_export_cancellation() {
    let _guard = EXPORT_TEST_LOCK.lock().unwrap_or_else(|e| e.into_inner());
    let Some(font_bytes) = load_system_cyrillic_font() else {
        return;
    };
    let root = app_root();
    let grid_bytes = fs::read(root.join("assets/papers/grid.jpg")).unwrap();
    let paper = PaperConfig::grid(Some(grid_bytes));
    let doc = DocumentModel::from_markdown("Проба", &fixture_markdown(), true);
    let report = inspect_font_bytes(&font_bytes).unwrap();
    let layout_cfg =
        LayoutConfig::grid_default().with_scaled_body_size(report.recommended_grid_body_size_pt);
    let mut humanize = HumanizeConfig::neat(42);

    let f1 =
        render_cached_preview(&doc, &font_bytes, &paper, &layout_cfg, &humanize, 0, 1.0).unwrap();
    assert_eq!(f1.width, 600);
    assert_eq!(f1.height, 1200);
    assert_eq!(f1.rgba.len(), 600 * 1200 * 4);

    // Visual-only slider update uses hot cache.
    humanize.base_slant_deg = 5.0;
    let f2 =
        render_cached_preview(&doc, &font_bytes, &paper, &layout_cfg, &humanize, 0, 1.0).unwrap();
    assert_ne!(f1.rgba, f2.rgba);

    // Ink color change and text offsets hit structural cache and still update pixels & bounds.
    let mut colored_layout = layout_cfg.clone();
    colored_layout.ink_color = [0, 0, 0];
    let f3 = render_cached_preview(
        &doc,
        &font_bytes,
        &paper,
        &colored_layout,
        &humanize,
        0,
        1.0,
    )
    .unwrap();
    assert_ne!(f2.rgba, f3.rgba);

    let mut shifted_layout = colored_layout.clone();
    shifted_layout.text_offset_x_pt = 24.0;
    shifted_layout.text_offset_y_pt = 12.0;
    let f4 = render_cached_preview(
        &doc,
        &font_bytes,
        &paper,
        &shifted_layout,
        &humanize,
        0,
        1.0,
    )
    .unwrap();
    assert!((f4.blocks[0].x_pt - f3.blocks[0].x_pt - 24.0).abs() < 2.0);
    assert!((f4.blocks[0].y_pt - f3.blocks[0].y_pt - 12.0).abs() < 2.0);

    // 12-byte cached asset tokens (`HWCF` / `HWCB`) match full bytes byte-for-byte.
    let make_token = |bytes: &[u8], magic: &[u8; 4]| -> Vec<u8> {
        let mut h: u32 = 0x811c_9dc5;
        let step = (bytes.len() / 64).max(1);
        let mut i = 0;
        while i < bytes.len() {
            h ^= u32::from(bytes[i]);
            h = h.wrapping_mul(0x0100_0193);
            i += step;
        }
        if let Some(&last) = bytes.last() {
            h ^= u32::from(last);
            h = h.wrapping_mul(0x0100_0193);
        }
        let mut out = Vec::with_capacity(12);
        out.extend_from_slice(magic);
        out.extend_from_slice(&(bytes.len() as u32).to_le_bytes());
        out.extend_from_slice(&h.to_le_bytes());
        out
    };
    let font_token = make_token(&font_bytes, b"HWCF");
    let bg_token = make_token(paper.background_image.as_ref().unwrap(), b"HWCB");
    let mut token_paper = paper.clone();
    token_paper.background_image = Some(bg_token);
    let f5 = render_cached_preview(
        &doc,
        &font_token,
        &token_paper,
        &shifted_layout,
        &humanize,
        0,
        1.0,
    )
    .unwrap();
    assert_eq!(f4.rgba, f5.rgba);
    assert_eq!(f4.blocks, f5.blocks);

    let bad_token = b"HWCF\x01\x00\x00\x00\x00\x00\x00\x00";
    let miss_err = render_cached_preview(
        &doc,
        bad_token,
        &token_paper,
        &shifted_layout,
        &humanize,
        0,
        1.0,
    )
    .err()
    .expect("Mismatched font token should fail with CACHE_MISS_FONT");
    assert!(miss_err.to_string().contains("CACHE_MISS_FONT"));

    // Pre-cancelled export returns Cancelled error cleanly.
    request_cancel_export();
    let export_cfg = ExportConfig::default_for(
        std::env::temp_dir()
            .join("handwrite_studio_phase1b_verify/cancelled")
            .to_string_lossy(),
        "cancelled",
    );
    let err = run_export_pipeline(
        &doc,
        &font_bytes,
        &paper,
        &layout_cfg,
        &humanize,
        &export_cfg,
        |_| {},
    )
    .unwrap_err();
    assert!(
        err.to_string().contains("cancelled"),
        "Unexpected error: {err}"
    );
    reset_cancel_export();
}
