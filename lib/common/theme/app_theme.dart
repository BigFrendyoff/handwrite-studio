import 'package:flutter/material.dart';
import 'package:handwrite_app/common/theme/colors/brand_palette.dart';

/// Builds coordinated Material 3 Light and Dark themes for Handwrite Studio.
class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: BrandPalette.studio.seedColor,
    );
    return _buildTheme(scheme: scheme, dividerAlpha: 0.75);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: BrandPalette.studio.seedColor,
      brightness: Brightness.dark,
    );
    return _buildTheme(scheme: scheme, dividerAlpha: 0.6);
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required double dividerAlpha,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: dividerAlpha),
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
