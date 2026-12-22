use std::collections::HashMap;

use rayon::prelude::*;
use rustybuzz::{Face as BuzzFace, Feature, UnicodeBuffer};
use ttf_parser::{Face as TtfFace, GlyphId, Rect as TtfRect, Tag};

use crate::parallel::compute_pool;

const MAX_SHAPING_CACHE_WORDS: usize = 16_384;

/// A single shaped glyph in horizontal line coordinates (in pt, relative to run start).
#[derive(Debug, Clone, PartialEq)]
pub struct ShapedGlyph {
    pub glyph_id: u16,
    /// Byte offset inside the shaped run text.
    pub cluster: u32,
    /// Original Unicode text mapped to this glyph (used for PDF `ToUnicode` and text recovery).
    pub text: String,
    /// Horizontal pen position (pt) before applying `x_offset`.
    pub x_pos_pt: f32,
    /// X/Y glyph placement offsets from GPOS (pt, Y-down screen coordinates).
    pub x_offset_pt: f32,
    pub y_offset_pt: f32,
    /// Horizontal advance (pt).
    pub x_advance_pt: f32,
    /// Word index inside the line (used for consistent per-word slant/salt/opacity).
    pub word_index: usize,
    /// `true` when `calt` altered this glyph or its neighbor so extra letter spacing must be avoided.
    pub is_calt_joined: bool,
    /// `true` for whitespace glyphs.
    pub is_whitespace: bool,
}

/// Complete shaped representation of a single line.
#[derive(Debug, Clone)]
pub struct ShapedRun {
    pub glyphs: Vec<ShapedGlyph>,
    pub advance_width_pt: f32,
    pub ink_min_x_pt: f32,
    pub ink_max_x_pt: f32,
    pub ink_ascent_pt: f32,
    pub ink_descent_pt: f32,
}

/// Measured ink bounds for a line of text at a given size (in pt, Y-up ascent / Y-down descent).
#[derive(Debug, Clone, Copy, Default)]
pub struct InkBounds {
    pub min_x_pt: f32,
    pub max_x_pt: f32,
    pub ascent_pt: f32,
    pub descent_pt: f32,
    pub advance_pt: f32,
}

impl InkBounds {
    pub fn ink_width_pt(self) -> f32 {
        (self.max_x_pt - self.min_x_pt).max(0.0)
    }

    /// Right-most extent relative to the line's origin `x = 0`, matching `rightEdge` in `layout-handwritten-pdf.cjs`.
    pub fn right_extent_pt(self) -> f32 {
        self.max_x_pt.max(self.advance_pt)
    }
}

/// Unscaled (font-unit) ink metrics for a single shaped word or whitespace segment.
#[derive(Debug, Clone, Copy)]
pub struct SegmentMetrics {
    pub advance_units: f32,
    pub min_x_units: f32,
    pub max_x_units: f32,
    pub ascent_units: f32,
    pub descent_units: f32,
}

impl Default for SegmentMetrics {
    fn default() -> Self {
        Self {
            advance_units: 0.0,
            min_x_units: f32::INFINITY,
            max_x_units: f32::NEG_INFINITY,
            ascent_units: 0.0,
            descent_units: 0.0,
        }
    }
}

#[derive(Debug, Clone)]
struct CachedShapedGlyph {
    glyph_id: u16,
    cluster: u32,
    text: String,
    x_offset_units: f32,
    y_offset_units: f32,
    x_advance_units: f32,
    is_calt_joined: bool,
}

#[derive(Debug, Clone)]
struct CachedShapedSegment {
    glyphs: Vec<CachedShapedGlyph>,
    metrics: SegmentMetrics,
}

#[derive(Debug, Clone, Copy)]
enum BboxSlot {
    Unknown,
    Empty,
    Rect(TtfRect),
}

/// Reusable per-font cache of glyph bounding boxes and unscaled (font-unit) word shaping/metrics.
/// Because all cached values are stored in font units, they remain valid across font size,
/// margin, spacing, seed, and document edits until the active font itself changes.
#[derive(Debug)]
pub struct FontShapingCache {
    pub font_has_calt: bool,
    bbox_slots: Vec<BboxSlot>,
    space_metrics: Option<SegmentMetrics>,
    measure_cache: HashMap<String, [Option<SegmentMetrics>; 4]>,
    shape_cache: HashMap<String, [Option<CachedShapedSegment>; 4]>,
}

