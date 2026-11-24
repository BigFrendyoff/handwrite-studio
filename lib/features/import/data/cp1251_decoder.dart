import 'dart:convert';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'cp1251_decoder.freezed.dart';

/// Result of decoding raw text bytes as UTF-8 or Windows-1251.
@freezed
abstract class DecodedText with _$DecodedText {
  const factory DecodedText({
    required String text,
    required String encoding,
  }) = _DecodedText;
}

/// Complete Windows-1251 (CP1251) mapping for bytes `0x80..0xFF`.
const List<int> _cp1251UpperTable = <int>[
  // 0x80..0x8F
  0x0402, 0x0403, 0x201A, 0x0453, 0x201E, 0x2026, 0x2020, 0x2021,
  0x20AC, 0x2030, 0x0409, 0x2039, 0x040A, 0x040C, 0x040B, 0x040F,
  // 0x90..0x9F
  0x0452, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
  0xFFFD, 0x2122, 0x0459, 0x203A, 0x045A, 0x045C, 0x045B, 0x045F,
  // 0xA0..0xAF
  0x00A0, 0x040E, 0x045E, 0x0408, 0x00A4, 0x0490, 0x00A6, 0x00A7,
  0x0401, 0x00A9, 0x0404, 0x00AB, 0x00AC, 0x00AD, 0x00AE, 0x0407,
  // 0xB0..0xBF
  0x00B0, 0x00B1, 0x0406, 0x0456, 0x0491, 0x00B5, 0x00B6, 0x00B7,
  0x0451, 0x2116, 0x0454, 0x00BB, 0x0458, 0x0405, 0x0455, 0x0457,
  // 0xC0..0xCF (А..П)
  0x0410, 0x0411, 0x0412, 0x0413, 0x0414, 0x0415, 0x0416, 0x0417,
  0x0418, 0x0419, 0x041A, 0x041B, 0x041C, 0x041D, 0x041E, 0x041F,
  // 0xD0..0xDF (Р..Я)
  0x0420, 0x0421, 0x0422, 0x0423, 0x0424, 0x0425, 0x0426, 0x0427,
  0x0428, 0x0429, 0x042A, 0x042B, 0x042C, 0x042D, 0x042E, 0x042F,
  // 0xE0..0xEF (а..п)
  0x0430, 0x0431, 0x0432, 0x0433, 0x0434, 0x0435, 0x0436, 0x0437,
  0x0438, 0x0439, 0x043A, 0x043B, 0x043C, 0x043D, 0x043E, 0x043F,
  // 0xF0..0xFF (р..я)
  0x0440, 0x0441, 0x0442, 0x0443, 0x0444, 0x0445, 0x0446, 0x0447,
  0x0448, 0x0449, 0x044A, 0x044B, 0x044C, 0x044D, 0x044E, 0x044F,
];

/// Decodes [bytes] strictly as Windows-1251 (CP1251).
String decodeCp1251(List<int> bytes) {
  final codeUnits = Uint16List(bytes.length);
  for (var i = 0; i < bytes.length; i++) {
    final byte = bytes[i] & 0xFF;
    codeUnits[i] = byte < 0x80 ? byte : _cp1251UpperTable[byte - 0x80];
  }
  return String.fromCharCodes(codeUnits);
}

/// Encodes [text] into Windows-1251 bytes (useful for tests and legacy fixtures).
Uint8List encodeCp1251(String text) {
  final reverseMap = <int, int>{};
  for (var i = 0; i < _cp1251UpperTable.length; i++) {
    final cp = _cp1251UpperTable[i];
    if (cp != 0xFFFD) {
      reverseMap[cp] = 0x80 + i;
    }
  }
  final out = Uint8List(text.length);
  for (var i = 0; i < text.length; i++) {
    final unit = text.codeUnitAt(i);
    if (unit < 0x80) {
      out[i] = unit;
    } else {
      final mapped = reverseMap[unit];
      if (mapped == null) {
        throw FormatException(
          'Character U+${unit.toRadixString(16).toUpperCase()} cannot be encoded in Windows-1251.',
        );
      }
      out[i] = mapped;
    }
  }
  return out;
}

/// Decodes raw text bytes preferring UTF-8 (with optional BOM) and falling back
/// to Windows-1251 when the byte stream is not valid UTF-8.
DecodedText decodeUtf8OrCp1251(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF) {
    final sliced = Uint8List.sublistView(bytes, 3);
    try {
      return DecodedText(
        text: utf8.decode(sliced),
        encoding: 'utf-8',
      );
    } on FormatException {
      return DecodedText(
        text: decodeCp1251(bytes),
        encoding: 'windows-1251',
      );
    }
  }

  try {
    return DecodedText(
      text: utf8.decode(bytes),
      encoding: 'utf-8',
    );
  } on FormatException {
    return DecodedText(
      text: decodeCp1251(bytes),
      encoding: 'windows-1251',
    );
  }
}
