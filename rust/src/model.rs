use serde::{Deserialize, Serialize};

/// A single logical block in a structured text document (heading, paragraph, or list item).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct DocumentBlock {
    pub text: String,
    /// `0` for regular paragraphs and list items; `1..=4` for headings (`#` .. `####`).
    pub level: u8,
    pub is_list_item: bool,
    /// User-adjusted horizontal offset in page points (applied in preview and all exports).
    #[serde(default)]
    pub offset_x_pt: f32,
    /// User-adjusted vertical offset in page points (applied in preview and all exports).
    #[serde(default)]
    pub offset_y_pt: f32,
}

impl DocumentBlock {
    pub fn heading(level: u8, text: impl Into<String>) -> Self {
        Self {
            text: text.into(),
            level: level.clamp(1, 4),
            is_list_item: false,
            offset_x_pt: 0.0,
            offset_y_pt: 0.0,
        }
    }

    pub fn paragraph(text: impl Into<String>) -> Self {
        Self {
            text: text.into(),
            level: 0,
            is_list_item: false,
            offset_x_pt: 0.0,
            offset_y_pt: 0.0,
        }
    }

    pub fn list_item(text: impl Into<String>) -> Self {
        Self {
            text: text.into(),
            level: 0,
            is_list_item: true,
            offset_x_pt: 0.0,
            offset_y_pt: 0.0,
        }
    }
}

/// Normalized input document consumed by the layout engine.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct DocumentModel {
    pub title: String,
    pub blocks: Vec<DocumentBlock>,
}

impl DocumentModel {
    /// Parse project-style Markdown (`#..####`, `- ` / `1. `, skipping `*...*` source notes).
    pub fn from_markdown(title: impl Into<String>, markdown: &str, skip_italic_notes: bool) -> Self {
        let mut blocks = Vec::new();
        for raw_line in markdown.lines() {
            let trimmed = raw_line.trim();
            if trimmed.is_empty() {
                continue;
            }
            if skip_italic_notes && trimmed.starts_with('*') {
                continue;
            }
            if let Some((hashes, rest)) = parse_heading_line(trimmed) {
                let normalized = normalize_whitespace(rest);
                if !normalized.is_empty() {
                    blocks.push(DocumentBlock::heading(hashes, normalized));
                }
                continue;
            }
            let normalized = normalize_whitespace(trimmed);
            if normalized.is_empty() {
                continue;
            }
            let is_list_item = is_markdown_list_line(&normalized);
            blocks.push(DocumentBlock {
                text: normalized,
                level: 0,
                is_list_item,
                offset_x_pt: 0.0,
                offset_y_pt: 0.0,
            });
        }
        Self {
            title: title.into(),
            blocks,
        }
    }
}

fn parse_heading_line(line: &str) -> Option<(u8, &str)> {
    let hashes = line.bytes().take_while(|&b| b == b'#').count();
    if hashes == 0 || hashes > 6 {
        return None;
    }
    let rest = line[hashes..].strip_prefix(' ')?;
    Some((hashes.min(4) as u8, rest))
}

pub fn is_markdown_list_line(line: &str) -> bool {
    if line.starts_with("- ") {
        return true;
    }
    let bytes = line.as_bytes();
    let digit_count = bytes.iter().take_while(|b| b.is_ascii_digit()).count();
    if digit_count == 0 {
        return false;
    }
    let rest = &line[digit_count..];
    rest.starts_with(". ") || rest.starts_with(") ")
}

fn normalize_whitespace(input: &str) -> String {
    input.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// Supported paper background presets.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum PaperPreset {
    Grid,
    Ruled,
    Plain,
    CustomImage,
}

/// Geometry and optional background asset for pages.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct PaperConfig {
    pub preset: PaperPreset,
    pub width_pt: f32,
    pub height_pt: f32,
    pub left_pt: f32,
    pub top_pt: f32,
    pub baseline_pt: f32,
    pub pitch_pt: f32,
    pub rows_per_page: u32,
    /// Paper fill color RGB used behind strokes or when no raster background is attached.
    pub paper_color: [u8; 3],
    /// Optional PNG or JPEG background image stretched to `(width_pt, height_pt)`.
    pub background_image: Option<Vec<u8>>,
    /// Optional vector PDF template (e.g., `ruled.pdf`) used for HiNote background attachment.
    pub background_pdf: Option<Vec<u8>>,
}

