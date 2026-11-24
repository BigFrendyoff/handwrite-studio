pub mod inspector;
pub mod shaper;

pub use inspector::{CharReplacement, FontReport, apply_replacements, inspect_font_bytes};
pub use shaper::{
    FontShapingCache, SegmentMetrics, ShapedGlyph, ShapedRun, measure_text_ink_bounds,
    measure_text_ink_bounds_cached, next_salt_variant, shape_line, shape_line_cached,
};
