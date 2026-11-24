import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/storage_typedefs.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod/riverpod.dart';

/// Base storage directory resolver (overridable in tests).
final storageDirectoryProvider = Provider<StorageDirectoryProvider>((ref) {
  return getApplicationSupportDirectory;
});

/// Base bundled asset byte loader (overridable in tests).
final assetBytesLoaderProvider = Provider<AssetBytesLoader>((ref) {
  return defaultAssetBytesLoader;
});

/// Preloaded initial [ThemeMode] injected into [ProviderContainer] at startup.
final initialThemeModeProvider = Provider<ThemeMode>((ref) {
  return ThemeMode.system;
});

/// Preloaded initial UI [Locale] (`null` follows the platform/system locale).
final initialLocaleProvider = Provider<Locale?>((ref) {
  return null;
});