impl FontShapingCache {
    pub fn new(font_has_calt: bool) -> Self {
        Self {
            font_has_calt,
            bbox_slots: Vec::new(),
            space_metrics: None,
            measure_cache: HashMap::new(),
            shape_cache: HashMap::new(),
        }
    }

    pub fn clear(&mut self, font_has_calt: bool) {
        self.font_has_calt = font_has_calt;
        self.bbox_slots.clear();
        self.space_metrics = None;
        self.measure_cache.clear();
        self.shape_cache.clear();
    }

    #[inline]
    fn salt_slot(salt_variant: Option<u32>) -> usize {
        match salt_variant {
            None => 0,
            Some(v) => 1 + (v as usize % 3),
        }
    }

    #[inline]
    fn glyph_bbox(&mut self, ttf_face: &TtfFace<'_>, glyph_id: u16) -> Option<TtfRect> {
        let idx = glyph_id as usize;
        if idx >= self.bbox_slots.len() {
            let new_len = (ttf_face.number_of_glyphs() as usize).max(idx + 1);
            self.bbox_slots.resize(new_len, BboxSlot::Unknown);
        }
        match self.bbox_slots[idx] {
            BboxSlot::Unknown => {
                let rect = ttf_face.glyph_bounding_box(GlyphId(glyph_id));
                self.bbox_slots[idx] = match rect {
                    Some(r) => BboxSlot::Rect(r),
                    None => BboxSlot::Empty,
                };
                rect
            }
            BboxSlot::Empty => None,
            BboxSlot::Rect(r) => Some(r),
        }
    }

    fn compute_metrics_units(
        &mut self,
        ttf_face: &TtfFace<'_>,
        raw_glyphs: &[RawShapedGlyph],
    ) -> SegmentMetrics {
        let mut pen_x = 0.0_f32;
        let mut min_x = f32::INFINITY;
        let mut max_x = f32::NEG_INFINITY;
        let mut max_ascent = 0.0_f32;
        let mut max_descent = 0.0_f32;

        for raw in raw_glyphs {
            let x_advance = raw.x_advance as f32;
            let x_offset = raw.x_offset as f32;
            let y_offset = -(raw.y_offset as f32);

            if let Some(bbox) = self.glyph_bbox(ttf_face, raw.glyph_id) {
                let gx0 = pen_x + x_offset + f32::from(bbox.x_min);
                let gx1 = pen_x + x_offset + f32::from(bbox.x_max);
                let ascent = f32::from(bbox.y_max) - y_offset;
                let descent = (-f32::from(bbox.y_min)) + y_offset;
                min_x = min_x.min(gx0);
                max_x = max_x.max(gx1);
                max_ascent = max_ascent.max(ascent);
                max_descent = max_descent.max(descent);
            }
            pen_x += x_advance;
        }

        SegmentMetrics {
            advance_units: pen_x,
            min_x_units: min_x,
            max_x_units: max_x,
            ascent_units: max_ascent,
            descent_units: max_descent,
        }
    }

    /// Measure a single ASCII space `" "` in unscaled font units (cached after first call).
    #[inline]
    pub fn measure_space(
        &mut self,
        buzz_face: &BuzzFace<'_>,
        ttf_face: &TtfFace<'_>,
    ) -> SegmentMetrics {
        if let Some(m) = self.space_metrics {
            return m;
        }
        let m = self.measure_segment_units(buzz_face, ttf_face, " ", None);
        self.space_metrics = Some(m);
        m
    }

