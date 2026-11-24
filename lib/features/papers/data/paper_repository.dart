import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/services/pdf_rasterizer_service.dart';
import 'package:handwrite_app/common/utils/storage_typedefs.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_calibration.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_template.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/lib.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'paper_repository.g.dart';

@Riverpod(keepAlive: true)
PaperRepository paperRepository(Ref ref) {
  return PaperRepository(
    storageDirProvider: ref.read(storageDirectoryProvider),
    assetLoader: ref.read(assetBytesLoaderProvider),
    pdfFirstPageRenderer: ref.read(pdfFirstPageRendererProvider),
  );
}

/// Manages built-in paper presets and user-imported custom paper backgrounds
/// (JPG/PNG or 1st page of PDF) with persisted calibration.
class PaperRepository {
  PaperRepository({
    StorageDirectoryProvider? storageDirProvider,
    AssetBytesLoader? assetLoader,
    PdfFirstPageRenderer? pdfFirstPageRenderer,
  })  : _storageDirProvider =
            storageDirProvider ?? getApplicationSupportDirectory,
        _assetLoader = assetLoader ?? defaultAssetBytesLoader,
        _pdfFirstPageRenderer =
            pdfFirstPageRenderer ?? renderPdfFirstPageToPng;

  final StorageDirectoryProvider _storageDirProvider;
  final AssetBytesLoader _assetLoader;
  final PdfFirstPageRenderer _pdfFirstPageRenderer;

  static const String gridPresetId = 'preset:grid';
  static const String ruledPresetId = 'preset:ruled';
  static const String plainPresetId = 'preset:plain';
  static const String defaultPaperId = gridPresetId;

