use std::collections::HashSet;

use rayon::prelude::*;
use rustybuzz::Face as BuzzFace;
use serde::{Deserialize, Serialize};
use ttf_parser::Face as TtfFace;

use crate::error::{HandwriteError, HandwriteResult};
use crate::font::inspector::{apply_replacements, inspect_font_bytes, FontReport};
use crate::font::shaper::{
    measure_text_ink_bounds_cached, next_salt_variant, shape_line_cached, FontShapingCache,
};
use crate::layout::humanize::{
    compute_glyph_visual, compute_left_margin_drift, sample_line_indent, sample_line_visual,
    sample_right_raggedness, Affine2D, LcgRng,
};
use crate::layout::hyphenator::{extract_hyphenatable_stem, russian_break_positions};
use crate::model::{DocumentModel, HumanizeConfig, LayoutConfig, PaperConfig};
use crate::parallel::compute_pool;

/// Pastel heading highlight colors matching `layout-handwritten-pdf.cjs`:
/// `#fcd6d6`, `#e6cffc`, `#d5f8f4`, `#faf6ad`.
pub const MARKER_COLORS: [[u8; 3]; 4] = [
    [0xFC, 0xD6, 0xD6],
    [0xE6, 0xCF, 0xFC],
    [0xD5, 0xF8, 0xF4],
    [0xFA, 0xF6, 0xAD],
];

/// Vector highlight stroke placed behind a notebook heading line.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct HighlightLine {
    pub x1_pt: f32,
    pub y1_pt: f32,
    pub x2_pt: f32,
    pub y2_pt: f32,
    pub width_pt: f32,
    pub color: [u8; 3],
}

/// A positioned glyph on a page with both its base coordinates (for fast re-humanization)
/// and its current visual 2D affine transform, pressure scale, and ink opacity.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct LaidOutGlyph {
    pub glyph_id: u16,
    pub text: String,
    pub font_size_pt: f32,
    pub base_x_pt: f32,
    pub base_y_pt: f32,
    pub advance_pt: f32,
    pub word_index: usize,
    pub is_calt_joined: bool,
    pub is_whitespace: bool,
    pub transform: Affine2D,
    pub pressure_scale: f32,
    pub opacity: f32,
}

/// A single laid-out text line on a page.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct LaidOutLine {
    pub block_index: usize,
    pub text: String,
    pub row: u32,
    pub level: u8,
    pub font_size_pt: f32,
    pub x_pt: f32,
    pub y_pt: f32,
    pub split_by_hyphen: bool,
    pub glyphs: Vec<LaidOutGlyph>,
}

/// A single laid-out page ready for fast `tiny-skia` preview, PDF export, or stroke tracing.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct LaidOutPage {
    pub index: usize,
    pub width_pt: f32,
    pub height_pt: f32,
    pub lines: Vec<LaidOutLine>,
    pub highlights: Vec<HighlightLine>,
}

/// Complete laid-out document produced by the layout engine.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct LaidOutDocument {
    pub title: String,
    pub right_margin_pt: f32,
    pub ink_color: [u8; 3],
    pub pages: Vec<LaidOutPage>,
    pub font_report: FontReport,
}

impl LaidOutDocument {
    /// Reconstruct normalized plain text from laid-out lines (removing synthetic wrap hyphens).
    pub fn recover_plain_text(&self) -> String {
        let mut out = String::new();
        for page in &self.pages {
            for line in &page.lines {
                if line.split_by_hyphen {
                    if let Some(without_hyphen) = line.text.strip_suffix('-') {
                        out.push_str(without_hyphen);
                    } else {
                        out.push_str(&line.text);
                    }
                } else {
                    out.push_str(&line.text);
                    out.push(' ');
                }
            }
        }
        out.trim_end().to_string()
    }
}

#[derive(Debug)]
struct WrappedLine {
    text: String,
    x_offset_pt: f32,
    split_by_hyphen: bool,
}

#[derive(Debug)]
struct WrappedGroup {
    block_index: usize,
    level: u8,
    font_size_pt: f32,
    is_list_item: bool,
    offset_x_pt: f32,
    offset_y_pt: f32,
    lines: Vec<WrappedLine>,
}