    /// Measure a single non-empty segment (word or spaces) in unscaled font units.
    /// Does NOT run the secondary `calt=0` pass or allocate cluster strings.
    pub fn measure_segment_units(
        &mut self,
        buzz_face: &BuzzFace<'_>,
        ttf_face: &TtfFace<'_>,
        segment: &str,
        salt_variant: Option<u32>,
    ) -> SegmentMetrics {
        if segment == " " && salt_variant.is_none() {
            if let Some(m) = self.space_metrics {
                return m;
            }
        }
        let slot = Self::salt_slot(salt_variant);
        if let Some(cached) = self.measure_cache.get(segment).and_then(|arr| arr[slot]) {
            return cached;
        }

        let raw = shape_segment_with_salt(buzz_face, segment, true, salt_variant);
        let metrics = self.compute_metrics_units(ttf_face, &raw);

        if segment == " " && salt_variant.is_none() {
            self.space_metrics = Some(metrics);
        } else {
            if self.measure_cache.len() >= MAX_SHAPING_CACHE_WORDS {
                self.measure_cache.clear();
            }
            let entry = self
                .measure_cache
                .entry(segment.to_string())
                .or_insert([None; 4]);
            entry[slot] = Some(metrics);
        }
        metrics
    }

    fn shape_segment_full(
        &mut self,
        buzz_face: &BuzzFace<'_>,
        ttf_face: &TtfFace<'_>,
        segment: &str,
        is_spaces: bool,
        salt_variant: Option<u32>,
    ) -> &CachedShapedSegment {
        let slot = Self::salt_slot(salt_variant);
        let has_entry = self
            .shape_cache
            .get(segment)
            .and_then(|arr| arr[slot].as_ref())
            .is_some();

        if !has_entry {
            let shaped_with_calt = shape_segment_with_salt(buzz_face, segment, true, salt_variant);

            // Detect `calt`-joined glyphs by comparing against `calt=0` only when the font has `calt`.
            let calt_changed_flags =
                if self.font_has_calt && !is_spaces && segment.chars().count() > 1 {
                    let shaped_no_calt =
                        shape_segment_with_salt(buzz_face, segment, false, salt_variant);
                    compute_calt_join_flags(&shaped_with_calt, &shaped_no_calt)
                } else {
                    vec![false; shaped_with_calt.len()]
                };

            let metrics = self.compute_metrics_units(ttf_face, &shaped_with_calt);
            let cluster_texts = extract_cluster_texts(segment, &shaped_with_calt);

            let glyphs = shaped_with_calt
                .into_iter()
                .zip(calt_changed_flags)
                .zip(cluster_texts)
                .map(|((raw, is_calt_joined), text)| CachedShapedGlyph {
                    glyph_id: raw.glyph_id,
                    cluster: raw.cluster,
                    text,
                    x_offset_units: raw.x_offset as f32,
                    y_offset_units: -(raw.y_offset as f32),
                    x_advance_units: raw.x_advance as f32,
                    is_calt_joined,
                })
                .collect();

            if segment == " " && salt_variant.is_none() {
                self.space_metrics = Some(metrics);
            } else {
                if self.measure_cache.len() >= MAX_SHAPING_CACHE_WORDS {
                    self.measure_cache.clear();
                }
                let m_entry = self
                    .measure_cache
                    .entry(segment.to_string())
                    .or_insert([None; 4]);
                m_entry[slot] = Some(metrics);
            }

            if self.shape_cache.len() >= MAX_SHAPING_CACHE_WORDS {
                self.shape_cache.clear();
            }
            let s_entry = self
                .shape_cache
                .entry(segment.to_string())
                .or_insert_with(|| [None, None, None, None]);
            s_entry[slot] = Some(CachedShapedSegment { glyphs, metrics });
        }

        self.shape_cache
            .get(segment)
            .and_then(|arr| arr[slot].as_ref())
            .expect("CachedShapedSegment just inserted")
    }