  static const Set<String> supportedCustomExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'pdf',
  };

  static const List<PaperTemplate> builtInPresets = <PaperTemplate>[
    PaperTemplate(
      id: gridPresetId,
      displayName: 'grid',
      preset: PaperPreset.grid,
      isBuiltIn: true,
      calibration: PaperCalibration.gridDefault,
      imageAssetPath: AppConfig.gridPaperAsset,
    ),
    PaperTemplate(
      id: ruledPresetId,
      displayName: 'ruled',
      preset: PaperPreset.ruled,
      isBuiltIn: true,
      calibration: PaperCalibration.ruledDefault,
      imageAssetPath: AppConfig.ruledPaperImageAsset,
      pdfAssetPath: AppConfig.ruledPaperAsset,
    ),
    PaperTemplate(
      id: plainPresetId,
      displayName: 'plain',
      preset: PaperPreset.plain,
      isBuiltIn: true,
      calibration: PaperCalibration.plainDefault,
    ),
  ];

  final List<PaperTemplate> _customPapers = <PaperTemplate>[];
  final Map<String, Uint8List> _assetBytesCache = <String, Uint8List>{};
  bool _initialized = false;

  /// Lists all built-in presets followed by user-imported custom papers.
  Future<List<PaperTemplate>> listPapers() async {
    await _ensureLoaded();
    return <PaperTemplate>[
      ...builtInPresets,
      ..._customPapers,
    ];
  }

  /// Finds a paper template by [paperId], or returns `null`.
  Future<PaperTemplate?> findById(String paperId) async {
    await _ensureLoaded();
    for (final preset in builtInPresets) {
      if (preset.id == paperId) return preset;
    }
    for (final custom in _customPapers) {
      if (custom.id == paperId) return custom;
    }
    return null;
  }

  /// Imports a custom paper file (`.jpg`, `.jpeg`, `.png`, or 1st page of `.pdf`)
  /// from [sourcePath] and persists it along with its calibration.
  Future<PaperTemplate> importCustomPaperFile(
    String sourcePath, {
    String? displayName,
    PaperCalibration? initialCalibration,
  }) async {
    final file = File(sourcePath);
    if (!await file.exists()) {
      throw FileSystemException('Paper file does not exist', sourcePath);
    }
    final bytes = await file.readAsBytes();
    return importCustomPaperBytes(
      bytes,
      fileName: p.basename(sourcePath),
      displayName: displayName,
      initialCalibration: initialCalibration,
    );
  }

  /// Imports raw custom paper bytes (`JPG`, `PNG`, or `PDF`), rasterizing the first
  /// page when the input is a PDF, and persists both the asset and calibration locally.
  Future<PaperTemplate> importCustomPaperBytes(
    Uint8List bytes, {
    required String fileName,
    String? displayName,
    PaperCalibration? initialCalibration,
  }) async {
    await _ensureLoaded();

    final ext = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    if (!supportedCustomExtensions.contains(ext)) {
      throw AppError.unsupportedPaperFormat(extension: ext);
    }
    if (bytes.isEmpty) {
      throw const AppError.emptyPaperFile();
    }

    final papersDir = await _papersDirectory();
    final hash = sha256.convert(bytes).toString().substring(0, 16);
    final id = 'custom:$hash';

    String imageFilePath;
    String? pdfFilePath;
    PaperCalibration calibration;

    if (ext == 'pdf') {
      final rendered = await _pdfFirstPageRenderer(
        bytes,
        sourceName: 'memory:$fileName',
      );
      imageFilePath = p.join(papersDir.path, '$hash.png');
      pdfFilePath = p.join(papersDir.path, '$hash.pdf');
      await File(imageFilePath).writeAsBytes(rendered.pngBytes, flush: true);
      await File(pdfFilePath).writeAsBytes(bytes, flush: true);
      calibration =
          initialCalibration ??
          PaperCalibration.estimatedForPage(
            widthPt: rendered.pageWidthPt,
            heightPt: rendered.pageHeightPt,
          );
    } else {
      final decoded = img.decodeImage(bytes);
      if (decoded == null || decoded.width <= 0 || decoded.height <= 0) {
        throw const AppError.invalidPaperImage();
      }
      final normalizedExt = ext == 'jpeg' ? 'jpg' : ext;
      imageFilePath = p.join(papersDir.path, '$hash.$normalizedExt');
      await File(imageFilePath).writeAsBytes(bytes, flush: true);

      const widthPt = 600.0;
      final heightPt = double.parse(
        (widthPt * decoded.height / decoded.width).toStringAsFixed(2),
      );
      calibration =
          initialCalibration ??
          PaperCalibration.estimatedForPage(
            widthPt: widthPt,
            heightPt: heightPt,
          );
    }

    final resolvedName = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : p.basenameWithoutExtension(fileName);

    final template = PaperTemplate(
      id: id,
      displayName: resolvedName,
      calibration: calibration,
      imageFilePath: imageFilePath,
      pdfFilePath: pdfFilePath,
      sourceFileName: fileName,
    );

    final existingIdx = _customPapers.indexWhere((e) => e.id == id);
    if (existingIdx >= 0) {
      _customPapers[existingIdx] = template;
    } else {
      _customPapers.add(template);
    }
    await _persistManifest();
    return template;
  }

  /// Updates and persists calibration parameters for a saved custom paper.
  Future<PaperTemplate> updateCustomPaperCalibration(
    String paperId,
    PaperCalibration calibration, {
    String? displayName,
  }) async {
    await _ensureLoaded();
    final idx = _customPapers.indexWhere((e) => e.id == paperId);
    if (idx < 0) {
      throw StateError('Custom paper not found: $paperId');
    }
    final updated = _customPapers[idx].copyWith(
      displayName: displayName ?? _customPapers[idx].displayName,
      calibration: calibration,
    );
    _customPapers[idx] = updated;
    await _persistManifest();
    return updated;
  }

  /// Deletes a user-imported custom paper from local storage.
  Future<void> deleteCustomPaper(String paperId) async {
    await _ensureLoaded();
    if (builtInPresets.any((e) => e.id == paperId)) {
      throw const AppError.cannotDeleteBuiltInPaper();
    }
    final idx = _customPapers.indexWhere((e) => e.id == paperId);
    if (idx < 0) return;

    final removed = _customPapers.removeAt(idx);
    if (removed.imageFilePath != null) {
      final f = File(removed.imageFilePath!);
      if (await f.exists()) await f.delete();
    }
    if (removed.pdfFilePath != null) {
      final f = File(removed.pdfFilePath!);
      if (await f.exists()) await f.delete();
    }
    await _persistManifest();
  }

  /// Builds a Rust [PaperConfig] ready for preview rendering or export.
  Future<PaperConfig> buildPaperConfig(
    String paperId, {
    PaperCalibration? calibrationOverride,
  }) async {
    final template = await findById(paperId);
    if (template == null) {
      throw StateError('Paper template not found: $paperId');
    }
    final cal = calibrationOverride ?? template.calibration;

    Uint8List? backgroundImage;
    if (template.imageAssetPath != null) {
      try {
        backgroundImage = await _loadAssetCached(template.imageAssetPath!);
      } catch (_) {
        backgroundImage = null;
      }
    } else if (template.imageFilePath != null) {
      backgroundImage = await File(template.imageFilePath!).readAsBytes();
    }

    Uint8List? backgroundPdf;
    if (template.pdfAssetPath != null) {
      backgroundPdf = await _loadAssetCached(template.pdfAssetPath!);
    } else if (template.pdfFilePath != null) {
      backgroundPdf = await File(template.pdfFilePath!).readAsBytes();
    }

    if (backgroundImage == null && backgroundPdf != null) {
      final cacheKey = 'rendered_pdf:${template.id}';
      final cachedRendered = _assetBytesCache[cacheKey];
      if (cachedRendered != null) {
        backgroundImage = cachedRendered;
      } else {
        try {
          final rendered = await _pdfFirstPageRenderer(
            backgroundPdf,
            sourceName: 'memory:${template.id}.pdf',
          );
          _assetBytesCache[cacheKey] = rendered.pngBytes;
          backgroundImage = rendered.pngBytes;
        } catch (_) {
          // Leave null to allow procedural fallback only when PDFium is unavailable.
        }
      }
    }

    return PaperConfig(
      preset: template.preset,
      widthPt: cal.widthPt,
      heightPt: cal.heightPt,
      leftPt: cal.leftPt,
      topPt: cal.topPt,
      baselinePt: cal.baselinePt,
      pitchPt: cal.pitchPt,
      rowsPerPage: cal.rowsPerPage,
      paperColor: U8Array3(
        Uint8List.fromList(<int>[
          cal.paperColorRgb[0],
          cal.paperColorRgb[1],
          cal.paperColorRgb[2],
        ]),
      ),
      backgroundImage: backgroundImage,
      backgroundPdf: backgroundPdf,
    );
  }

  Future<Uint8List> _loadAssetCached(String assetPath) async {
    final cached = _assetBytesCache[assetPath];
    if (cached != null) return cached;
    final loaded = await _assetLoader(assetPath);
    _assetBytesCache[assetPath] = loaded;
    return loaded;
  }

  Future<void> _ensureLoaded() async {
    if (_initialized) return;

    final manifestFile = await _manifestFile();
    if (await manifestFile.exists()) {
      try {
        final raw = await manifestFile.readAsString();
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is! Map<String, dynamic>) continue;
            final entry = PaperTemplate.fromJson(item).copyWith(
              preset: PaperPreset.customImage,
              isBuiltIn: false,
            );
            if (entry.imageFilePath != null &&
                await File(entry.imageFilePath!).exists()) {
              _customPapers.add(entry);
            }
          }
        }
      } on FormatException {
        // Ignore corrupted manifest and rebuild cleanly on next save.
      }
    }

    _initialized = true;
  }

  Future<Directory> _papersDirectory() async {
    final root = await _storageDirProvider();
    final dir = Directory(p.join(root.path, 'papers'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _manifestFile() async {
    final dir = await _papersDirectory();
    return File(p.join(dir.path, 'manifest.json'));
  }

  Future<void> _persistManifest() async {
    final file = await _manifestFile();
    final payload = _customPapers
        .map((e) => e.toJson())
        .toList(growable: false);
    await file.writeAsString(jsonEncode(payload), flush: true);
  }
}
