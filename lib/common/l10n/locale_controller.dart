import 'package:flutter/material.dart';
import 'package:handwrite_app/common/core/dependency_override.dart';
import 'package:handwrite_app/common/l10n/locale_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_controller.g.dart';

/// Manages the active UI [Locale] (`null` follows the platform/system locale).
@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  LocaleRepository get _repository => ref.read(localeRepositoryProvider);

  @override
  Locale? build() {
    return ref.read(initialLocaleProvider);
  }

  /// Loads any previously saved [Locale] from storage and updates state.
  Future<void> load() async {
    final saved = await _repository.loadLocale();
    if (saved != state) {
      state = saved;
    }
  }

  /// Updates [state] immediately and persists the selection to disk.
  Future<void> setLocale(Locale? locale) async {
    if (state == locale) return;
    state = locale;
    await _repository.saveLocale(locale);
  }
}
