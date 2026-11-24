import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/utils/storage_typedefs.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_repository.g.dart';

@Riverpod(keepAlive: true)
ThemeRepository themeRepository(Ref ref) {
  return ThemeRepository(
    storageDirProvider: ref.read(storageDirectoryProvider),
  );
}

/// Persists the user's preferred [ThemeMode] in local application support storage.
class ThemeRepository {
  ThemeRepository({
    StorageDirectoryProvider? storageDirProvider,
  }) : _storageDirProvider =
           storageDirProvider ?? getApplicationSupportDirectory;

  final StorageDirectoryProvider _storageDirProvider;

  Future<File> _prefsFile() async {
    final dir = await _storageDirProvider();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File(p.join(dir.path, 'theme_prefs.json'));
  }

  /// Loads the saved [ThemeMode], or returns `null` when none is persisted.
  Future<ThemeMode?> loadThemeMode() async {
    try {
      final file = await _prefsFile();
      if (!file.existsSync()) return null;
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is Map<String, dynamic>) {
        return _parseMode(decoded['themeMode']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Saves [mode] to disk.
  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final file = await _prefsFile();
      file.writeAsStringSync(
        jsonEncode(<String, dynamic>{'themeMode': mode.name}),
        flush: true,
      );
    } catch (_) {
      // Ignore non-critical persistence errors in restricted environments.
    }
  }

  static ThemeMode? _parseMode(Object? raw) {
    if (raw is! String) return null;
    switch (raw.trim().toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return null;
    }
  }
}
