import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_calibration.dart';

part 'preview_tool.freezed.dart';

/// Interactive tool active in the live page preview.
enum PreviewTool {
  /// Pan and pinch-zoom the page canvas normally.
  view,

  /// Tap any text block directly on the preview to edit its text or style.
  editText,

  /// Drag a text block or the entire text layer directly on the preview.
  moveText,
}

/// Target scope for the [PreviewTool.moveText] tool.
enum PreviewMoveScope {
  /// Move one selected document block (`DocumentBlock.offsetXPt/offsetYPt`).
  block,

  /// Shift the entire text layer across the sheet (`LayoutConfig.textOffsetXPt/textOffsetYPt`).
  allText,
}

/// Result returned by the single-block preview editor sheet.
@freezed
sealed class PreviewBlockEditResult with _$PreviewBlockEditResult {
  const factory PreviewBlockEditResult.save({
    required String text,
    required int level,
    required bool isListItem,
  }) = PreviewBlockEditSave;

  const factory PreviewBlockEditResult.insertBelow({
    required String text,
    required int level,
    required bool isListItem,
  }) = PreviewBlockEditInsertBelow;

  const factory PreviewBlockEditResult.delete() = PreviewBlockEditDelete;
}

/// Result returned by the full-document preview Markdown editor sheet.
@freezed
abstract class PreviewFullTextEditResult with _$PreviewFullTextEditResult {
  const factory PreviewFullTextEditResult({
    required String title,
    required String markdown,
  }) = _PreviewFullTextEditResult;
}

/// Result returned by the visual custom paper calibrator dialog.
@freezed
abstract class PaperCalibrationResult with _$PaperCalibrationResult {
  const factory PaperCalibrationResult({
    required String displayName,
    required PaperCalibration calibration,
  }) = _PaperCalibrationResult;
}
