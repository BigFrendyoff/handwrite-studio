use std::fs;
use std::path::{Path, PathBuf};
use std::time::Instant;

use handwrite_core::font::{inspect_font_bytes, shape_line};
use handwrite_core::layout::{
    layout_document, reapply_visual_humanization, russian_break_positions,
};
use handwrite_core::model::{DocumentModel, HumanizeConfig, LayoutConfig, PaperConfig};
use handwrite_core::pdf::write_vector_pdf;
use handwrite_core::preview::{PreviewCache, encode_rgba_to_png, render_page_rgba};
use rustybuzz::Face as BuzzFace;
use ttf_parser::Face as TtfFace;

fn app_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn fixture_markdown() -> String {
    let path = app_root().join("test_fixtures/sample.md");
    fs::read_to_string(path).expect("sample.md fixture must exist")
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
fn russian_hyphenation_matches_rules() {
    let posle = russian_break_positions("после");
    assert!(
        posle.contains(&2),
        "Expected cut 2 in 'после', got {posle:?}"
    );

    let contra = russian_break_positions("противопоказание");
    assert!(
        contra.contains(&3),
        "Expected cut 3 in 'противопоказание', got {contra:?}"
    );

    // Must never break before й, ь, ъ, ы or between consonant and vowel.
    for word in ["подъезд", "объявление", "районирование", "болезнь", "подъём"] {
        let chars: Vec<char> = word.chars().collect();
        for cut in russian_break_positions(word) {
            assert!(cut >= 2 && cut <= chars.len() - 2);
            assert!(
                !matches!(chars[cut], 'й' | 'ь' | 'ъ' | 'ы'),
                "Forbidden cut before {:?} in {word}",
                chars[cut]
            );
        }
    }
}

#[test]
fn opentype_shaping_and_font_inspection() {
    let Some(font_bytes) = load_system_cyrillic_font() else {
        return;
    };

    let report = inspect_font_bytes(&font_bytes).unwrap();
    assert!(report.has_full_cyrillic);
    assert!(report.has_yo);
    assert!(report.has_digits);
    assert!(report.lowercase_o_height_em.is_some());
    assert!(report.recommended_grid_body_size_pt > 8.0);
    assert!(report.recommended_ruled_body_size_pt > report.recommended_grid_body_size_pt);

    let ttf = TtfFace::parse(&font_bytes, 0).unwrap();
    let buzz = BuzzFace::from_slice(&font_bytes, 0).unwrap();
    let sample = "Привет, Ёж и ёлка! 123";
    let shaped = shape_line(
        &buzz,
        &ttf,
        sample,
        report.recommended_grid_body_size_pt,
        true,
        report.has_salt,
    );
    let reconstructed: String = shaped.glyphs.iter().map(|g| g.text.as_str()).collect();
    assert_eq!(reconstructed, sample);
}

#[test]
fn determinism_text_invariance_and_fast_rehumanize() {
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

    let h1 = HumanizeConfig::natural(424242);
    let mut laid1 = layout_document(&doc, &font_bytes, &paper, &layout_cfg, &h1).unwrap();
    let laid2 = layout_document(&doc, &font_bytes, &paper, &layout_cfg, &h1).unwrap();
    assert_eq!(laid1, laid2, "Same seed must produce identical layout");

    // Verify recovered text matches input blocks verbatim.
    let expected_plain: String = doc
        .blocks
        .iter()
        .map(|b| b.text.as_str())
        .collect::<Vec<_>>()
        .join(" ");
    assert_eq!(laid1.recover_plain_text(), expected_plain);

    // Different seed produces distinct transforms.
    let h_other = HumanizeConfig::natural(999999);
    let laid_other = layout_document(&doc, &font_bytes, &paper, &layout_cfg, &h_other).unwrap();
    assert_ne!(
        laid1.pages[0].lines[0].glyphs[0].transform,
        laid_other.pages[0].lines[0].glyphs[0].transform
    );

    // Visual-only re-humanization is fast and updates transforms without re-wrapping.
    let before_t = laid1.pages[0].lines[0].glyphs[0].transform;
    let mut h_slanted = h1.clone();
    h_slanted.base_slant_deg = 8.0;
    let t0 = Instant::now();
    reapply_visual_humanization(&mut laid1, &h_slanted);
    let rehumanize_ms = t0.elapsed().as_secs_f64() * 1000.0;
    assert_ne!(before_t, laid1.pages[0].lines[0].glyphs[0].transform);
    println!("reapply_visual_humanization took {rehumanize_ms:.3} ms");
}

#[test]
fn generate_reference_previews_and_vector_pdfs() {
    let Some(font_bytes) = load_system_cyrillic_font() else {
        return;
    };
    let root = app_root();
    let out_dir = std::env::temp_dir().join("handwrite_studio_phase1a_verify");
    fs::create_dir_all(&out_dir).unwrap();

    let doc = DocumentModel::from_markdown("Краткий конспект", &fixture_markdown(), true);
    let grid_bytes = fs::read(root.join("assets/papers/grid.jpg")).unwrap();
    let report = inspect_font_bytes(&font_bytes).unwrap();

    // 1. Squared grid sheet
    {
        let paper = PaperConfig::grid(Some(grid_bytes));
        let layout_cfg = LayoutConfig::grid_default()
            .with_scaled_body_size(report.recommended_grid_body_size_pt);
        let humanize = HumanizeConfig::neat(20261116);
        let laid = layout_document(&doc, &font_bytes, &paper, &layout_cfg, &humanize).unwrap();
        assert!(!laid.pages.is_empty());

        let mut preview_cache = PreviewCache::new();
        let _warm = render_page_rgba(
            &laid.pages[0],
            &font_bytes,
            &paper,
            laid.ink_color,
            1.0,
            Some(&mut preview_cache),
        )
        .unwrap();
        let rendered = render_page_rgba(
            &laid.pages[0],
            &font_bytes,
            &paper,
            laid.ink_color,
            1.0,
            Some(&mut preview_cache),
        )
        .unwrap();
        fs::write(
            out_dir.join("grid_page1.png"),
            encode_rgba_to_png(&rendered).unwrap(),
        )
        .unwrap();

        let pdf_bytes = write_vector_pdf(&laid, &font_bytes, &paper).unwrap();
        assert!(pdf_bytes.starts_with(b"%PDF-"));
        fs::write(out_dir.join("grid_sample.pdf"), &pdf_bytes).unwrap();
    }

    // 2. Ruled Huawei layout
    {
        let paper = PaperConfig::ruled(None, None);
        let layout_cfg = LayoutConfig::huawei_ruled_default()
            .with_scaled_body_size(report.recommended_ruled_body_size_pt);
        let humanize = HumanizeConfig::neat(20261116);
        let laid = layout_document(&doc, &font_bytes, &paper, &layout_cfg, &humanize).unwrap();
        assert!(!laid.pages.is_empty());

        let rendered =
            render_page_rgba(&laid.pages[0], &font_bytes, &paper, laid.ink_color, 0.5, None)
                .unwrap();
        fs::write(
            out_dir.join("ruled_page1.png"),
            encode_rgba_to_png(&rendered).unwrap(),
        )
        .unwrap();

        let pdf_bytes = write_vector_pdf(&laid, &font_bytes, &paper).unwrap();
        assert!(pdf_bytes.starts_with(b"%PDF-"));
        fs::write(out_dir.join("ruled_sample.pdf"), &pdf_bytes).unwrap();
    }
}