    /// Pre-shape all missing unique words (and their `salt` variants when applicable) in parallel
    /// across `compute_pool()`, populating both `measure_cache` and `shape_cache` so subsequent
    /// wrapping and pagination hit the cache with bit-for-bit identical results.
    pub fn prewarm_words_parallel(
        &mut self,
        font_bytes: &[u8],
        words: &[String],
        use_salt: bool,
        font_has_salt: bool,
    ) {
        if words.is_empty() {
            return;
        }

        let mut missing: Vec<(&str, Option<u32>)> = Vec::new();
        for word in words {
            if word.is_empty() || word == " " {
                continue;
            }
            if use_salt && font_has_salt && has_cyrillic(word) {
                for variant in 0..3_u32 {
                    let slot = Self::salt_slot(Some(variant));
                    let cached = self
                        .shape_cache
                        .get(word.as_str())
                        .and_then(|arr| arr[slot].as_ref())
                        .is_some();
                    if !cached {
                        missing.push((word.as_str(), Some(variant)));
                    }
                }
            } else {
                let slot = Self::salt_slot(None);
                let cached = self
                    .shape_cache
                    .get(word.as_str())
                    .and_then(|arr| arr[slot].as_ref())
                    .is_some();
                if !cached {
                    missing.push((word.as_str(), None));
                }
            }
        }

        // Skip thread-pool dispatch overhead for tiny incremental edits.
        if missing.len() < 32 {
            return;
        }

        let font_has_calt = self.font_has_calt;
        let shaped: Vec<(String, Option<u32>, CachedShapedSegment)> = compute_pool().install(|| {
            missing
                .par_iter()
                .map_init(
                    || {
                        (
                            BuzzFace::from_slice(font_bytes, 0),
                            TtfFace::parse(font_bytes, 0).ok(),
                        )
                    },
                    |(buzz_opt, ttf_opt), &(segment, salt_variant)| {
                        let (Some(buzz_face), Some(ttf_face)) = (buzz_opt.as_ref(), ttf_opt.as_ref())
                        else {
                            return None;
                        };
                        let shaped_with_calt =
                            shape_segment_with_salt(buzz_face, segment, true, salt_variant);
                        let calt_changed_flags =
                            if font_has_calt && segment.chars().count() > 1 {
                                let shaped_no_calt = shape_segment_with_salt(
                                    buzz_face,
                                    segment,
                                    false,
                                    salt_variant,
                                );
                                compute_calt_join_flags(&shaped_with_calt, &shaped_no_calt)
                            } else {
                                vec![false; shaped_with_calt.len()]
                            };
                        let metrics =
                            compute_metrics_units_stateless(ttf_face, &shaped_with_calt);
                        let cluster_texts = extract_cluster_texts(segment, &shaped_with_calt);
                        let glyphs = shaped_with_calt
                            .into_iter()
                            .zip(calt_changed_flags)
                            .zip(cluster_texts)
                            .map(|((raw, is_calt_joined), text)| CachedShapedGlyph {
                                glyph_id: raw.glyph_id,
                                cluster: raw.cluster,
                                text,
                                x_offset_units: raw.x_offset as f32,
                                y_offset_units: -(raw.y_offset as f32),
                                x_advance_units: raw.x_advance as f32,
                                is_calt_joined,
                            })
                            .collect();
                        Some((
                            segment.to_string(),
                            salt_variant,
                            CachedShapedSegment { glyphs, metrics },
                        ))
                    },
                )
                .flatten()
                .collect()
        });

        for (segment, salt_variant, entry_val) in shaped {
            let slot = Self::salt_slot(salt_variant);
            let metrics = entry_val.metrics;

            if self.measure_cache.len() >= MAX_SHAPING_CACHE_WORDS
                && !self.measure_cache.contains_key(&segment)
            {
                self.measure_cache.clear();
            }
            let m_entry = self
                .measure_cache
                .entry(segment.clone())
                .or_insert([None; 4]);
            m_entry[slot] = Some(metrics);

            if self.shape_cache.len() >= MAX_SHAPING_CACHE_WORDS
                && !self.shape_cache.contains_key(&segment)
            {
                self.shape_cache.clear();
            }
            let s_entry = self
                .shape_cache
                .entry(segment)
                .or_insert_with(|| [None, None, None, None]);
            s_entry[slot] = Some(entry_val);
        }
    }
}

