import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/utils/color_utils.dart';
import 'package:handwrite_app/features/fonts/data/font_repository.dart';
import 'package:handwrite_app/features/papers/data/paper_repository.dart';
import 'package:handwrite_app/features/workspace/data/rust_workspace_gateway.dart';
import 'package:handwrite_app/features/workspace/domain/model/export_job_state.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/src/rust/api.dart';
import 'package:handwrite_app/src/rust/font/inspector.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:riverpod/riverpod.dart';

final Uint8List _fakeFontBytes = Uint8List.fromList(<int>[
  0x4F,
  0x54,
  0x54,
  0x4F,
  1,
  2,
  3,
  4,
]);

FontReport _mockReport({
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
    missingChars: const <String>[],
    replacements: const <CharReplacement>[],
    lowercaseOHeightEm: 0.19,
    recommendedGridBodySizePt: gridSize,
    recommendedRuledBodySizePt: ruledSize,
  );
}

PreviewFrame _makeFrame({
  required int markerByte,
  int pageIndex = 0,
  int totalPages = 3,
}) {
  return PreviewFrame(
    pageIndex: pageIndex,
    totalPages: totalPages,
    width: 10,
    height: 10,
    pageWidthPt: 600.0,
    pageHeightPt: 1200.0,
    rgba: Uint8List.fromList(List<int>.filled(400, markerByte)),
    blocks: const <PreviewBlockBounds>[
      PreviewBlockBounds(
        blockIndex: 0,
        xPt: 16.0,
        yPt: 30.0,
        widthPt: 400.0,
        heightPt: 40.0,
      ),
    ],
  );
}

