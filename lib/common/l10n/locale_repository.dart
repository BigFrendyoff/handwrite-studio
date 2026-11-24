import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/utils/storage_typedefs.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_repository.g.dart';

@Riverpod(keepAlive: true)
LocaleRepository localeRepository(Ref ref) {
  return LocaleRepository(
    storageDirProvider: ref.read(storageDirectoryProvider),
  );
}

/// Persists the user's preferred UI [Locale] (`null` = follow system locale).
class LocaleRepository {
  LocaleRepository({
    StorageDirectoryProvider? storageDirProvider,
  }) : _storageDirProvider =
           storageDirProvider ?? getApplicationSupportDirectory;

  final StorageDirectoryProvider _storageDirProvider;

  Future<File> _prefsFile() async {
    final dir = await _storageDirProvider();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File(p.join(dir.path, 'locale_prefs.json'));
  }

  /// Loads the saved [Locale], or returns `null` when following system locale.
  Future<Locale?> loadLocale() async {
    try {
      final file = await _prefsFile();
      if (!file.existsSync()) return null;
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is Map<String, dynamic>) {
        return parseLocaleCode(decoded['locale']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Persists [locale] (`null` stores `'system'`).
  Future<void> saveLocale(Locale? locale) async {
    try {
      final file = await _prefsFile();
      file.writeAsStringSync(
        jsonEncode(<String, dynamic>{
          'locale': locale?.languageCode ?? 'system',
        }),
        flush: true,
      );
    } catch (_) {
      // Ignore non-critical persistence errors in restricted environments.
    }
  }

  static Locale? parseLocaleCode(Object? raw) {
    if (raw is! String) return null;
    switch (raw.trim().toLowerCase()) {
      case 'en':
        return const Locale('en');
      case 'ru':
        return const Locale('ru');
      case 'system':
      default:
        return null;
    }
  }
}
