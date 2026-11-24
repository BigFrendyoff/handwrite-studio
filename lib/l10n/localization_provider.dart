import 'package:flutter/material.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'localization_provider.g.dart';

/// Провайдер для использования локализации без BuildContext (например, в сервисах или репозиториях).
@riverpod
Future<AppLocalizations> appLocalizations(Ref ref) async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  final preferred = binding.platformDispatcher.locales;
  const supported = AppLocalizations.supportedLocales;
  final locale = basicLocaleListResolution(preferred, supported);
  return AppLocalizations.delegate.load(locale);
}
