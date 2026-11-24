import 'package:handwrite_app/src/rust/font/inspector.dart';
import 'package:json_annotation/json_annotation.dart';

/// Serializes and deserializes Rust [FontReport] instances for local disk caching.
class FontReportJsonConverter
    implements JsonConverter<FontReport?, Map<String, dynamic>?> {
  const FontReportJsonConverter();

  @override
  FontReport? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final rawMissing =
        (json['missingChars'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => e.toString())
            .toList(growable: false);
    final rawReplacements =
        (json['replacements'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(
              (r) => CharReplacement(
                source: r['source'] as String,
                replacement: r['replacement'] as String,
                reason: r['reason'] as String,
              ),
            )
            .toList(growable: false);

    return FontReport(
      familyName: json['familyName'] as String,
      postscriptName: json['postscriptName'] as String,
      unitsPerEm: (json['unitsPerEm'] as num).toInt(),
      hasFullCyrillic: json['hasFullCyrillic'] as bool,
      hasYo: json['hasYo'] as bool,
      hasDigits: json['hasDigits'] as bool,
      hasLiga: json['hasLiga'] as bool,
      hasCalt: json['hasCalt'] as bool,
      hasSalt: json['hasSalt'] as bool,
      missingChars: rawMissing,
      replacements: rawReplacements,
      lowercaseOHeightEm: (json['lowercaseOHeightEm'] as num?)?.toDouble(),
      recommendedGridBodySizePt: (json['recommendedGridBodySizePt'] as num)
          .toDouble(),
      recommendedRuledBodySizePt: (json['recommendedRuledBodySizePt'] as num)
          .toDouble(),
    );
  }

  @override
  Map<String, dynamic>? toJson(FontReport? report) {
    if (report == null) return null;
    return <String, dynamic>{
      'familyName': report.familyName,
      'postscriptName': report.postscriptName,
      'unitsPerEm': report.unitsPerEm,
      'hasFullCyrillic': report.hasFullCyrillic,
      'hasYo': report.hasYo,
      'hasDigits': report.hasDigits,
      'hasLiga': report.hasLiga,
      'hasCalt': report.hasCalt,
      'hasSalt': report.hasSalt,
      'missingChars': report.missingChars,
      'replacements': report.replacements
          .map(
            (r) => <String, dynamic>{
              'source': r.source,
              'replacement': r.replacement,
              'reason': r.reason,
            },
          )
          .toList(growable: false),
      'lowercaseOHeightEm': report.lowercaseOHeightEm,
      'recommendedGridBodySizePt': report.recommendedGridBodySizePt,
      'recommendedRuledBodySizePt': report.recommendedRuledBodySizePt,
    };
  }
}