impl PaperConfig {
    /// Standard squared paper (600 × 1200 pt).
    pub fn grid(background_jpeg: Option<Vec<u8>>) -> Self {
        Self {
            preset: PaperPreset::Grid,
            width_pt: 600.0,
            height_pt: 1200.0,
            left_pt: 16.0,
            top_pt: 0.0,
            baseline_pt: 55.38,
            pitch_pt: 38.25,
            rows_per_page: 30,
            paper_color: [252, 252, 252],
            background_image: background_jpeg,
            background_pdf: None,
        }
    }

    /// Huawei ruled paper (1600 × 2560 pt).
    pub fn ruled(background_image: Option<Vec<u8>>, background_pdf: Option<Vec<u8>>) -> Self {
        Self {
            preset: PaperPreset::Ruled,
            width_pt: 1600.0,
            height_pt: 2560.0,
            left_pt: 48.0,
            top_pt: 222.0,
            baseline_pt: 291.0,
            pitch_pt: 70.51,
            rows_per_page: 32,
            paper_color: [255, 255, 255],
            background_image,
            background_pdf,
        }
    }

    /// Plain white sheet with standard grid metrics (600 × 1200 pt).
    pub fn plain_standard() -> Self {
        Self {
            preset: PaperPreset::Plain,
            background_image: None,
            background_pdf: None,
            paper_color: [255, 255, 255],
            ..Self::grid(None)
        }
    }

    /// Plain white sheet with Huawei metrics (1600 × 2560 pt).
    pub fn plain_huawei() -> Self {
        Self {
            preset: PaperPreset::Plain,
            background_image: None,
            background_pdf: None,
            paper_color: [255, 255, 255],
            ..Self::ruled(None, None)
        }
    }
}

/// Glyph used to measure the default right margin width (plus 2 pt).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum MarginMark {
    Hyphen,
    EnDash,
    EmDash,
}

impl MarginMark {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Hyphen => "-",
            Self::EnDash => "\u{2013}",
            Self::EmDash => "\u{2014}",
        }
    }
}

/// Typography and page layout configuration.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct LayoutConfig {
    pub body_size_pt: f32,
    pub title_size_pt: f32,
    pub heading_size_pt: f32,
    pub ink_color: [u8; 3],
    pub notebook_highlights: bool,
    pub huawei_spacing: bool,
    pub hyphenation_enabled: bool,
    pub margin_mark: MarginMark,
    /// Optional explicit right margin in pt. When `None`, derived from `margin_mark` ink width + 2 pt.
    pub right_margin_override_pt: Option<f32>,
    pub replace_dashes_with_hyphen: bool,
    /// Global horizontal shift of all text on every page (in points).
    #[serde(default)]
    pub text_offset_x_pt: f32,
    /// Global vertical shift of all text on every page (in points).
    #[serde(default)]
    pub text_offset_y_pt: f32,
}

impl LayoutConfig {
    pub fn grid_default() -> Self {
        Self {
            body_size_pt: 54.0,
            title_size_pt: 65.0,
            heading_size_pt: 58.0,
            ink_color: [20, 71, 255],
            notebook_highlights: true,
            huawei_spacing: false,
            hyphenation_enabled: true,
            margin_mark: MarginMark::Hyphen,
            right_margin_override_pt: None,
            replace_dashes_with_hyphen: false,
            text_offset_x_pt: 0.0,
            text_offset_y_pt: 0.0,
        }
    }

    pub fn compact_grid_default() -> Self {
        Self {
            body_size_pt: 27.0,
            title_size_pt: 32.5,
            heading_size_pt: 29.0,
            ink_color: [20, 71, 255],
            notebook_highlights: true,
            huawei_spacing: false,
            hyphenation_enabled: true,
            margin_mark: MarginMark::Hyphen,
            right_margin_override_pt: None,
            replace_dashes_with_hyphen: false,
            text_offset_x_pt: 0.0,
            text_offset_y_pt: 0.0,
        }
    }

    pub fn huawei_ruled_default() -> Self {
        Self {
            body_size_pt: 170.0,
            title_size_pt: 185.0,
            heading_size_pt: 178.0,
            ink_color: [0, 0, 0],
            notebook_highlights: false,
            huawei_spacing: true,
            hyphenation_enabled: true,
            margin_mark: MarginMark::Hyphen,
            right_margin_override_pt: None,
            replace_dashes_with_hyphen: true,
            text_offset_x_pt: 0.0,
            text_offset_y_pt: 0.0,
        }
    }