fn compute_metrics_units_stateless(
    ttf_face: &TtfFace<'_>,
    raw_glyphs: &[RawShapedGlyph],
) -> SegmentMetrics {
    let mut pen_x = 0.0_f32;
    let mut min_x = f32::INFINITY;
    let mut max_x = f32::NEG_INFINITY;
    let mut max_ascent = 0.0_f32;
    let mut max_descent = 0.0_f32;

    for raw in raw_glyphs {
        let x_advance = raw.x_advance as f32;
        let x_offset = raw.x_offset as f32;
        let y_offset = -(raw.y_offset as f32);

        if let Some(bbox) = ttf_face.glyph_bounding_box(GlyphId(raw.glyph_id)) {
            let gx0 = pen_x + x_offset + f32::from(bbox.x_min);
            let gx1 = pen_x + x_offset + f32::from(bbox.x_max);
            let ascent = f32::from(bbox.y_max) - y_offset;
            let descent = (-f32::from(bbox.y_min)) + y_offset;
            min_x = min_x.min(gx0);
            max_x = max_x.max(gx1);
            max_ascent = max_ascent.max(ascent);
            max_descent = max_descent.max(descent);
        }
        pen_x += x_advance;
    }

    SegmentMetrics {
        advance_units: pen_x,
        min_x_units: min_x,
        max_x_units: max_x,
        ascent_units: max_ascent,
        descent_units: max_descent,
    }
}

/// Advance the deterministic per-word OpenType `salt` selector (`0/1/2`), matching
/// `setLetterForms` in `tools/layout-handwritten-pdf.cjs`.
#[inline]
pub fn next_salt_variant(
    segment: &str,
    is_spaces: bool,
    use_salt: bool,
    font_has_salt: bool,
    previous_salt: u32,
) -> (Option<u32>, u32) {
    if use_salt && font_has_salt && !is_spaces && has_cyrillic(segment) {
        let hash = js_word_hash(segment);
        let variant = hash.wrapping_add(previous_salt) % 3;
        (Some(variant), (variant + 1) % 3)
    } else {
        (None, previous_salt)
    }
}

/// Shape a full line using `rustybuzz` (`liga`, `calt`, and optional per-word `salt` 0/1/2 alternation
/// matching `setLetterForms` in `tools/layout-handwritten-pdf.cjs`).
pub fn shape_line(
    buzz_face: &BuzzFace<'_>,
    ttf_face: &TtfFace<'_>,
    line: &str,
    font_size_pt: f32,
    use_salt: bool,
    font_has_salt: bool,
) -> ShapedRun {
    let mut cache = FontShapingCache::new(true);
    shape_line_cached(
        buzz_face,
        ttf_face,
        &mut cache,
        line,
        font_size_pt,
        use_salt,
        font_has_salt,
    )
}

/// Shape a full line using a reusable `FontShapingCache`.
pub fn shape_line_cached(
    buzz_face: &BuzzFace<'_>,
    ttf_face: &TtfFace<'_>,
    cache: &mut FontShapingCache,
    line: &str,
    font_size_pt: f32,
    use_salt: bool,
    font_has_salt: bool,
) -> ShapedRun {
    let upem = f32::from(ttf_face.units_per_em()).max(1.0);
    let scale = font_size_pt / upem;

    let mut glyphs = Vec::new();
    let mut pen_x_units = 0.0_f32;
    let mut min_x_units = f32::INFINITY;
    let mut max_x_units = f32::NEG_INFINITY;
    let mut max_ascent_units = 0.0_f32;
    let mut max_descent_units = 0.0_f32;

    let mut previous_salt = 0_u32;
    let mut word_index = 0_usize;

    for (segment, is_spaces) in split_by_spaces(line) {
        if segment.is_empty() {
            continue;
        }
        let (salt_variant, next_salt) =
            next_salt_variant(segment, is_spaces, use_salt, font_has_salt, previous_salt);
        previous_salt = next_salt;

        let cached =
            cache.shape_segment_full(buzz_face, ttf_face, segment, is_spaces, salt_variant);

        if cached.metrics.min_x_units.is_finite() {
            min_x_units = min_x_units.min(pen_x_units + cached.metrics.min_x_units);
            max_x_units = max_x_units.max(pen_x_units + cached.metrics.max_x_units);
            max_ascent_units = max_ascent_units.max(cached.metrics.ascent_units);
            max_descent_units = max_descent_units.max(cached.metrics.descent_units);
        }

        let mut local_pen_units = pen_x_units;
        for g in &cached.glyphs {
            glyphs.push(ShapedGlyph {
                glyph_id: g.glyph_id,
                cluster: g.cluster,
                text: g.text.clone(),
                x_pos_pt: local_pen_units * scale,
                x_offset_pt: g.x_offset_units * scale,
                y_offset_pt: g.y_offset_units * scale,
                x_advance_pt: g.x_advance_units * scale,
                word_index,
                is_calt_joined: g.is_calt_joined,
                is_whitespace: is_spaces,
            });
            local_pen_units += g.x_advance_units;
        }
        pen_x_units += cached.metrics.advance_units;

        if !is_spaces {
            word_index += 1;
        }
    }

    let advance_pt = pen_x_units * scale;
    let (min_x_pt, max_x_pt) = if min_x_units.is_finite() {
        (min_x_units * scale, max_x_units * scale)
    } else {
        (0.0, advance_pt)
    };

    ShapedRun {
        glyphs,
        advance_width_pt: advance_pt,
        ink_min_x_pt: min_x_pt,
        ink_max_x_pt: max_x_pt,
        ink_ascent_pt: max_ascent_units * scale,
        ink_descent_pt: max_descent_units * scale,
    }
}

