import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/features/fonts/data/font_repository.dart';
import 'package:handwrite_app/features/papers/data/paper_repository.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/font/inspector.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:image/image.dart' as img;

FontReport _fakeFontReport(String familyName) {
  return FontReport(
    familyName: familyName,
    postscriptName: familyName.replaceAll(' ', ''),
    unitsPerEm: 1000,
    hasFullCyrillic: true,
    hasYo: true,
    hasDigits: true,
    hasLiga: true,
    hasCalt: false,
    hasSalt: true,
    missingChars: const <String>[],
    replacements: const <CharReplacement>[],
    lowercaseOHeightEm: 0.19,
    recommendedGridBodySizePt: 52.0,
    recommendedRuledBodySizePt: 170.0,
  );
}

Uint8List _createTestPng(int width, int height) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(248, 248, 248));
  return Uint8List.fromList(img.encodePng(image));
}

Future<Uint8List> _fileSystemAssetLoader(String assetPath) async {
  switch (assetPath) {
    case AppConfig.gridPaperAsset:
      return File('assets/papers/grid.jpg').readAsBytes();
    case AppConfig.ruledPaperAsset:
      return File('assets/papers/ruled.pdf').readAsBytes();
    case AppConfig.ruledPaperImageAsset:
      return File('assets/papers/ruled.png').readAsBytes();
    default:
      throw StateError('Unexpected asset path in test: $assetPath');
  }
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('handwrite_repo_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('FontRepository', () {
    test('starts empty, imports user fonts, caches FontReport by SHA-256, and deletes cleanly', () async {
      var inspectCalls = 0;
      final repo1 = FontRepository(
        storageDirProvider: () async => tempDir,
        fontInspector: (_) async {
          inspectCalls++;
          return _fakeFontReport('MyCustomFont');
        },
      );

      expect(await repo1.listFonts(), isEmpty);

      final fakeOtfBytes = Uint8List.fromList(<int>[0x4F, 0x54, 0x54, 0x4F, 1, 2, 3, 4]);
      final imported = await repo1.importFontBytes(
        fakeOtfBytes,
        fileName: 'MyFont.otf',
      );
      expect(imported.entry.displayName, 'MyCustomFont');
      expect(inspectCalls, 1);

      final duplicate = await repo1.importFontBytes(
        fakeOtfBytes,
        fileName: 'MyFontCopy.otf',
      );
      expect(duplicate.entry.id, imported.entry.id);
      expect(inspectCalls, 1);

      final repo2 = FontRepository(
        storageDirProvider: () async => tempDir,
        fontInspector: (_) async {
          inspectCalls++;
          return _fakeFontReport('ShouldNotBeCalled');
        },
      );
      final persistedFonts = await repo2.listFonts();
      expect(persistedFonts.length, 1);
      final reloaded = await repo2.loadFont(persistedFonts.first.id);
      expect(reloaded.report.familyName, 'MyCustomFont');
      expect(inspectCalls, 1);

      await repo2.deleteFont(persistedFonts.first.id);
      expect(await repo2.listFonts(), isEmpty);
    });

    test('rejects unsupported font formats and empty files', () async {
      final repo = FontRepository(
        storageDirProvider: () async => tempDir,
        fontInspector: (_) async => _fakeFontReport('Ignored'),
      );

      await expectLater(
        () => repo.importFontBytes(
          Uint8List.fromList(<int>[1, 2, 3]),
          fileName: 'font.woff2',
        ),
        throwsA(isA<UnsupportedFontFormatAppError>()),
      );

      await expectLater(
        () => repo.importFontBytes(Uint8List(0), fileName: 'empty.otf'),
        throwsA(isA<EmptyFontFileAppError>()),
      );
    });
  });

  group('PaperRepository presets and custom grids', () {
    test('exposes grid, ruled and plain presets with grid as default', () async {
      expect(PaperRepository.defaultPaperId, PaperRepository.gridPresetId);

      final repo = PaperRepository(
        storageDirProvider: () async => tempDir,
        assetLoader: _fileSystemAssetLoader,
      );
      final papers = await repo.listPapers();
      expect(papers.length, 3);
      expect(
        papers.map((p) => p.id),
        containsAll(<String>[
          PaperRepository.gridPresetId,
          PaperRepository.ruledPresetId,
          PaperRepository.plainPresetId,
        ]),
      );

      final gridCfg = await repo.buildPaperConfig(PaperRepository.gridPresetId);
      expect(gridCfg.preset, PaperPreset.grid);
      expect(gridCfg.widthPt, 600.0);
      expect(gridCfg.heightPt, 1200.0);
      expect(gridCfg.pitchPt, 38.25);
      expect(gridCfg.backgroundImage, isNotNull);

      final ruledCfg = await repo.buildPaperConfig(PaperRepository.ruledPresetId);
      expect(ruledCfg.preset, PaperPreset.ruled);
      expect(ruledCfg.widthPt, 1600.0);
      expect(ruledCfg.heightPt, 2560.0);
      expect(ruledCfg.pitchPt, 70.51);
      expect(ruledCfg.backgroundImage, isNotNull);
      expect(ruledCfg.backgroundImage!.length, greaterThan(1000));
      expect(ruledCfg.backgroundPdf, isNotNull);

      final plainCfg = await repo.buildPaperConfig(PaperRepository.plainPresetId);
      expect(plainCfg.preset, PaperPreset.plain);
      expect(plainCfg.backgroundImage, isNull);
      expect(plainCfg.backgroundPdf, isNull);

      await expectLater(
        () => repo.deleteCustomPaper(PaperRepository.gridPresetId),
        throwsA(isA<CannotDeleteBuiltInPaperAppError>()),
      );
    });

    test('imports custom PNG grid, persists calibration edits, and deletes cleanly', () async {
      final repo1 = PaperRepository(
        storageDirProvider: () async => tempDir,
        assetLoader: _fileSystemAssetLoader,
      );

      final pngBytes = _createTestPng(600, 900);
      final imported = await repo1.importCustomPaperBytes(
        pngBytes,
        fileName: 'my_grid.png',
        displayName: 'Моя тетрадь',
      );
      expect(imported.isBuiltIn, isFalse);
      expect(imported.preset, PaperPreset.customImage);
      expect(imported.calibration.widthPt, 600.0);
      expect(imported.calibration.heightPt, 900.0);

      final tunedCalibration = imported.calibration
          .copyWith(
            pitchPt: 34.5,
            baselinePt: 60.0,
            topPt: 18.0,
            leftPt: 22.0,
          )
          .withRecomputedRows();

      await repo1.updateCustomPaperCalibration(imported.id, tunedCalibration);

      final repo2 = PaperRepository(
        storageDirProvider: () async => tempDir,
        assetLoader: _fileSystemAssetLoader,
      );
      final reloaded = await repo2.findById(imported.id);
      expect(reloaded, isNotNull);
      expect(reloaded!.displayName, 'Моя тетрадь');
      expect(reloaded.calibration.pitchPt, 34.5);
      expect(reloaded.calibration.baselinePt, 60.0);
      expect(reloaded.calibration.topPt, 18.0);
      expect(reloaded.calibration.leftPt, 22.0);
      expect(reloaded.calibration.rowsPerPage, tunedCalibration.rowsPerPage);

      final paperConfig = await repo2.buildPaperConfig(imported.id);
      expect(paperConfig.preset, PaperPreset.customImage);
      expect(paperConfig.backgroundImage, isNotNull);
      expect(paperConfig.pitchPt, 34.5);

      await repo2.deleteCustomPaper(imported.id);
      expect(await repo2.findById(imported.id), isNull);
    });

    test('imports 1st page of custom PDF paper via pdfrx preserving dimensions', () async {
      final repo = PaperRepository(
        storageDirProvider: () async => tempDir,
        assetLoader: _fileSystemAssetLoader,
      );
      final ruledPdfBytes = await File('assets/papers/ruled.pdf').readAsBytes();

      final imported = await repo.importCustomPaperBytes(
        ruledPdfBytes,
        fileName: 'custom_ruled.pdf',
      );

      expect(imported.preset, PaperPreset.customImage);
      expect(imported.calibration.widthPt, closeTo(1600.0, 2.0));
      expect(imported.calibration.heightPt, closeTo(2560.0, 2.0));

      final cfg = await repo.buildPaperConfig(imported.id);
      expect(cfg.backgroundImage, isNotNull);
      expect(cfg.backgroundPdf, isNotNull);
      expect(cfg.backgroundImage!.length, greaterThan(100));
    });
  });
}
