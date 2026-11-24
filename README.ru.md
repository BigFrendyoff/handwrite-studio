<div align="center">

<img src="docs/images/logo.png" alt="Логотип Handwrite Studio" width="128" height="128" />

# Handwrite Studio

**Превращайте электронные конспекты в реалистичные рукописные страницы — полностью офлайн, на Flutter и Rust.**

Импортируйте `TXT`, `Markdown`, `DOCX` или текстовые `PDF`, загружайте любой свой рукописный шрифт `.otf` / `.ttf`, настраивайте 19 параметров «живого почерка» в реальном времени и экспортируйте в **векторный PDF с поиском**, **редактируемые заметки Samsung Notes (`.sdocx`)** и **Huawei Notes (`.hinote`)**.

<p>
  <a href="README.md">English</a> &nbsp;•&nbsp;
  <a href="README.ru.md"><strong>Русский</strong></a>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-3.44+-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Rust-Нативное_ядро-DEA584?style=flat-square&logo=rust&logoColor=black" alt="Rust" />
  <img src="https://img.shields.io/badge/Платформы-Windows_%7C_Android-4F46E5?style=flat-square" alt="Платформы" />
  <img src="https://img.shields.io/badge/100%25-Офлайн-10B981?style=flat-square" alt="100% Офлайн" />
  <img src="https://img.shields.io/badge/Экспорт-PDF_%7C_.sdocx_%7C_.hinote-7C3AED?style=flat-square" alt="Экспорт" />
  <img src="https://img.shields.io/badge/Интерфейс-Русский_%7C_English-0EA5E9?style=flat-square" alt="Языки интерфейса" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/Лицензия-GPL--3.0-blue?style=flat-square" alt="Лицензия: GPL-3.0" /></a>
</p>

<br />

<img src="docs/images/desktop-light.png" alt="Handwrite Studio — Светлая тема на Windows" width="960" />

</div>

---

## Ключевые возможности

- **Любой пользовательский шрифт (`.otf` / `.ttf`)** — загружайте любые собственные или свободные рукописные шрифты. Встроенный Rust-инспектор (`ttf-parser` + `rustybuzz`) проверяет покрытие кириллицы, букв `Ё/ё`, цифр, OpenType-таблиц (`liga`, `calt`, `salt`), формирует безопасные автозамены отсутствующих символов и автоматически подбирает кегль под клетку или линейку.
- **«Живой почерк» в реальном времени** — **19 детерминированных параметров** с воспроизводимым `Seed` и кнопкой «Перемешать»: случайные отступы начала строк, плавный дрейф левого поля вниз по листу, рваность правого края, русские переносы слов, разброс межстрочного расстояния, синусоидальная волна базовой линии, вертикальное дрожание, базовый наклон и его разброс, микроповорот и масштаб букв, вариация пробелов и трекинга (без разрыва OpenType `calt`-соединений), чередование `salt`-форм, вариация нажима пера и насыщенности чернил. Обновление превью занимает `< 20 мс` благодаря `tiny-skia`.
- **Прямое редактирование и перемещение текста на листе** — в панели превью доступны отдельные инструменты **«Текст»** (редактирование, добавление и удаление абзацев и заголовков прямо по клику на лист) и **«Двигать»** (перетаскивание отдельного блока или всего текста целиком с сохранением смещений во всех форматах экспорта).
- **Готовые подложки и калибратор своей сетки** — встроены клетка (`600 × 1200 пт`), линейка (`1600 × 2560 пт`) и чистый белый лист. Можно импортировать любую собственную подложку (`JPG`, `PNG` или первую страницу `PDF`) и визуально откалибровать первую базовую линию, шаг строк и поля прямо поверх изображения.
- **Экспорт в PDF и нативные редактируемые заметки**:
  - **Векторный PDF** с внедрёнными глифами, подложкой, цветными маркерами заголовков и таблицей `ToUnicode` (текст полностью выделяется и копируется).
  - **Samsung Notes (`.sdocx` + нарезка `parts` в ZIP)** с настоящими редактируемыми векторными штрихами S-Pen, профилями пера Windows и Android, соблюдением лимита 4096 объектов на слой и встроенным фоном листа.
  - **Huawei Notes (`.hinote`)** с нативными штрихами `PENCILENGINE`, произвольным цветом чернил, PDF-подложкой и миниатюрами страниц.