/// Measure ink bounding box of `text` at `font_size_pt` (lightweight pass without `calt=0`
/// comparison or cluster string extraction).
pub fn measure_text_ink_bounds(
    buzz_face: &BuzzFace<'_>,
    ttf_face: &TtfFace<'_>,
    text: &str,
    font_size_pt: f32,
    use_salt: bool,
    font_has_salt: bool,
) -> InkBounds {
    let mut cache = FontShapingCache::new(false);
    measure_text_ink_bounds_cached(
        buzz_face,
        ttf_face,
        &mut cache,
        text,
        font_size_pt,
        use_salt,
        font_has_salt,
    )
}

/// Measure ink bounding box of `text` at `font_size_pt` using a reusable `FontShapingCache`.
pub fn measure_text_ink_bounds_cached(
    buzz_face: &BuzzFace<'_>,
    ttf_face: &TtfFace<'_>,
    cache: &mut FontShapingCache,
    text: &str,
    font_size_pt: f32,
    use_salt: bool,
    font_has_salt: bool,
) -> InkBounds {
    let upem = f32::from(ttf_face.units_per_em()).max(1.0);
    let scale = font_size_pt / upem;

    let mut pen_x_units = 0.0_f32;
    let mut min_x_units = f32::INFINITY;
    let mut max_x_units = f32::NEG_INFINITY;
    let mut max_ascent_units = 0.0_f32;
    let mut max_descent_units = 0.0_f32;
    let mut previous_salt = 0_u32;

    for (segment, is_spaces) in split_by_spaces(text) {
        if segment.is_empty() {
            continue;
        }
        let (salt_variant, next_salt) =
            next_salt_variant(segment, is_spaces, use_salt, font_has_salt, previous_salt);
        previous_salt = next_salt;

        let metrics = cache.measure_segment_units(buzz_face, ttf_face, segment, salt_variant);
        if metrics.min_x_units.is_finite() {
            min_x_units = min_x_units.min(pen_x_units + metrics.min_x_units);
            max_x_units = max_x_units.max(pen_x_units + metrics.max_x_units);
            max_ascent_units = max_ascent_units.max(metrics.ascent_units);
            max_descent_units = max_descent_units.max(metrics.descent_units);
        }
        pen_x_units += metrics.advance_units;
    }

    let advance_pt = pen_x_units * scale;
    let (min_x_pt, max_x_pt) = if min_x_units.is_finite() {
        (min_x_units * scale, max_x_units * scale)
    } else {
        (0.0, advance_pt)
    };

    InkBounds {
        min_x_pt,
        max_x_pt,
        ascent_pt: max_ascent_units * scale,
        descent_pt: max_descent_units * scale,
        advance_pt,
    }
}

#[derive(Debug, Clone, Copy)]
struct RawShapedGlyph {
    glyph_id: u16,
    cluster: u32,
    x_advance: i32,
    x_offset: i32,
    y_offset: i32,
}

fn shape_segment_with_salt(
    buzz_face: &BuzzFace<'_>,
    segment: &str,
    enable_calt: bool,
    salt_variant: Option<u32>,
) -> Vec<RawShapedGlyph> {
    let calt_val = u32::from(enable_calt);
    let liga = Feature::new(Tag::from_bytes(b"liga"), 1, ..);
    let calt = Feature::new(Tag::from_bytes(b"calt"), calt_val, ..);
    if let Some(variant) = salt_variant {
        let features = [liga, calt, Feature::new(Tag::from_bytes(b"salt"), variant, ..)];
        shape_segment(buzz_face, segment, &features)
    } else {
        let features = [liga, calt];
        shape_segment(buzz_face, segment, &features)
    }
}