/// Lay out a `DocumentModel` onto pages using `font_bytes`, `paper`, `layout_cfg`, and `humanize`.
pub fn layout_document(
    document: &DocumentModel,
    font_bytes: &[u8],
    paper: &PaperConfig,
    layout_cfg: &LayoutConfig,
    humanize: &HumanizeConfig,
) -> HandwriteResult<LaidOutDocument> {
    let font_report = inspect_font_bytes(font_bytes)?;
    let mut shaping_cache = FontShapingCache::new(font_report.has_calt);
    layout_document_with_cache(
        document,
        font_bytes,
        &font_report,
        &mut shaping_cache,
        paper,
        layout_cfg,
        humanize,
        false,
        || false,
    )
}

/// Lay out a `DocumentModel` reusing a cached `FontReport` and `FontShapingCache`,
/// with optional zero-offset base mode (for fast live offset dragging in preview)
/// and cooperative cancellation callback checked between blocks.
#[allow(clippy::too_many_arguments)]
pub fn layout_document_with_cache<F>(
    document: &DocumentModel,
    font_bytes: &[u8],
    font_report: &FontReport,
    shaping_cache: &mut FontShapingCache,
    paper: &PaperConfig,
    layout_cfg: &LayoutConfig,
    humanize: &HumanizeConfig,
    ignore_text_offsets: bool,
    is_cancelled: F,
) -> HandwriteResult<LaidOutDocument>
where
    F: Fn() -> bool,
{
    if paper.width_pt <= 20.0 || paper.height_pt <= 20.0 || paper.rows_per_page == 0 {
        return Err(HandwriteError::InvalidConfig(
            "Paper dimensions and rows_per_page must be positive".to_string(),
        ));
    }
    if layout_cfg.body_size_pt <= 0.0
        || layout_cfg.title_size_pt <= 0.0
        || layout_cfg.heading_size_pt <= 0.0
    {
        return Err(HandwriteError::InvalidConfig(
            "Font sizes must be positive".to_string(),
        ));
    }

    shaping_cache.font_has_calt = font_report.has_calt;

    let ttf_face = TtfFace::parse(font_bytes, 0)
        .map_err(|err| HandwriteError::FontParse(format!("Failed to parse font: {err}")))?;
    let buzz_face = BuzzFace::from_slice(font_bytes, 0)
        .ok_or_else(|| HandwriteError::FontParse("Failed to build rustybuzz face".to_string()))?;

    let use_salt = humanize.use_salt_alternation && font_report.has_salt;

    // Right margin = visible width of margin mark + 2 pt (unless overridden).
    let right_margin_pt = match layout_cfg.right_margin_override_pt {
        Some(explicit) if explicit >= 0.0 => explicit,
        _ => {
            let mark = measure_text_ink_bounds_cached(
                &buzz_face,
                &ttf_face,
                shaping_cache,
                layout_cfg.margin_mark.as_str(),
                layout_cfg.body_size_pt,
                false,
                false,
            );
            (mark.ink_width_pt() + 2.0).max(4.0)
        }
    };
    let right_limit = (paper.width_pt - right_margin_pt).max(paper.left_pt + 20.0);

    let mut rng = LcgRng::new(humanize.seed);

    // Normalize blocks once and pre-warm the word shaping cache in parallel across all cores.
    let mut normalized_blocks = Vec::with_capacity(document.blocks.len());
    let mut unique_words: HashSet<String> = HashSet::new();
    for (block_index, block) in document.blocks.iter().enumerate() {
        if is_cancelled() {
            return Err(HandwriteError::Cancelled);
        }
        let substituted = apply_replacements(
            &block.text,
            &font_report.replacements,
            layout_cfg.replace_dashes_with_hyphen,
        );
        let normalized = substituted.split_whitespace().collect::<Vec<_>>().join(" ");
        if normalized.is_empty() {
            continue;
        }
        for word in normalized.split(' ') {
            if !word.is_empty() {
                unique_words.insert(word.to_string());
            }
        }
        normalized_blocks.push((block_index, block, normalized));
    }

    if !unique_words.is_empty() {
        let word_list: Vec<String> = unique_words.into_iter().collect();
        shaping_cache.prewarm_words_parallel(
            font_bytes,
            &word_list,
            use_salt,
            font_report.has_salt,
        );
    }

    // Prepare wrapped groups for every block.
    let mut groups = Vec::with_capacity(normalized_blocks.len());
    for (block_index, block, normalized) in normalized_blocks {
        if is_cancelled() {
            return Err(HandwriteError::Cancelled);
        }
        let size = layout_cfg.size_for_level(block.level);
        let list_item = (layout_cfg.notebook_highlights || layout_cfg.huawei_spacing)
            && block.level == 0
            && block.is_list_item;

        let mut lines = wrap_block(
            &normalized,
            size,
            list_item,
            paper.left_pt,
            right_limit,
            layout_cfg.hyphenation_enabled,
            &buzz_face,
            &ttf_face,
            shaping_cache,
            use_salt,
            font_report.has_salt,
            humanize,
            &mut rng,
        )?;

        if layout_cfg.huawei_spacing && block.level == 1 {
            for line in &mut lines {
                let width = measure_text_ink_bounds_cached(
                    &buzz_face,
                    &ttf_face,
                    shaping_cache,
                    &line.text,
                    size,
                    use_salt,
                    font_report.has_salt,
                )
                .right_extent_pt();
                let centered = ((paper.width_pt - width) * 0.5).max(paper.left_pt);
                line.x_offset_pt = centered - paper.left_pt;
            }
        }

        groups.push(WrappedGroup {
            block_index,
            level: block.level,
            font_size_pt: size,
            is_list_item: list_item,
            offset_x_pt: if ignore_text_offsets {
                0.0
            } else {
                block.offset_x_pt
            },
            offset_y_pt: if ignore_text_offsets {
                0.0
            } else {
                block.offset_y_pt
            },
            lines,
        });
    }

    let global_dx = if ignore_text_offsets {
        0.0
    } else {
        layout_cfg.text_offset_x_pt
    };
    let global_dy = if ignore_text_offsets {
        0.0
    } else {
        layout_cfg.text_offset_y_pt
    };

    // Paginate groups onto pages with heading keep-with-next and top collision check.
    let mut pages: Vec<LaidOutPage> = Vec::new();
    let mut current_page = new_page(0, paper);
    let mut row: u32 = 0;

    for idx in 0..groups.len() {
        if is_cancelled() {
            return Err(HandwriteError::Cancelled);
        }
        let group = &groups[idx];
        let previous = idx.checked_sub(1).map(|i| &groups[i]);
        let next = groups.get(idx + 1);

        let wants_gap = if layout_cfg.huawei_spacing {
            huawei_gap(group, previous)
        } else if layout_cfg.notebook_highlights {
            group.level > 0
        } else {
            group.level == 0
        };

        let mut keep: u32 = if group.level > 0 {
            group.lines.len() as u32 + u32::from(next.is_some())
        } else {
            1
        };
        if layout_cfg.huawei_spacing && group.level > 0 {
            if let Some(next_group) = next {
                if huawei_gap(next_group, Some(group)) {
                    keep += 1;
                }
            }
        }

        if row > 0 && row + u32::from(wants_gap) + keep > paper.rows_per_page {
            pages.push(current_page);
            current_page = new_page(pages.len(), paper);
            row = 0;
        }
        if row > 0 && wants_gap {
            row += 1;
        }

        for wline in &group.lines {
            if row >= paper.rows_per_page {
                pages.push(current_page);
                current_page = new_page(pages.len(), paper);
                row = 0;
            }
            if row == 0 && paper.top_pt > 0.0 {
                let bounds = measure_text_ink_bounds_cached(
                    &buzz_face,
                    &ttf_face,
                    shaping_cache,
                    &wline.text,
                    group.font_size_pt,
                    use_salt,
                    font_report.has_salt,
                );
                if paper.baseline_pt - bounds.ascent_pt < paper.top_pt {
                    row += 1;
                }
            }

            let page_index = current_page.index;
            let line_index = current_page.lines.len();
            let drift = if layout_cfg.huawei_spacing && group.level == 1 {
                0.0
            } else {
                compute_left_margin_drift(
                    humanize.seed,
                    page_index,
                    row,
                    paper.rows_per_page,
                    humanize,
                )
            };

            let block_dx = global_dx + group.offset_x_pt;
            let block_dy = global_dy + group.offset_y_pt;
            let x_pt = (paper.left_pt + wline.x_offset_pt + drift).max(5.0) + block_dx;
            let y_pt = paper.baseline_pt + (row as f32) * paper.pitch_pt + block_dy;

            let shaped = shape_line_cached(
                &buzz_face,
                &ttf_face,
                shaping_cache,
                &wline.text,
                group.font_size_pt,
                use_salt,
                font_report.has_salt,
            );

            // Apply subtle word-spacing and safe (non-calt-joined) letter-spacing jitter.
            let mut spacing_rng =
                LcgRng::derived(humanize.seed, page_index as u32 + 7, line_index as u32 + 31);
            let mut cursor_x = x_pt;
            let mut glyphs = Vec::with_capacity(shaped.glyphs.len());
            let mut line_min_x = f32::INFINITY;
            let mut line_max_x = f32::NEG_INFINITY;

            for (g_idx, sg) in shaped.glyphs.iter().enumerate() {
                let base_gx = cursor_x + sg.x_offset_pt;
                let base_gy = y_pt + sg.y_offset_pt;

                let mut extra_advance = 0.0_f32;
                if sg.is_whitespace {
                    let ws_jitter = humanize.word_spacing_jitter.clamp(0.0, 0.5);
                    if ws_jitter > 1e-4 {
                        extra_advance = sg.x_advance_pt * spacing_rng.next_triangular() * ws_jitter;
                    }
                } else if !sg.is_calt_joined && humanize.letter_spacing_jitter_pt.abs() > 1e-4 {
                    let next_joined = shaped
                        .glyphs
                        .get(g_idx + 1)
                        .map(|n| n.is_calt_joined || n.is_whitespace)
                        .unwrap_or(true);
                    if !next_joined {
                        extra_advance =
                            spacing_rng.next_triangular() * humanize.letter_spacing_jitter_pt;
                    }
                }

                // Keep line inside right page edge even with spacing jitter.
                let advance = (sg.x_advance_pt + extra_advance).max(sg.x_advance_pt * 0.5);
                if !sg.is_whitespace {
                    line_min_x = line_min_x.min(base_gx);
                    line_max_x = line_max_x.max(base_gx + advance);
                }

                glyphs.push(LaidOutGlyph {
                    glyph_id: sg.glyph_id,
                    text: sg.text.clone(),
                    font_size_pt: group.font_size_pt,
                    base_x_pt: base_gx,
                    base_y_pt: base_gy,
                    advance_pt: advance,
                    word_index: sg.word_index,
                    is_calt_joined: sg.is_calt_joined,
                    is_whitespace: sg.is_whitespace,
                    transform: Affine2D::IDENTITY,
                    pressure_scale: 1.0,
                    opacity: 1.0,
                });
                cursor_x += advance;
            }

            if layout_cfg.notebook_highlights && group.level > 0 && line_min_x.is_finite() {
                let color_idx = (group.level as usize).saturating_sub(1).min(MARKER_COLORS.len() - 1);
                let start_x = if block_dx.abs() < 1e-4 {
                    (line_min_x - 1.0).max(5.0)
                } else {
                    line_min_x - 1.0
                };
                let end_x = if block_dx.abs() < 1e-4 {
                    line_max_x.min(right_limit + 2.0).max(start_x + 4.0)
                } else {
                    line_max_x.max(start_x + 4.0)
                };
                current_page.highlights.push(HighlightLine {
                    x1_pt: start_x,
                    y1_pt: y_pt - 4.5,
                    x2_pt: end_x,
                    y2_pt: y_pt - 5.5,
                    width_pt: 10.0,
                    color: MARKER_COLORS[color_idx],
                });
            }

            current_page.lines.push(LaidOutLine {
                block_index: group.block_index,
                text: wline.text.clone(),
                row,
                level: group.level,
                font_size_pt: group.font_size_pt,
                x_pt,
                y_pt,
                split_by_hyphen: wline.split_by_hyphen,
                glyphs,
            });
            row += 1;
        }
    }

    if !current_page.lines.is_empty() || pages.is_empty() {
        pages.push(current_page);
    }

    let mut doc = LaidOutDocument {
        title: document.title.clone(),
        right_margin_pt,
        ink_color: layout_cfg.ink_color,
        pages,
        font_report: font_report.clone(),
    };
    if !ignore_text_offsets {
        reapply_visual_humanization(&mut doc, humanize);
    }
    Ok(doc)
}

