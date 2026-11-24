import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'locales/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @defaultDocumentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Конспект'**
  String get defaultDocumentTitle;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @apply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get apply;

  /// No description provided for @add.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @reset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get reset;

  /// No description provided for @next.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get next;

  /// No description provided for @back.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @done.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get done;

  /// No description provided for @select.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get select;

  /// No description provided for @unitPt.
  ///
  /// In ru, this message translates to:
  /// **'пт'**
  String get unitPt;

  /// No description provided for @unitPagesShort.
  ///
  /// In ru, this message translates to:
  /// **'стр.'**
  String get unitPagesShort;

  /// No description provided for @unitBytes.
  ///
  /// In ru, this message translates to:
  /// **'{value} Б'**
  String unitBytes(int value);

  /// No description provided for @unitKilobytes.
  ///
  /// In ru, this message translates to:
  /// **'{value} КБ'**
  String unitKilobytes(String value);

  /// No description provided for @unitMegabytes.
  ///
  /// In ru, this message translates to:
  /// **'{value} МБ'**
  String unitMegabytes(String value);

  /// No description provided for @startupPreparingWorkspace.
  ///
  /// In ru, this message translates to:
  /// **'Подготовка рабочего пространства...'**
  String get startupPreparingWorkspace;

  /// No description provided for @tabDocument.
  ///
  /// In ru, this message translates to:
  /// **'Документ'**
  String get tabDocument;

  /// No description provided for @tabFontAndPaper.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт и лист'**
  String get tabFontAndPaper;

  /// No description provided for @tabHandwriting.
  ///
  /// In ru, this message translates to:
  /// **'Почерк'**
  String get tabHandwriting;

  /// No description provided for @tabExport.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт'**
  String get tabExport;

  /// No description provided for @noFontShort.
  ///
  /// In ru, this message translates to:
  /// **'Без шрифта'**
  String get noFontShort;

  /// No description provided for @tooltipOpenDocument.
  ///
  /// In ru, this message translates to:
  /// **'Открыть документ'**
  String get tooltipOpenDocument;

  /// No description provided for @tooltipShuffleSeed.
  ///
  /// In ru, this message translates to:
  /// **'Перемешать почерк (Seed)'**
  String get tooltipShuffleSeed;

  /// No description provided for @tooltipSwitchToLightTheme.
  ///
  /// In ru, this message translates to:
  /// **'Переключить на светлую тему'**
  String get tooltipSwitchToLightTheme;

  /// No description provided for @tooltipSwitchToDarkTheme.
  ///
  /// In ru, this message translates to:
  /// **'Переключить на тёмную тему'**
  String get tooltipSwitchToDarkTheme;

  /// No description provided for @tooltipSwitchLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык интерфейса'**
  String get tooltipSwitchLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In ru, this message translates to:
  /// **'Системный'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @tooltipHideOnboarding.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть подсказки обучения'**
  String get tooltipHideOnboarding;

  /// No description provided for @tooltipShowOnboarding.
  ///
  /// In ru, this message translates to:
  /// **'Показать обучение по возможностям'**
  String get tooltipShowOnboarding;

  /// No description provided for @dropOverlayTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отпустите файл для импорта'**
  String get dropOverlayTitle;

  /// No description provided for @dropOverlaySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Документ (TXT / MD / DOCX / PDF), шрифт (OTF / TTF) или подложка (JPG / PNG)'**
  String get dropOverlaySubtitle;

  /// No description provided for @snackDocumentLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Загружен документ: {fileName}'**
  String snackDocumentLoaded(String fileName);

  /// No description provided for @snackFontLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Загружен шрифт: {fileName}'**
  String snackFontLoaded(String fileName);

  /// No description provided for @snackUnsupportedFile.
  ///
  /// In ru, this message translates to:
  /// **'Неподдерживаемый файл: {fileName}'**
  String snackUnsupportedFile(String fileName);

  /// No description provided for @dialogOpenDocumentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Открыть документ (TXT, MD, DOCX, PDF)'**
  String get dialogOpenDocumentTitle;

  /// No description provided for @dialogPickFontTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите шрифт (.otf или .ttf)'**
  String get dialogPickFontTitle;

  /// No description provided for @dialogPickCustomPaperTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите свою подложку (JPG, PNG или PDF)'**
  String get dialogPickCustomPaperTitle;

  /// No description provided for @dialogPickExportDirTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите папку для экспорта'**
  String get dialogPickExportDirTitle;

  /// No description provided for @dialogSaveFileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить {fileName}'**
  String dialogSaveFileTitle(String fileName);

  /// No description provided for @docImportCardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Импорт документа'**
  String get docImportCardTitle;

  /// No description provided for @docClearTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Очистить документ'**
  String get docClearTooltip;

  /// No description provided for @docImportHintDesktop.
  ///
  /// In ru, this message translates to:
  /// **'Выберите файл (.txt, .md, .docx, текстовый .pdf) или перетащите его в окно приложения.'**
  String get docImportHintDesktop;

  /// No description provided for @docImportHintMobile.
  ///
  /// In ru, this message translates to:
  /// **'Выберите файл (.txt, .md, .docx или текстовый .pdf) с устройства.'**
  String get docImportHintMobile;

  /// No description provided for @docOpenFileButton.
  ///
  /// In ru, this message translates to:
  /// **'Открыть файл'**
  String get docOpenFileButton;

  /// No description provided for @docLoadSampleButton.
  ///
  /// In ru, this message translates to:
  /// **'Пример текста'**
  String get docLoadSampleButton;

  /// No description provided for @docSkipItalicTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пропускать пометы источников (*...*)'**
  String get docSkipItalicTitle;

  /// No description provided for @docSkipItalicSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Строки курсивом в Markdown не попадают в конспект'**
  String get docSkipItalicSubtitle;

  /// No description provided for @docTextSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Текст конспекта'**
  String get docTextSectionTitle;

  /// No description provided for @docTitleFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок документа'**
  String get docTitleFieldLabel;

  /// No description provided for @docTitleFieldHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: Болезни органов пищеварения'**
  String get docTitleFieldHint;

  /// No description provided for @docBodyFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Содержимое (поддерживается Markdown: #, ##, ###, - , 1. )'**
  String get docBodyFieldLabel;

  /// No description provided for @docBodyFieldHint.
  ///
  /// In ru, this message translates to:
  /// **'Откройте файл или вставьте текст конспекта прямо сюда...\n\n# Заголовок раздела\nОбычный абзац текста.\n- Пункт списка'**
  String get docBodyFieldHint;

  /// No description provided for @docBlockStats.
  ///
  /// In ru, this message translates to:
  /// **'Блоков в документе: {total} ({headings} заголовков, {listItems} пунктов списка)'**
  String docBlockStats(int total, int headings, int listItems);

  /// No description provided for @docScannedPdfBannerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сканированный PDF без текстового слоя'**
  String get docScannedPdfBannerTitle;

  /// No description provided for @docImportErrorBannerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка импорта документа'**
  String get docImportErrorBannerTitle;

  /// No description provided for @docMetaPdfPages.
  ///
  /// In ru, this message translates to:
  /// **'{count} стр. PDF'**
  String docMetaPdfPages(int count);

  /// No description provided for @docMetaSkippedNotes.
  ///
  /// In ru, this message translates to:
  /// **'Пропущено помет: {count}'**
  String docMetaSkippedNotes(int count);

  /// No description provided for @paperPresetGrid.
  ///
  /// In ru, this message translates to:
  /// **'Клетка'**
  String get paperPresetGrid;

  /// No description provided for @paperPresetRuled.
  ///
  /// In ru, this message translates to:
  /// **'Линейка (Huawei)'**
  String get paperPresetRuled;

  /// No description provided for @paperPresetPlain.
  ///
  /// In ru, this message translates to:
  /// **'Чистый белый лист'**
  String get paperPresetPlain;

  /// No description provided for @fontSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт (OTF / TTF)'**
  String get fontSectionTitle;

  /// No description provided for @fontEmptyListHint.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите «Добавить», чтобы загрузить свой шрифт .otf или .ttf.'**
  String get fontEmptyListHint;

  /// No description provided for @fontDeleteTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Удалить шрифт'**
  String get fontDeleteTooltip;

  /// No description provided for @fontBadgeCyrillic.
  ///
  /// In ru, this message translates to:
  /// **'Кириллица'**
  String get fontBadgeCyrillic;

  /// No description provided for @fontBadgeYo.
  ///
  /// In ru, this message translates to:
  /// **'Ё / ё'**
  String get fontBadgeYo;

  /// No description provided for @fontBadgeDigits.
  ///
  /// In ru, this message translates to:
  /// **'Цифры'**
  String get fontBadgeDigits;

  /// No description provided for @fontBadgeLiga.
  ///
  /// In ru, this message translates to:
  /// **'liga'**
  String get fontBadgeLiga;

  /// No description provided for @fontBadgeCalt.
  ///
  /// In ru, this message translates to:
  /// **'calt'**
  String get fontBadgeCalt;

  /// No description provided for @fontBadgeSalt.
  ///
  /// In ru, this message translates to:
  /// **'salt'**
  String get fontBadgeSalt;

  /// No description provided for @fontReportRecommendedSizes.
  ///
  /// In ru, this message translates to:
  /// **'Рекоменд. кегль: клетка {gridSize} пт • линейка {ruledSize} пт'**
  String fontReportRecommendedSizes(String gridSize, String ruledSize);

  /// No description provided for @fontReportLowercaseO.
  ///
  /// In ru, this message translates to:
  /// **' • строчная «о» {percent}% em'**
  String fontReportLowercaseO(String percent);

  /// No description provided for @fontReportMissingChars.
  ///
  /// In ru, this message translates to:
  /// **'Нет в шрифте ({count}): {chars}'**
  String fontReportMissingChars(int count, String chars);

  /// No description provided for @fontReportReplacementsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Автозамены символов ({count})'**
  String fontReportReplacementsTitle(int count);

  /// No description provided for @fontReportReplacementPair.
  ///
  /// In ru, this message translates to:
  /// **'«{source}» → «{replacement}»'**
  String fontReportReplacementPair(String source, String replacement);

  /// No description provided for @paperSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бумага и подложка'**
  String get paperSectionTitle;

  /// No description provided for @paperImportCustomButton.
  ///
  /// In ru, this message translates to:
  /// **'+ Своя сетка'**
  String get paperImportCustomButton;

  /// No description provided for @paperMetricsLine1.
  ///
  /// In ru, this message translates to:
  /// **'Лист: {width} × {height} пт  •  Шаг: {pitch} пт'**
  String paperMetricsLine1(String width, String height, String pitch);

  /// No description provided for @paperMetricsLine2.
  ///
  /// In ru, this message translates to:
  /// **'1-я строка: {baseline} пт  •  Левое поле: {left} пт  •  Строк: {rows}'**
  String paperMetricsLine2(String baseline, String left, int rows);

  /// No description provided for @paperCalibrateButton.
  ///
  /// In ru, this message translates to:
  /// **'Калибровать сетку'**
  String get paperCalibrateButton;

  /// No description provided for @inkSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чернила, кегль и оформление'**
  String get inkSectionTitle;

  /// No description provided for @inkColorLabel.
  ///
  /// In ru, this message translates to:
  /// **'Цвет чернил'**
  String get inkColorLabel;

  /// No description provided for @inkPresetBlue.
  ///
  /// In ru, this message translates to:
  /// **'Синяя ручка'**
  String get inkPresetBlue;

  /// No description provided for @inkPresetBlack.
  ///
  /// In ru, this message translates to:
  /// **'Чёрная'**
  String get inkPresetBlack;

  /// No description provided for @inkPresetDarkBlue.
  ///
  /// In ru, this message translates to:
  /// **'Тёмно-синяя'**
  String get inkPresetDarkBlue;

  /// No description provided for @inkPresetGraphite.
  ///
  /// In ru, this message translates to:
  /// **'Графит'**
  String get inkPresetGraphite;

  /// No description provided for @inkPresetTeal.
  ///
  /// In ru, this message translates to:
  /// **'Бирюзовая'**
  String get inkPresetTeal;

  /// No description provided for @inkPresetPurple.
  ///
  /// In ru, this message translates to:
  /// **'Фиолетовая'**
  String get inkPresetPurple;

  /// No description provided for @inkPresetTooltip.
  ///
  /// In ru, this message translates to:
  /// **'{label} ({hex})'**
  String inkPresetTooltip(String label, String hex);

  /// No description provided for @inkCustomColorButton.
  ///
  /// In ru, this message translates to:
  /// **'Свой цвет'**
  String get inkCustomColorButton;

  /// No description provided for @bodySizeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Кегль основного текста: {size} пт'**
  String bodySizeLabel(String size);

  /// No description provided for @valueInPt.
  ///
  /// In ru, this message translates to:
  /// **'{value} пт'**
  String valueInPt(String value);

  /// No description provided for @valuePlusMinusPt.
  ///
  /// In ru, this message translates to:
  /// **'±{value} пт'**
  String valuePlusMinusPt(String value);

  /// No description provided for @valueDegrees.
  ///
  /// In ru, this message translates to:
  /// **'{value}°'**
  String valueDegrees(String value);

  /// No description provided for @valuePlusMinusDegrees.
  ///
  /// In ru, this message translates to:
  /// **'±{value}°'**
  String valuePlusMinusDegrees(String value);

  /// No description provided for @valuePercent.
  ///
  /// In ru, this message translates to:
  /// **'{value}%'**
  String valuePercent(String value);

  /// No description provided for @valuePlusMinusPercent.
  ///
  /// In ru, this message translates to:
  /// **'±{value}%'**
  String valuePlusMinusPercent(String value);

  /// No description provided for @autoBodySizePlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Автоподбор по клетке/линейке'**
  String get autoBodySizePlaceholder;

  /// No description provided for @autoBodySizeForPaper.
  ///
  /// In ru, this message translates to:
  /// **'Автоподбор ({paperKind}: {size} пт)'**
  String autoBodySizeForPaper(String paperKind, String size);

  /// No description provided for @paperKindRuled.
  ///
  /// In ru, this message translates to:
  /// **'линейка'**
  String get paperKindRuled;

  /// No description provided for @paperKindGrid.
  ///
  /// In ru, this message translates to:
  /// **'клетка'**
  String get paperKindGrid;

  /// No description provided for @notebookHighlightsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выделять заголовки маркером'**
  String get notebookHighlightsTitle;

  /// No description provided for @notebookHighlightsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Режим тетради (--notebook), цветные линии'**
  String get notebookHighlightsSubtitle;

  /// No description provided for @huaweiSpacingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Интервалы профиля Huawei'**
  String get huaweiSpacingTitle;

  /// No description provided for @huaweiSpacingSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Увеличенные отбивки заголовков и списков для линейки'**
  String get huaweiSpacingSubtitle;

  /// No description provided for @replaceDashesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заменять тире на дефис'**
  String get replaceDashesTitle;

  /// No description provided for @replaceDashesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Для шрифтов без отдельных глифов – и —'**
  String get replaceDashesSubtitle;

  /// No description provided for @inkPickerDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выбор цвета чернил'**
  String get inkPickerDialogTitle;

  /// No description provided for @inkPickerPreviewLabel.
  ///
  /// In ru, this message translates to:
  /// **'{hex}  •  RGB({r}, {g}, {b})'**
  String inkPickerPreviewLabel(String hex, int r, int g, int b);

  /// No description provided for @inkPickerHue.
  ///
  /// In ru, this message translates to:
  /// **'Оттенок ({degrees}°)'**
  String inkPickerHue(int degrees);

  /// No description provided for @inkPickerSaturation.
  ///
  /// In ru, this message translates to:
  /// **'Насыщенность ({percent}%)'**
  String inkPickerSaturation(int percent);

  /// No description provided for @inkPickerValue.
  ///
  /// In ru, this message translates to:
  /// **'Яркость ({percent}%)'**
  String inkPickerValue(int percent);

  /// No description provided for @inkPickerHexLabel.
  ///
  /// In ru, this message translates to:
  /// **'HEX-код'**
  String get inkPickerHexLabel;

  /// No description provided for @inkPickerHexLengthError.
  ///
  /// In ru, this message translates to:
  /// **'Введите 6 HEX-символов, например #1447FF'**
  String get inkPickerHexLengthError;

  /// No description provided for @inkPickerHexInvalidError.
  ///
  /// In ru, this message translates to:
  /// **'Недопустимые HEX-символы'**
  String get inkPickerHexInvalidError;

  /// No description provided for @calibratorDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Калибровка пользовательской сетки'**
  String get calibratorDialogTitle;

  /// No description provided for @calibratorHint.
  ///
  /// In ru, this message translates to:
  /// **'Тяните красную (1-я строка), оранжевую (шаг) или синюю (левое поле) линии прямо по листу.'**
  String get calibratorHint;

  /// No description provided for @calibratorNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название подложки'**
  String get calibratorNameLabel;

  /// No description provided for @calibratorBaselineLabel.
  ///
  /// In ru, this message translates to:
  /// **'1-я базовая строка (baseline)'**
  String get calibratorBaselineLabel;

  /// No description provided for @calibratorPitchLabel.
  ///
  /// In ru, this message translates to:
  /// **'Шаг между строками (pitch)'**
  String get calibratorPitchLabel;

  /// No description provided for @calibratorLeftLabel.
  ///
  /// In ru, this message translates to:
  /// **'Левое поле (left)'**
  String get calibratorLeftLabel;

  /// No description provided for @calibratorTopLabel.
  ///
  /// In ru, this message translates to:
  /// **'Верхний отступ (top)'**
  String get calibratorTopLabel;

  /// No description provided for @calibratorAutoRowsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Авторасчёт числа строк'**
  String get calibratorAutoRowsTitle;

  /// No description provided for @calibratorRowsPerPageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Строк на странице'**
  String get calibratorRowsPerPageLabel;

  /// No description provided for @humanizePresetsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пресеты живости'**
  String get humanizePresetsTitle;

  /// No description provided for @humanizeSeedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Seed: {seed}'**
  String humanizeSeedLabel(int seed);

  /// No description provided for @humanizePresetNeat.
  ///
  /// In ru, this message translates to:
  /// **'Аккуратный'**
  String get humanizePresetNeat;

  /// No description provided for @humanizePresetNatural.
  ///
  /// In ru, this message translates to:
  /// **'Естественный'**
  String get humanizePresetNatural;

  /// No description provided for @humanizePresetQuickNotes.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый конспект'**
  String get humanizePresetQuickNotes;

  /// No description provided for @humanizePresetZero.
  ///
  /// In ru, this message translates to:
  /// **'Ровный'**
  String get humanizePresetZero;

  /// No description provided for @humanizeShuffleSeedButton.
  ///
  /// In ru, this message translates to:
  /// **'Перемешать (Seed)'**
  String get humanizeShuffleSeedButton;

  /// No description provided for @humanizeMarginsSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отступы и поля'**
  String get humanizeMarginsSectionTitle;

  /// No description provided for @humanizeIndentRateLabel.
  ///
  /// In ru, this message translates to:
  /// **'Доля строк со сдвигом'**
  String get humanizeIndentRateLabel;

  /// No description provided for @humanizeIndentRangeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Диапазон отступа (мин – макс)'**
  String get humanizeIndentRangeLabel;

  /// No description provided for @humanizeIndentRangeValue.
  ///
  /// In ru, this message translates to:
  /// **'{min} – {max} пт'**
  String humanizeIndentRangeValue(String min, String max);

  /// No description provided for @humanizeLeftDriftLabel.
  ///
  /// In ru, this message translates to:
  /// **'Дрейф левого поля вниз по листу'**
  String get humanizeLeftDriftLabel;

  /// No description provided for @humanizeRightMarginManualTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ручное правое поле'**
  String get humanizeRightMarginManualTitle;

  /// No description provided for @humanizeRightMarginAutoSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Авто: ширина знака переноса + 2 пт'**
  String get humanizeRightMarginAutoSubtitle;

  /// No description provided for @humanizeRightMarginManualSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Задано вручную: {value} пт'**
  String humanizeRightMarginManualSubtitle(String value);

  /// No description provided for @humanizeRightMarginLabel.
  ///
  /// In ru, this message translates to:
  /// **'Правое поле'**
  String get humanizeRightMarginLabel;

  /// No description provided for @humanizeMarginMarkLabel.
  ///
  /// In ru, this message translates to:
  /// **'Знак правого поля:'**
  String get humanizeMarginMarkLabel;

  /// No description provided for @humanizeMarginMarkHyphen.
  ///
  /// In ru, this message translates to:
  /// **'Дефис -'**
  String get humanizeMarginMarkHyphen;

  /// No description provided for @humanizeMarginMarkEnDash.
  ///
  /// In ru, this message translates to:
  /// **'Тире –'**
  String get humanizeMarginMarkEnDash;

  /// No description provided for @humanizeMarginMarkEmDash.
  ///
  /// In ru, this message translates to:
  /// **'Длинное —'**
  String get humanizeMarginMarkEmDash;

  /// No description provided for @humanizeRightRaggednessLabel.
  ///
  /// In ru, this message translates to:
  /// **'Рваность правого края'**
  String get humanizeRightRaggednessLabel;

  /// No description provided for @humanizeHyphenationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Русские переносы слов'**
  String get humanizeHyphenationTitle;

  /// No description provided for @humanizeHyphenationSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'От 2 букв в слоге, гласные в обеих частях'**
  String get humanizeHyphenationSubtitle;

  /// No description provided for @humanizeLinesSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Строки и базовая линия'**
  String get humanizeLinesSectionTitle;

  /// No description provided for @humanizeLineSpacingJitterLabel.
  ///
  /// In ru, this message translates to:
  /// **'Разброс межстрочного расстояния'**
  String get humanizeLineSpacingJitterLabel;

  /// No description provided for @humanizeBaselineWaveAmpLabel.
  ///
  /// In ru, this message translates to:
  /// **'Волна базовой линии (амплитуда)'**
  String get humanizeBaselineWaveAmpLabel;

  /// No description provided for @humanizeBaselineWavePeriodLabel.
  ///
  /// In ru, this message translates to:
  /// **'Период волны базовой линии'**
  String get humanizeBaselineWavePeriodLabel;

  /// No description provided for @humanizeCharVerticalJitterLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вертикальное дрожание букв'**
  String get humanizeCharVerticalJitterLabel;

  /// No description provided for @humanizeLettersSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Буквы и перо'**
  String get humanizeLettersSectionTitle;

  /// No description provided for @humanizeBaseSlantLabel.
  ///
  /// In ru, this message translates to:
  /// **'Базовый наклон букв'**
  String get humanizeBaseSlantLabel;

  /// No description provided for @humanizeSlantJitterLabel.
  ///
  /// In ru, this message translates to:
  /// **'Случайный разброс наклона'**
  String get humanizeSlantJitterLabel;

  /// No description provided for @humanizeCharRotationLabel.
  ///
  /// In ru, this message translates to:
  /// **'Микроповорот букв'**
  String get humanizeCharRotationLabel;

  /// No description provided for @humanizeCharScaleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вариация размера букв'**
  String get humanizeCharScaleLabel;

  /// No description provided for @humanizeWordSpacingLabel.
  ///
  /// In ru, this message translates to:
  /// **'Разброс межсловных пробелов'**
  String get humanizeWordSpacingLabel;

  /// No description provided for @humanizeLetterSpacingLabel.
  ///
  /// In ru, this message translates to:
  /// **'Разброс трекинга (без разрыва calt)'**
  String get humanizeLetterSpacingLabel;

  /// No description provided for @humanizeSaltTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чередовать OpenType salt-формы'**
  String get humanizeSaltTitle;

  /// No description provided for @humanizeSaltSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Альтернативные начертания букв (если есть в шрифте)'**
  String get humanizeSaltSubtitle;

  /// No description provided for @humanizeStrokePressureLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вариация нажима / толщины штриха'**
  String get humanizeStrokePressureLabel;

  /// No description provided for @humanizeInkOpacityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Вариация насыщенности чернил'**
  String get humanizeInkOpacityLabel;

  /// No description provided for @exportFormatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Форматы экспорта'**
  String get exportFormatsTitle;

  /// No description provided for @exportPdfTitle.
  ///
  /// In ru, this message translates to:
  /// **'PDF (векторный с извлекаемым текстом)'**
  String get exportPdfTitle;

  /// No description provided for @exportPdfSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'С подложкой, глифами шрифта и ToUnicode'**
  String get exportPdfSubtitle;

  /// No description provided for @exportSdocxTitle.
  ///
  /// In ru, this message translates to:
  /// **'Samsung Notes (.sdocx)'**
  String get exportSdocxTitle;

  /// No description provided for @exportSdocxSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактируемые штрихи пера + подложка'**
  String get exportSdocxSubtitle;

  /// No description provided for @exportSdocxPartsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Разбивать на части (parts + ZIP)'**
  String get exportSdocxPartsTitle;

  /// No description provided for @exportSdocxPagesPerPart.
  ///
  /// In ru, this message translates to:
  /// **'Страниц в части: {count}'**
  String exportSdocxPagesPerPart(int count);

  /// No description provided for @exportSdocxMaxPartSize.
  ///
  /// In ru, this message translates to:
  /// **'Макс. размер части: {sizeKb} КБ'**
  String exportSdocxMaxPartSize(int sizeKb);

  /// No description provided for @exportSamsungPenProfileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль пера Samsung Notes'**
  String get exportSamsungPenProfileTitle;

  /// No description provided for @exportPenProfileWindows.
  ///
  /// In ru, this message translates to:
  /// **'Windows'**
  String get exportPenProfileWindows;

  /// No description provided for @exportPenProfileAndroid.
  ///
  /// In ru, this message translates to:
  /// **'Android'**
  String get exportPenProfileAndroid;

  /// No description provided for @exportHinoteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Huawei Notes (.hinote)'**
  String get exportHinoteTitle;

  /// No description provided for @exportHinoteSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактируемые штрихи PENCILENGINE + PDF-подложка'**
  String get exportHinoteSubtitle;

  /// No description provided for @exportTraceModeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Режим трассировки штрихов'**
  String get exportTraceModeTitle;

  /// No description provided for @exportTraceModeFast.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый'**
  String get exportTraceModeFast;

  /// No description provided for @exportTraceModeHighAccuracy.
  ///
  /// In ru, this message translates to:
  /// **'Макс. точность'**
  String get exportTraceModeHighAccuracy;

  /// No description provided for @exportTraceModeFastDescription.
  ///
  /// In ru, this message translates to:
  /// **'Кэш штрихов по глифам с аффинными искажениями. Экспорт в разы быстрее, высокая точность контуров.'**
  String get exportTraceModeFastDescription;

  /// No description provided for @exportTraceModeHighAccuracyDescription.
  ///
  /// In ru, this message translates to:
  /// **'Рендер 576 dpi + скелетизация Zhang–Suen + субпиксельная подгонка (F1 > 99%). Подходит для финальной выгрузки.'**
  String get exportTraceModeHighAccuracyDescription;

  /// No description provided for @exportDestinationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Имя файла и сохранение'**
  String get exportDestinationTitle;

  /// No description provided for @exportFileStemLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя файла (без расширения)'**
  String get exportFileStemLabel;

  /// No description provided for @exportDefaultDirLabel.
  ///
  /// In ru, this message translates to:
  /// **'Папка по умолчанию (Документы)'**
  String get exportDefaultDirLabel;

  /// No description provided for @exportPickDirButton.
  ///
  /// In ru, this message translates to:
  /// **'Папка...'**
  String get exportPickDirButton;

  /// No description provided for @exportAndroidHint.
  ///
  /// In ru, this message translates to:
  /// **'На Android файлы сохраняются во внутреннее хранилище, после чего их можно сохранить через системный диалог (SAF) или отправить в Samsung/Huawei Notes.'**
  String get exportAndroidHint;

  /// No description provided for @exportSelectFormatHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите хотя бы один формат'**
  String get exportSelectFormatHint;

  /// No description provided for @exportStartButton.
  ///
  /// In ru, this message translates to:
  /// **'Экспортировать ({formats})'**
  String exportStartButton(String formats);

  /// No description provided for @exportPrerequisitesHint.
  ///
  /// In ru, this message translates to:
  /// **'Для экспорта нужен загруженный документ, шрифт и подложка.'**
  String get exportPrerequisitesHint;

  /// No description provided for @exportIncompleteFallback.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт не завершён.'**
  String get exportIncompleteFallback;

  /// No description provided for @exportPreparing.
  ///
  /// In ru, this message translates to:
  /// **'Подготовка экспорта...'**
  String get exportPreparing;

  /// No description provided for @exportStageProgress.
  ///
  /// In ru, this message translates to:
  /// **'{stage}: стр. {current} из {total}'**
  String exportStageProgress(String stage, int current, int total);

  /// No description provided for @exportCancelButton.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get exportCancelButton;

  /// No description provided for @exportCompletedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт завершён ({pageCount} стр.)'**
  String exportCompletedTitle(int pageCount);

  /// No description provided for @exportSaveAsTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить как...'**
  String get exportSaveAsTooltip;

  /// No description provided for @exportShareTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get exportShareTooltip;

  /// No description provided for @exportOpenFolderButton.
  ///
  /// In ru, this message translates to:
  /// **'Открыть папку'**
  String get exportOpenFolderButton;

  /// No description provided for @exportShareAllButton.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться всеми'**
  String get exportShareAllButton;

  /// No description provided for @exportStageLayout.
  ///
  /// In ru, this message translates to:
  /// **'Вёрстка'**
  String get exportStageLayout;

  /// No description provided for @exportStagePdf.
  ///
  /// In ru, this message translates to:
  /// **'PDF'**
  String get exportStagePdf;

  /// No description provided for @exportStageTrace.
  ///
  /// In ru, this message translates to:
  /// **'Трассировка'**
  String get exportStageTrace;

  /// No description provided for @exportStageSdocx.
  ///
  /// In ru, this message translates to:
  /// **'Samsung Notes'**
  String get exportStageSdocx;

  /// No description provided for @exportStageSdocxParts.
  ///
  /// In ru, this message translates to:
  /// **'Нарезка parts'**
  String get exportStageSdocxParts;

  /// No description provided for @exportStageHinote.
  ///
  /// In ru, this message translates to:
  /// **'Huawei Notes'**
  String get exportStageHinote;

  /// No description provided for @exportStageDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get exportStageDone;

  /// No description provided for @previewUpdating.
  ///
  /// In ru, this message translates to:
  /// **'Обновление...'**
  String get previewUpdating;

  /// No description provided for @previewToolView.
  ///
  /// In ru, this message translates to:
  /// **'Обзор'**
  String get previewToolView;

  /// No description provided for @previewToolViewTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Листать и масштабировать лист'**
  String get previewToolViewTooltip;

  /// No description provided for @previewToolEditText.
  ///
  /// In ru, this message translates to:
  /// **'Текст'**
  String get previewToolEditText;

  /// No description provided for @previewToolEditTextTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Инструмент редактирования текста на листе'**
  String get previewToolEditTextTooltip;

  /// No description provided for @previewToolMoveText.
  ///
  /// In ru, this message translates to:
  /// **'Двигать'**
  String get previewToolMoveText;

  /// No description provided for @previewToolMoveTextTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Инструмент перемещения текста по листу'**
  String get previewToolMoveTextTooltip;

  /// No description provided for @previewEditHint.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на любой абзац или заголовок на листе, чтобы изменить текст.'**
  String get previewEditHint;

  /// No description provided for @previewMoveBlockHint.
  ///
  /// In ru, this message translates to:
  /// **'Потяните нужный блок текста пальцем или мышью по листу.'**
  String get previewMoveBlockHint;

  /// No description provided for @previewMoveAllHint.
  ///
  /// In ru, this message translates to:
  /// **'Потяните лист, чтобы сместить весь текст целиком.'**
  String get previewMoveAllHint;

  /// No description provided for @previewEditFullTextButton.
  ///
  /// In ru, this message translates to:
  /// **'Весь текст'**
  String get previewEditFullTextButton;

  /// No description provided for @previewAddBlockButton.
  ///
  /// In ru, this message translates to:
  /// **'Блок'**
  String get previewAddBlockButton;

  /// No description provided for @previewMoveScopeBlock.
  ///
  /// In ru, this message translates to:
  /// **'Блок'**
  String get previewMoveScopeBlock;

  /// No description provided for @previewMoveScopeAll.
  ///
  /// In ru, this message translates to:
  /// **'Весь текст'**
  String get previewMoveScopeAll;

  /// No description provided for @previewMoveCoords.
  ///
  /// In ru, this message translates to:
  /// **'X {x}  Y {y} пт'**
  String previewMoveCoords(String x, String y);

  /// No description provided for @previewNoFontTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт не выбран'**
  String get previewNoFontTitle;

  /// No description provided for @previewNoFontSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Загрузите пользовательский рукописный шрифт (.otf или .ttf), чтобы увидеть живое превью конспекта.'**
  String get previewNoFontSubtitle;

  /// No description provided for @previewPickFontButton.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать шрифт (.otf / .ttf)'**
  String get previewPickFontButton;

  /// No description provided for @previewNoDocumentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Откройте текст для конспекта'**
  String get previewNoDocumentTitle;

  /// No description provided for @previewNoDocumentSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Поддерживаются файлы TXT, Markdown, DOCX и текстовые PDF. На Windows файл можно перетащить прямо в окно.'**
  String get previewNoDocumentSubtitle;

  /// No description provided for @previewLoadSampleButton.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить пример текста'**
  String get previewLoadSampleButton;

  /// No description provided for @previewRenderingPage.
  ///
  /// In ru, this message translates to:
  /// **'Отрисовка страницы...'**
  String get previewRenderingPage;

  /// No description provided for @previewPrevPageTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущая страница'**
  String get previewPrevPageTooltip;

  /// No description provided for @previewNextPageTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Следующая страница'**
  String get previewNextPageTooltip;

  /// No description provided for @previewPageIndicator.
  ///
  /// In ru, this message translates to:
  /// **'Стр. {current} из {total}'**
  String previewPageIndicator(int current, int total);

  /// No description provided for @previewNoPages.
  ///
  /// In ru, this message translates to:
  /// **'Нет страниц'**
  String get previewNoPages;

  /// No description provided for @previewZoomOutTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Уменьшить'**
  String get previewZoomOutTooltip;

  /// No description provided for @previewZoomInTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Увеличить'**
  String get previewZoomInTooltip;

  /// No description provided for @previewQualityFast.
  ///
  /// In ru, this message translates to:
  /// **'Быстро'**
  String get previewQualityFast;

  /// No description provided for @previewQualitySharp.
  ///
  /// In ru, this message translates to:
  /// **'Чётко'**
  String get previewQualitySharp;

  /// No description provided for @previewQualityHd.
  ///
  /// In ru, this message translates to:
  /// **'HD'**
  String get previewQualityHd;

  /// No description provided for @blockEditorNewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новый блок текста'**
  String get blockEditorNewTitle;

  /// No description provided for @blockEditorEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать блок #{number}'**
  String blockEditorEditTitle(int number);

  /// No description provided for @blockEditorDeleteTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Удалить блок'**
  String get blockEditorDeleteTooltip;

  /// No description provided for @blockKindParagraph.
  ///
  /// In ru, this message translates to:
  /// **'Абзац'**
  String get blockKindParagraph;

  /// No description provided for @blockKindH1.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок 1'**
  String get blockKindH1;

  /// No description provided for @blockKindH2.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок 2'**
  String get blockKindH2;

  /// No description provided for @blockKindH3.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок 3'**
  String get blockKindH3;

  /// No description provided for @blockKindList.
  ///
  /// In ru, this message translates to:
  /// **'Список'**
  String get blockKindList;

  /// No description provided for @blockEditorTextLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст блока'**
  String get blockEditorTextLabel;

  /// No description provided for @blockEditorTextHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите текст абзаца, заголовка или пункта списка...'**
  String get blockEditorTextHint;

  /// No description provided for @blockEditorInsertBelow.
  ///
  /// In ru, this message translates to:
  /// **'Добавить блок ниже'**
  String get blockEditorInsertBelow;

  /// No description provided for @fullTextEditorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Весь текст конспекта'**
  String get fullTextEditorTitle;

  /// No description provided for @fullTextEditorBodyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст (поддерживаются #, ##, ###, - , 1. )'**
  String get fullTextEditorBodyLabel;

  /// No description provided for @onboardingCloseTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Выключить обучение'**
  String get onboardingCloseTooltip;

  /// No description provided for @onboardingDisableButton.
  ///
  /// In ru, this message translates to:
  /// **'Выключить'**
  String get onboardingDisableButton;

  /// No description provided for @onboardingCounter.
  ///
  /// In ru, this message translates to:
  /// **'{current} / {total}'**
  String onboardingCounter(int current, int total);

  /// No description provided for @onboardingStep1Title.
  ///
  /// In ru, this message translates to:
  /// **'Импорт и правка текста'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Description.
  ///
  /// In ru, this message translates to:
  /// **'Откройте файл TXT, MD, DOCX или текстовый PDF (на Windows его можно перетащить прямо в окно) либо нажмите «Пример текста». После загрузки конспект сразу появится в превью в HD-качестве.'**
  String get onboardingStep1Description;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт и проверка символов'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Description.
  ///
  /// In ru, this message translates to:
  /// **'Загрузите любой рукописный шрифт в формате OTF или TTF. Приложение проверит кириллицу, букву Ё/ё, OpenType-связки и подберёт оптимальный кегль.'**
  String get onboardingStep2Description;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In ru, this message translates to:
  /// **'Бумага, своя сетка и чернила'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Description.
  ///
  /// In ru, this message translates to:
  /// **'Выбирайте клетку, линейку или чистый лист либо добавьте свою подложку (JPG/PNG/PDF) и откалибруйте строки и поля прямо поверх листа. Здесь же настраиваются цвет чернил и маркеры заголовков.'**
  String get onboardingStep3Description;

  /// No description provided for @onboardingStep4Title.
  ///
  /// In ru, this message translates to:
  /// **'Живой почерк в реальном времени'**
  String get onboardingStep4Title;

  /// No description provided for @onboardingStep4Description.
  ///
  /// In ru, this message translates to:
  /// **'Переключайте пресеты живости, нажимайте «Перемешать (Seed)» и двигайте ползунки отступов, волны строк, наклона и нажима — лист обновляется мгновенно прямо во время настройки.'**
  String get onboardingStep4Description;

  /// No description provided for @onboardingStep5Title.
  ///
  /// In ru, this message translates to:
  /// **'Интерактивное HD-превью'**
  String get onboardingStep5Title;

  /// No description provided for @onboardingStep5Description.
  ///
  /// In ru, this message translates to:
  /// **'Масштабируйте и двигайте лист мышью или жестами, перелистывайте страницы на нижней панели и при желании переключайте качество рендера между «Быстро», «Чётко» и «HD».'**
  String get onboardingStep5Description;

  /// No description provided for @onboardingStep6Title.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт в PDF, Samsung и Huawei Notes'**
  String get onboardingStep6Title;

  /// No description provided for @onboardingStep6Description.
  ///
  /// In ru, this message translates to:
  /// **'Выгружайте сразу векторный PDF с текстом, редактируемые заметки Samsung Notes (.sdocx + части parts) и Huawei Notes (.hinote) в быстром режиме или режиме максимальной точности.'**
  String get onboardingStep6Description;

  /// No description provided for @errorScannedPdf.
  ///
  /// In ru, this message translates to:
  /// **'PDF не содержит текстового слоя (похоже на скан из {pageCount} стр.). Распознайте текст (OCR) перед импортом.'**
  String errorScannedPdf(int pageCount);

  /// No description provided for @errorUnsupportedDocumentFormat.
  ///
  /// In ru, this message translates to:
  /// **'Формат «{format}» не поддерживается. Доступны: .txt, .md, .docx, .pdf.'**
  String errorUnsupportedDocumentFormat(String format);

  /// No description provided for @errorDocumentFileNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Файл не найден: {filePath}'**
  String errorDocumentFileNotFound(String filePath);

  /// No description provided for @errorDocxUnpackFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось распаковать DOCX-архив.'**
  String get errorDocxUnpackFailed;

  /// No description provided for @errorDocxMissingDocumentXml.
  ///
  /// In ru, this message translates to:
  /// **'В файле DOCX отсутствует word/document.xml.'**
  String get errorDocxMissingDocumentXml;

  /// No description provided for @errorDocxMissingBody.
  ///
  /// In ru, this message translates to:
  /// **'В word/document.xml отсутствует элемент w:body.'**
  String get errorDocxMissingBody;

  /// No description provided for @errorDocxInvalidXml.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось разобрать XML-файл {entryPath} внутри DOCX.'**
  String errorDocxInvalidXml(String entryPath);

  /// No description provided for @errorPdfOpenFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть PDF-документ.'**
  String get errorPdfOpenFailed;

  /// No description provided for @errorPdfEmpty.
  ///
  /// In ru, this message translates to:
  /// **'PDF-документ не содержит страниц.'**
  String get errorPdfEmpty;

  /// No description provided for @errorUnsupportedFontFormat.
  ///
  /// In ru, this message translates to:
  /// **'Неподдерживаемый формат шрифта «.{ext}». Выберите файл .otf или .ttf.'**
  String errorUnsupportedFontFormat(String ext);

  /// No description provided for @errorEmptyFontFile.
  ///
  /// In ru, this message translates to:
  /// **'Файл шрифта пустой.'**
  String get errorEmptyFontFile;

  /// No description provided for @errorUnsupportedPaperFormat.
  ///
  /// In ru, this message translates to:
  /// **'Неподдерживаемый формат подложки «.{ext}». Доступны: JPG, PNG, PDF.'**
  String errorUnsupportedPaperFormat(String ext);

  /// No description provided for @errorEmptyPaperFile.
  ///
  /// In ru, this message translates to:
  /// **'Файл подложки пустой.'**
  String get errorEmptyPaperFile;

  /// No description provided for @errorInvalidPaperImage.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось декодировать изображение подложки (JPG/PNG).'**
  String get errorInvalidPaperImage;

  /// No description provided for @errorCannotDeleteBuiltInPaper.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя удалить встроенный шаблон бумаги.'**
  String get errorCannotDeleteBuiltInPaper;

  /// No description provided for @errorExportPrerequisitesMissing.
  ///
  /// In ru, this message translates to:
  /// **'Сначала выберите документ, шрифт и бумагу.'**
  String get errorExportPrerequisitesMissing;

  /// No description provided for @errorExportCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт отменён.'**
  String get errorExportCancelled;

  /// No description provided for @sampleDocumentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Физиология пищеварения'**
  String get sampleDocumentTitle;

  /// No description provided for @sampleDocumentMarkdown.
  ///
  /// In ru, this message translates to:
  /// **'# Физиология пищеварения\n\n## 1. Общая характеристика процесса\n\nПищеварение — это совокупность механических, химических и физиологических процессов расщепления питательных веществ до мономеров, способных всасываться в кровь и лимфу.\n\n- Полостное пищеварение протекает в просвете желудочно-кишечного тракта под действием ферментов соков.\n- Пристеночное (мембранное) пищеварение происходит на поверхности микроворсинок энтероцитов тонкой кишки.\n- Всасывание обеспечивает транспорт воды, солей, аминокислот, моносахаридов и липидов во внутреннюю среду организма.\n\n## 2. Основные этапы в отделах ЖКТ\n\n### Ротовая полость и пищевод\n\nВ ротовой полости пища измельчается, смачивается слюной и формируется пищевой комок. Амилаза слюны начинает гидролиз крахмала до декстринов и мальтозы.\n\n### Желудок и двенадцатиперстная кишка\n\n1. Желудочный сок содержит соляную кислоту, пепсиноген, слизь и внутренний фактор Касла.\n2. Поджелудочная железа выделяет трипсиноген, химотрипсиноген, липазу и панкреатическую амилазу.\n3. Жёлчь эмульгирует жиры, активирует липазу и облегчает всасывание жирорастворимых витаминов.'**
  String get sampleDocumentMarkdown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
