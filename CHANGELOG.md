# Changelog

All notable changes to **Handwrite Studio** will be documented in this file.

## [1.0.0] - 2026-11-24

### Added
- **Offline Flutter + Rust Core** (`flutter_rust_bridge` + Cargokit) targeting Windows x64 and Android (`minSdk 24`).
- **Bring Your Own Font (`.otf` / `.ttf`)** with built-in Rust inspector (`ttf-parser` + `rustybuzz`) for Cyrillic/digits/OpenType (`liga`, `calt`, `salt`) diagnostics, safe character fallbacks, and automatic paper-pitch font size calibration.
- **Document Importers** for `.txt` (UTF-8 & Windows-1251), `.md`, `.docx`, and text `.pdf` (PDFium via `pdfrx_engine`).
- **Real-Time Live Handwriting Engine** with 19 deterministic seeded parameters and `< 20 ms` `tiny-skia` preview rendering.
- **Direct On-Page Editing & Block Positioning** right on the live preview canvas.
- **Built-in & Custom Calibrated Paper** (squared grid, ruled, plain white, plus custom `JPG` / `PNG` / `PDF` paper with visual calibrator).
- **Multi-Format Export**:
  - Searchable vector **PDF** (`ToUnicode` CMap, notebook heading highlighters).
  - Editable **Samsung Notes (`.sdocx` + split `parts` ZIP)** with Fast and High Accuracy (Zhang–Suen 576 DPI) stroke tracing.
  - Editable **Huawei Notes (`.hinote`)** with native `PENCILENGINE` strokes and PDF backgrounds.
- **Adaptive Material 3 UI** with Light/Dark themes and full English & Russian (`l10n`) localization.
