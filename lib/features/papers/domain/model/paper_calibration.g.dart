// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paper_calibration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaperCalibration _$PaperCalibrationFromJson(Map<String, dynamic> json) =>
    _PaperCalibration(
      widthPt: (json['widthPt'] as num).toDouble(),
      heightPt: (json['heightPt'] as num).toDouble(),
      leftPt: (json['leftPt'] as num).toDouble(),
      topPt: (json['topPt'] as num).toDouble(),
      baselinePt: (json['baselinePt'] as num).toDouble(),
      pitchPt: (json['pitchPt'] as num).toDouble(),
      rowsPerPage: (json['rowsPerPage'] as num).toInt(),
      paperColorRgb:
          (json['paperColorRgb'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[255, 255, 255],
    );

Map<String, dynamic> _$PaperCalibrationToJson(_PaperCalibration instance) =>
    <String, dynamic>{
      'widthPt': instance.widthPt,
      'heightPt': instance.heightPt,
      'leftPt': instance.leftPt,
      'topPt': instance.topPt,
      'baselinePt': instance.baselinePt,
      'pitchPt': instance.pitchPt,
      'rowsPerPage': instance.rowsPerPage,
      'paperColorRgb': instance.paperColorRgb,
    };
