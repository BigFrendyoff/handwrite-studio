import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/model.dart';

part 'export_job_state.freezed.dart';

/// Current status of a background document export job.
enum ExportJobStatus { idle, running, completed, cancelled, failed }

/// Immutable snapshot of export progress and produced output paths.
@freezed
abstract class ExportJobState with _$ExportJobState {
  const factory ExportJobState({
    @Default(ExportJobStatus.idle) ExportJobStatus status,
    ExportProgress? progress,
    ExportOutput? output,
    AppError? error,
  }) = _ExportJobState;

  const ExportJobState._();

  bool get isRunning => status == ExportJobStatus.running;
}
