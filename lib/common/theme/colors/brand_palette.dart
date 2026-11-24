import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'brand_palette.freezed.dart';

/// Visual color palette tying together the app icon, logo mark,
/// calligraphic loader, and Material 3 theme seed.
@freezed
abstract class BrandPalette with _$BrandPalette {
  const factory BrandPalette({
    required Color seedColor,
    required Color bgTop,
    required Color bgBottom,
    required Color inkColor,
    required Color accentCollar,
    required Color paperHighlight,
    required Color gridLineColor,
    required Color nibDark,
  }) = _BrandPalette;

  static const BrandPalette studio = BrandPalette(
    seedColor: Color(0xFF4F46E5),
    bgTop: Color(0xFF7C3AED),
    bgBottom: Color(0xFF3730A3),
    inkColor: Color(0xFF4F46E5),
    accentCollar: Color(0xFFFBBF24),
    paperHighlight: Color(0xB8C4B5FD),
    gridLineColor: Color(0xFFDDD6FE),
    nibDark: Color(0xFF2E1065),
  );
}
