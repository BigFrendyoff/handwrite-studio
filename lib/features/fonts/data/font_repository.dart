import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/utils/storage_typedefs.dart';
import 'package:handwrite_app/features/fonts/domain/model/font_entry.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/api.dart' as rust_api;
import 'package:handwrite_app/src/rust/font/inspector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'font_repository.g.dart';

/// Function signature for inspecting an `OTF`/`TTF` binary via Rust FFI.
typedef FontInspectorFn = Future<FontReport> Function(List<int> fontBytes);

@Riverpod(keepAlive: true)
FontInspectorFn fontInspector(Ref ref) {
  return (List<int> fontBytes) => rust_api.inspectFont(fontBytes: fontBytes);
}

@Riverpod(keepAlive: true)
FontRepository fontRepository(Ref ref) {
  return FontRepository(
    storageDirProvider: ref.read(storageDirectoryProvider),
    fontInspector: ref.read(fontInspectorProvider),
  );
}

/// Manages local user-imported `.otf`/`.ttf` fonts and SHA-256 cached
/// [FontReport] inspection results from Rust.
class FontRepository {
  FontRepository({
    StorageDirectoryProvider? storageDirProvider,
    FontInspectorFn? fontInspector,
  })  : _storageDirProvider =
            storageDirProvider ?? getApplicationSupportDirectory,
        _fontInspector = fontInspector ?? _defaultFontInspector;

  final StorageDirectoryProvider _storageDirProvider;
  final FontInspectorFn _fontInspector;

  static const Set<String> supportedExtensions = <String>{'otf', 'ttf'};

  final Map<String, FontReport> _reportCacheByHash = <String, FontReport>{};
  final Map<String, Uint8List> _bytesCacheById = <String, Uint8List>{};
  final List<FontEntry> _userFonts = <FontEntry>[];
  bool _initialized = false;

  /// Returns all locally imported user fonts.
  Future<List<FontEntry>> listFonts() async {
    await _ensureLoaded();
    return List<FontEntry>.unmodifiable(_userFonts);
  }

  /// Loads font bytes and returns a cached (or freshly inspected) [FontReport].
  Future<LoadedFont> loadFont(String fontId) async {
    await _ensureLoaded();
    final entry = _findEntryById(fontId);
    if (entry == null) {
      throw StateError('Font not found: $fontId');
    }

    final bytes = await _readFontBytes(entry);
    final hash = entry.sha256Hash ?? _sha256Hex(bytes);

    FontReport? report = _reportCacheByHash[hash] ?? entry.cachedReport;
    report ??= await _fontInspector(bytes);
    _reportCacheByHash[hash] = report;

    final updated = entry.copyWith(
      sha256Hash: hash,
      cachedReport: report,
    );
    _updateEntryInMemory(updated);
    if (entry.cachedReport == null) {
      await _persistManifest();
    }

    return LoadedFont(
      entry: updated,
      bytes: bytes,
      report: report,
    );
  }

  /// Imports a user `.otf`/`.ttf` file from [sourcePath], inspects it via Rust,
  /// saves it into app storage, and caches its [FontReport].
  Future<LoadedFont> importFontFile(
    String sourcePath, {
    String? displayName,
  }) async {
    final file = File(sourcePath);
    if (!await file.exists()) {
      throw FileSystemException('Font file does not exist', sourcePath);
    }
    final bytes = await file.readAsBytes();
    return importFontBytes(
      bytes,
      fileName: p.basename(sourcePath),
      displayName: displayName,
    );
  }

