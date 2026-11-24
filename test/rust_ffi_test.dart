import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/core/rust_library_loader.dart';
import 'package:handwrite_app/features/papers/data/paper_repository.dart';
import 'package:handwrite_app/features/workspace/data/rust_workspace_gateway.dart';
import 'package:handwrite_app/features/workspace/domain/model/export_job_state.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_state.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/src/rust/api.dart';
import 'package:handwrite_app/src/rust/frb_generated.dart';
import 'package:handwrite_app/src/rust/lib.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:riverpod/riverpod.dart';

String? _findCompiledLibrary() {
  if (!Platform.isWindows) return null;
  const candidates = <String>[
    'rust/target/release/handwrite_core.dll',
    'rust/target/debug/handwrite_core.dll',
    'build/windows/x64/runner/Debug/handwrite_core.dll',
    'build/windows/x64/runner/Release/handwrite_core.dll',
  ];
  String? newestPath;
  DateTime? newestMtime;
  for (final path in candidates) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final mtime = file.lastModifiedSync();
    if (newestMtime == null || mtime.isAfter(newestMtime)) {
      newestMtime = mtime;
      newestPath = path;
    }
  }
  return newestPath;
}

File? _findSystemCyrillicFont() {
  const candidates = <String>[
    r'C:\Windows\Fonts\segoesc.ttf',
    r'C:\Windows\Fonts\arial.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
    '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf',
  ];
  for (final path in candidates) {
    final file = File(path);
    if (file.existsSync()) return file;
  }
  return null;
}

Future<void> _waitForPreviewReady(
  ProviderContainer container, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    final state = container.read(workspaceControllerProvider);
    if (!state.isPreviewLoading &&
        (state.previewFrame != null || state.previewError != null)) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
}

Future<Uint8List> _loadPaperAsset(String assetPath) async {
  switch (assetPath) {
    case AppConfig.gridPaperAsset:
      return File('assets/papers/grid.jpg').readAsBytes();
    case AppConfig.ruledPaperAsset:
      return File('assets/papers/ruled.pdf').readAsBytes();
    case AppConfig.ruledPaperImageAsset:
      return File('assets/papers/ruled.png').readAsBytes();
    default:
      throw StateError('Unexpected asset: $assetPath');
  }
}

