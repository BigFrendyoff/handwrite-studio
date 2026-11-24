import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:handwrite_app/src/rust/lib.dart';

/// Parses a `#RRGGBB` color string into a Rust [U8Array3].
U8Array3 hexToU8Array3(String hex) {
  final clean = hex.replaceFirst('#', '').trim();
  if (clean.length != 6) {
    throw FormatException('Expected #RRGGBB color, got "$hex".');
  }
  final r = int.parse(clean.substring(0, 2), radix: 16);
  final g = int.parse(clean.substring(2, 4), radix: 16);
  final b = int.parse(clean.substring(4, 6), radix: 16);
  return U8Array3(Uint8List.fromList(<int>[r, g, b]));
}

/// Formats a Rust [U8Array3] color as `#RRGGBB`.
String u8Array3ToHex(U8Array3 rgb) {
  final r = rgb[0].toRadixString(16).padLeft(2, '0').toUpperCase();
  final g = rgb[1].toRadixString(16).padLeft(2, '0').toUpperCase();
  final b = rgb[2].toRadixString(16).padLeft(2, '0').toUpperCase();
  return '#$r$g$b';
}

/// Converts a Rust [U8Array3] RGB triplet into an opaque Flutter [Color].
Color u8Array3ToColor(U8Array3 rgb) {
  return Color.fromARGB(255, rgb[0], rgb[1], rgb[2]);
}

/// Formats a Flutter [Color] as uppercase `#RRGGBB`.
String colorToHex(Color color) {
  final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
  final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
  final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${(r + g + b).toUpperCase()}';
}
