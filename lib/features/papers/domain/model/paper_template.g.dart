// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paper_template.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaperTemplate _$PaperTemplateFromJson(Map<String, dynamic> json) =>
    _PaperTemplate(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      preset:
          $enumDecodeNullable(_$PaperPresetEnumMap, json['preset']) ??
          PaperPreset.customImage,
      isBuiltIn: json['isBuiltIn'] as bool? ?? false,
      calibration: PaperCalibration.fromJson(
        json['calibration'] as Map<String, dynamic>,
      ),
      imageAssetPath: json['imageAssetPath'] as String?,
      pdfAssetPath: json['pdfAssetPath'] as String?,
      imageFilePath: json['imageFilePath'] as String?,
      pdfFilePath: json['pdfFilePath'] as String?,
      sourceFileName: json['sourceFileName'] as String?,
    );

Map<String, dynamic> _$PaperTemplateToJson(_PaperTemplate instance) =>
    <String, dynamic>{
      'id': instance.id,
      'displayName': instance.displayName,
      'preset': _$PaperPresetEnumMap[instance.preset]!,
      'isBuiltIn': instance.isBuiltIn,
      'calibration': instance.calibration.toJson(),
      'imageAssetPath': instance.imageAssetPath,
      'pdfAssetPath': instance.pdfAssetPath,
      'imageFilePath': instance.imageFilePath,
      'pdfFilePath': instance.pdfFilePath,
      'sourceFileName': instance.sourceFileName,
    };

const _$PaperPresetEnumMap = {
  PaperPreset.grid: 'grid',
  PaperPreset.ruled: 'ruled',
  PaperPreset.plain: 'plain',
  PaperPreset.customImage: 'customImage',
};
