import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/services/platform_file_service.dart';
import 'package:handwrite_app/common/utils/color_utils.dart';
import 'package:handwrite_app/features/fonts/data/font_repository.dart';
import 'package:handwrite_app/features/import/data/document_importer.dart';
import 'package:handwrite_app/features/import/domain/model/import_exceptions.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/features/workspace/data/onboarding_repository.dart';
import 'package:handwrite_app/features/workspace/data/rust_workspace_gateway.dart';
import 'package:handwrite_app/features/workspace/domain/model/export_job_state.dart';
import 'package:handwrite_app/features/workspace/domain/model/onboarding_step.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_state.dart';
import 'package:handwrite_app/features/workspace/domain/state/onboarding_controller.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/main.dart';
import 'package:handwrite_app/src/rust/api.dart';
import 'package:handwrite_app/src/rust/font/inspector.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:image/image.dart' as img;

class _FakePlatformFileService extends PlatformFileService {
  _FakePlatformFileService({
    this.desktop = true,
    this.android = false,
    required this.defaultExportDir,
    this.nextPickedFile,
  });

  final bool desktop;
  final bool android;
  final String defaultExportDir;
  PickedPlatformFile? nextPickedFile;
  final List<List<String>> sharedCalls = <List<String>>[];

  @override
  bool get isDesktop => desktop;

  @override
  bool get isWindows => desktop;

  @override
  bool get isAndroid => android;

  @override
  Future<PickedPlatformFile?> pickSingleFile({
    required String dialogTitle,
    required List<String> allowedExtensions,
  }) async {
    return nextPickedFile;
  }

  @override
  Future<String?> pickExportDirectory({
    required String dialogTitle,
    String? initialDirectory,
  }) async {
    return defaultExportDir;
  }

  @override
  Future<String> resolveDefaultExportDirectory() async => defaultExportDir;

  @override
  Future<void> shareFiles(
    List<String> filePaths, {
    String? subject,
    String? text,
  }) async {
    sharedCalls.add(filePaths);
  }
}

class _ScannedPdfThrowingImporter extends DocumentImporter {
  const _ScannedPdfThrowingImporter();

  @override
  Future<ImportedDocument> importBytes(
    Uint8List bytes, {
    required String fileName,
    DocumentSourceFormat? formatOverride,
    DocumentImportOptions options = const DocumentImportOptions(),
  }) async {
    if (fileName.endsWith('.pdf')) {
      throw ScannedPdfUnsupportedException(pageCount: 4);
    }
    return super.importBytes(
      bytes,
      fileName: fileName,
      formatOverride: formatOverride,
      options: options,
    );
  }
}

FontReport _sampleFontReport({
  String family = 'DemoScript',
  double gridSize = 52.0,
  double ruledSize = 170.0,
}) {
  return FontReport(
    familyName: family,
    postscriptName: family,
    unitsPerEm: 1000,
    hasFullCyrillic: true,
    hasYo: true,
    hasDigits: true,
    hasLiga: true,
    hasCalt: true,
    hasSalt: true,
    missingChars: const <String>['§'],
    replacements: const <CharReplacement>[
      CharReplacement(
        source: '—',
        replacement: '-',
        reason: 'замена тире на дефис',
      ),
    ],
    lowercaseOHeightEm: 0.19,
    recommendedGridBodySizePt: gridSize,
    recommendedRuledBodySizePt: ruledSize,
  );
}

PreviewFrame _solidPreviewFrame({
  int pageIndex = 0,
  int totalPages = 3,
  int width = 20,
  int height = 40,
  double pageWidthPt = 600.0,
  double pageHeightPt = 1200.0,
  List<PreviewBlockBounds> blocks = const <PreviewBlockBounds>[
    PreviewBlockBounds(
      blockIndex: 0,
      xPt: 16.0,
      yPt: 30.0,
      widthPt: 520.0,
      heightPt: 60.0,
    ),
    PreviewBlockBounds(
      blockIndex: 1,
      xPt: 16.0,
      yPt: 110.0,
      widthPt: 520.0,
      heightPt: 80.0,
    ),
  ],
}) {
  final rgba = Uint8List(width * height * 4);
  for (var i = 0; i < rgba.length; i += 4) {
    rgba[i] = 252;
    rgba[i + 1] = 252;
    rgba[i + 2] = 252;
    rgba[i + 3] = 255;
  }
  return PreviewFrame(
    pageIndex: pageIndex,
    totalPages: totalPages,
    width: width,
    height: height,
    pageWidthPt: pageWidthPt,
    pageHeightPt: pageHeightPt,
    rgba: rgba,
    blocks: blocks,
  );
}

