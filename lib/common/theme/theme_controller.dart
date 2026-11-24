import 'package:flutter/material.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/theme/theme_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_controller.g.dart';

/// Manages the active light/dark/system [ThemeMode] using Riverpod.
@Riverpod(keepAlive: true)
class ThemeController extends _$ThemeController {
  ThemeRepository get _repository => ref.read(themeRepositoryProvider);

  @override
  ThemeMode build() {
    return ref.read(initialThemeModeProvider);
  }

  /// Resolves whether the app is currently displaying dark UI given [platformBrightness].
  bool isDarkFor(Brightness platformBrightness) {
    switch (state) {
      case ThemeMode.light:
        return false;
      case ThemeMode.dark:
        return true;
      case ThemeMode.system:
        return platformBrightness == Brightness.dark;
    }
  }

  /// Loads any previously saved [ThemeMode] from storage and updates state.
  Future<void> load() async {
    final saved = await _repository.loadThemeMode();
    if (saved != null && saved != state) {
      state = saved;
    }
  }

  /// Updates [state] immediately and persists the selection to disk.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    await _repository.saveThemeMode(mode);
  }

  /// Toggles cleanly between light and dark themes based on the active brightness.
  Future<void> toggleLightDark(Brightness platformBrightness) {
    final currentlyDark = isDarkFor(platformBrightness);
    return setThemeMode(currentlyDark ? ThemeMode.light : ThemeMode.dark);
  }
}
