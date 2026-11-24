import 'package:freezed_annotation/freezed_annotation.dart';

part 'paper_calibration.freezed.dart';
part 'paper_calibration.g.dart';

/// Geometric line & margin calibration for a sheet of paper.
@freezed
abstract class PaperCalibration with _$PaperCalibration {
  const factory PaperCalibration({
    required double widthPt,
    required double heightPt,
    required double leftPt,
    required double topPt,
    required double baselinePt,
    required double pitchPt,
    required int rowsPerPage,
    @Default(<int>[255, 255, 255]) List<int> paperColorRgb,
  }) = _PaperCalibration;

  const PaperCalibration._();

  factory PaperCalibration.fromJson(Map<String, dynamic> json) =>
      _$PaperCalibrationFromJson(json);

  /// Standard squared paper (`assets/papers/grid.jpg`, 600 × 1200 pt).
  static const PaperCalibration gridDefault = PaperCalibration(
    widthPt: 600.0,
    heightPt: 1200.0,
    leftPt: 16.0,
    topPt: 0.0,
    baselinePt: 55.38,
    pitchPt: 38.25,
    rowsPerPage: 30,
    paperColorRgb: <int>[252, 252, 252],
  );

  /// Huawei ruled paper (`assets/papers/ruled.pdf`, 1600 × 2560 pt).
  static const PaperCalibration ruledDefault = PaperCalibration(
    widthPt: 1600.0,
    heightPt: 2560.0,
    leftPt: 48.0,
    topPt: 222.0,
    baselinePt: 291.0,
    pitchPt: 70.51,
    rowsPerPage: 32,
  );

  /// Plain white sheet with standard grid metrics (600 × 1200 pt).
  static const PaperCalibration plainDefault = PaperCalibration(
    widthPt: 600.0,
    heightPt: 1200.0,
    leftPt: 16.0,
    topPt: 0.0,
    baselinePt: 55.38,
    pitchPt: 38.25,
    rowsPerPage: 30,
  );

  /// Plain white sheet with Huawei page dimensions (1600 × 2560 pt).
  static const PaperCalibration plainHuawei = PaperCalibration(
    widthPt: 1600.0,
    heightPt: 2560.0,
    leftPt: 48.0,
    topPt: 222.0,
    baselinePt: 291.0,
    pitchPt: 70.51,
    rowsPerPage: 32,
  );

  /// Computes a sensible default calibration for a custom background of size [widthPt] × [heightPt].
  factory PaperCalibration.estimatedForPage({
    required double widthPt,
    required double heightPt,
    int targetRows = 30,
  }) {
    final safeW = widthPt > 0 ? widthPt : 600.0;
    final safeH = heightPt > 0 ? heightPt : 1200.0;
    final leftPt = double.parse((safeW * (16.0 / 600.0)).toStringAsFixed(2));
    const topPt = 0.0;
    final pitchPt = double.parse(
      ((safeH * 0.92) / targetRows).clamp(12.0, 200.0).toStringAsFixed(2),
    );
    final baselinePt = double.parse(
      (pitchPt * 1.45).clamp(12.0, safeH * 0.5).toStringAsFixed(2),
    );
    final rows = computeRowsPerPage(
      heightPt: safeH,
      baselinePt: baselinePt,
      pitchPt: pitchPt,
    );
    return PaperCalibration(
      widthPt: safeW,
      heightPt: safeH,
      leftPt: leftPt,
      topPt: topPt,
      baselinePt: baselinePt,
      pitchPt: pitchPt,
      rowsPerPage: rows,
    );
  }

  /// Calculates how many text rows fit on a page given [heightPt], [baselinePt], and [pitchPt].
  static int computeRowsPerPage({
    required double heightPt,
    required double baselinePt,
    required double pitchPt,
    double bottomMarginPt = 16.0,
  }) {
    if (pitchPt <= 0) return 1;
    final usable = heightPt - baselinePt - bottomMarginPt;
    if (usable <= 0) return 1;
    return (usable / pitchPt).floor() + 1;
  }

  /// Returns a copy with [rowsPerPage] recalculated from the current vertical geometry.
  PaperCalibration withRecomputedRows({double bottomMarginPt = 16.0}) {
    return copyWith(
      rowsPerPage: computeRowsPerPage(
        heightPt: heightPt,
        baselinePt: baselinePt,
        pitchPt: pitchPt,
        bottomMarginPt: bottomMarginPt,
      ),
    );
  }
}