    /// Scale `title_size_pt` and `heading_size_pt` proportionally to a new body size.
    pub fn with_scaled_body_size(mut self, new_body_size_pt: f32) -> Self {
        if self.body_size_pt > 0.0 && new_body_size_pt > 0.0 {
            let ratio = new_body_size_pt / self.body_size_pt;
            self.body_size_pt = new_body_size_pt;
            self.title_size_pt *= ratio;
            self.heading_size_pt *= ratio;
        }
        self
    }

    pub fn size_for_level(&self, level: u8) -> f32 {
        match level {
            0 => self.body_size_pt,
            1 => self.title_size_pt,
            _ => self.heading_size_pt,
        }
    }
}

/// Real-time "live handwriting" randomization parameters driven deterministically by `seed`.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct HumanizeConfig {
    pub seed: u32,
    /// Probability `[0.0, 1.0]` that a non-list line starts with a random extra left indent.
    pub indent_rate: f32,
    pub indent_min_pt: f32,
    pub indent_max_pt: f32,
    /// Gradual horizontal drift of the left margin from the top to the bottom of a page (pt).
    pub left_margin_drift_pt: f32,
    /// Maximum random inward pull of the right wrap boundary per line (pt).
    pub right_edge_raggedness_pt: f32,
    /// Random per-line vertical offset around the nominal grid/ruled baseline (pt).
    pub line_spacing_jitter_pt: f32,
    /// Amplitude of the smooth sinusoidal wave along a line's baseline (pt).
    pub baseline_wave_amp_pt: f32,
    /// Spatial period of the baseline wave in pt (default ~240 pt).
    pub baseline_wave_period_pt: f32,
    /// Per-glyph vertical micro-jitter (pt).
    pub char_vertical_jitter_pt: f32,
    /// Global shear slant angle in degrees (positive tilts tops to the right).
    pub base_slant_deg: f32,
    /// Random per-word/glyph slant spread around `base_slant_deg` (degrees).
    pub slant_jitter_deg: f32,
    /// Per-glyph micro-rotation amplitude (degrees).
    pub char_rotation_deg: f32,
    /// Per-glyph fractional size variation (e.g. `0.04` = ±4%).
    pub char_scale_jitter: f32,
    /// Fractional variation of inter-word space width (e.g. `0.15` = ±15%).
    pub word_spacing_jitter: f32,
    /// Extra tracking jitter between unjoined letters in pt (protects `calt` joins).
    pub letter_spacing_jitter_pt: f32,
    /// Alternate OpenType `salt` forms (`0/1/2`) deterministically across Cyrillic words.
    pub use_salt_alternation: bool,
    /// Fractional variation in traced pen stroke width/pressure (`0.0..=0.5`).
    pub stroke_pressure_jitter: f32,
    /// Subtle ink opacity/saturation variation per word/glyph (`0.0..=0.3`).
    pub ink_opacity_jitter: f32,
}

impl Default for HumanizeConfig {
    fn default() -> Self {
        Self::neat(20261116)
    }
}

impl HumanizeConfig {
    /// Completely regular baseline without random perturbations (still supports `salt`).
    pub fn zero(seed: u32) -> Self {
        Self {
            seed,
            indent_rate: 0.0,
            indent_min_pt: 5.0,
            indent_max_pt: 13.0,
            left_margin_drift_pt: 0.0,
            right_edge_raggedness_pt: 0.0,
            line_spacing_jitter_pt: 0.0,
            baseline_wave_amp_pt: 0.0,
            baseline_wave_period_pt: 240.0,
            char_vertical_jitter_pt: 0.0,
            base_slant_deg: 0.0,
            slant_jitter_deg: 0.0,
            char_rotation_deg: 0.0,
            char_scale_jitter: 0.0,
            word_spacing_jitter: 0.0,
            letter_spacing_jitter_pt: 0.0,
            use_salt_alternation: true,
            stroke_pressure_jitter: 0.0,
            ink_opacity_jitter: 0.0,
        }
    }

    /// Default "Neat" handwriting preset.
    pub fn neat(seed: u32) -> Self {
        Self {
            seed,
            indent_rate: 0.15,
            indent_min_pt: 5.0,
            indent_max_pt: 13.0,
            left_margin_drift_pt: 1.5,
            right_edge_raggedness_pt: 4.0,
            line_spacing_jitter_pt: 0.4,
            baseline_wave_amp_pt: 0.6,
            baseline_wave_period_pt: 260.0,
            char_vertical_jitter_pt: 0.35,
            base_slant_deg: 0.0,
            slant_jitter_deg: 1.2,
            char_rotation_deg: 0.8,
            char_scale_jitter: 0.025,
            word_spacing_jitter: 0.08,
            letter_spacing_jitter_pt: 0.15,
            use_salt_alternation: true,
            stroke_pressure_jitter: 0.06,
            ink_opacity_jitter: 0.04,
        }
    }

