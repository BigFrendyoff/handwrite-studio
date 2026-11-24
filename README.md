<div align="center">

<img src="docs/images/logo.png" alt="Handwrite Studio Logo" width="128" height="128" />

# Handwrite Studio

**Turn digital notes into realistic handwritten pages — 100% offline, powered by Flutter & Rust.**

Import `TXT`, `Markdown`, `DOCX`, or `PDF`, load any `.otf` / `.ttf` handwriting font, fine-tune 19 real-time natural handwriting parameters, and export to **searchable vector PDF**, **editable Samsung Notes (`.sdocx`)**, and **editable Huawei Notes (`.hinote`)**.

<p>
  <a href="README.md"><strong>English</strong></a> &nbsp;•&nbsp;
  <a href="README.ru.md">Русский</a>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-3.44+-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Rust-Native_Core-DEA584?style=flat-square&logo=rust&logoColor=black" alt="Rust" />
  <img src="https://img.shields.io/badge/Platforms-Windows_%7C_Android-4F46E5?style=flat-square" alt="Platforms" />
  <img src="https://img.shields.io/badge/100%25-Offline-10B981?style=flat-square" alt="100% Offline" />
  <img src="https://img.shields.io/badge/Exports-PDF_%7C_.sdocx_%7C_.hinote-7C3AED?style=flat-square" alt="Exports" />
  <img src="https://img.shields.io/badge/UI-English_%7C_%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-0EA5E9?style=flat-square" alt="Languages" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=flat-square" alt="License: GPL-3.0" /></a>
</p>

<br />

<img src="docs/images/en/desktop-light.png" alt="Handwrite Studio — Desktop Light Theme" width="960" />

</div>

---

## Highlights

- **Bring Your Own Handwriting Font (`.otf` / `.ttf`)** — Load any custom or open-source handwriting font directly from disk. A built-in Rust inspector (`ttf-parser` + `rustybuzz`) checks Cyrillic, `Ё/ё`, digits, OpenType features (`liga`, `calt`, `salt`), safe fallback character replacements, and automatically calibrates font size to your paper lines.
- **Real-Time Live Handwriting Engine** — Tune **19 deterministic parameters** driven by a reproducible `Seed`: per-line random indents, gradual left-margin drift, right-edge raggedness, baseline wave, vertical letter jitter, slant & slant spread, micro-rotation, letter scale variation, word/letter spacing jitter (protecting OpenType `calt` cursive joins), `salt` glyph alternation, pen pressure variation, and ink opacity variation — with `< 20 ms` interactive preview updates via `tiny-skia`.
- **Direct On-Page Editing & Positioning** — Click/tap any paragraph or heading directly on the live preview to edit its text or style, or drag individual blocks (or the whole page text) to align notes precisely on the sheet.
- **Built-in & Custom Calibrated Paper** — Includes squared grid (`600 × 1200 pt`), ruled (`1600 × 2560 pt`), and plain white sheets, plus **custom paper import** (`JPG`, `PNG`, or 1st page of any `PDF`) with an interactive visual calibrator for first baseline, line pitch, and margins.
- **Native Editable Note Export** — Export simultaneously to:
  - **Vector PDF** with embedded glyphs, paper background, heading highlighters, and `ToUnicode` CMap (fully searchable & copyable text).
  - **Samsung Notes (`.sdocx` + split `parts` ZIP)** with real editable S-Pen vector strokes, Windows/Android pen profiles, automatic 4096-object layer limit enforcement, and background image embedding.
  - **Huawei Notes (`.hinote`)** with native `PENCILENGINE` strokes, arbitrary ink colors, and vector PDF page backgrounds.
- **Dual Stroke Tracing Modes** — Choose **Fast** (cached per-glyph strokes with direct affine transforms) for instant multi-page export, or **High Accuracy** (576 DPI rasterization + Zhang–Suen thinning + subpixel stroke fitting, **F1 > 99%**) for archival-grade stroke fidelity.
- **Adaptive Material 3 UI (Light & Dark, English & Russian)** — Two-pane desktop workspace with drag-and-drop on Windows, top-preview + collapsible `DraggableScrollableSheet` workflow on Android, and full `l10n` localization with instant System / English / Russian switching in the top bar.