fn shape_segment(
    buzz_face: &BuzzFace<'_>,
    segment: &str,
    features: &[Feature],
) -> Vec<RawShapedGlyph> {
    let mut buffer = UnicodeBuffer::new();
    buffer.push_str(segment);
    buffer.guess_segment_properties();
    let output = rustybuzz::shape(buzz_face, features, buffer);
    let infos = output.glyph_infos();
    let positions = output.glyph_positions();
    infos
        .iter()
        .zip(positions.iter())
        .map(|(info, pos)| RawShapedGlyph {
            glyph_id: info.glyph_id as u16,
            cluster: info.cluster,
            x_advance: pos.x_advance,
            x_offset: pos.x_offset,
            y_offset: pos.y_offset,
        })
        .collect()
}

fn compute_calt_join_flags(with_calt: &[RawShapedGlyph], without_calt: &[RawShapedGlyph]) -> Vec<bool> {
    let mut flags = vec![false; with_calt.len()];
    if with_calt.len() != without_calt.len() {
        // Length changed due to contextual substitution — protect the entire word.
        flags.fill(true);
        return flags;
    }
    for i in 0..with_calt.len() {
        if with_calt[i].glyph_id != without_calt[i].glyph_id
            || with_calt[i].x_advance != without_calt[i].x_advance
            || with_calt[i].x_offset != without_calt[i].x_offset
        {
            flags[i] = true;
            if i > 0 {
                flags[i - 1] = true;
            }
        }
    }
    flags
}

fn extract_cluster_texts(segment: &str, glyphs: &[RawShapedGlyph]) -> Vec<String> {
    let len = segment.len();
    let mut result = Vec::with_capacity(glyphs.len());
    for (idx, glyph) in glyphs.iter().enumerate() {
        let start = (glyph.cluster as usize).min(len);
        // Find the next distinct cluster boundary (handles multi-glyph expansions of one cluster).
        let mut end = len;
        for next in &glyphs[idx + 1..] {
            let next_start = (next.cluster as usize).min(len);
            if next_start > start {
                end = next_start;
                break;
            }
        }
        // Only emit text on the first glyph of a shared cluster.
        let is_repeat_cluster = idx > 0 && glyphs[idx - 1].cluster == glyph.cluster;
        if is_repeat_cluster || start >= end || !segment.is_char_boundary(start) || !segment.is_char_boundary(end) {
            result.push(String::new());
        } else {
            result.push(segment[start..end].to_string());
        }
    }
    result
}

/// Split a line into alternating `(text, is_spaces)` chunks, matching JS `line.split(/( +)/)`.
fn split_by_spaces(line: &str) -> Vec<(&str, bool)> {
    let mut parts = Vec::new();
    let mut start = 0;
    let mut in_spaces: Option<bool> = None;
    for (idx, ch) in line.char_indices() {
        let is_space = ch == ' ';
        if let Some(prev) = in_spaces {
            if prev != is_space {
                parts.push((&line[start..idx], prev));
                start = idx;
                in_spaces = Some(is_space);
            }
        } else {
            in_spaces = Some(is_space);
        }
    }
    if let Some(prev) = in_spaces {
        parts.push((&line[start..], prev));
    }
    parts
}

fn has_cyrillic(text: &str) -> bool {
    text.chars()
        .any(|ch| ('а'..='я').contains(&ch) || ('А'..='Я').contains(&ch) || ch == 'ё' || ch == 'Ё')
}

/// Exact match of `layout-handwritten-pdf.cjs`:
/// `hash = (Math.imul(hash, 31) + letter.charCodeAt(0)) >>> 0`
fn js_word_hash(word: &str) -> u32 {
    let mut hash = 0_u32;
    for unit in word.encode_utf16() {
        hash = hash.wrapping_mul(31).wrapping_add(u32::from(unit));
    }
    hash
}