- **Два режима трассировки штрихов** — **Быстрый** (кэширование штрихов по глифам с аффинными преобразованиями для мгновенной выгрузки) и **Максимальная точность** (рендер 576 dpi + скелетизация Zhang–Suen + субпиксельная подгонка, **F1 > 99%**).
- **Адаптивный Material 3 интерфейс (светлая/тёмная темы, Русский и English)** — двухпанельный интерфейс с drag-and-drop на Windows, мобильная компоновка с верхним превью и шторкой `DraggableScrollableSheet` на Android, а также полная локализация `l10n` с мгновенным переключением языка (Системный / English / Русский) в верхней панели.

---

## Скриншоты

<table>
  <tr>
    <td align="center" width="50%">
      <strong>Windows — Тёмная тема и инспектор шрифта</strong><br />
      <sub>Диагностика шрифта, бейджи OpenType, линейка и тёмные чернила</sub><br /><br />
      <img src="docs/images/desktop-dark.png" alt="Тёмная тема Windows" />
    </td>
    <td align="center" width="50%">
      <strong>Центр мультиформатного экспорта</strong><br />
      <sub>PDF, Samsung Notes (.sdocx + parts) и Huawei Notes (.hinote)</sub><br /><br />
      <img src="docs/images/desktop-export.png" alt="Вкладка экспорта" />
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Примеры готовых рукописных страниц</strong><br />
      <sub>Клетка с синей ручкой и маркерами заголовков vs. линейка с чёрными чернилами</sub><br /><br />
      <img src="docs/images/handwriting-showcase.png" alt="Примеры рукописных страниц" />
    </td>
    <td align="center" width="50%">
      <strong>Адаптивный интерфейс для Android</strong><br />
      <sub>Живое превью сверху + сворачиваемая шторка настроек</sub><br /><br />
      <img src="docs/images/mobile-android.png" alt="Мобильный интерфейс Android" width="300" />
    </td>
  </tr>
</table>

> *Скриншоты выше получены с использованием стандартного системного рукописного шрифта (`Segoe Script`), загруженного пользователем — сторонние шрифты в репозиторий не включены.*

---

## Поддерживаемые форматы

### Импорт документов

| Формат | Возможности |
|---|---|
| **`.txt`** | Автоопределение кодировок UTF-8 и Windows-1251; сохранение абзацев, маркированных и нумерованных списков. |
| **`.md`** | Заголовки `#`–`####`, абзацы, списки `- ` / `1. `, опциональный пропуск курсивных помет источников (`*...*`). |
| **`.docx`** | Разбор `document.xml`, `styles.xml` и `numbering.xml` с сохранением иерархии заголовков и списков. |
| **`.pdf`** | Извлечение текстового слоя через PDFium (`pdfrx_engine`); автоматическое распознавание сканов без текста. |

### Экспорт конспектов

| Формат | Содержимое | Особенности |
|---|---|---|
| **`.pdf`** | Векторные контуры глифов (Type 3) + фон листа | Извлекаемый текст (`ToUnicode`), цветные маркеры заголовков |
| **`.sdocx`** | Нативный формат Samsung Notes (`+ parts/*.sdocx` ZIP) | Редактируемые штрихи пера, профили Windows/Android, нарезка по страницам и КБ |
| **`.hinote`** | Нативный формат Huawei Notes | Редактируемые штрихи `PENCILENGINE`, любой цвет чернил, PDF-подложка и превью |

---

## Архитектура

Handwrite Studio объединяет адаптивный интерфейс на **Flutter (Material 3 + Riverpod)** и высокопроизводительное нативное ядро на **Rust**, связанное через `flutter_rust_bridge` и автоматически собираемое через Cargokit под Windows x64 и Android (`arm64-v8a`, `armeabi-v7a`, `x86_64`).

```mermaid
flowchart LR
    UI["Flutter Material 3 UI<br/>Windows и Android"] --> State["Riverpod + Импортёры<br/>TXT · MD · DOCX · PDF"]
    State <-->|"flutter_rust_bridge FFI"| Core["Ядро Rust (handwrite_core)"]
    Core --> Font["ttf-parser + rustybuzz<br/>Инспектор и OpenType-шейпинг"]
    Font --> Layout["Вёрстка и «Живой почерк»<br/>Переносы · 19 параметров Seed"]
    Layout --> Preview["Рендерер tiny-skia<br/>Кэшируемое превью (<20 мс)"]
    Layout --> Pdf["pdf-writer<br/>Векторный PDF + ToUnicode"]
    Layout --> Trace["Трассировщик Rayon<br/>Быстрый кэш и 576 dpi Zhang–Suen"]
    Trace --> Sdocx["Экспорт .sdocx<br/>Samsung Notes + parts ZIP"]
    Trace --> Hinote["Экспорт .hinote<br/>Huawei Notes PENCILENGINE"]
```

---

## Быстрый старт

### Требования к окружению