---

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <strong>Desktop — Dark Theme &amp; Font Inspector</strong><br />
      <sub>Font diagnostics, OpenType feature badges, ruled sheet &amp; dark ink</sub><br /><br />
      <img src="docs/images/en/desktop-dark.png" alt="Desktop Dark Theme" />
    </td>
    <td align="center" width="50%">
      <strong>Multi-Format Export Center</strong><br />
      <sub>PDF, Samsung Notes (.sdocx + parts) &amp; Huawei Notes (.hinote)</sub><br /><br />
      <img src="docs/images/en/desktop-export.png" alt="Multi-Format Export" />
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Handwritten Output Showcase</strong><br />
      <sub>Squared grid + blue ink + notebook highlights vs. ruled sheet + dark ink</sub><br /><br />
      <img src="docs/images/en/handwriting-showcase.png" alt="Handwritten Output Showcase" />
    </td>
    <td align="center" width="50%">
      <strong>Adaptive Android Mobile Layout</strong><br />
      <sub>Live top preview + collapsible Material 3 control sheet</sub><br /><br />
      <img src="docs/images/en/mobile-android.png" alt="Android Mobile Layout" width="300" />
    </td>
  </tr>
</table>

> *Screenshots above were rendered using a standard system cursive font (`Segoe Script`) loaded by the user — no third-party fonts are bundled in this repository.*

---

## Supported Formats

### Input Documents

| Format | Details |
|---|---|
| **`.txt`** | Auto-detects UTF-8 and Windows-1251; preserves paragraphs, bullet lists, and numbered lists. |
| **`.md`** | Parses headings (`#`–`####`), paragraphs, `-` / `1.` lists, and optionally skips italic source notes (`*...*`). |
| **`.docx`** | Parses `document.xml`, `styles.xml`, and `numbering.xml` preserving heading hierarchy and lists. |
| **`.pdf`** | Extracts text layer via PDFium (`pdfrx_engine`); detects scanned image-only PDFs with a clear warning. |

### Output Formats

| Format | Content | Highlights |
|---|---|---|
| **`.pdf`** | Vector Type 3 glyph outlines + paper background | Searchable & copyable text (`ToUnicode`), notebook highlighter bars |
| **`.sdocx`** | Native Samsung Notes archive (`+ parts/*.sdocx` ZIP) | Editable vector strokes, Windows & Android pen profiles, configurable page/KB splitting |
| **`.hinote`** | Native Huawei Notes archive | Editable `PENCILENGINE` strokes, arbitrary ink colors, PDF sheet background + thumbnails |

---

## Architecture

Handwrite Studio pairs an adaptive **Flutter (Material 3 + Riverpod)** interface with a high-performance **Rust** core connected via `flutter_rust_bridge` and compiled automatically by Cargokit for Windows x64 and Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`).

```mermaid
flowchart LR
    UI["Flutter Material 3 UI<br/>Windows & Android"] --> State["Riverpod State & Importers<br/>TXT · MD · DOCX · PDF"]
    State <-->|"flutter_rust_bridge FFI"| Core["Rust Core (handwrite_core)"]
    Core --> Font["ttf-parser + rustybuzz<br/>Font Inspector & OpenType Shaping"]
    Font --> Layout["Layout & Humanize Engine<br/>Hyphenation · 19 Seeded Params"]
    Layout --> Preview["tiny-skia Renderer<br/>Hot-Cached Live Preview (<20 ms)"]
    Layout --> Pdf["pdf-writer<br/>Vector PDF + ToUnicode"]
    Layout --> Trace["Rayon Stroke Tracer<br/>Fast Cache & 576 DPI Zhang–Suen"]
    Trace --> Sdocx[".sdocx Exporter<br/>Samsung Notes + Parts ZIP"]
    Trace --> Hinote[".hinote Exporter<br/>Huawei Notes PENCILENGINE"]
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** `>= 3.44` (Dart `>= 3.12`)
- **Rust toolchain** (`rustup`, `cargo`, `rustc`)
  - Windows Desktop: `x86_64-pc-windows-msvc` + Visual Studio C++ Desktop workload
  - Android: `aarch64-linux-android`, `armv7-linux-androideabi`, `x86_64-linux-android` + Android SDK/NDK (`minSdk 24`)

