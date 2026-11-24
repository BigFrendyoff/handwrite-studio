// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get defaultDocumentTitle => 'Study Notes';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get apply => 'Apply';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get reset => 'Reset';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get done => 'Done';

  @override
  String get select => 'Select';

  @override
  String get unitPt => 'pt';

  @override
  String get unitPagesShort => 'p.';

  @override
  String unitBytes(int value) {
    return '$value B';
  }

  @override
  String unitKilobytes(String value) {
    return '$value KB';
  }

  @override
  String unitMegabytes(String value) {
    return '$value MB';
  }

  @override
  String get startupPreparingWorkspace => 'Preparing workspace...';

  @override
  String get tabDocument => 'Document';

  @override
  String get tabFontAndPaper => 'Font & Paper';

  @override
  String get tabHandwriting => 'Handwriting';

  @override
  String get tabExport => 'Export';

  @override
  String get noFontShort => 'No font';

  @override
  String get tooltipOpenDocument => 'Open document';

  @override
  String get tooltipShuffleSeed => 'Shuffle handwriting (Seed)';

  @override
  String get tooltipSwitchToLightTheme => 'Switch to light theme';

  @override
  String get tooltipSwitchToDarkTheme => 'Switch to dark theme';

  @override
  String get tooltipSwitchLanguage => 'Interface language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get tooltipHideOnboarding => 'Hide walkthrough hints';

  @override
  String get tooltipShowOnboarding => 'Show feature walkthrough';

  @override
  String get dropOverlayTitle => 'Drop file to import';

  @override
  String get dropOverlaySubtitle =>
      'Document (TXT / MD / DOCX / PDF), font (OTF / TTF), or paper (JPG / PNG)';

  @override
  String snackDocumentLoaded(String fileName) {
    return 'Document loaded: $fileName';
  }

  @override
  String snackFontLoaded(String fileName) {
    return 'Font loaded: $fileName';
  }

  @override
  String snackUnsupportedFile(String fileName) {
    return 'Unsupported file: $fileName';
  }

  @override
  String get dialogOpenDocumentTitle => 'Open document (TXT, MD, DOCX, PDF)';

  @override
  String get dialogPickFontTitle => 'Choose a font (.otf or .ttf)';

  @override
  String get dialogPickCustomPaperTitle =>
      'Choose custom paper (JPG, PNG, or PDF)';

  @override
  String get dialogPickExportDirTitle => 'Choose export folder';

  @override
  String dialogSaveFileTitle(String fileName) {
    return 'Save $fileName';
  }

  @override
  String get docImportCardTitle => 'Import Document';

  @override
  String get docClearTooltip => 'Clear document';

  @override
  String get docImportHintDesktop =>
      'Choose a file (.txt, .md, .docx, text .pdf) or drag and drop it into the window.';

  @override
  String get docImportHintMobile =>
      'Choose a file (.txt, .md, .docx, or text .pdf) from your device.';

  @override
  String get docOpenFileButton => 'Open File';

  @override
  String get docLoadSampleButton => 'Sample Text';

  @override
  String get docSkipItalicTitle => 'Skip source notes (*...*)';

  @override
  String get docSkipItalicSubtitle =>
      'Italic Markdown lines are excluded from the notes';

  @override
  String get docTextSectionTitle => 'Note Text';

  @override
  String get docTitleFieldLabel => 'Document title';

  @override
  String get docTitleFieldHint => 'e.g. Digestive System Physiology';

  @override
  String get docBodyFieldLabel =>
      'Content (Markdown supported: #, ##, ###, - , 1. )';

  @override
  String get docBodyFieldHint =>
      'Open a file or paste your notes right here...\n\n# Section Heading\nRegular paragraph text.\n- List item';

  @override
  String docBlockStats(int total, int headings, int listItems) {
    return 'Blocks in document: $total ($headings headings, $listItems list items)';
  }

  @override
  String get docScannedPdfBannerTitle => 'Scanned PDF without text layer';

  @override
  String get docImportErrorBannerTitle => 'Document import error';

  @override
  String docMetaPdfPages(int count) {
    return '$count PDF p.';
  }

  @override
  String docMetaSkippedNotes(int count) {
    return 'Skipped notes: $count';
  }

  @override
  String get paperPresetGrid => 'Squared Grid';

  @override
  String get paperPresetRuled => 'Ruled Sheet (Huawei)';

  @override
  String get paperPresetPlain => 'Plain White Sheet';

  @override
  String get fontSectionTitle => 'Font (OTF / TTF)';

  @override
  String get fontEmptyListHint =>
      'Click \"Add\" to load your own .otf or .ttf font.';

  @override
  String get fontDeleteTooltip => 'Delete font';

  @override
  String get fontBadgeCyrillic => 'Cyrillic';

  @override
  String get fontBadgeYo => 'Ё / ё';

  @override
  String get fontBadgeDigits => 'Digits';

  @override
  String get fontBadgeLiga => 'liga';

  @override
  String get fontBadgeCalt => 'calt';

  @override
  String get fontBadgeSalt => 'salt';

  @override
  String fontReportRecommendedSizes(String gridSize, String ruledSize) {
    return 'Rec. size: grid $gridSize pt • ruled $ruledSize pt';
  }

  @override
  String fontReportLowercaseO(String percent) {
    return ' • lowercase \"o\" $percent% em';
  }

  @override
  String fontReportMissingChars(int count, String chars) {
    return 'Missing in font ($count): $chars';
  }

  @override
  String fontReportReplacementsTitle(int count) {
    return 'Character fallbacks ($count)';
  }

  @override
  String fontReportReplacementPair(String source, String replacement) {
    return '\"$source\" → \"$replacement\"';
  }

  @override
  String get paperSectionTitle => 'Paper & Background';

  @override
  String get paperImportCustomButton => '+ Custom Grid';

  @override
  String paperMetricsLine1(String width, String height, String pitch) {
    return 'Sheet: $width × $height pt  •  Pitch: $pitch pt';
  }

  @override
  String paperMetricsLine2(String baseline, String left, int rows) {
    return '1st line: $baseline pt  •  Left margin: $left pt  •  Rows: $rows';
  }

  @override
  String get paperCalibrateButton => 'Calibrate Grid';

  @override
  String get inkSectionTitle => 'Ink, Font Size & Style';

  @override
  String get inkColorLabel => 'Ink color';

  @override
  String get inkPresetBlue => 'Blue pen';

  @override
  String get inkPresetBlack => 'Black';

  @override
  String get inkPresetDarkBlue => 'Dark blue';

  @override
  String get inkPresetGraphite => 'Graphite';

  @override
  String get inkPresetTeal => 'Teal';

  @override
  String get inkPresetPurple => 'Purple';

  @override
  String inkPresetTooltip(String label, String hex) {
    return '$label ($hex)';
  }

  @override
  String get inkCustomColorButton => 'Custom color';

  @override
  String bodySizeLabel(String size) {
    return 'Body font size: $size pt';
  }

  @override
  String valueInPt(String value) {
    return '$value pt';
  }

  @override
  String valuePlusMinusPt(String value) {
    return '±$value pt';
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
  String get autoBodySizePlaceholder => 'Auto-fit to grid/ruled lines';

  @override
  String autoBodySizeForPaper(String paperKind, String size) {
    return 'Auto-fit ($paperKind: $size pt)';
  }

  @override
  String get paperKindRuled => 'ruled';

  @override
  String get paperKindGrid => 'grid';

  @override
  String get notebookHighlightsTitle => 'Highlight headings with marker';

  @override
  String get notebookHighlightsSubtitle =>
      'Notebook mode (--notebook), colored underlines';

  @override
  String get huaweiSpacingTitle => 'Huawei profile spacing';

  @override
  String get huaweiSpacingSubtitle =>
      'Increased heading and list spacing for ruled sheets';

  @override
  String get replaceDashesTitle => 'Replace dashes with hyphen';

  @override
  String get replaceDashesSubtitle =>
      'For fonts without separate – and — glyphs';

  @override
  String get inkPickerDialogTitle => 'Pick Ink Color';

  @override
  String inkPickerPreviewLabel(String hex, int r, int g, int b) {
    return '$hex  •  RGB($r, $g, $b)';
  }

  @override
  String inkPickerHue(int degrees) {
    return 'Hue ($degrees°)';
  }

  @override
  String inkPickerSaturation(int percent) {
    return 'Saturation ($percent%)';
  }

  @override
  String inkPickerValue(int percent) {
    return 'Brightness ($percent%)';
  }

  @override
  String get inkPickerHexLabel => 'HEX code';

  @override
  String get inkPickerHexLengthError => 'Enter 6 HEX characters, e.g. #1447FF';

  @override
  String get inkPickerHexInvalidError => 'Invalid HEX characters';

  @override
  String get calibratorDialogTitle => 'Custom Grid Calibration';

  @override
  String get calibratorHint =>
      'Drag the red (1st line), orange (pitch), or blue (left margin) lines directly on the sheet.';

  @override
  String get calibratorNameLabel => 'Background name';

  @override
  String get calibratorBaselineLabel => '1st baseline';

  @override
  String get calibratorPitchLabel => 'Line pitch';

  @override
  String get calibratorLeftLabel => 'Left margin';

  @override
  String get calibratorTopLabel => 'Top margin';

  @override
  String get calibratorAutoRowsTitle => 'Auto-calculate row count';

  @override
  String get calibratorRowsPerPageLabel => 'Rows per page';

  @override
  String get humanizePresetsTitle => 'Humanize Presets';

  @override
  String humanizeSeedLabel(int seed) {
    return 'Seed: $seed';
  }

  @override
  String get humanizePresetNeat => 'Neat';

  @override
  String get humanizePresetNatural => 'Natural';

  @override
  String get humanizePresetQuickNotes => 'Quick Notes';

  @override
  String get humanizePresetZero => 'Uniform';

  @override
  String get humanizeShuffleSeedButton => 'Shuffle (Seed)';

  @override
  String get humanizeMarginsSectionTitle => 'Indents & Margins';

  @override
  String get humanizeIndentRateLabel => 'Indented lines ratio';

  @override
  String get humanizeIndentRangeLabel => 'Indent range (min – max)';

  @override
  String humanizeIndentRangeValue(String min, String max) {
    return '$min – $max pt';
  }

  @override
  String get humanizeLeftDriftLabel => 'Left margin drift down the page';

  @override
  String get humanizeRightMarginManualTitle => 'Manual right margin';

  @override
  String get humanizeRightMarginAutoSubtitle =>
      'Auto: hyphen mark width + 2 pt';

  @override
  String humanizeRightMarginManualSubtitle(String value) {
    return 'Manual: $value pt';
  }

  @override
  String get humanizeRightMarginLabel => 'Right margin';

  @override
  String get humanizeMarginMarkLabel => 'Right margin mark:';

  @override
  String get humanizeMarginMarkHyphen => 'Hyphen -';

  @override
  String get humanizeMarginMarkEnDash => 'En dash –';

  @override
  String get humanizeMarginMarkEmDash => 'Em dash —';

  @override
  String get humanizeRightRaggednessLabel => 'Right-edge raggedness';

  @override
  String get humanizeHyphenationTitle => 'Russian word hyphenation';

  @override
  String get humanizeHyphenationSubtitle => '≥ 2 letters, vowels in both parts';

  @override
  String get humanizeLinesSectionTitle => 'Lines & Baseline';

  @override
  String get humanizeLineSpacingJitterLabel => 'Line spacing jitter';

  @override
  String get humanizeBaselineWaveAmpLabel => 'Baseline wave amplitude';

  @override
  String get humanizeBaselineWavePeriodLabel => 'Baseline wave period';

  @override
  String get humanizeCharVerticalJitterLabel => 'Vertical character jitter';

  @override
  String get humanizeLettersSectionTitle => 'Letters & Pen';

  @override
  String get humanizeBaseSlantLabel => 'Base letter slant';

  @override
  String get humanizeSlantJitterLabel => 'Random slant spread';

  @override
  String get humanizeCharRotationLabel => 'Letter micro-rotation';

  @override
  String get humanizeCharScaleLabel => 'Letter scale variation';

  @override
  String get humanizeWordSpacingLabel => 'Word spacing jitter';

  @override
  String get humanizeLetterSpacingLabel => 'Tracking jitter (preserves calt)';

  @override
  String get humanizeSaltTitle => 'Alternate OpenType salt glyphs';

  @override
  String get humanizeSaltSubtitle =>
      'Use stylistic alternates when available in font';

  @override
  String get humanizeStrokePressureLabel =>
      'Pen pressure / stroke width variation';

  @override
  String get humanizeInkOpacityLabel => 'Ink opacity variation';

  @override
  String get exportFormatsTitle => 'Export Formats';

  @override
  String get exportPdfTitle => 'PDF (vector with searchable text)';

  @override
  String get exportPdfSubtitle =>
      'With paper background, embedded glyphs & ToUnicode';

  @override
  String get exportSdocxTitle => 'Samsung Notes (.sdocx)';

  @override
  String get exportSdocxSubtitle => 'Editable pen strokes + paper background';

  @override
  String get exportSdocxPartsTitle => 'Split into parts (parts + ZIP)';

  @override
  String exportSdocxPagesPerPart(int count) {
    return 'Pages per part: $count';
  }

  @override
  String exportSdocxMaxPartSize(int sizeKb) {
    return 'Max part size: $sizeKb KB';
  }

  @override
  String get exportSamsungPenProfileTitle => 'Samsung Notes pen profile';

  @override
  String get exportPenProfileWindows => 'Windows';

  @override
  String get exportPenProfileAndroid => 'Android';

  @override
  String get exportHinoteTitle => 'Huawei Notes (.hinote)';

  @override
  String get exportHinoteSubtitle =>
      'Editable PENCILENGINE strokes + PDF background';

  @override
  String get exportTraceModeTitle => 'Stroke Tracing Mode';

  @override
  String get exportTraceModeFast => 'Fast';

  @override
  String get exportTraceModeHighAccuracy => 'High Accuracy';

  @override
  String get exportTraceModeFastDescription =>
      'Cached per-glyph strokes with affine transforms. Much faster export with clean contours.';

  @override
  String get exportTraceModeHighAccuracyDescription =>
      '576 DPI rasterization + Zhang–Suen thinning + subpixel fitting (F1 > 99%). Best for final export.';

  @override
  String get exportDestinationTitle => 'File Name & Destination';

  @override
  String get exportFileStemLabel => 'File name (without extension)';

  @override
  String get exportDefaultDirLabel => 'Default folder (Documents)';

  @override
  String get exportPickDirButton => 'Folder...';

  @override
  String get exportAndroidHint =>
      'On Android, files are saved to app storage first, then you can save via the system dialog (SAF) or share to Samsung/Huawei Notes.';

  @override
  String get exportSelectFormatHint => 'Select at least one format';

  @override
  String exportStartButton(String formats) {
    return 'Export ($formats)';
  }

  @override
  String get exportPrerequisitesHint =>
      'Export requires a loaded document, font, and paper template.';

  @override
  String get exportIncompleteFallback => 'Export did not complete.';

  @override
  String get exportPreparing => 'Preparing export...';

  @override
  String exportStageProgress(String stage, int current, int total) {
    return '$stage: p. $current of $total';
  }

  @override
  String get exportCancelButton => 'Cancel';

  @override
  String exportCompletedTitle(int pageCount) {
    return 'Export complete ($pageCount p.)';
  }

  @override
  String get exportSaveAsTooltip => 'Save as...';

  @override
  String get exportShareTooltip => 'Share';

  @override
  String get exportOpenFolderButton => 'Open Folder';

  @override
  String get exportShareAllButton => 'Share All';

  @override
  String get exportStageLayout => 'Layout';

  @override
  String get exportStagePdf => 'PDF';

  @override
  String get exportStageTrace => 'Tracing';

  @override
  String get exportStageSdocx => 'Samsung Notes';

  @override
  String get exportStageSdocxParts => 'Splitting parts';

  @override
  String get exportStageHinote => 'Huawei Notes';

  @override
  String get exportStageDone => 'Done';

  @override
  String get previewUpdating => 'Updating...';

  @override
  String get previewToolView => 'View';

  @override
  String get previewToolViewTooltip => 'Pan and zoom the sheet';

  @override
  String get previewToolEditText => 'Text';

  @override
  String get previewToolEditTextTooltip => 'Edit text directly on the sheet';

  @override
  String get previewToolMoveText => 'Move';

  @override
  String get previewToolMoveTextTooltip => 'Move text blocks on the sheet';

  @override
  String get previewEditHint =>
      'Click any paragraph or heading on the sheet to edit its text.';

  @override
  String get previewMoveBlockHint =>
      'Drag any text block across the sheet with your mouse or finger.';

  @override
  String get previewMoveAllHint =>
      'Drag the sheet to shift the entire page text at once.';

  @override
  String get previewEditFullTextButton => 'Full Text';

  @override
  String get previewAddBlockButton => 'Block';

  @override
  String get previewMoveScopeBlock => 'Block';

  @override
  String get previewMoveScopeAll => 'All Text';

  @override
  String previewMoveCoords(String x, String y) {
    return 'X $x  Y $y pt';
  }

  @override
  String get previewNoFontTitle => 'No font selected';

  @override
  String get previewNoFontSubtitle =>
      'Load a custom handwriting font (.otf or .ttf) to see a live preview of your notes.';

  @override
  String get previewPickFontButton => 'Choose font (.otf / .ttf)';

  @override
  String get previewNoDocumentTitle => 'Open text for your notes';

  @override
  String get previewNoDocumentSubtitle =>
      'Supports TXT, Markdown, DOCX, and text PDFs. On Windows, you can drag and drop a file into the window.';

  @override
  String get previewLoadSampleButton => 'Load Sample Text';

  @override
  String get previewRenderingPage => 'Rendering page...';

  @override
  String get previewPrevPageTooltip => 'Previous page';

  @override
  String get previewNextPageTooltip => 'Next page';

  @override
  String previewPageIndicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get previewNoPages => 'No pages';

  @override
  String get previewZoomOutTooltip => 'Zoom out';

  @override
  String get previewZoomInTooltip => 'Zoom in';

  @override
  String get previewQualityFast => 'Fast';

  @override
  String get previewQualitySharp => 'Sharp';

  @override
  String get previewQualityHd => 'HD';

  @override
  String get blockEditorNewTitle => 'New Text Block';

  @override
  String blockEditorEditTitle(int number) {
    return 'Edit Block #$number';
  }

  @override
  String get blockEditorDeleteTooltip => 'Delete block';

  @override
  String get blockKindParagraph => 'Paragraph';

  @override
  String get blockKindH1 => 'Heading 1';

  @override
  String get blockKindH2 => 'Heading 2';

  @override
  String get blockKindH3 => 'Heading 3';

  @override
  String get blockKindList => 'List';

  @override
  String get blockEditorTextLabel => 'Block text';

  @override
  String get blockEditorTextHint =>
      'Enter paragraph, heading, or list item text...';

  @override
  String get blockEditorInsertBelow => 'Add block below';

  @override
  String get fullTextEditorTitle => 'Full Note Text';

  @override
  String get fullTextEditorBodyLabel => 'Text (supports #, ##, ###, - , 1. )';

  @override
  String get onboardingCloseTooltip => 'Disable walkthrough';

  @override
  String get onboardingDisableButton => 'Disable';

  @override
  String onboardingCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get onboardingStep1Title => 'Import & Edit Text';

  @override
  String get onboardingStep1Description =>
      'Open a TXT, MD, DOCX, or text PDF file (on Windows you can drag and drop it into the window) or click \"Sample Text\". Your notes will appear immediately in HD preview.';

  @override
  String get onboardingStep2Title => 'Font & Glyph Inspector';

  @override
  String get onboardingStep2Description =>
      'Load any custom OTF or TTF handwriting font. The app checks Cyrillic, Ё/ё, OpenType features, and picks an optimal font size.';

  @override
  String get onboardingStep3Title => 'Paper, Custom Grid & Ink';

  @override
  String get onboardingStep3Description =>
      'Choose grid, ruled, or plain paper, or import your own background (JPG/PNG/PDF) and calibrate lines and margins directly on the sheet. Ink color and heading highlighters are configured here too.';

  @override
  String get onboardingStep4Title => 'Real-Time Live Handwriting';

  @override
  String get onboardingStep4Description =>
      'Switch humanize presets, click \"Shuffle (Seed)\", and adjust sliders for indents, baseline wave, slant, and pen pressure — the preview updates instantaneously as you tune.';

  @override
  String get onboardingStep5Title => 'Interactive HD Preview';

  @override
  String get onboardingStep5Description =>
      'Zoom and pan the sheet with mouse or gestures, flip through pages on the bottom bar, and switch render quality between Fast, Sharp, and HD.';

  @override
  String get onboardingStep6Title => 'Export to PDF, Samsung & Huawei Notes';

  @override
  String get onboardingStep6Description =>
      'Export searchable vector PDFs, editable Samsung Notes (.sdocx + parts), and Huawei Notes (.hinote) in Fast or High Accuracy mode.';

  @override
  String errorScannedPdf(int pageCount) {
    return 'PDF has no text layer (looks like a $pageCount-page scan). Run OCR before importing.';
  }

  @override
  String errorUnsupportedDocumentFormat(String format) {
    return 'Format \"$format\" is not supported. Supported: .txt, .md, .docx, .pdf.';
  }

  @override
  String errorDocumentFileNotFound(String filePath) {
    return 'File not found: $filePath';
  }

  @override
  String get errorDocxUnpackFailed => 'Failed to unpack DOCX archive.';

  @override
  String get errorDocxMissingDocumentXml =>
      'DOCX file is missing word/document.xml.';

  @override
  String get errorDocxMissingBody =>
      'word/document.xml is missing the w:body element.';

  @override
  String errorDocxInvalidXml(String entryPath) {
    return 'Failed to parse XML entry $entryPath inside DOCX.';
  }

  @override
  String get errorPdfOpenFailed => 'Failed to open PDF document.';

  @override
  String get errorPdfEmpty => 'PDF document contains no pages.';

  @override
  String errorUnsupportedFontFormat(String ext) {
    return 'Unsupported font format \".$ext\". Choose an .otf or .ttf file.';
  }

  @override
  String get errorEmptyFontFile => 'Font file is empty.';

  @override
  String errorUnsupportedPaperFormat(String ext) {
    return 'Unsupported paper format \".$ext\". Supported: JPG, PNG, PDF.';
  }

  @override
  String get errorEmptyPaperFile => 'Paper file is empty.';

  @override
  String get errorInvalidPaperImage =>
      'Failed to decode paper image (JPG/PNG).';

  @override
  String get errorCannotDeleteBuiltInPaper =>
      'Cannot delete a built-in paper template.';

  @override
  String get errorExportPrerequisitesMissing =>
      'Please select a document, font, and paper first.';

  @override
  String get errorExportCancelled => 'Export cancelled.';

  @override
  String get sampleDocumentTitle => 'Digestive System Physiology';

  @override
  String get sampleDocumentMarkdown =>
      '# Digestive System Physiology\n\n## 1. General Overview\n\nDigestion is the coordinated set of mechanical, chemical, and physiological processes that break down nutrients into monomers capable of being absorbed into the blood and lymph.\n\n- Luminal digestion occurs in the lumen of the gastrointestinal tract under the action of secreted enzymes.\n- Membrane digestion takes place on the microvilli surface of small-intestine enterocytes.\n- Absorption transports water, electrolytes, amino acids, monosaccharides, and lipids into the internal environment.\n\n## 2. Main Stages Along the GI Tract\n\n### Oral Cavity and Esophagus\n\nIn the oral cavity, food is mechanically broken down, moistened with saliva, and shaped into a bolus. Salivary amylase begins starch hydrolysis into dextrins and maltose.\n\n### Stomach and Duodenum\n\n1. Gastric juice contains hydrochloric acid, pepsinogen, mucus, and intrinsic factor.\n2. The pancreas secretes trypsinogen, chymotrypsinogen, lipase, and pancreatic amylase.\n3. Bile emulsifies fats, activates lipase, and aids absorption of fat-soluble vitamins.';
}
