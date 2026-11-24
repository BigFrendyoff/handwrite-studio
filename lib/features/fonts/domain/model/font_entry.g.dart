// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'font_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FontEntry _$FontEntryFromJson(Map<String, dynamic> json) => _FontEntry(
  id: json['id'] as String,
  displayName: json['displayName'] as String,
  fileName: json['fileName'] as String,
  sha256Hash: json['sha256Hash'] as String?,
  filePath: json['filePath'] as String?,
  cachedReport: const FontReportJsonConverter().fromJson(
    json['cachedReport'] as Map<String, dynamic>?,
  ),
);

Map<String, dynamic> _$FontEntryToJson(
  _FontEntry instance,
) => <String, dynamic>{
  'id': instance.id,
  'displayName': instance.displayName,
  'fileName': instance.fileName,
  'sha256Hash': instance.sha256Hash,
  'filePath': instance.filePath,
  'cachedReport': const FontReportJsonConverter().toJson(instance.cachedReport),
};