Uint8List _createTinyPngBytes() {
  final canvas = img.Image(width: 60, height: 120);
  img.fill(canvas, color: img.ColorRgb8(248, 250, 252));
  return Uint8List.fromList(img.encodePng(canvas));
}

final Uint8List _mockFontBytes = Uint8List.fromList(<int>[
  0x4F,
  0x54,
  0x54,
  0x4F,
  1,
  2,
  3,
  4,
]);

Future<Uint8List> _mockAssetLoader(String assetPath) async {
  switch (assetPath) {
    case AppConfig.gridPaperAsset:
      return _createTinyPngBytes();
    case AppConfig.ruledPaperAsset:
      return Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46]);
    case AppConfig.ruledPaperImageAsset:
      return _createTinyPngBytes();
    default:
      throw StateError('Unknown mock asset: $assetPath');
  }
}

Future<void> _settleWithImageDecode(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 40)),
  );
  await tester.pumpAndSettle();
}

Future<void> _waitForCondition(
  WidgetTester tester,
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 3),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump();
    if (predicate()) {
      await tester.pumpAndSettle();
      return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('handwrite_ui_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  ProviderContainer buildContainer({
    DocumentImporter? importer,
    PlatformFileService? platformFiles,
    PreviewRendererFn? previewRenderer,
    DocumentExporterFn? documentExporter,
    VoidCallback? exportCanceller,
    bool? initialShowOnboarding = false,
    OnboardingRepository? onboardingRepository,
    Locale? initialLocale = const Locale('ru'),
  }) {
    return ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
        assetBytesLoaderProvider.overrideWithValue(_mockAssetLoader),
        initialLocaleProvider.overrideWithValue(initialLocale),
        fontInspectorProvider.overrideWithValue(
          (_) async => _sampleFontReport(),
        ),
        if (importer != null)
          documentImporterProvider.overrideWithValue(importer),
        platformFileServiceProvider.overrideWithValue(
          platformFiles ??
              _FakePlatformFileService(defaultExportDir: tempDir.path),
        ),
        if (onboardingRepository != null)
          onboardingRepositoryProvider.overrideWithValue(onboardingRepository),
        initialShowOnboardingProvider.overrideWithValue(initialShowOnboarding),
        previewDebounceProvider.overrideWithValue(Duration.zero),
        rustWorkspaceGatewayProvider.overrideWithValue(
          RustWorkspaceGateway(
            renderPreviewPage:
                previewRenderer ??
                ({
                  required document,
                  required fontBytes,
                  required paper,
                  required layout,
                  required humanize,
                  required pageIndex,
                  required scale,
                }) async => _solidPreviewFrame(pageIndex: pageIndex),
            exportDocument:
                documentExporter ??
                const RustWorkspaceGateway().exportDocument,
            cancelExport:
                exportCanceller ?? const RustWorkspaceGateway().cancelExport,
          ),
        ),
      ],
    );
  }

  Future<void> initWorkspaceWithFont(ProviderContainer container) async {
    final notifier = container.read(workspaceControllerProvider.notifier);
    await notifier.initialize();
    await notifier.importCustomFontBytes(
      _mockFontBytes,
      fileName: 'DemoScript.otf',
    );
  }

  testWidgets(
    'Desktop layout renders two panes, loads sample, and paginates preview',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = buildContainer();
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('desktop_two_pane_layout')), findsOneWidget);
      expect(find.byKey(const Key('mobile_sheet_layout')), findsNothing);
      expect(find.text('Handwrite Studio'), findsOneWidget);

      await tester.tap(find.byKey(const Key('doc_load_sample_btn')));
      await _settleWithImageDecode(tester);

      expect(
        find.byKey(const Key('live_preview_interactive_viewer')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('live_preview_raw_image')), findsOneWidget);
      expect(find.text('Стр. 1 из 3'), findsOneWidget);

      await tester.tap(find.byKey(const Key('preview_next_page_btn')));
      await _settleWithImageDecode(tester);
      expect(find.text('Стр. 2 из 3'), findsOneWidget);
      expect(container.read(workspaceControllerProvider).pageIndex, 1);

      await tester.tap(find.byKey(const Key('preview_prev_page_btn')));
      await _settleWithImageDecode(tester);
      expect(find.text('Стр. 1 из 3'), findsOneWidget);
    },
  );

  testWidgets(
    'Mobile Android layout renders top preview + DraggableScrollableSheet',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = buildContainer(
        platformFiles: _FakePlatformFileService(
          desktop: false,
          android: true,
          defaultExportDir: tempDir.path,
        ),
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('mobile_sheet_layout')), findsOneWidget);
      expect(find.byKey(const Key('mobile_controls_sheet')), findsOneWidget);
      expect(find.text('Handwrite Studio'), findsOneWidget);

      await tester.tap(find.byKey(const Key('workspace_tab_2')));
      await tester.pumpAndSettle();
      expect(find.text('Пресеты живости'), findsOneWidget);
    },
  );

  testWidgets('Document tab edits text and shows scanned PDF warning banner', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = buildContainer(
      importer: const _ScannedPdfThrowingImporter(),
      platformFiles: _FakePlatformFileService(
        defaultExportDir: tempDir.path,
        nextPickedFile: PickedPlatformFile(
          name: 'scan.pdf',
          bytes: Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46]),
        ),
      ),
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => initWorkspaceWithFont(container));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const HandwriteApp(enableDesktopDrop: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('doc_pick_file_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('doc_scanned_pdf_banner')), findsOneWidget);
    expect(find.text('Сканированный PDF без текстового слоя'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('doc_title_field')),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byKey(const Key('doc_title_field')),
      'Новый конспект',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('doc_body_field')),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byKey(const Key('doc_body_field')),
      '# Раздел 1\nКороткий абзац текста.\n- Первый пункт',
    );
    await tester.ensureVisible(find.byKey(const Key('doc_apply_edits_btn')));
    await tester.tap(find.byKey(const Key('doc_apply_edits_btn')));
    await _settleWithImageDecode(tester);

    final state = container.read(workspaceControllerProvider);
    expect(state.document?.title, 'Новый конспект');
    expect(state.document?.blocks.length, 3);
    expect(state.documentError, isNull);
  });

  testWidgets(
    'Font & Paper tab shows FontReport, applies auto size, ink color, and calibrator',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = buildContainer(
        platformFiles: _FakePlatformFileService(
          defaultExportDir: tempDir.path,
          nextPickedFile: PickedPlatformFile(
            name: 'my_grid.png',
            bytes: _createTinyPngBytes(),
          ),
        ),
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('workspace_tab_1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('font_report_card')), findsOneWidget);
      expect(find.text('Кириллица'), findsOneWidget);
      expect(find.text('Ё / ё'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('auto_body_size_btn')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('auto_body_size_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('auto_body_size_btn')));
      await tester.pumpAndSettle();
      expect(
        container.read(workspaceControllerProvider).layout.bodySizePt,
        closeTo(52.0, 0.01),
      );

      await tester.ensureVisible(find.byKey(const Key('ink_preset_#000000')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ink_preset_#000000')));
      await tester.pumpAndSettle();
      expect(
        u8Array3ToHex(
          container.read(workspaceControllerProvider).layout.inkColor,
        ),
        '#000000',
      );

      await tester.ensureVisible(find.byKey(const Key('ink_custom_color_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ink_custom_color_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('ink_color_hex_field')),
        '#AA2244',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('ink_color_apply_btn')));
      await tester.pumpAndSettle();
      expect(
        u8Array3ToHex(
          container.read(workspaceControllerProvider).layout.inkColor,
        ),
        '#AA2244',
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('paper_import_custom_btn')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const Key('paper_import_custom_btn')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('paper_import_custom_btn')));
      await _waitForCondition(
        tester,
        () => find
            .text('Калибровка пользовательской сетки')
            .evaluate()
            .isNotEmpty,
      );

      expect(find.text('Калибровка пользовательской сетки'), findsOneWidget);
      expect(
        find.byKey(const Key('calibrator_gesture_canvas')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('calibrator_name_field')),
        'Тетрадь в клетку 5мм',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('calibrator_save_btn')));
      await _waitForCondition(
        tester,
        () =>
            container
                .read(workspaceControllerProvider)
                .selectedPaperTemplate
                ?.displayName ==
            'Тетрадь в клетку 5мм',
      );

      final selectedPaper = container
          .read(workspaceControllerProvider)
          .selectedPaperTemplate;
      expect(selectedPaper?.displayName, 'Тетрадь в клетку 5мм');
      expect(selectedPaper?.isBuiltIn, isFalse);
    },
  );

  testWidgets(
    'Live Handwriting tab switches presets, shuffles seed, and updates sliders',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var renderCount = 0;
      final container = buildContainer(
        previewRenderer: ({
          required document,
          required fontBytes,
          required paper,
          required layout,
          required humanize,
          required pageIndex,
          required scale,
        }) async {
          renderCount++;
          return _solidPreviewFrame(pageIndex: pageIndex);
        },
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('doc_load_sample_btn')));
      await _settleWithImageDecode(tester);
      final initialRenders = renderCount;
      expect(initialRenders, greaterThan(0));

      await tester.tap(find.byKey(const Key('workspace_tab_2')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('preset_quick_chip')));
      await _settleWithImageDecode(tester);
      expect(
        container.read(workspaceControllerProvider).activeHumanizePreset,
        HumanizePreset.quickNotes,
      );
      expect(
        container.read(workspaceControllerProvider).humanize.indentRate,
        closeTo(0.35, 0.001),
      );
      expect(renderCount, greaterThan(initialRenders));

      final oldSeed = container.read(workspaceControllerProvider).humanize.seed;
      await tester.tap(find.byKey(const Key('humanize_shuffle_seed_btn')));
      await _settleWithImageDecode(tester);
      expect(
        container.read(workspaceControllerProvider).humanize.seed,
        isNot(oldSeed),
      );

      await tester.tap(find.byKey(const Key('humanize_reset_btn')));
      await _settleWithImageDecode(tester);
      expect(
        container.read(workspaceControllerProvider).activeHumanizePreset,
        HumanizePreset.neat,
      );
      expect(
        container.read(workspaceControllerProvider).humanize.indentRate,
        closeTo(0.15, 0.001),
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('switch_hyphenation')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('switch_hyphenation')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('switch_hyphenation')));
      await _settleWithImageDecode(tester);
      expect(
        container.read(workspaceControllerProvider).layout.hyphenationEnabled,
        isFalse,
      );
    },
  );

  testWidgets(
    'Export tab configures formats/modes, runs export, and supports cancel',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      ExportConfig? capturedConfig;
      var cancelled = false;
      final streamController = StreamController<ExportProgress>.broadcast();
      addTearDown(streamController.close);

      final container = buildContainer(
        documentExporter: ({
          required document,
          required fontBytes,
          required paper,
          required layout,
          required humanize,
          required exportConfig,
        }) {
          capturedConfig = exportConfig;
          return streamController.stream;
        },
        exportCanceller: () {
          cancelled = true;
          streamController.addError(StateError('Export cancelled by user'));
        },
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('doc_load_sample_btn')));
      await _settleWithImageDecode(tester);

      await tester.tap(find.byKey(const Key('workspace_tab_3')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('export_format_sdocx')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('export_format_hinote')),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('export_format_hinote')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('export_format_hinote')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('export_trace_mode')),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('export_trace_mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Макс. точность'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('export_start_btn')),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('export_start_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('export_start_btn')));
      await tester.pump();

      expect(capturedConfig, isNotNull);
      expect(
        capturedConfig!.formats,
        containsAll(<ExportFormat>[
          ExportFormat.pdf,
          ExportFormat.sdocx,
          ExportFormat.hinote,
        ]),
      );
      expect(capturedConfig!.traceMode, TraceMode.highAccuracy);

      streamController.add(
        const ExportProgress(
          stage: 'trace',
          currentPage: 1,
          totalPages: 3,
          fraction: 0.33,
          message: 'Трассировка стр. 1 из 3',
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('export_progress_card')), findsOneWidget);
      expect(find.text('Трассировка: стр. 1 из 3'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('export_cancel_btn')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('export_cancel_btn')));
      await tester.pumpAndSettle();

      expect(cancelled, isTrue);
      expect(
        container.read(workspaceControllerProvider).exportState.status,
        ExportJobStatus.cancelled,
      );
      expect(
        find.byKey(const Key('export_status_error_banner')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'App starts with empty font prompt until a user font is loaded',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = buildContainer();
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(workspaceControllerProvider.notifier).initialize(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Handwrite Studio'), findsOneWidget);
      expect(find.text('Шрифт не выбран'), findsOneWidget);
    },
  );

  testWidgets(
    'Non-blocking onboarding shows step counter, allows input, steps forward/back, disables and re-opens',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final onboardingRepo = OnboardingRepository(
        storageDirProvider: () async => tempDir,
      );
      final container = buildContainer(
        onboardingRepository: onboardingRepo,
        initialShowOnboarding: true,
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('onboarding_card')), findsOneWidget);
      expect(find.text('1 / ${kOnboardingSteps.length}'), findsOneWidget);

      await tester.tap(find.byKey(const Key('doc_load_sample_btn')));
      await _settleWithImageDecode(tester);
      expect(container.read(workspaceControllerProvider).document, isNotNull);
      expect(find.byKey(const Key('live_preview_raw_image')), findsOneWidget);
      expect(find.byKey(const Key('onboarding_card')), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding_next_btn')));
      await tester.pumpAndSettle();
      expect(find.text('2 / ${kOnboardingSteps.length}'), findsOneWidget);
      expect(find.byKey(const Key('font_report_card')), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding_prev_btn')));
      await tester.pumpAndSettle();
      expect(find.text('1 / ${kOnboardingSteps.length}'), findsOneWidget);

      final prefsFile = File(
        '${tempDir.path}${Platform.pathSeparator}onboarding_prefs.json',
      );
      await tester.tap(find.byKey(const Key('onboarding_disable_btn')));
      await _waitForCondition(
        tester,
        () =>
            prefsFile.existsSync() &&
            prefsFile.lengthSync() > 0 &&
            prefsFile.readAsStringSync().contains('true'),
      );
      expect(find.byKey(const Key('onboarding_card')), findsNothing);

      final shouldShowNextLaunch = await tester.runAsync(
        onboardingRepo.shouldShowOnLaunch,
      );
      expect(shouldShowNextLaunch, isFalse);

      await tester.tap(find.byKey(const Key('appbar_onboarding_btn')));
      await _waitForCondition(
        tester,
        () =>
            prefsFile.existsSync() &&
            prefsFile.lengthSync() > 0 &&
            prefsFile.readAsStringSync().contains('false'),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
      expect(find.byKey(const Key('onboarding_card')), findsOneWidget);
      expect(find.text('1 / ${kOnboardingSteps.length}'), findsOneWidget);
    },
  );

  testWidgets(
    'Loading a file immediately renders preview in HD quality even if lower scale was active',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      double? renderedScale;
      final mdBytes = Uint8List.fromList(
        utf8.encode(
          '# Тестовый конспект\n\nАбзац с буквой ё для проверки HD превью.',
        ),
      );
      final container = buildContainer(
        platformFiles: _FakePlatformFileService(
          defaultExportDir: tempDir.path,
          nextPickedFile: PickedPlatformFile(
            name: 'lecture.md',
            bytes: mdBytes,
          ),
        ),
        previewRenderer: ({
          required document,
          required fontBytes,
          required paper,
          required layout,
          required humanize,
          required pageIndex,
          required scale,
        }) async {
          renderedScale = scale;
          return _solidPreviewFrame(pageIndex: pageIndex, totalPages: 2);
        },
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      container
          .read(workspaceControllerProvider.notifier)
          .setPreviewScale(0.5);
      expect(container.read(workspaceControllerProvider).previewScale, 0.5);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('doc_pick_file_btn')));
      await _settleWithImageDecode(tester);

      expect(
        container.read(workspaceControllerProvider).previewScale,
        kHdPreviewScale,
      );
      expect(renderedScale, kHdPreviewScale);
      expect(find.byKey(const Key('live_preview_raw_image')), findsOneWidget);
      expect(find.text('Стр. 1 из 2'), findsOneWidget);
    },
  );

  testWidgets(
    'Mobile preview exposes two separate tools to edit text and move text on the page',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = buildContainer(
        platformFiles: _FakePlatformFileService(
          desktop: false,
          android: true,
          defaultExportDir: tempDir.path,
        ),
      );
      addTearDown(container.dispose);
      await tester.runAsync(() => initWorkspaceWithFont(container));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('doc_load_sample_btn')));
      await _settleWithImageDecode(tester);

      expect(find.byKey(const Key('preview_tool_edit_text')), findsOneWidget);
      expect(find.byKey(const Key('preview_tool_move_text')), findsOneWidget);

      await tester.tap(find.byKey(const Key('preview_tool_edit_text')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('preview_edit_gesture_layer')),
        findsOneWidget,
      );

      final editLayer = find.byKey(const Key('preview_edit_gesture_layer'));
      final editRect = tester.getRect(editLayer);
      await tester.tapAt(
        Offset(
          editRect.left + editRect.width * 0.4,
          editRect.top + editRect.height * 0.05,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('preview_block_text_field')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('preview_block_text_field')),
        'Обновлённый заголовок из превью',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('preview_block_save_btn')));
      await _settleWithImageDecode(tester);

      expect(
        container.read(workspaceControllerProvider).document!.blocks.first.text,
        'Обновлённый заголовок из превью',
      );

      await tester.tap(find.byKey(const Key('preview_tool_move_text')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('preview_move_gesture_layer')),
        findsOneWidget,
      );

      final moveLayer = find.byKey(const Key('preview_move_gesture_layer'));
      final moveRect = tester.getRect(moveLayer);
      await tester.dragFrom(
        Offset(
          moveRect.left + moveRect.width * 0.4,
          moveRect.top + moveRect.height * 0.05,
        ),
        const Offset(24, 30),
      );
      await _settleWithImageDecode(tester);

      expect(
        container
            .read(workspaceControllerProvider)
            .document!
            .blocks
            .first
            .offsetXPt,
        greaterThan(10),
      );
      expect(
        container
            .read(workspaceControllerProvider)
            .document!
            .blocks
            .first
            .offsetYPt,
        greaterThan(10),
      );

      await tester.tap(find.byKey(const Key('preview_move_reset_btn')));
      await _settleWithImageDecode(tester);
      expect(
        container
            .read(workspaceControllerProvider)
            .document!
            .blocks
            .first
            .offsetXPt,
        0.0,
      );
      expect(
        container
            .read(workspaceControllerProvider)
            .document!
            .blocks
            .first
            .offsetYPt,
        0.0,
      );

      await tester.tap(find.byKey(const Key('preview_move_scope_all')));
      await tester.pumpAndSettle();
      await tester.dragFrom(moveRect.center, const Offset(18, 22));
      await _settleWithImageDecode(tester);

      expect(
        container.read(workspaceControllerProvider).layout.textOffsetXPt,
        greaterThan(5),
      );
      expect(
        container.read(workspaceControllerProvider).layout.textOffsetYPt,
        greaterThan(5),
      );
    },
  );

  testWidgets(
    'English localization renders by default on en system and switches dynamically via AppBar menu',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = buildContainer(
        initialLocale: null,
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container.read(workspaceControllerProvider.notifier).initialize(),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const HandwriteApp(enableDesktopDrop: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No font selected'), findsOneWidget);
      expect(find.text('Document'), findsOneWidget);
      expect(find.text('Font & Paper'), findsOneWidget);
      expect(find.text('Handwriting'), findsOneWidget);
      expect(find.text('Export'), findsOneWidget);

      await tester.tap(find.byKey(const Key('appbar_language_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lang_option_ru')));
      await tester.pumpAndSettle();

      expect(find.text('Шрифт не выбран'), findsOneWidget);
      expect(find.text('Документ'), findsOneWidget);

      await tester.tap(find.byKey(const Key('appbar_language_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lang_option_en')));
      await tester.pumpAndSettle();

      expect(find.text('No font selected'), findsOneWidget);
      expect(find.text('Document'), findsOneWidget);
    },
  );
}