### Setup & Run

```bash
# 1. Fetch Dart packages & generate localization / Freezed / Riverpod code
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs

# 2. Run on Windows Desktop
flutter run -d windows

# 3. Run on Android device/emulator
flutter run -d android
```

### Build Release Artifacts

You can build Windows x64 and Android APK releases directly with Flutter, or use the helper PowerShell script:

```powershell
# Build both Windows Release x64 and Android Release APK into build/release_artifacts/
.\scripts\build_release.ps1

# Or build a single platform
.\scripts\build_release.ps1 -Platforms windows
.\scripts\build_release.ps1 -Platforms android
```

### Running Tests

```bash
# Rust core unit & integration tests (layout, shaping, PDF, .sdocx, .hinote)
cd rust && cargo test --release && cargo build --release && cd ..

# Flutter static analysis & unit/widget/FFI tests
flutter analyze
flutter test
```

> **Note:** Live FFI tests (`test/rust_ffi_test.dart`) and Rust integration tests automatically use a Cyrillic-capable system font (such as `segoesc.ttf`, `arial.ttf`, or `DejaVuSans.ttf`) when present on the host, and skip gracefully otherwise.

---

## Project Structure

```text
handwrite-studio/
├── assets/
│   └── papers/                 # Built-in grid & ruled paper templates
├── docs/
│   └── images/                 # App logo & README screenshots
├── lib/
│   ├── common/
│   │   ├── config/             # AppConfig constants
│   │   ├── core/               # ProviderContainer & native Rust DLL loader
│   │   ├── l10n/               # Persisted UI LocaleController & LocaleRepository
│   │   ├── services/           # Platform file picker/share & PDF rasterizer
│   │   └── theme/              # Material 3 Light/Dark themes & BrandPalette
│   ├── features/
│   │   ├── fonts/              # User .otf/.ttf repository & SHA-256 report cache
│   │   ├── import/             # TXT (UTF-8/CP1251), MD, DOCX, PDF parsers
│   │   ├── papers/             # Built-in & custom paper calibration repository
│   │   └── workspace/          # Riverpod controller, adaptive desktop/mobile UI
│   ├── l10n/                   # Localization resources (app_en.arb, app_ru.arb)
│   ├── shared/                 # Branded logo, calligraphic loader & domain errors
│   └── src/rust/               # Generated flutter_rust_bridge Dart bindings
├── rust/
│   ├── src/
│   │   ├── api/                # FFI entrypoints (inspect, preview, export, cancel)
│   │   ├── export/             # Native .sdocx (+ parts) & .hinote encoders
│   │   ├── font/               # Font inspector & OpenType shaper
│   │   ├── layout/             # Line wrapping, hyphenation & humanize engine
│   │   ├── pdf/                # Vector PDF writer with ToUnicode CMap
│   │   ├── preview/            # Cached tiny-skia RGBA renderer
│   │   └── trace/              # Fast glyph-cache & HighAccuracy Zhang–Suen tracer
│   └── tests/                  # Rust integration tests
├── rust_builder/               # Cargokit native build integration
├── scripts/                    # Release build & branding icon generator scripts
└── test/                       # Flutter unit, widget & live Rust FFI tests
```

---

## First Launch Tip

On first launch, click **Add** in the *Font & Paper* tab (or drag and drop any `.otf` / `.ttf` file into the window on Windows) and open a document — or click **Sample Text** to preview your font immediately in HD.

---

## License

Handwrite Studio is free and open-source software licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see the [LICENSE](LICENSE) file for details.

---

<div align="center">
  <sub>Built with Flutter, Riverpod, Rust, tiny-skia, rustybuzz, and flutter_rust_bridge.</sub>
</div>
