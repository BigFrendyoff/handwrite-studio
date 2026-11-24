import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/features/fonts/domain/model/font_entry.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/features/papers/data/paper_repository.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_template.dart';
import 'package:handwrite_app/features/workspace/domain/model/export_job_state.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/api.dart';
import 'package:handwrite_app/src/rust/model.dart';

part 'workspace_state.freezed.dart';

/// Default HD preview render scale (`1.25×`, e.g. 750×1500 px on 600×1200 pt grid).
const double kHdPreviewScale = 1.25;

/// Immutable snapshot of the active workspace state consumed by UI and tests.
@freezed
abstract class WorkspaceState with _$WorkspaceState {
  const factory WorkspaceState({
    @Default(false) bool isInitialized,
    ImportedDocument? importedDocument,
    DocumentModel? document,
    AppError? documentError,
    String? documentErrorCode,
    @Default(<FontEntry>[]) List<FontEntry> availableFonts,
    LoadedFont? selectedFont,
    AppError? fontError,
    @Default(PaperRepository.builtInPresets) List<PaperTemplate> availablePapers,
    required String selectedPaperId,
    PaperConfig? selectedPaperConfig,
    AppError? paperError,
    required LayoutConfig layout,
    required HumanizeConfig humanize,
    HumanizePreset? activeHumanizePreset,
    @Default(0) int pageIndex,
    @Default(kHdPreviewScale) double previewScale,
    @Default(true) bool skipItalicSourceNotes,
    PreviewFrame? previewFrame,
    @Default(false) bool isPreviewLoading,
    String? previewError,
    @Default(ExportJobState()) ExportJobState exportState,
  }) = _WorkspaceState;

  const WorkspaceState._();

  factory WorkspaceState.initial() {
    return WorkspaceState(
      layout: buildDefaultLayout(),
      humanize: buildHumanizePreset(HumanizePreset.neat),
      activeHumanizePreset: HumanizePreset.neat,
      selectedPaperId: PaperRepository.defaultPaperId,
    );
  }

  int get totalPages => previewFrame?.totalPages ?? 0;

  bool get isScannedPdfError =>
      documentError is ScannedPdfAppError ||
      documentErrorCode == 'ScannedPdfUnsupported';

  PaperTemplate? get selectedPaperTemplate {
    for (final paper in availablePapers) {
      if (paper.id == selectedPaperId) return paper;
    }
    return null;
  }

  bool get canRenderPreview =>
      document != null &&
      document!.blocks.isNotEmpty &&
      selectedFont != null &&
      selectedPaperConfig != null;
}
