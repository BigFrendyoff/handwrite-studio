import 'package:flutter/material.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';

/// Convenience getters on [BuildContext] matching the `flex` project conventions.
extension ContextExtensions on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  ThemeData get theme => Theme.of(this);

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);

  Size get screenSize => MediaQuery.sizeOf(this);

  Brightness get platformBrightness => MediaQuery.platformBrightnessOf(this);
}