    /// Balanced "Естественный" preset.
    pub fn natural(seed: u32) -> Self {
        Self {
            seed,
            indent_rate: 0.22,
            indent_min_pt: 5.0,
            indent_max_pt: 14.0,
            left_margin_drift_pt: 3.5,
            right_edge_raggedness_pt: 10.0,
            line_spacing_jitter_pt: 1.0,
            baseline_wave_amp_pt: 1.3,
            baseline_wave_period_pt: 220.0,
            char_vertical_jitter_pt: 0.7,
            base_slant_deg: 0.0,
            slant_jitter_deg: 2.5,
            char_rotation_deg: 1.6,
            char_scale_jitter: 0.045,
            word_spacing_jitter: 0.15,
            letter_spacing_jitter_pt: 0.3,
            use_salt_alternation: true,
            stroke_pressure_jitter: 0.12,
            ink_opacity_jitter: 0.08,
        }
    }

    /// Lively "Быстрый конспект" preset.
    pub fn quick_notes(seed: u32) -> Self {
        Self {
            seed,
            indent_rate: 0.35,
            indent_min_pt: 4.0,
            indent_max_pt: 16.0,
            left_margin_drift_pt: 6.0,
            right_edge_raggedness_pt: 18.0,
            line_spacing_jitter_pt: 1.8,
            baseline_wave_amp_pt: 2.2,
            baseline_wave_period_pt: 190.0,
            char_vertical_jitter_pt: 1.1,
            base_slant_deg: 1.5,
            slant_jitter_deg: 4.0,
            char_rotation_deg: 2.6,
            char_scale_jitter: 0.07,
            word_spacing_jitter: 0.22,
            letter_spacing_jitter_pt: 0.5,
            use_salt_alternation: true,
            stroke_pressure_jitter: 0.18,
            ink_opacity_jitter: 0.12,
        }
    }
}

/// Tracing quality vs speed tradeoff for `.sdocx` and `.hinote` vector strokes.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum TraceMode {
    /// Cached glyph strokes transformed directly by each glyph's affine matrix.
    Fast,
    /// Full high-DPI rasterization + Zhang–Suen thinning + `fit_strokes` + subpixel `tune_strokes`.
    HighAccuracy,
}

/// Samsung Notes pen width encoding profile.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
pub enum SamsungPenProfile {
    /// Calibrated discrete pen runs for Samsung Notes on Windows (`windows_pen.py`).
    WindowsCalibrated,
    /// Variable pressure curve for Samsung Notes on Android/S-Pen.
    AndroidPressure,
}

/// Supported export formats.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
pub enum ExportFormat {
    Pdf,
    Sdocx,
    Hinote,
}

/// Complete export request configuration.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct ExportConfig {
    pub formats: Vec<ExportFormat>,
    pub output_dir: String,
    pub file_stem: String,
    pub trace_mode: TraceMode,
    pub samsung_pen_profile: SamsungPenProfile,
    pub sdocx_generate_parts: bool,
    pub sdocx_pages_per_part: u32,
    pub sdocx_part_max_kb: u32,
}

impl ExportConfig {
    pub fn default_for(output_dir: impl Into<String>, file_stem: impl Into<String>) -> Self {
        Self {
            formats: vec![ExportFormat::Pdf],
            output_dir: output_dir.into(),
            file_stem: file_stem.into(),
            trace_mode: TraceMode::Fast,
            samsung_pen_profile: SamsungPenProfile::WindowsCalibrated,
            sdocx_generate_parts: true,
            sdocx_pages_per_part: 2,
            sdocx_part_max_kb: 900,
        }
    }
}

/// Progress update emitted during multi-page export.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct ExportProgress {
    pub stage: String,
    pub current_page: u32,
    pub total_pages: u32,
    pub fraction: f32,
    pub message: String,
    /// Populated on the final `"done"` event with all produced file paths.
    pub output: Option<ExportOutput>,
}

/// Output summary returned after a successful export.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct ExportOutput {
    pub pdf_path: Option<String>,
    pub sdocx_path: Option<String>,
    pub sdocx_parts_zip_path: Option<String>,
    pub hinote_path: Option<String>,
    pub page_count: u32,
}
