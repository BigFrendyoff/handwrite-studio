use serde::{Deserialize, Serialize};
use ttf_parser::{Face, Tag};

use crate::error::{HandwriteError, HandwriteResult};

/// Target visible lowercase `'о'` height (in pt) on standard squared paper.
pub const GRID_TARGET_O_HEIGHT_PT: f32 = 10.0;

/// Target visible lowercase `'о'` height (in pt) on Huawei ruled paper.
pub const RULED_TARGET_O_HEIGHT_PT: f32 = 32.0;

const CYRILLIC_UPPER: &str = "АБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ";
const CYRILLIC_LOWER: &str = "абвгдежзийклмнопрстуфхцчшщъыьэюя";
const DIGITS: &str = "0123456789";
const ESSENTIAL_PUNCTUATION: &str = ".,:;!?-–—()\"'«»/%№°+";

/// Safe substitution rule applied when a font lacks a specific code point.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct CharReplacement {
    pub source: String,
    pub replacement: String,
    pub reason: String,
}

/// Diagnostic report produced by inspecting an `OTF` or `TTF` font file.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct FontReport {
    pub family_name: String,
    pub postscript_name: String,
    pub units_per_em: u16,
    pub has_full_cyrillic: bool,
    pub has_yo: bool,
    pub has_digits: bool,
    pub has_liga: bool,
    pub has_calt: bool,
    pub has_salt: bool,
    pub missing_chars: Vec<String>,
    pub replacements: Vec<CharReplacement>,
    pub lowercase_o_height_em: Option<f32>,
    pub recommended_grid_body_size_pt: f32,
    pub recommended_ruled_body_size_pt: f32,
}

/// Inspect an `OTF`/`TTF` binary and return its glyph coverage, OpenType features,
/// safe character replacements, and recommended body sizes calibrated by lowercase `'о'`.
pub fn inspect_font_bytes(font_bytes: &[u8]) -> HandwriteResult<FontReport> {
    let face = Face::parse(font_bytes, 0)
        .map_err(|err| HandwriteError::FontParse(format!("Invalid OTF/TTF font: {err}")))?;

    let family_name = extract_name(&face, ttf_parser::name_id::FAMILY)
        .or_else(|| extract_name(&face, ttf_parser::name_id::FULL_NAME))
        .unwrap_or_else(|| "Unknown Font".to_string());
    let postscript_name = extract_name(&face, ttf_parser::name_id::POST_SCRIPT_NAME)
        .unwrap_or_else(|| family_name.replace(' ', ""));
    let units_per_em = face.units_per_em();

    let has_char = |ch: char| face.glyph_index(ch).map(|gid| gid.0 != 0).unwrap_or(false);

    let has_upper = CYRILLIC_UPPER.chars().all(has_char);
    let has_lower = CYRILLIC_LOWER.chars().all(has_char);
    let has_yo = has_char('Ё') && has_char('ё');
    let has_full_cyrillic = has_upper && has_lower && has_yo;
    let has_digits = DIGITS.chars().all(has_char);

    let mut missing_chars = Vec::new();
    for ch in CYRILLIC_UPPER
        .chars()
        .chain(std::iter::once('Ё'))
        .chain(CYRILLIC_LOWER.chars())
        .chain(std::iter::once('ё'))
        .chain(DIGITS.chars())
        .chain(ESSENTIAL_PUNCTUATION.chars())
    {
        if !has_char(ch) {
            missing_chars.push(ch.to_string());
        }
    }

    let replacements = build_replacements(&face);

    let has_liga = has_gsub_feature(&face, Tag::from_bytes(b"liga"));
    let has_calt = has_gsub_feature(&face, Tag::from_bytes(b"calt"));
    let has_salt = has_gsub_feature(&face, Tag::from_bytes(b"salt"));

    let lowercase_o_height_em = measure_lowercase_o_height_em(&face);
    let recommended_grid_body_size_pt =
        recommended_body_size_for_o_height(lowercase_o_height_em, GRID_TARGET_O_HEIGHT_PT, 27.0);
    let recommended_ruled_body_size_pt =
        recommended_body_size_for_o_height(lowercase_o_height_em, RULED_TARGET_O_HEIGHT_PT, 86.0);

    Ok(FontReport {
        family_name,
        postscript_name,
        units_per_em,
        has_full_cyrillic,
        has_yo,
        has_digits,
        has_liga,
        has_calt,
        has_salt,
        missing_chars,
        replacements,
        lowercase_o_height_em,
        recommended_grid_body_size_pt,
        recommended_ruled_body_size_pt,
    })
}