/// Fast visual-only pass on a single page: updates all glyph transforms, pressure scales,
/// and opacities in place without re-wrapping or re-shaping text.
pub fn reapply_visual_humanization_page(page: &mut LaidOutPage, humanize: &HumanizeConfig) {
    let page_index = page.index;
    for (line_index, line) in page.lines.iter_mut().enumerate() {
        let line_visual = sample_line_visual(humanize, page_index, line_index);
        for (glyph_index, glyph) in line.glyphs.iter_mut().enumerate() {
            let visual = compute_glyph_visual(
                humanize,
                line_visual,
                page_index,
                line_index,
                glyph.word_index,
                glyph_index,
                glyph.base_x_pt,
                glyph.base_y_pt,
            );
            glyph.transform = visual.transform;
            glyph.pressure_scale = visual.pressure_scale;
            glyph.opacity = visual.opacity;
        }
    }
}

/// Apply global and per-block X/Y offsets to an unshifted page copy in place and refresh
/// heading highlights so text-move dragging avoids re-running `layout_document`.
pub fn apply_offsets_to_page(
    page: &mut LaidOutPage,
    document: &DocumentModel,
    paper: &PaperConfig,
    layout_cfg: &LayoutConfig,
    right_margin_pt: f32,
) {
    let global_dx = layout_cfg.text_offset_x_pt;
    let global_dy = layout_cfg.text_offset_y_pt;
    let right_limit = (paper.width_pt - right_margin_pt).max(paper.left_pt + 20.0);

    let mut any_offset = global_dx.abs() >= 1e-4 || global_dy.abs() >= 1e-4;
    if !any_offset {
        for line in &page.lines {
            if let Some(block) = document.blocks.get(line.block_index) {
                if block.offset_x_pt.abs() >= 1e-4 || block.offset_y_pt.abs() >= 1e-4 {
                    any_offset = true;
                    break;
                }
            }
        }
    }
    if !any_offset {
        return;
    }

    if layout_cfg.notebook_highlights {
        page.highlights.clear();
    }

    for line in &mut page.lines {
        let (b_dx, b_dy) = document
            .blocks
            .get(line.block_index)
            .map(|b| (b.offset_x_pt, b.offset_y_pt))
            .unwrap_or((0.0, 0.0));
        let dx = global_dx + b_dx;
        let dy = global_dy + b_dy;

        if dx.abs() >= 1e-4 || dy.abs() >= 1e-4 {
            line.x_pt += dx;
            line.y_pt += dy;
            for glyph in &mut line.glyphs {
                glyph.base_x_pt += dx;
                glyph.base_y_pt += dy;
            }
        }

        if layout_cfg.notebook_highlights && line.level > 0 {
            let mut line_min_x = f32::INFINITY;
            let mut line_max_x = f32::NEG_INFINITY;
            for glyph in &line.glyphs {
                if !glyph.is_whitespace {
                    line_min_x = line_min_x.min(glyph.base_x_pt);
                    line_max_x = line_max_x.max(glyph.base_x_pt + glyph.advance_pt);
                }
            }
            if line_min_x.is_finite() {
                let color_idx =
                    (line.level as usize).saturating_sub(1).min(MARKER_COLORS.len() - 1);
                let start_x = if dx.abs() < 1e-4 {
                    (line_min_x - 1.0).max(5.0)
                } else {
                    line_min_x - 1.0
                };
                let end_x = if dx.abs() < 1e-4 {
                    line_max_x.min(right_limit + 2.0).max(start_x + 4.0)
                } else {
                    line_max_x.max(start_x + 4.0)
                };
                page.highlights.push(HighlightLine {
                    x1_pt: start_x,
                    y1_pt: line.y_pt - 4.5,
                    x2_pt: end_x,
                    y2_pt: line.y_pt - 5.5,
                    width_pt: 10.0,
                    color: MARKER_COLORS[color_idx],
                });
            }
        }
    }
}

