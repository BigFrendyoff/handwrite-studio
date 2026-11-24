use std::sync::OnceLock;

use hyphenation::{Hyphenator, Language, Load, Standard};

static RUSSIAN_DICT: OnceLock<Standard> = OnceLock::new();

fn russian_dictionary() -> &'static Standard {
    RUSSIAN_DICT.get_or_init(|| {
        Standard::from_embedded(Language::Russian)
            .expect("Embedded Russian hyphenation dictionary must be available")
    })
}

/// Return valid character-index break positions for a Cyrillic word, combining the
/// embedded TeX/Liang Russian hyphenation dictionary with the project's safety filters:
/// - at least 2 letters before and after the break (`cut in 2..=len-2`);
/// - at least one vowel in both halves;
/// - never break immediately before `й`, `ь`, `ъ`, or `ы`;
/// - never break between a consonant and a following vowel.
pub fn russian_break_positions(word: &str) -> Vec<usize> {
    let lower = word.to_lowercase();
    let chars: Vec<char> = lower.chars().collect();
    if chars.len() < 4 {
        return Vec::new();
    }

    let dict = russian_dictionary();
    let opportunities = dict.hyphenate(&lower).breaks;

    let mut cuts = Vec::new();
    for byte_idx in opportunities {
        if !lower.is_char_boundary(byte_idx) {
            continue;
        }
        let char_idx = lower[..byte_idx].chars().count();
        if char_idx < 2 || char_idx > chars.len() - 2 {
            continue;
        }
        let start = &chars[..char_idx];
        let end = &chars[char_idx..];

        if !start.iter().copied().any(is_vowel) || !end.iter().copied().any(is_vowel) {
            continue;
        }
        if matches!(end[0], 'й' | 'ь' | 'ъ' | 'ы') {
            continue;
        }
        if is_vowel(end[0]) && is_consonant(*start.last().unwrap()) {
            continue;
        }
        cuts.push(char_idx);
    }
    cuts
}

/// Extract a leading Cyrillic stem of length ≥ 5 if the token consists solely of Cyrillic
/// letters followed by optional trailing punctuation (`[.,:;!?)]*`), matching
/// `/^([а-яё]{5,})[.,:;!?)]*$/i` in `tools/layout-handwritten-pdf.cjs`.
pub fn extract_hyphenatable_stem(word: &str) -> Option<&str> {
    let mut split_byte = 0;
    let mut letter_count = 0;
    for (idx, ch) in word.char_indices() {
        if is_cyrillic_letter(ch) {
            letter_count += 1;
            split_byte = idx + ch.len_utf8();
        } else {
            break;
        }
    }
    if letter_count < 5 {
        return None;
    }
    let suffix = &word[split_byte..];
    if suffix
        .chars()
        .all(|ch| matches!(ch, '.' | ',' | ':' | ';' | '!' | '?' | ')'))
    {
        Some(&word[..split_byte])
    } else {
        None
    }
}

fn is_cyrillic_letter(ch: char) -> bool {
    ('а'..='я').contains(&ch) || ('А'..='Я').contains(&ch) || ch == 'ё' || ch == 'Ё'
}

fn is_vowel(ch: char) -> bool {
    matches!(ch, 'а' | 'е' | 'ё' | 'и' | 'о' | 'у' | 'ы' | 'э' | 'ю' | 'я')
}

fn is_consonant(ch: char) -> bool {
    matches!(
        ch,
        'б' | 'в'
            | 'г'
            | 'д'
            | 'ж'
            | 'з'
            | 'й'
            | 'к'
            | 'л'
            | 'м'
            | 'н'
            | 'п'
            | 'р'
            | 'с'
            | 'т'
            | 'ф'
            | 'х'
            | 'ц'
            | 'ч'
            | 'ш'
            | 'щ'
    )
}