/// Compute the recommended body font size (in pt) so that the visible height of lowercase `'о'`
/// matches `target_o_height_pt`.
pub fn recommended_body_size_for_o_height(
    lowercase_o_height_em: Option<f32>,
    target_o_height_pt: f32,
    fallback_pt: f32,
) -> f32 {
    match lowercase_o_height_em {
        Some(ratio) if ratio > 0.01 => {
            let raw = target_o_height_pt / ratio;
            (raw * 2.0).round() / 2.0
        }
        _ => fallback_pt,
    }
}

/// Apply safe text substitutions for characters missing from the active font (plus optional dash normalization).
pub fn apply_replacements(
    text: &str,
    replacements: &[CharReplacement],
    replace_dashes_with_hyphen: bool,
) -> String {
    let mut output = String::with_capacity(text.len());
    for ch in text.chars() {
        if replace_dashes_with_hyphen && matches!(ch, '\u{2010}' | '\u{2011}' | '\u{2013}' | '\u{2014}') {
            output.push('-');
            continue;
        }
        if matches!(ch, '\u{00A0}' | '\u{2009}' | '\u{202F}') {
            output.push(' ');
            continue;
        }
        if let Some(rule) = replacements
            .iter()
            .find(|rule| rule.source.chars().count() == 1 && rule.source.starts_with(ch))
        {
            output.push_str(&rule.replacement);
        } else {
            output.push(ch);
        }
    }
    output
}

fn measure_lowercase_o_height_em(face: &Face<'_>) -> Option<f32> {
    let upem = f32::from(face.units_per_em());
    if upem <= 0.0 {
        return None;
    }
    for probe in ['о', 'o'] {
        if let Some(gid) = face.glyph_index(probe) {
            if gid.0 != 0 {
                if let Some(bbox) = face.glyph_bounding_box(gid) {
                    let h = f32::from(bbox.y_max - bbox.y_min);
                    if h > 0.0 {
                        return Some(h / upem);
                    }
                }
            }
        }
    }
    face.x_height().map(|xh| f32::from(xh) / upem)
}

fn build_replacements(face: &Face<'_>) -> Vec<CharReplacement> {
    let has = |ch: char| face.glyph_index(ch).map(|gid| gid.0 != 0).unwrap_or(false);
    let candidates: &[(char, &str, &str)] = &[
        ('\u{2014}', "-", "длинное тире заменено на дефис"),
        ('\u{2013}', "-", "короткое тире заменено на дефис"),
        ('\u{2010}', "-", "типографский дефис заменен на обычный"),
        ('\u{2011}', "-", "неразрывный дефис заменен на обычный"),
        ('\u{2212}', "-", "математический минус заменен на дефис"),
        ('«', "\"", "кавычка-елочка заменена на прямую кавычку"),
        ('»', "\"", "кавычка-елочка заменена на прямую кавычку"),
        ('„', "\"", "нижняя кавычка заменена на прямую кавычку"),
        ('“', "\"", "верхняя кавычка заменена на прямую кавычку"),
        ('”', "\"", "верхняя кавычка заменена на прямую кавычку"),
        ('…', "...", "многоточие заменено на три точки"),
        ('№', "No", "знак номера заменен на No"),
        ('°', " град.", "знак градуса заменен словом"),
        ('±', "+/-", "знак плюс-минус заменен на +/-"),
        ('×', "x", "знак умножения заменен на x"),
        ('Ё', "Е", "отсутствует Ё, заменено на Е"),
        ('ё', "е", "отсутствует ё, заменено на е"),
    ];

    let mut rules = Vec::new();
    for &(src, fallback, reason) in candidates {
        if !has(src) {
            let safe_fallback = if fallback.chars().all(has) {
                fallback.to_string()
            } else if fallback == "\"" && has('\'') {
                "'".to_string()
            } else if fallback == "No" && has('N') {
                "N".to_string()
            } else if fallback == "x" && has('х') {
                "х".to_string()
            } else {
                fallback.to_string()
            };
            rules.push(CharReplacement {
                source: src.to_string(),
                replacement: safe_fallback,
                reason: reason.to_string(),
            });
        }
    }
    rules
}

fn has_gsub_feature(face: &Face<'_>, tag: Tag) -> bool {
    let Some(gsub) = face.tables().gsub else {
        return false;
    };
    gsub.features
        .into_iter()
        .any(|feature| feature.tag == tag)
}

fn extract_name(face: &Face<'_>, name_id: u16) -> Option<String> {
    let mut fallback = None;
    for name in face.names() {
        if name.name_id != name_id {
            continue;
        }
        if let Some(decoded) = name.to_string() {
            let trimmed = decoded.trim();
            if trimmed.is_empty() {
                continue;
            }
            if name.is_unicode() {
                return Some(trimmed.to_string());
            }
            if fallback.is_none() {
                fallback = Some(trimmed.to_string());
            }
        }
    }
    fallback
}
