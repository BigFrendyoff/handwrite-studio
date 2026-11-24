import 'package:flutter/material.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/l10n/locale_repository.dart';
import 'package:handwrite_app/common/theme/theme_repository.dart';
import 'package:riverpod/riverpod.dart';

/// Builds the application root [ProviderContainer] with preloaded startup
/// dependencies.
Future<ProviderContainer> createAppContainer() async {
  final themeRepo = ThemeRepository();
  final localeRepo = LocaleRepository();
  final savedThemeMode = await themeRepo.loadThemeMode() ?? ThemeMode.system;
  final savedLocale = await localeRepo.loadLocale();

  return ProviderContainer(
    overrides: [
      initialThemeModeProvider.overrideWithValue(savedThemeMode),
      initialLocaleProvider.overrideWithValue(savedLocale),
    ],
  );
}