/// Fast visual-only pass: updates all glyph transforms, pressure scales, and opacities in place
/// without re-wrapping or re-shaping text. Ideal for sub-20 ms slider previews.
pub fn reapply_visual_humanization(doc: &mut LaidOutDocument, humanize: &HumanizeConfig) {
    if doc.pages.len() <= 1 {
        for page in &mut doc.pages {
            reapply_visual_humanization_page(page, humanize);
        }
    } else {
        compute_pool().install(|| {
            doc.pages
                .par_iter_mut()
                .for_each(|page| reapply_visual_humanization_page(page, humanize));
        });
    }
}

fn new_page(index: usize, paper: &PaperConfig) -> LaidOutPage {
    LaidOutPage {
        index,
        width_pt: paper.width_pt,
        height_pt: paper.height_pt,
        lines: Vec::new(),
        highlights: Vec::new(),
    }
}

fn huawei_gap(group: &WrappedGroup, previous: Option<&WrappedGroup>) -> bool {
    group.level > 0
        || previous.map(|p| p.level == 1).unwrap_or(false)
        || (!group.is_list_item && previous.map(|p| p.level == 0).unwrap_or(true))
}

#[derive(Debug, Clone, Copy)]
struct LineMeasureState {
    pen_x_units: f32,
    max_x_units: f32,
    previous_salt: u32,
}

