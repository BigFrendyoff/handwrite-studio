// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get defaultDocumentTitle => 'Конспект';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get apply => 'Применить';

  @override
  String get add => 'Добавить';

  @override
  String get delete => 'Удалить';

  @override
  String get reset => 'Сбросить';

  @override
  String get next => 'Далее';

  @override
  String get back => 'Назад';

  @override
  String get done => 'Готово';

  @override
  String get select => 'Выбрать';

  @override
  String get unitPt => 'пт';

  @override
  String get unitPagesShort => 'стр.';

  @override
  String unitBytes(int value) {
    return '$value Б';
  }

  @override
  String unitKilobytes(String value) {
    return '$value КБ';
  }

  @override
  String unitMegabytes(String value) {
    return '$value МБ';
  }

  @override
  String get startupPreparingWorkspace => 'Подготовка рабочего пространства...';

  @override
  String get tabDocument => 'Документ';

  @override
  String get tabFontAndPaper => 'Шрифт и лист';

  @override
  String get tabHandwriting => 'Почерк';

  @override
  String get tabExport => 'Экспорт';

  @override
  String get noFontShort => 'Без шрифта';

  @override
  String get tooltipOpenDocument => 'Открыть документ';

  @override
  String get tooltipShuffleSeed => 'Перемешать почерк (Seed)';

  @override
  String get tooltipSwitchToLightTheme => 'Переключить на светлую тему';

  @override
  String get tooltipSwitchToDarkTheme => 'Переключить на тёмную тему';

  @override
  String get tooltipSwitchLanguage => 'Язык интерфейса';

  @override
  String get languageSystem => 'Системный';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get tooltipHideOnboarding => 'Скрыть подсказки обучения';

  @override
  String get tooltipShowOnboarding => 'Показать обучение по возможностям';

  @override
  String get dropOverlayTitle => 'Отпустите файл для импорта';

  @override
  String get dropOverlaySubtitle =>
      'Документ (TXT / MD / DOCX / PDF), шрифт (OTF / TTF) или подложка (JPG / PNG)';

  @override
  String snackDocumentLoaded(String fileName) {
    return 'Загружен документ: $fileName';
  }

  @override
  String snackFontLoaded(String fileName) {
    return 'Загружен шрифт: $fileName';
  }

  @override
  String snackUnsupportedFile(String fileName) {
    return 'Неподдерживаемый файл: $fileName';
  }

  @override
  String get dialogOpenDocumentTitle => 'Открыть документ (TXT, MD, DOCX, PDF)';

  @override
  String get dialogPickFontTitle => 'Выберите шрифт (.otf или .ttf)';

  @override
  String get dialogPickCustomPaperTitle =>
      'Выберите свою подложку (JPG, PNG или PDF)';

  @override
  String get dialogPickExportDirTitle => 'Выберите папку для экспорта';

  @override
  String dialogSaveFileTitle(String fileName) {
    return 'Сохранить $fileName';
  }

  @override
  String get docImportCardTitle => 'Импорт документа';

  @override
  String get docClearTooltip => 'Очистить документ';

  @override
  String get docImportHintDesktop =>
      'Выберите файл (.txt, .md, .docx, текстовый .pdf) или перетащите его в окно приложения.';

  @override
  String get docImportHintMobile =>
      'Выберите файл (.txt, .md, .docx или текстовый .pdf) с устройства.';

  @override
  String get docOpenFileButton => 'Открыть файл';

  @override
  String get docLoadSampleButton => 'Пример текста';

  @override
  String get docSkipItalicTitle => 'Пропускать пометы источников (*...*)';

  @override
  String get docSkipItalicSubtitle =>
      'Строки курсивом в Markdown не попадают в конспект';

  @override
  String get docTextSectionTitle => 'Текст конспекта';

  @override
  String get docTitleFieldLabel => 'Заголовок документа';

  @override
  String get docTitleFieldHint => 'Например: Болезни органов пищеварения';

  @override
  String get docBodyFieldLabel =>
      'Содержимое (поддерживается Markdown: #, ##, ###, - , 1. )';

  @override
  String get docBodyFieldHint =>
      'Откройте файл или вставьте текст конспекта прямо сюда...\n\n# Заголовок раздела\nОбычный абзац текста.\n- Пункт списка';

  @override
  String docBlockStats(int total, int headings, int listItems) {
    return 'Блоков в документе: $total ($headings заголовков, $listItems пунктов списка)';
  }

  @override
  String get docScannedPdfBannerTitle =>
      'Сканированный PDF без текстового слоя';

  @override
  String get docImportErrorBannerTitle => 'Ошибка импорта документа';

  @override
  String docMetaPdfPages(int count) {
    return '$count стр. PDF';
  }

  @override
  String docMetaSkippedNotes(int count) {
    return 'Пропущено помет: $count';
  }

  @override
  String get paperPresetGrid => 'Клетка';

  @override
  String get paperPresetRuled => 'Линейка (Huawei)';

  @override
  String get paperPresetPlain => 'Чистый белый лист';

  @override
  String get fontSectionTitle => 'Шрифт (OTF / TTF)';

  @override
  String get fontEmptyListHint =>
      'Нажмите «Добавить», чтобы загрузить свой шрифт .otf или .ttf.';

  @override
  String get fontDeleteTooltip => 'Удалить шрифт';

  @override
  String get fontBadgeCyrillic => 'Кириллица';

  @override
  String get fontBadgeYo => 'Ё / ё';

  @override
  String get fontBadgeDigits => 'Цифры';

  @override
  String get fontBadgeLiga => 'liga';

  @override
  String get fontBadgeCalt => 'calt';

  @override
  String get fontBadgeSalt => 'salt';

  @override
  String fontReportRecommendedSizes(String gridSize, String ruledSize) {
    return 'Рекоменд. кегль: клетка $gridSize пт • линейка $ruledSize пт';
  }

  @override
  String fontReportLowercaseO(String percent) {
    return ' • строчная «о» $percent% em';
  }

  @override
  String fontReportMissingChars(int count, String chars) {
    return 'Нет в шрифте ($count): $chars';
  }

  @override
  String fontReportReplacementsTitle(int count) {
    return 'Автозамены символов ($count)';
  }

  @override
  String fontReportReplacementPair(String source, String replacement) {
    return '«$source» → «$replacement»';
  }

  @override
  String get paperSectionTitle => 'Бумага и подложка';

  @override
  String get paperImportCustomButton => '+ Своя сетка';

  @override
  String paperMetricsLine1(String width, String height, String pitch) {
    return 'Лист: $width × $height пт  •  Шаг: $pitch пт';
  }

  @override
  String paperMetricsLine2(String baseline, String left, int rows) {
    return '1-я строка: $baseline пт  •  Левое поле: $left пт  •  Строк: $rows';
  }

  @override
  String get paperCalibrateButton => 'Калибровать сетку';

  @override
  String get inkSectionTitle => 'Чернила, кегль и оформление';

  @override
  String get inkColorLabel => 'Цвет чернил';

  @override
  String get inkPresetBlue => 'Синяя ручка';

  @override
  String get inkPresetBlack => 'Чёрная';

  @override
  String get inkPresetDarkBlue => 'Тёмно-синяя';

  @override
  String get inkPresetGraphite => 'Графит';

  @override
  String get inkPresetTeal => 'Бирюзовая';

  @override
  String get inkPresetPurple => 'Фиолетовая';

  @override
  String inkPresetTooltip(String label, String hex) {
    return '$label ($hex)';
  }

  @override
  String get inkCustomColorButton => 'Свой цвет';

  @override
  String bodySizeLabel(String size) {
    return 'Кегль основного текста: $size пт';
  }

  @override
  String valueInPt(String value) {
    return '$value пт';
  }

  @override
  String valuePlusMinusPt(String value) {
    return '±$value пт';
  }

  @override
  String valueDegrees(String value) {
    return '$value°';
  }

  @override
  String valuePlusMinusDegrees(String value) {
    return '±$value°';
  }

  @override
  String valuePercent(String value) {
    return '$value%';
  }

  @override
  String valuePlusMinusPercent(String value) {
    return '±$value%';
  }

  @override
  String get autoBodySizePlaceholder => 'Автоподбор по клетке/линейке';

  @override
  String autoBodySizeForPaper(String paperKind, String size) {
    return 'Автоподбор ($paperKind: $size пт)';
  }

  @override
  String get paperKindRuled => 'линейка';

  @override
  String get paperKindGrid => 'клетка';

  @override
  String get notebookHighlightsTitle => 'Выделять заголовки маркером';

  @override
  String get notebookHighlightsSubtitle =>
      'Режим тетради (--notebook), цветные линии';

  @override
  String get huaweiSpacingTitle => 'Интервалы профиля Huawei';

  @override
  String get huaweiSpacingSubtitle =>
      'Увеличенные отбивки заголовков и списков для линейки';

  @override
  String get replaceDashesTitle => 'Заменять тире на дефис';

  @override
  String get replaceDashesSubtitle => 'Для шрифтов без отдельных глифов – и —';

  @override
  String get inkPickerDialogTitle => 'Выбор цвета чернил';

  @override
  String inkPickerPreviewLabel(String hex, int r, int g, int b) {
    return '$hex  •  RGB($r, $g, $b)';
  }

  @override
  String inkPickerHue(int degrees) {
    return 'Оттенок ($degrees°)';
  }

  @override
  String inkPickerSaturation(int percent) {
    return 'Насыщенность ($percent%)';
  }

  @override
  String inkPickerValue(int percent) {
    return 'Яркость ($percent%)';
  }

  @override
  String get inkPickerHexLabel => 'HEX-код';

  @override
  String get inkPickerHexLengthError =>
      'Введите 6 HEX-символов, например #1447FF';

  @override
  String get inkPickerHexInvalidError => 'Недопустимые HEX-символы';

  @override
  String get calibratorDialogTitle => 'Калибровка пользовательской сетки';

  @override
  String get calibratorHint =>
      'Тяните красную (1-я строка), оранжевую (шаг) или синюю (левое поле) линии прямо по листу.';

  @override
  String get calibratorNameLabel => 'Название подложки';

  @override
  String get calibratorBaselineLabel => '1-я базовая строка (baseline)';

  @override
  String get calibratorPitchLabel => 'Шаг между строками (pitch)';

  @override
  String get calibratorLeftLabel => 'Левое поле (left)';

  @override
  String get calibratorTopLabel => 'Верхний отступ (top)';

  @override
  String get calibratorAutoRowsTitle => 'Авторасчёт числа строк';

  @override
  String get calibratorRowsPerPageLabel => 'Строк на странице';

  @override
  String get humanizePresetsTitle => 'Пресеты живости';

  @override
  String humanizeSeedLabel(int seed) {
    return 'Seed: $seed';
  }

  @override
  String get humanizePresetNeat => 'Аккуратный';

  @override
  String get humanizePresetNatural => 'Естественный';

  @override
  String get humanizePresetQuickNotes => 'Быстрый конспект';

  @override
  String get humanizePresetZero => 'Ровный';

  @override
  String get humanizeShuffleSeedButton => 'Перемешать (Seed)';

  @override
  String get humanizeMarginsSectionTitle => 'Отступы и поля';

  @override
  String get humanizeIndentRateLabel => 'Доля строк со сдвигом';

  @override
  String get humanizeIndentRangeLabel => 'Диапазон отступа (мин – макс)';

  @override
  String humanizeIndentRangeValue(String min, String max) {
    return '$min – $max пт';
  }

  @override
  String get humanizeLeftDriftLabel => 'Дрейф левого поля вниз по листу';

  @override
  String get humanizeRightMarginManualTitle => 'Ручное правое поле';

  @override
  String get humanizeRightMarginAutoSubtitle =>
      'Авто: ширина знака переноса + 2 пт';

  @override
  String humanizeRightMarginManualSubtitle(String value) {
    return 'Задано вручную: $value пт';
  }

  @override
  String get humanizeRightMarginLabel => 'Правое поле';

  @override
  String get humanizeMarginMarkLabel => 'Знак правого поля:';

  @override
  String get humanizeMarginMarkHyphen => 'Дефис -';

  @override
  String get humanizeMarginMarkEnDash => 'Тире –';

  @override
  String get humanizeMarginMarkEmDash => 'Длинное —';

  @override
  String get humanizeRightRaggednessLabel => 'Рваность правого края';

  @override
  String get humanizeHyphenationTitle => 'Русские переносы слов';

  @override
  String get humanizeHyphenationSubtitle =>
      'От 2 букв в слоге, гласные в обеих частях';

  @override
  String get humanizeLinesSectionTitle => 'Строки и базовая линия';

  @override
  String get humanizeLineSpacingJitterLabel =>
      'Разброс межстрочного расстояния';

  @override
  String get humanizeBaselineWaveAmpLabel => 'Волна базовой линии (амплитуда)';

  @override
  String get humanizeBaselineWavePeriodLabel => 'Период волны базовой линии';

  @override
  String get humanizeCharVerticalJitterLabel => 'Вертикальное дрожание букв';

  @override
  String get humanizeLettersSectionTitle => 'Буквы и перо';

  @override
  String get humanizeBaseSlantLabel => 'Базовый наклон букв';

  @override
  String get humanizeSlantJitterLabel => 'Случайный разброс наклона';

  @override
  String get humanizeCharRotationLabel => 'Микроповорот букв';

  @override
  String get humanizeCharScaleLabel => 'Вариация размера букв';

  @override
  String get humanizeWordSpacingLabel => 'Разброс межсловных пробелов';

  @override
  String get humanizeLetterSpacingLabel =>
      'Разброс трекинга (без разрыва calt)';

  @override
  String get humanizeSaltTitle => 'Чередовать OpenType salt-формы';

  @override
  String get humanizeSaltSubtitle =>
      'Альтернативные начертания букв (если есть в шрифте)';

  @override
  String get humanizeStrokePressureLabel => 'Вариация нажима / толщины штриха';

  @override
  String get humanizeInkOpacityLabel => 'Вариация насыщенности чернил';

  @override
  String get exportFormatsTitle => 'Форматы экспорта';

  @override
  String get exportPdfTitle => 'PDF (векторный с извлекаемым текстом)';

  @override
  String get exportPdfSubtitle => 'С подложкой, глифами шрифта и ToUnicode';

  @override
  String get exportSdocxTitle => 'Samsung Notes (.sdocx)';

  @override
  String get exportSdocxSubtitle => 'Редактируемые штрихи пера + подложка';

  @override
  String get exportSdocxPartsTitle => 'Разбивать на части (parts + ZIP)';

  @override
  String exportSdocxPagesPerPart(int count) {
    return 'Страниц в части: $count';
  }

  @override
  String exportSdocxMaxPartSize(int sizeKb) {
    return 'Макс. размер части: $sizeKb КБ';
  }

  @override
  String get exportSamsungPenProfileTitle => 'Профиль пера Samsung Notes';

  @override
  String get exportPenProfileWindows => 'Windows';

  @override
  String get exportPenProfileAndroid => 'Android';

  @override
  String get exportHinoteTitle => 'Huawei Notes (.hinote)';

  @override
  String get exportHinoteSubtitle =>
      'Редактируемые штрихи PENCILENGINE + PDF-подложка';

  @override
  String get exportTraceModeTitle => 'Режим трассировки штрихов';

  @override
  String get exportTraceModeFast => 'Быстрый';

  @override
  String get exportTraceModeHighAccuracy => 'Макс. точность';

  @override
  String get exportTraceModeFastDescription =>
      'Кэш штрихов по глифам с аффинными искажениями. Экспорт в разы быстрее, высокая точность контуров.';

  @override
  String get exportTraceModeHighAccuracyDescription =>
      'Рендер 576 dpi + скелетизация Zhang–Suen + субпиксельная подгонка (F1 > 99%). Подходит для финальной выгрузки.';

  @override
  String get exportDestinationTitle => 'Имя файла и сохранение';

  @override
  String get exportFileStemLabel => 'Имя файла (без расширения)';

  @override
  String get exportDefaultDirLabel => 'Папка по умолчанию (Документы)';

  @override
  String get exportPickDirButton => 'Папка...';

  @override
  String get exportAndroidHint =>
      'На Android файлы сохраняются во внутреннее хранилище, после чего их можно сохранить через системный диалог (SAF) или отправить в Samsung/Huawei Notes.';

  @override
  String get exportSelectFormatHint => 'Выберите хотя бы один формат';

  @override
  String exportStartButton(String formats) {
    return 'Экспортировать ($formats)';
  }

  @override
  String get exportPrerequisitesHint =>
      'Для экспорта нужен загруженный документ, шрифт и подложка.';

  @override
  String get exportIncompleteFallback => 'Экспорт не завершён.';

  @override
  String get exportPreparing => 'Подготовка экспорта...';

  @override
  String exportStageProgress(String stage, int current, int total) {
    return '$stage: стр. $current из $total';
  }

  @override
  String get exportCancelButton => 'Отменить';

  @override
  String exportCompletedTitle(int pageCount) {
    return 'Экспорт завершён ($pageCount стр.)';
  }

  @override
  String get exportSaveAsTooltip => 'Сохранить как...';

  @override
  String get exportShareTooltip => 'Поделиться';

  @override
  String get exportOpenFolderButton => 'Открыть папку';

  @override
  String get exportShareAllButton => 'Поделиться всеми';

  @override
  String get exportStageLayout => 'Вёрстка';

  @override
  String get exportStagePdf => 'PDF';

  @override
  String get exportStageTrace => 'Трассировка';

  @override
  String get exportStageSdocx => 'Samsung Notes';

  @override
  String get exportStageSdocxParts => 'Нарезка parts';

  @override
  String get exportStageHinote => 'Huawei Notes';

  @override
  String get exportStageDone => 'Готово';

  @override
  String get previewUpdating => 'Обновление...';

  @override
  String get previewToolView => 'Обзор';

  @override
  String get previewToolViewTooltip => 'Листать и масштабировать лист';

  @override
  String get previewToolEditText => 'Текст';

  @override
  String get previewToolEditTextTooltip =>
      'Инструмент редактирования текста на листе';

  @override
  String get previewToolMoveText => 'Двигать';

  @override
  String get previewToolMoveTextTooltip =>
      'Инструмент перемещения текста по листу';

  @override
  String get previewEditHint =>
      'Нажмите на любой абзац или заголовок на листе, чтобы изменить текст.';

  @override
  String get previewMoveBlockHint =>
      'Потяните нужный блок текста пальцем или мышью по листу.';

  @override
  String get previewMoveAllHint =>
      'Потяните лист, чтобы сместить весь текст целиком.';

  @override
  String get previewEditFullTextButton => 'Весь текст';

  @override
  String get previewAddBlockButton => 'Блок';

  @override
  String get previewMoveScopeBlock => 'Блок';

  @override
  String get previewMoveScopeAll => 'Весь текст';

  @override
  String previewMoveCoords(String x, String y) {
    return 'X $x  Y $y пт';
  }

  @override
  String get previewNoFontTitle => 'Шрифт не выбран';

  @override
  String get previewNoFontSubtitle =>
      'Загрузите пользовательский рукописный шрифт (.otf или .ttf), чтобы увидеть живое превью конспекта.';

  @override
  String get previewPickFontButton => 'Выбрать шрифт (.otf / .ttf)';

  @override
  String get previewNoDocumentTitle => 'Откройте текст для конспекта';

  @override
  String get previewNoDocumentSubtitle =>
      'Поддерживаются файлы TXT, Markdown, DOCX и текстовые PDF. На Windows файл можно перетащить прямо в окно.';

  @override
  String get previewLoadSampleButton => 'Загрузить пример текста';

  @override
  String get previewRenderingPage => 'Отрисовка страницы...';

  @override
  String get previewPrevPageTooltip => 'Предыдущая страница';

  @override
  String get previewNextPageTooltip => 'Следующая страница';

  @override
  String previewPageIndicator(int current, int total) {
    return 'Стр. $current из $total';
  }

  @override
  String get previewNoPages => 'Нет страниц';

  @override
  String get previewZoomOutTooltip => 'Уменьшить';

  @override
  String get previewZoomInTooltip => 'Увеличить';

  @override
  String get previewQualityFast => 'Быстро';

  @override
  String get previewQualitySharp => 'Чётко';

  @override
  String get previewQualityHd => 'HD';

  @override
  String get blockEditorNewTitle => 'Новый блок текста';

  @override
  String blockEditorEditTitle(int number) {
    return 'Редактировать блок #$number';
  }

  @override
  String get blockEditorDeleteTooltip => 'Удалить блок';

  @override
  String get blockKindParagraph => 'Абзац';

  @override
  String get blockKindH1 => 'Заголовок 1';

  @override
  String get blockKindH2 => 'Заголовок 2';

  @override
  String get blockKindH3 => 'Заголовок 3';

  @override
  String get blockKindList => 'Список';

  @override
  String get blockEditorTextLabel => 'Текст блока';

  @override
  String get blockEditorTextHint =>
      'Введите текст абзаца, заголовка или пункта списка...';

  @override
  String get blockEditorInsertBelow => 'Добавить блок ниже';

  @override
  String get fullTextEditorTitle => 'Весь текст конспекта';

  @override
  String get fullTextEditorBodyLabel =>
      'Текст (поддерживаются #, ##, ###, - , 1. )';

  @override
  String get onboardingCloseTooltip => 'Выключить обучение';

  @override
  String get onboardingDisableButton => 'Выключить';

  @override
  String onboardingCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get onboardingStep1Title => 'Импорт и правка текста';

  @override
  String get onboardingStep1Description =>
      'Откройте файл TXT, MD, DOCX или текстовый PDF (на Windows его можно перетащить прямо в окно) либо нажмите «Пример текста». После загрузки конспект сразу появится в превью в HD-качестве.';

  @override
  String get onboardingStep2Title => 'Шрифт и проверка символов';

  @override
  String get onboardingStep2Description =>
      'Загрузите любой рукописный шрифт в формате OTF или TTF. Приложение проверит кириллицу, букву Ё/ё, OpenType-связки и подберёт оптимальный кегль.';

  @override
  String get onboardingStep3Title => 'Бумага, своя сетка и чернила';

  @override
  String get onboardingStep3Description =>
      'Выбирайте клетку, линейку или чистый лист либо добавьте свою подложку (JPG/PNG/PDF) и откалибруйте строки и поля прямо поверх листа. Здесь же настраиваются цвет чернил и маркеры заголовков.';

  @override
  String get onboardingStep4Title => 'Живой почерк в реальном времени';

  @override
  String get onboardingStep4Description =>
      'Переключайте пресеты живости, нажимайте «Перемешать (Seed)» и двигайте ползунки отступов, волны строк, наклона и нажима — лист обновляется мгновенно прямо во время настройки.';

  @override
  String get onboardingStep5Title => 'Интерактивное HD-превью';

  @override
  String get onboardingStep5Description =>
      'Масштабируйте и двигайте лист мышью или жестами, перелистывайте страницы на нижней панели и при желании переключайте качество рендера между «Быстро», «Чётко» и «HD».';

  @override
  String get onboardingStep6Title => 'Экспорт в PDF, Samsung и Huawei Notes';

  @override
  String get onboardingStep6Description =>
      'Выгружайте сразу векторный PDF с текстом, редактируемые заметки Samsung Notes (.sdocx + части parts) и Huawei Notes (.hinote) в быстром режиме или режиме максимальной точности.';

  @override
  String errorScannedPdf(int pageCount) {
    return 'PDF не содержит текстового слоя (похоже на скан из $pageCount стр.). Распознайте текст (OCR) перед импортом.';
  }

  @override
  String errorUnsupportedDocumentFormat(String format) {
    return 'Формат «$format» не поддерживается. Доступны: .txt, .md, .docx, .pdf.';
  }

  @override
  String errorDocumentFileNotFound(String filePath) {
    return 'Файл не найден: $filePath';
  }

  @override
  String get errorDocxUnpackFailed => 'Не удалось распаковать DOCX-архив.';

  @override
  String get errorDocxMissingDocumentXml =>
      'В файле DOCX отсутствует word/document.xml.';

  @override
  String get errorDocxMissingBody =>
      'В word/document.xml отсутствует элемент w:body.';

  @override
  String errorDocxInvalidXml(String entryPath) {
    return 'Не удалось разобрать XML-файл $entryPath внутри DOCX.';
  }

  @override
  String get errorPdfOpenFailed => 'Не удалось открыть PDF-документ.';

  @override
  String get errorPdfEmpty => 'PDF-документ не содержит страниц.';

  @override
  String errorUnsupportedFontFormat(String ext) {
    return 'Неподдерживаемый формат шрифта «.$ext». Выберите файл .otf или .ttf.';
  }

  @override
  String get errorEmptyFontFile => 'Файл шрифта пустой.';

  @override
  String errorUnsupportedPaperFormat(String ext) {
    return 'Неподдерживаемый формат подложки «.$ext». Доступны: JPG, PNG, PDF.';
  }

  @override
  String get errorEmptyPaperFile => 'Файл подложки пустой.';

  @override
  String get errorInvalidPaperImage =>
      'Не удалось декодировать изображение подложки (JPG/PNG).';

  @override
  String get errorCannotDeleteBuiltInPaper =>
      'Нельзя удалить встроенный шаблон бумаги.';

  @override
  String get errorExportPrerequisitesMissing =>
      'Сначала выберите документ, шрифт и бумагу.';

  @override
  String get errorExportCancelled => 'Экспорт отменён.';

  @override
  String get sampleDocumentTitle => 'Физиология пищеварения';

  @override
  String get sampleDocumentMarkdown =>
      '# Физиология пищеварения\n\n## 1. Общая характеристика процесса\n\nПищеварение — это совокупность механических, химических и физиологических процессов расщепления питательных веществ до мономеров, способных всасываться в кровь и лимфу.\n\n- Полостное пищеварение протекает в просвете желудочно-кишечного тракта под действием ферментов соков.\n- Пристеночное (мембранное) пищеварение происходит на поверхности микроворсинок энтероцитов тонкой кишки.\n- Всасывание обеспечивает транспорт воды, солей, аминокислот, моносахаридов и липидов во внутреннюю среду организма.\n\n## 2. Основные этапы в отделах ЖКТ\n\n### Ротовая полость и пищевод\n\nВ ротовой полости пища измельчается, смачивается слюной и формируется пищевой комок. Амилаза слюны начинает гидролиз крахмала до декстринов и мальтозы.\n\n### Желудок и двенадцатиперстная кишка\n\n1. Желудочный сок содержит соляную кислоту, пепсиноген, слизь и внутренний фактор Касла.\n2. Поджелудочная железа выделяет трипсиноген, химотрипсиноген, липазу и панкреатическую амилазу.\n3. Жёлчь эмульгирует жиры, активирует липазу и облегчает всасывание жирорастворимых витаминов.';
}