Future<Uint8List> _testAssetLoader(String assetPath) async {
  switch (assetPath) {
    case AppConfig.gridPaperAsset:
      return File('assets/papers/grid.jpg').readAsBytes();
    case AppConfig.ruledPaperAsset:
      return File('assets/papers/ruled.pdf').readAsBytes();
    case AppConfig.ruledPaperImageAsset:
      return File('assets/papers/ruled.png').readAsBytes();
    default:
      throw StateError('Unknown asset: $assetPath');
  }
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('handwrite_ws_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('debounces rapid slider updates into a single preview render call', () async {
    var renderCalls = 0;
    double? lastSlantRendered;

    final container = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
        assetBytesLoaderProvider.overrideWithValue(_testAssetLoader),
        fontInspectorProvider.overrideWithValue((_) async => _mockReport()),
        rustWorkspaceGatewayProvider.overrideWithValue(
          RustWorkspaceGateway(
            renderPreviewPage: ({
              required document,
              required fontBytes,
              required paper,
              required layout,
              required humanize,
              required pageIndex,
              required scale,
            }) async {
              renderCalls++;
              lastSlantRendered = humanize.baseSlantDeg;
              return _makeFrame(
                markerByte: humanize.baseSlantDeg.round().clamp(0, 255),
              );
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(workspaceControllerProvider.notifier);
    await notifier.initialize();
    await notifier.importCustomFontBytes(
      _fakeFontBytes,
      fileName: 'DemoScript.otf',
    );
    await notifier.importDocumentFromFile('test_fixtures/sample.md');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(renderCalls, 1);

    for (var i = 1; i <= 20; i++) {
      notifier.updateHumanize(
        container
            .read(workspaceControllerProvider)
            .humanize
            .copyWith(baseSlantDeg: i.toDouble()),
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 60));

    final state = container.read(workspaceControllerProvider);
    expect(renderCalls, 2);
    expect(lastSlantRendered, 20.0);
    expect(state.previewFrame?.rgba.first, 20);
    expect(state.isPreviewLoading, isFalse);
  });

  test('coalesces rapid in-flight updates into a single follow-up render and discards stale frames', () async {
    final firstCompleter = Completer<PreviewFrame>();
    final secondCompleter = Completer<PreviewFrame>();
    var callIndex = 0;
    double? secondSlant;

    final container = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
        assetBytesLoaderProvider.overrideWithValue(_testAssetLoader),
        fontInspectorProvider.overrideWithValue((_) async => _mockReport()),
        previewDebounceProvider.overrideWithValue(
          const Duration(milliseconds: 20),
        ),
        rustWorkspaceGatewayProvider.overrideWithValue(
          RustWorkspaceGateway(
            renderPreviewPage: ({
              required document,
              required fontBytes,
              required paper,
              required layout,
              required humanize,
              required pageIndex,
              required scale,
            }) {
              callIndex++;
              if (callIndex == 1) return firstCompleter.future;
              secondSlant = humanize.slantJitterDeg;
              return secondCompleter.future;
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(workspaceControllerProvider.notifier);
    await notifier.initialize();
    await notifier.importCustomFontBytes(
      _fakeFontBytes,
      fileName: 'DemoScript.otf',
    );
    await notifier.importDocumentFromFile('test_fixtures/sample.md');
    expect(callIndex, 1);
    expect(container.read(workspaceControllerProvider).isPreviewLoading, isTrue);

    for (var i = 1; i <= 15; i++) {
      notifier.updateHumanize(
        container
            .read(workspaceControllerProvider)
            .humanize
            .copyWith(slantJitterDeg: i.toDouble()),
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(callIndex, 1);

    firstCompleter.complete(_makeFrame(markerByte: 11));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(callIndex, 2);
    expect(secondSlant, 15.0);
    expect(container.read(workspaceControllerProvider).previewFrame, isNull);
    expect(container.read(workspaceControllerProvider).isPreviewLoading, isTrue);

    secondCompleter.complete(_makeFrame(markerByte: 99));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(
      container.read(workspaceControllerProvider).previewFrame?.rgba.first,
      99,
    );
    expect(
      container.read(workspaceControllerProvider).isPreviewLoading,
      isFalse,
    );
  });

  test('defaults, presets, auto body size, and export progress work end-to-end', () async {
    var cancelCalled = false;

    final container = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
        assetBytesLoaderProvider.overrideWithValue(_testAssetLoader),
        fontInspectorProvider.overrideWithValue(
          (_) async => _mockReport(
            family: 'DemoRuledFont',
            gridSize: 48.0,
            ruledSize: 168.5,
          ),
        ),
        previewDebounceProvider.overrideWithValue(Duration.zero),
        rustWorkspaceGatewayProvider.overrideWithValue(
          RustWorkspaceGateway(
            renderPreviewPage: ({
              required document,
              required fontBytes,
              required paper,
              required layout,
              required humanize,
              required pageIndex,
              required scale,
            }) async => _makeFrame(markerByte: 7, pageIndex: pageIndex),
            exportDocument: ({
              required document,
              required fontBytes,
              required paper,
              required layout,
              required humanize,
              required exportConfig,
            }) async* {
              yield const ExportProgress(
                stage: 'pdf',
                currentPage: 1,
                totalPages: 2,
                fraction: 0.5,
                message: 'Страница 1 из 2',
              );
              yield const ExportProgress(
                stage: 'done',
                currentPage: 2,
                totalPages: 2,
                fraction: 1.0,
                message: 'Готово',
                output: ExportOutput(
                  pdfPath: 'out/test.pdf',
                  pageCount: 2,
                ),
              );
            },
            cancelExport: () {
              cancelCalled = true;
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(workspaceControllerProvider.notifier);
    await notifier.initialize();
    expect(
      container.read(workspaceControllerProvider).selectedPaperId,
      PaperRepository.gridPresetId,
    );
    expect(
      u8Array3ToHex(container.read(workspaceControllerProvider).layout.inkColor),
      '#1447FF',
    );

    await notifier.importCustomFontBytes(
      _fakeFontBytes,
      fileName: 'DemoRuledFont.otf',
    );
    await notifier.selectPaper(PaperRepository.ruledPresetId);
    notifier.applyRecommendedBodySize();
    expect(
      container.read(workspaceControllerProvider).layout.bodySizePt,
      closeTo(168.5, 0.01),
    );

    notifier.applyHumanizePreset(HumanizePreset.quickNotes);
    expect(
      container.read(workspaceControllerProvider).activeHumanizePreset,
      HumanizePreset.quickNotes,
    );
    expect(
      container.read(workspaceControllerProvider).humanize.indentRate,
      0.35,
    );

    final oldSeed = container.read(workspaceControllerProvider).humanize.seed;
    notifier.randomizeSeed();
    expect(
      container.read(workspaceControllerProvider).humanize.seed,
      isNot(oldSeed),
    );

    await notifier.importDocumentFromFile('test_fixtures/sample.md');
    await notifier.startExport(
      const ExportConfig(
        formats: <ExportFormat>[ExportFormat.pdf],
        outputDir: 'out',
        fileStem: 'test',
        traceMode: TraceMode.fast,
        samsungPenProfile: SamsungPenProfile.windowsCalibrated,
        sdocxGenerateParts: false,
        sdocxPagesPerPart: 2,
        sdocxPartMaxKb: 900,
      ),
    );
    final exportState = container.read(workspaceControllerProvider).exportState;
    expect(exportState.status, ExportJobStatus.completed);
    expect(exportState.output?.pdfPath, 'out/test.pdf');
    expect(cancelCalled, isFalse);
  });

  test('starts without preinstalled font and cancelActiveExport invokes canceller', () async {
    var cancelCalled = false;
    final exportStreamController = StreamController<ExportProgress>();

    final container = ProviderContainer(
      overrides: [
        storageDirectoryProvider.overrideWithValue(() async => tempDir),
        assetBytesLoaderProvider.overrideWithValue(_testAssetLoader),
        fontInspectorProvider.overrideWithValue(
          (_) async => _mockReport(family: 'CustomUserFont'),
        ),
        previewDebounceProvider.overrideWithValue(Duration.zero),
        rustWorkspaceGatewayProvider.overrideWithValue(
          RustWorkspaceGateway(
            renderPreviewPage: ({
              required document,
              required fontBytes,
              required paper,
              required layout,
              required humanize,
              required pageIndex,
              required scale,
            }) async => _makeFrame(markerByte: 42, pageIndex: pageIndex),
            exportDocument: ({
              required document,
              required fontBytes,
              required paper,
              required layout,
              required humanize,
              required exportConfig,
            }) => exportStreamController.stream,
            cancelExport: () {
              cancelCalled = true;
              exportStreamController.addError(
                StateError('Export cancelled by user'),
              );
              unawaited(exportStreamController.close());
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(workspaceControllerProvider.notifier);
    await notifier.initialize();
    expect(container.read(workspaceControllerProvider).selectedFont, isNull);
    expect(
      container.read(workspaceControllerProvider).canRenderPreview,
      isFalse,
    );
    expect(
      container.read(workspaceControllerProvider).selectedPaperId,
      PaperRepository.gridPresetId,
    );

    await notifier.importCustomFontBytes(
      Uint8List.fromList(<int>[0x4F, 0x54, 0x54, 0x4F, 9, 8, 7, 6]),
      fileName: 'CustomUser.otf',
    );
    await notifier.importDocumentFromFile('test_fixtures/sample.txt');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(container.read(workspaceControllerProvider).canRenderPreview, isTrue);
    expect(
      container.read(workspaceControllerProvider).previewFrame?.rgba.first,
      42,
    );

    final exportFuture = notifier.startExport(
      const ExportConfig(
        formats: <ExportFormat>[ExportFormat.sdocx],
        outputDir: 'out',
        fileStem: 'cancelled_test',
        traceMode: TraceMode.fast,
        samsungPenProfile: SamsungPenProfile.windowsCalibrated,
        sdocxGenerateParts: true,
        sdocxPagesPerPart: 2,
        sdocxPartMaxKb: 900,
      ),
    );
    expect(
      container.read(workspaceControllerProvider).exportState.isRunning,
      isTrue,
    );

    notifier.cancelActiveExport();
    await exportFuture;

    expect(cancelCalled, isTrue);
    expect(
      container.read(workspaceControllerProvider).exportState.status,
      ExportJobStatus.cancelled,
    );
  });
}