- **Flutter SDK** `>= 3.44` (Dart `>= 3.12`)
- **Rust toolchain** (`rustup`, `cargo`, `rustc`)
  - Windows Desktop: таргет `x86_64-pc-windows-msvc` + Visual Studio C++ Desktop workload
  - Android: таргеты `aarch64-linux-android`, `armv7-linux-androideabi`, `x86_64-linux-android` + Android SDK/NDK (`minSdk 24`)

### Установка и запуск

```bash
# 1. Установка зависимостей и генерация локализации / Freezed / Riverpod
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs

# 2. Запуск на Windows Desktop
flutter run -d windows

# 3. Запуск на Android-устройстве или эмуляторе
flutter run -d android
```

### Сборка релизов

Релизные сборки для Windows x64 и Android APK можно собрать напрямую командами `flutter build` или через готовый PowerShell-скрипт:

```powershell
# Собрать Windows Release x64 и Android Release APK в build/release_artifacts/
.\scripts\build_release.ps1

# Или собрать только одну платформу
.\scripts\build_release.ps1 -Platforms windows
.\scripts\build_release.ps1 -Platforms android
```

### Запуск тестов

```bash
# Unit- и интеграционные тесты Rust-ядра (вёрстка, OpenType, PDF, .sdocx, .hinote)
cd rust && cargo test --release && cargo build --release && cd ..

# Статический анализ и тесты Flutter (включая живой Rust FFI)
flutter analyze
flutter test
```

> **Примечание:** интеграционные тесты Rust и FFI-тесты (`test/rust_ffi_test.dart`) автоматически используют системный шрифт с кириллицей (`segoesc.ttf`, `arial.ttf` или `DejaVuSans.ttf`), если он доступен в ОС, и корректно пропускаются, если системного шрифта нет.

---

## Структура проекта

```text
handwrite-studio/
├── assets/
│   └── papers/                 # Встроенные подложки: клетка и линейка
├── docs/
│   └── images/                 # Логотип и скриншоты для README
├── lib/
│   ├── common/
│   │   ├── config/             # Константы AppConfig
│   │   ├── core/               # ProviderContainer и загрузчик нативной Rust DLL
│   │   ├── l10n/               # Контроллер и сохранение языка интерфейса
│   │   ├── services/           # Диалоги файлов, шаринг и растеризация PDF
│   │   └── theme/              # Светлая/тёмная темы Material 3 и BrandPalette
│   ├── features/
│   │   ├── fonts/              # Репозиторий пользовательских .otf/.ttf и кэш отчётов
│   │   ├── import/             # Парсеры TXT (UTF-8/CP1251), MD, DOCX и PDF
│   │   ├── papers/             # Репозиторий встроенных и калибруемых подложек
│   │   └── workspace/          # Riverpod-контроллер и адаптивный UI
│   ├── l10n/                   # Файлы локализации (app_ru.arb, app_en.arb)
│   ├── shared/                 # Векторный логотип, каллиграфический лоадер и ошибки
│   └── src/rust/               # Сгенерированные биндинги flutter_rust_bridge
├── rust/
│   ├── src/
│   │   ├── api/                # FFI-методы (инспекция, превью, экспорт, отмена)
│   │   ├── export/             # Кодеки .sdocx (+ parts) и .hinote
│   │   ├── font/               # Инспектор шрифтов и OpenType-шейпер
│   │   ├── layout/             # Вёрстка, переносы и движок «живого почерка»
│   │   ├── pdf/                # Генератор векторного PDF с ToUnicode
│   │   ├── preview/            # Кэшируемый рендерер tiny-skia
│   │   └── trace/              # Быстрая и высокоточная трассировка Zhang–Suen
│   └── tests/                  # Интеграционные тесты Rust
├── rust_builder/               # Интеграция сборки Rust через Cargokit
├── scripts/                    # Скрипты релизной сборки и генерации иконок
└── test/                       # Unit-, widget- и FFI-тесты Flutter
```

---

## Первый запуск

После первого запуска нажмите **«Добавить»** на вкладке «Шрифт и лист» (или просто перетащите файл `.otf` / `.ttf` в окно на Windows), затем откройте документ либо нажмите **«Пример текста»** — страница мгновенно отобразится в HD-превью.

---

## Лицензия

Handwrite Studio распространяется как свободное ПО с открытым исходным кодом под лицензией **GNU General Public License v3.0 (GPL-3.0)** — подробнее см. в файле [LICENSE](LICENSE).

---

<div align="center">
  <sub>Сделано на Flutter, Riverpod, Rust, tiny-skia, rustybuzz и flutter_rust_bridge.</sub>
</div>
