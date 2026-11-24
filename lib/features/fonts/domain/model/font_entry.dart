import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/features/fonts/data/font_report_mapper.dart';
import 'package:handwrite_app/src/rust/font/inspector.dart';

part 'font_entry.freezed.dart';
part 'font_entry.g.dart';

/// Metadata describing a user-imported `.otf`/`.ttf` font.
@freezed
abstract class FontEntry with _$FontEntry {
  const factory FontEntry({
    required String id,
    required String displayName,
    required String fileName,
    String? sha256Hash,
    String? filePath,
    @FontReportJsonConverter() FontReport? cachedReport,
  }) = _FontEntry;

  factory FontEntry.fromJson(Map<String, dynamic> json) =>
      _$FontEntryFromJson(json);
}

/// Fully loaded font binary paired with its cached Rust [FontReport].
@freezed
abstract class LoadedFont with _$LoadedFont {
  const factory LoadedFont({
    required FontEntry entry,
    required Uint8List bytes,
    required FontReport report,
  }) = _LoadedFont;
}