impl LineMeasureState {
    const EMPTY: Self = Self {
        pen_x_units: 0.0,
        max_x_units: f32::NEG_INFINITY,
        previous_salt: 0,
    };
}

#[allow(clippy::too_many_arguments)]
fn wrap_block(
    text: &str,
    font_size_pt: f32,
    is_list_item: bool,
    left_pt: f32,
    right_limit: f32,
    hyphenation_enabled: bool,
    buzz_face: &BuzzFace<'_>,
    ttf_face: &TtfFace<'_>,
    shaping_cache: &mut FontShapingCache,
    use_salt: bool,
    font_has_salt: bool,
    humanize: &HumanizeConfig,
    rng: &mut LcgRng,
) -> HandwriteResult<Vec<WrappedLine>> {
    let upem = f32::from(ttf_face.units_per_em()).max(1.0);
    let scale = font_size_pt / upem;
    let space_metrics = shaping_cache.measure_space(buzz_face, ttf_face);

    let mut lines = Vec::new();
    let mut x_offset = if is_list_item {
        8.0
    } else {
        sample_line_indent(rng, humanize)
    };
    let mut line_right_limit = (right_limit - sample_right_raggedness(rng, humanize))
        .max(left_pt + x_offset + 40.0);
    let mut current_line = String::new();
    let mut line_state = LineMeasureState::EMPTY;

    let measure_after = |cache: &mut FontShapingCache,
                         base: LineMeasureState,
                         with_leading_space: bool,
                         segment: &str|
     -> (f32, LineMeasureState) {
        let (start_pen, start_max_x) = if with_leading_space {
            let max_x = if space_metrics.max_x_units.is_finite() {
                base.max_x_units
                    .max(base.pen_x_units + space_metrics.max_x_units)
            } else {
                base.max_x_units
            };
            (base.pen_x_units + space_metrics.advance_units, max_x)
        } else {
            (base.pen_x_units, base.max_x_units)
        };

        let (salt_var, next_salt) =
            next_salt_variant(segment, false, use_salt, font_has_salt, base.previous_salt);
        let word_m = cache.measure_segment_units(buzz_face, ttf_face, segment, salt_var);

        let next_pen = start_pen + word_m.advance_units;
        let next_max_x = if word_m.max_x_units.is_finite() {
            start_max_x.max(start_pen + word_m.max_x_units)
        } else {
            start_max_x
        };
        let right_extent_units = if next_max_x.is_finite() {
            next_max_x.max(next_pen)
        } else {
            next_pen
        };
        (
            right_extent_units * scale,
            LineMeasureState {
                pen_x_units: next_pen,
                max_x_units: next_max_x,
                previous_salt: next_salt,
            },
        )
    };

    for word in text.split(' ') {
        let with_space = !current_line.is_empty();
        let (cand_right_pt, cand_state) =
            measure_after(shaping_cache, line_state, with_space, word);

        if left_pt + x_offset + cand_right_pt <= line_right_limit {
            if with_space {
                current_line.push(' ');
            }
            current_line.push_str(word);
            line_state = cand_state;
            continue;
        }

        // Handle oversized single token at start of an empty line gracefully by character split.
        if current_line.is_empty() {
            let pieces = hard_split_long_word(word, |part| {
                let (w_pt, _) =
                    measure_after(shaping_cache, LineMeasureState::EMPTY, false, part);
                left_pt + x_offset + w_pt <= right_limit
            });
            for (idx, piece) in pieces.iter().enumerate() {
                if idx + 1 < pieces.len() {
                    lines.push(WrappedLine {
                        text: format!("{piece}-"),
                        x_offset_pt: x_offset,
                        split_by_hyphen: true,
                    });
                    x_offset = if is_list_item {
                        24.0
                    } else {
                        sample_line_indent(rng, humanize)
                    };
                    line_right_limit = (right_limit - sample_right_raggedness(rng, humanize))
                        .max(left_pt + x_offset + 40.0);
                } else {
                    let (_, next_state) =
                        measure_after(shaping_cache, LineMeasureState::EMPTY, false, piece);
                    current_line = piece.clone();
                    line_state = next_state;
                }
            }
            continue;
        }

        // Try Russian dictionary hyphenation on Cyrillic stems of length >= 5.
        let mut hyphen_cut: Option<usize> = None;
        if hyphenation_enabled {
            if let Some(stem) = extract_hyphenatable_stem(word) {
                let stem_chars: Vec<char> = stem.chars().collect();
                for cut in russian_break_positions(stem).into_iter().rev() {
                    let mut prefix_hyphen: String = stem_chars[..cut].iter().collect();
                    prefix_hyphen.push('-');
                    let (cand_pt, _) =
                        measure_after(shaping_cache, line_state, true, &prefix_hyphen);
                    if left_pt + x_offset + cand_pt <= line_right_limit {
                        hyphen_cut = Some(cut);
                        break;
                    }
                }
            }
        }

        if let Some(cut) = hyphen_cut {
            let word_chars: Vec<char> = word.chars().collect();
            let prefix: String = word_chars[..cut].iter().collect();
            let remainder: String = word_chars[cut..].iter().collect();
            lines.push(WrappedLine {
                text: format!("{current_line} {prefix}-"),
                x_offset_pt: x_offset,
                split_by_hyphen: true,
            });
            x_offset = if is_list_item {
                24.0
            } else {
                sample_line_indent(rng, humanize)
            };
            line_right_limit = (right_limit - sample_right_raggedness(rng, humanize))
                .max(left_pt + x_offset + 40.0);
            let (_, rem_state) =
                measure_after(shaping_cache, LineMeasureState::EMPTY, false, &remainder);
            current_line = remainder;
            line_state = rem_state;
        } else {
            lines.push(WrappedLine {
                text: current_line,
                x_offset_pt: x_offset,
                split_by_hyphen: false,
            });
            x_offset = if is_list_item {
                24.0
            } else {
                sample_line_indent(rng, humanize)
            };
            line_right_limit = (right_limit - sample_right_raggedness(rng, humanize))
                .max(left_pt + x_offset + 40.0);
            let (_, word_state) =
                measure_after(shaping_cache, LineMeasureState::EMPTY, false, word);
            current_line = word.to_string();
            line_state = word_state;
        }
    }

    if !current_line.is_empty() {
        lines.push(WrappedLine {
            text: current_line,
            x_offset_pt: x_offset,
            split_by_hyphen: false,
        });
    }

    // Invariant check: recovered text must equal input text verbatim.
    let mut recovered = String::new();
    for item in &lines {
        if item.split_by_hyphen {
            if let Some(stripped) = item.text.strip_suffix('-') {
                recovered.push_str(stripped);
            } else {
                recovered.push_str(&item.text);
            }
        } else {
            recovered.push_str(&item.text);
            recovered.push(' ');
        }
    }
    if recovered.trim_end() != text {
        return Err(HandwriteError::Layout(format!(
            "Text changed during wrapping: expected `{text}`, got `{}`",
            recovered.trim_end()
        )));
    }

    Ok(lines)
}

fn hard_split_long_word<F>(word: &str, mut fits: F) -> Vec<String>
where
    F: FnMut(&str) -> bool,
{
    let chars: Vec<char> = word.chars().collect();
    let mut result = Vec::new();
    let mut start = 0;
    while start < chars.len() {
        let mut best_end = start + 1;
        for end in (start + 1)..=chars.len() {
            let chunk: String = chars[start..end].iter().collect();
            let probe = if end < chars.len() {
                format!("{chunk}-")
            } else {
                chunk
            };
            if fits(&probe) {
                best_end = end;
            } else {
                break;
            }
        }
        result.push(chars[start..best_end].iter().collect());
        start = best_end;
    }
    result
}