void main() {
  group('resolveBundledRustLibraryPath', () {
    test('prefers handwrite_core.dll next to the Windows executable', () {
      const exePath =
          r'C:\handwrite-studio\build\windows\x64\runner\Debug\handwrite_app.exe';
      const expectedDll =
          r'C:\handwrite-studio\build\windows\x64\runner\Debug\handwrite_core.dll';
      final resolved = resolveBundledRustLibraryPath(
        resolvedExecutable: exePath,
        isWindows: true,
        isLinux: false,
        fileExists: (path) => path == expectedDll,
      );
      expect(resolved, expectedDll);
    });

    test('returns null when no bundled DLL exists next to executable', () {
      final resolved = resolveBundledRustLibraryPath(
        resolvedExecutable: r'C:\flutter\bin\cache\artifacts\flutter_tester.exe',
        isWindows: true,
        isLinux: false,
        fileExists: (_) => false,
      );
      expect(resolved, isNull);
    });
  });

  final libPath = _findCompiledLibrary();
  final systemFont = _findSystemCyrillicFont();

  group(
    'Rust FFI bridge',
    () {
      setUpAll(() async {
        await RustLib.init(externalLibrary: ExternalLibrary.open(libPath!));
      });

      tearDownAll(RustLib.dispose);

      test('ping() returns expected string', () {
        expect(ping(), 'pong from handwrite_core');
      });

      test('inspectFont() reports Cyrillic coverage and auto body size', () async {
        final report = await inspectFont(
          fontBytes: await systemFont!.readAsBytes(),
        );
        expect(report.hasFullCyrillic, isTrue);
        expect(report.hasYo, isTrue);
        expect(report.hasDigits, isTrue);
        expect(report.recommendedGridBodySizePt, greaterThan(8.0));
        expect(
          report.recommendedRuledBodySizePt,
          greaterThan(report.recommendedGridBodySizePt),
        );
      });

      test('renderPreviewPage() renders valid RGBA preview frame', () async {
        final fontBytes = await systemFont!.readAsBytes();
        final gridBytes = await File('assets/papers/grid.jpg').readAsBytes();
        final report = await inspectFont(fontBytes: fontBytes);

        const doc = DocumentModel(
          title: 'Проба FFI',
          blocks: <DocumentBlock>[
            DocumentBlock(
              text: 'Краткий учебный конспект',
              level: 1,
              isListItem: false,
              offsetXPt: 0.0,
              offsetYPt: 0.0,
            ),
            DocumentBlock(
              text: 'Гастрит — воспаление слизистой оболочки желудка.',
              level: 0,
              isListItem: false,
              offsetXPt: 0.0,
              offsetYPt: 0.0,
            ),
          ],
        );

        final paper = PaperConfig(
          preset: PaperPreset.grid,
          widthPt: 600.0,
          heightPt: 1200.0,
          leftPt: 16.0,
          topPt: 0.0,
          baselinePt: 55.38,
          pitchPt: 38.25,
          rowsPerPage: 30,
          paperColor: U8Array3(Uint8List.fromList(<int>[252, 252, 252])),
          backgroundImage: gridBytes,
        );

        final layout = buildDefaultLayout().withScaledBodySize(
          report.recommendedGridBodySizePt,
        );

        const humanize = HumanizeConfig(
          seed: 20261116,
          indentRate: 0.15,
          indentMinPt: 5.0,
          indentMaxPt: 13.0,
          leftMarginDriftPt: 1.5,
          rightEdgeRaggednessPt: 4.0,
          lineSpacingJitterPt: 0.4,
          baselineWaveAmpPt: 0.6,
          baselineWavePeriodPt: 260.0,
          charVerticalJitterPt: 0.35,
          baseSlantDeg: 0.0,
          slantJitterDeg: 1.2,
          charRotationDeg: 0.8,
          charScaleJitter: 0.025,
          wordSpacingJitter: 0.08,
          letterSpacingJitterPt: 0.15,
          useSaltAlternation: true,
          strokePressureJitter: 0.06,
          inkOpacityJitter: 0.04,
        );

        final frame = await renderPreviewPage(
          document: doc,
          fontBytes: fontBytes,
          paper: paper,
          layout: layout,
          humanize: humanize,
          pageIndex: 0,
          scale: 0.5,
        );

        expect(frame.pageIndex, 0);
        expect(frame.totalPages, 1);
        expect(frame.width, 300);
        expect(frame.height, 600);
        expect(frame.pageWidthPt, 600.0);
        expect(frame.pageHeightPt, 1200.0);
        expect(frame.rgba.length, 300 * 600 * 4);
        expect(frame.blocks.length, 2);

        final shiftedDoc = DocumentModel(
          title: doc.title,
          blocks: <DocumentBlock>[
            doc.blocks[0].copyWith(offsetXPt: 40.0, offsetYPt: 25.0),
            doc.blocks[1],
          ],
        );
        final shiftedFrame = await renderPreviewPage(
          document: shiftedDoc,
          fontBytes: fontBytes,
          paper: paper,
          layout: layout,
          humanize: humanize,
          pageIndex: 0,
          scale: 0.5,
        );
        expect(
          shiftedFrame.blocks.first.xPt - frame.blocks.first.xPt,
          closeTo(40.0, 2.0),
        );
        expect(
          shiftedFrame.blocks.first.yPt - frame.blocks.first.yPt,
          closeTo(25.0, 2.0),
        );
      });

      test('Huawei ruled preset renders exact mint header from ruled.pdf', () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'handwrite_ffi_huawei_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final container = ProviderContainer(
          overrides: [
            storageDirectoryProvider.overrideWithValue(() async => tempDir),
            assetBytesLoaderProvider.overrideWithValue(_loadPaperAsset),
            previewDebounceProvider.overrideWithValue(Duration.zero),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(workspaceControllerProvider.notifier);
        await notifier.initialize();
        await notifier.selectPaper(PaperRepository.ruledPresetId);
        await notifier.importCustomFontFile(
          systemFont!.path,
          autoApplyRecommendedSize: true,
        );
        await notifier.importDocumentFromFile('test_fixtures/sample.md');
        await _waitForPreviewReady(container);

        final state = container.read(workspaceControllerProvider);
        expect(state.previewError, isNull);
        final frame = state.previewFrame!;
        expect(frame.pageWidthPt, 1600.0);
        expect(frame.pageHeightPt, 2560.0);
        final r = frame.rgba[0];
        final g = frame.rgba[1];
        final b = frame.rgba[2];
        expect(r, inInclusiveRange(180, 200));
        expect(g, inInclusiveRange(215, 235));
        expect(b, inInclusiveRange(210, 230));
      });

      test('WorkspaceController renders imported DOCX and PDF fixtures via real Rust FFI', () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'handwrite_ffi_ws_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });

        final container = ProviderContainer(
          overrides: [
            storageDirectoryProvider.overrideWithValue(() async => tempDir),
            assetBytesLoaderProvider.overrideWithValue(_loadPaperAsset),
            previewDebounceProvider.overrideWithValue(Duration.zero),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(workspaceControllerProvider.notifier);
        await notifier.initialize();
        await notifier.importCustomFontFile(
          systemFont!.path,
          autoApplyRecommendedSize: true,
        );
        expect(
          container
              .read(workspaceControllerProvider)
              .selectedFont
              ?.report
              .hasFullCyrillic,
          isTrue,
        );

        await notifier.importDocumentFromFile('test_fixtures/sample.docx');
        await _waitForPreviewReady(container);
        var state = container.read(workspaceControllerProvider);
        expect(state.previewError, isNull);
        expect(state.previewFrame, isNotNull);
        expect(state.previewFrame!.totalPages, greaterThanOrEqualTo(1));

        await notifier.importDocumentFromFile('test_fixtures/sample.pdf');
        await _waitForPreviewReady(container);
        state = container.read(workspaceControllerProvider);
        expect(state.previewError, isNull);
        expect(state.previewFrame, isNotNull);
        expect(state.previewScale, kHdPreviewScale);
        expect(state.previewFrame!.width, 750);
      });

      test(
        'WorkspaceController updates live preview on slider change and exports PDF, sdocx (+parts), and hinote via real Rust FFI',
        () async {
          final tempDir = await Directory.systemTemp.createTemp(
            'handwrite_ffi_export_',
          );
          addTearDown(() async {
            if (await tempDir.exists()) {
              await tempDir.delete(recursive: true);
            }
          });

          final container = ProviderContainer(
            overrides: [
              storageDirectoryProvider.overrideWithValue(() async => tempDir),
              assetBytesLoaderProvider.overrideWithValue(_loadPaperAsset),
              previewDebounceProvider.overrideWithValue(Duration.zero),
            ],
          );
          addTearDown(container.dispose);

          final notifier = container.read(workspaceControllerProvider.notifier);
          await notifier.initialize();
          await notifier.importCustomFontFile(
            systemFont!.path,
            autoApplyRecommendedSize: true,
          );
          await notifier.importDocumentFromFile('test_fixtures/sample.md');
          await _waitForPreviewReady(container);
          final beforeRgba = Uint8List.fromList(
            container.read(workspaceControllerProvider).previewFrame!.rgba,
          );

          notifier.updateHumanize(
            container
                .read(workspaceControllerProvider)
                .humanize
                .copyWith(
                  baseSlantDeg: 8.0,
                  baselineWaveAmpPt: 3.0,
                ),
          );
          await _waitForPreviewReady(container);
          final afterRgba =
              container.read(workspaceControllerProvider).previewFrame!.rgba;
          var diffPixels = 0;
          for (var i = 0; i < beforeRgba.length; i += 4) {
            if (beforeRgba[i] != afterRgba[i] ||
                beforeRgba[i + 1] != afterRgba[i + 1] ||
                beforeRgba[i + 2] != afterRgba[i + 2]) {
              diffPixels++;
            }
          }
          expect(diffPixels, greaterThan(50));

          final outDir = Directory(
            '${tempDir.path}${Platform.pathSeparator}out',
          );
          await outDir.create(recursive: true);

          await notifier.startExport(
            ExportConfig(
              formats: const <ExportFormat>[
                ExportFormat.pdf,
                ExportFormat.sdocx,
                ExportFormat.hinote,
              ],
              outputDir: outDir.path,
              fileStem: 'ffi_verify',
              traceMode: TraceMode.fast,
              samsungPenProfile: SamsungPenProfile.windowsCalibrated,
              sdocxGenerateParts: true,
              sdocxPagesPerPart: 1,
              sdocxPartMaxKb: 900,
            ),
          );

          final exportState =
              container.read(workspaceControllerProvider).exportState;
          expect(
            exportState.status,
            ExportJobStatus.completed,
            reason: exportState.error?.toString(),
          );
          final output = exportState.output!;
          expect(output.pdfPath, isNotNull);
          expect(output.sdocxPath, isNotNull);
          expect(output.sdocxPartsZipPath, isNotNull);
          expect(output.hinotePath, isNotNull);

          final pdfBytes = await File(output.pdfPath!).readAsBytes();
          final sdocxBytes = await File(output.sdocxPath!).readAsBytes();
          final partsZipBytes = await File(
            output.sdocxPartsZipPath!,
          ).readAsBytes();
          final hinoteBytes = await File(output.hinotePath!).readAsBytes();

          expect(String.fromCharCodes(pdfBytes.take(5)), '%PDF-');
          expect(String.fromCharCodes(sdocxBytes.take(2)), 'PK');
          expect(String.fromCharCodes(partsZipBytes.take(2)), 'PK');
          expect(String.fromCharCodes(hinoteBytes.take(2)), 'PK');
        },
      );
    },
    skip: libPath == null
        ? 'Native handwrite_core.dll not built yet; build rust/windows target first.'
        : (systemFont == null
              ? 'No system Cyrillic TTF font available on this host.'
              : false),
  );
}