  /// Imports raw `.otf`/`.ttf` bytes, validates and inspects them via Rust,
  /// and saves them locally under `<storageDir>/fonts/`.
  Future<LoadedFont> importFontBytes(
    Uint8List bytes, {
    required String fileName,
    String? displayName,
  }) async {
    await _ensureLoaded();

    final ext = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    if (!supportedExtensions.contains(ext)) {
      throw AppError.unsupportedFontFormat(extension: ext);
    }
    if (bytes.isEmpty) {
      throw const AppError.emptyFontFile();
    }

    final hash = _sha256Hex(bytes);
    final report = _reportCacheByHash[hash] ?? await _fontInspector(bytes);
    _reportCacheByHash[hash] = report;

    final existingIdx = _userFonts.indexWhere((e) => e.sha256Hash == hash);
    if (existingIdx >= 0) {
      final existing = _userFonts[existingIdx].copyWith(
        displayName: displayName ?? _userFonts[existingIdx].displayName,
        cachedReport: report,
      );
      _userFonts[existingIdx] = existing;
      _bytesCacheById[existing.id] = bytes;
      await _persistManifest();
      return LoadedFont(entry: existing, bytes: bytes, report: report);
    }

    final fontsDir = await _fontsDirectory();
    final shortHash = hash.substring(0, 16);
    final id = 'user:$shortHash';
    final storedPath = p.join(fontsDir.path, '$shortHash.$ext');
    await File(storedPath).writeAsBytes(bytes, flush: true);

    final resolvedName = _resolveDisplayName(
      explicitName: displayName,
      familyName: report.familyName,
      fileName: fileName,
    );

    final entry = FontEntry(
      id: id,
      displayName: resolvedName,
      fileName: fileName,
      sha256Hash: hash,
      filePath: storedPath,
      cachedReport: report,
    );

    _userFonts.add(entry);
    _bytesCacheById[id] = bytes;
    await _persistManifest();

    return LoadedFont(
      entry: entry,
      bytes: bytes,
      report: report,
    );
  }

  /// Removes a previously imported user font from local storage.
  Future<void> deleteFont(String fontId) async {
    await _ensureLoaded();
    final idx = _userFonts.indexWhere((e) => e.id == fontId);
    if (idx < 0) return;

    final removed = _userFonts.removeAt(idx);
    _bytesCacheById.remove(fontId);
    if (removed.filePath != null) {
      final file = File(removed.filePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
    await _persistManifest();
  }

  /// Looks up a cached [FontReport] by SHA-256 hash without invoking FFI.
  FontReport? getCachedReportByHash(String sha256Hash) =>
      _reportCacheByHash[sha256Hash];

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
            final entry = FontEntry.fromJson(item);
            if (entry.filePath != null && await File(entry.filePath!).exists()) {
              _userFonts.add(entry);
              if (entry.sha256Hash != null && entry.cachedReport != null) {
                _reportCacheByHash[entry.sha256Hash!] = entry.cachedReport!;
              }
            }
          }
        }
      } on FormatException {
        // Ignore corrupted manifest and rebuild cleanly on next save.
      }
    }

    _initialized = true;
  }

  FontEntry? _findEntryById(String fontId) {
    for (final entry in _userFonts) {
      if (entry.id == fontId) return entry;
    }
    return null;
  }

  void _updateEntryInMemory(FontEntry updated) {
    final idx = _userFonts.indexWhere((e) => e.id == updated.id);
    if (idx >= 0) {
      _userFonts[idx] = updated;
    }
  }

  Future<Uint8List> _readFontBytes(FontEntry entry) async {
    final cached = _bytesCacheById[entry.id];
    if (cached != null) return cached;

    final path = entry.filePath;
    if (path == null) {
      throw StateError('Missing filePath for user font ${entry.id}');
    }
    final bytes = await File(path).readAsBytes();
    _bytesCacheById[entry.id] = bytes;
    return bytes;
  }

  Future<Directory> _fontsDirectory() async {
    final root = await _storageDirProvider();
    final dir = Directory(p.join(root.path, 'fonts'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _manifestFile() async {
    final dir = await _fontsDirectory();
    return File(p.join(dir.path, 'manifest.json'));
  }

  Future<void> _persistManifest() async {
    final file = await _manifestFile();
    final payload = _userFonts.map((e) => e.toJson()).toList(growable: false);
    await file.writeAsString(jsonEncode(payload), flush: true);
  }

  static String _resolveDisplayName({
    required String? explicitName,
    required String familyName,
    required String fileName,
  }) {
    if (explicitName != null && explicitName.trim().isNotEmpty) {
      return explicitName.trim();
    }
    if (familyName.trim().isNotEmpty) {
      return familyName.trim();
    }
    return p.basenameWithoutExtension(fileName);
  }

  static String _sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

  static Future<FontReport> _defaultFontInspector(List<int> fontBytes) {
    return rust_api.inspectFont(fontBytes: fontBytes);
  }
}
