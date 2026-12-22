import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:handwrite_app/features/fonts/data/font_repository.dart';
import 'package:handwrite_app/features/fonts/domain/model/font_entry.dart';
import 'package:handwrite_app/features/import/data/document_importer.dart';
import 'package:handwrite_app/features/import/domain/model/import_exceptions.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/features/papers/data/paper_repository.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_calibration.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_template.dart';
import 'package:handwrite_app/features/workspace/data/rust_workspace_gateway.dart';
import 'package:handwrite_app/features/workspace/domain/model/document_serializer.dart';
import 'package:handwrite_app/features/workspace/domain/model/export_job_state.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_state.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/api.dart';
import 'package:handwrite_app/src/rust/lib.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'workspace_controller.g.dart';

/// Central Riverpod state controller for the Handwrite workspace.
///
/// Coordinates document import, font and paper repositories, debounced live
/// preview rendering with stale-request cancellation, and cancellable exports.
@Riverpod(keepAlive: true)
class WorkspaceController extends _$WorkspaceController {
  Timer? _previewDebounceTimer;
  Timer? _hdUpgradeTimer;
  int _previewRequestSeq = 0;
  bool _isPreviewInFlight = false;
  bool _hasPendingPreview = false;
  bool _pendingUseDraftScale = false;
  bool _pendingSilent = false;
  DateTime? _lastInteractiveEventAt;
  Uint8List? _lastUploadedFontBytes;
  Uint8List? _lastUploadedFontToken;
  Uint8List? _lastUploadedBgBytes;
  Uint8List? _lastUploadedBgToken;
  StreamSubscription<ExportProgress>? _exportSubscription;
  bool _exportCancelRequested = false;
  bool _disposed = false;

  DocumentImporter get _importer => ref.read(documentImporterProvider);
  FontRepository get _fontRepository => ref.read(fontRepositoryProvider);
  PaperRepository get _paperRepository => ref.read(paperRepositoryProvider);
  RustWorkspaceGateway get _gateway => ref.read(rustWorkspaceGatewayProvider);
  Duration get _previewDebounce => ref.read(previewDebounceProvider);
  Random get _random => ref.read(workspaceRandomProvider);

  @override
  WorkspaceState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _previewRequestSeq++;
      _hasPendingPreview = false;
      _previewDebounceTimer?.cancel();
      _previewDebounceTimer = null;
      _hdUpgradeTimer?.cancel();
      _hdUpgradeTimer = null;
      unawaited(_exportSubscription?.cancel());
    });
    return WorkspaceState.initial();
  }

  /// Loads available user fonts and papers and selects the default paper and first saved font if any.
  Future<void> initialize() async {
    final fonts = await _fontRepository.listFonts();
    final papers = await _paperRepository.listPapers();

    LoadedFont? initialFont;
    AppError? fontError;
    if (fonts.isNotEmpty) {
      try {
        initialFont = await _fontRepository.loadFont(fonts.first.id);
      } catch (error) {
        fontError = _toAppError(error);
      }
    }

    const defaultPaperId = PaperRepository.defaultPaperId;
    PaperConfig? initialPaperConfig;
    AppError? paperError;
    try {
      initialPaperConfig = await _paperRepository.buildPaperConfig(
        defaultPaperId,
      );
    } catch (error) {
      paperError = _toAppError(error);
    }

    final refreshedFonts = await _fontRepository.listFonts();
    _emit(
      state.copyWith(
        isInitialized: true,
        availableFonts: refreshedFonts,
        selectedFont: initialFont,
        fontError: fontError,
        availablePapers: papers,
        selectedPaperId: defaultPaperId,
        selectedPaperConfig: initialPaperConfig,
        paperError: paperError,
      ),
    );
    schedulePreview(immediate: true);
  }

  /// Imports a document file (`.txt`, `.md`, `.docx`, `.pdf`) from disk.
  Future<void> importDocumentFromFile(
    String filePath, {
    String? fallbackTitle,
  }) async {
    try {
      final imported = await _importer.importFile(
        filePath,
        options: DocumentImportOptions(
          skipItalicSourceNotes: state.skipItalicSourceNotes,
          fallbackTitle: fallbackTitle,
        ),
      );
      _applyImportedDocument(imported);
    } on DocumentImportException catch (error) {
      _emit(
        state.copyWith(
          documentError: error.appError,
          documentErrorCode: error.code,
        ),
      );
    } catch (error) {
      _emit(
        state.copyWith(
          documentError: _toAppError(error),
          documentErrorCode: null,
        ),
      );
    }
  }

  /// Imports a document from raw bytes and [fileName].
  Future<void> importDocumentFromBytes(
    Uint8List bytes, {
    required String fileName,
    DocumentSourceFormat? formatOverride,
    String? fallbackTitle,
  }) async {
    try {
      final imported = await _importer.importBytes(
        bytes,
        fileName: fileName,
        formatOverride: formatOverride,
        options: DocumentImportOptions(
          skipItalicSourceNotes: state.skipItalicSourceNotes,
          fallbackTitle: fallbackTitle,
        ),
      );
      _applyImportedDocument(imported);
    } on DocumentImportException catch (error) {
      _emit(
        state.copyWith(
          documentError: error.appError,
          documentErrorCode: error.code,
        ),
      );
    } catch (error) {
      _emit(
        state.copyWith(
          documentError: _toAppError(error),
          documentErrorCode: null,
        ),
      );
    }
  }

  void _applyImportedDocument(ImportedDocument imported) {
    _emit(
      state.copyWith(
        importedDocument: imported,
        document: imported.document,
        documentError: null,
        documentErrorCode: null,
        pageIndex: 0,
        previewScale: kHdPreviewScale,
      ),
    );
    schedulePreview(immediate: true);
  }

  /// Replaces the active [DocumentModel] directly (for quick inline editing).
  void setDocument(
    DocumentModel document, {
    bool immediate = false,
    bool preservePageIndex = false,
  }) {
    final isFirstLoad = state.document == null;
    _emit(
      state.copyWith(
        document: document,
        documentError: null,
        documentErrorCode: null,
        pageIndex: preservePageIndex ? state.pageIndex : 0,
        previewScale: isFirstLoad ? kHdPreviewScale : state.previewScale,
      ),
    );
    schedulePreview(immediate: immediate || isFirstLoad);
  }

  /// Applies edited Markdown while preserving existing per-block offsets.
  void applyEditedMarkdown({
    required String title,
    required String markdown,
    required String fallbackTitle,
    bool immediate = false,
  }) {
    if (markdown.trim().isEmpty) return;
    final nextDoc = updateDocumentFromMarkdownPreservingOffsets(
      markdown: markdown,
      title: title,
      fallbackTitle: fallbackTitle,
      skipItalicSourceNotes: state.skipItalicSourceNotes,
      previousDocument: state.document,
    );
    setDocument(nextDoc, immediate: immediate, preservePageIndex: true);
  }

  /// Updates a single block's text/level/list style directly from the preview
  /// Edit Text tool while preserving its position offset and current page.
  void updateBlock(
    int blockIndex, {
    required String text,
    required int level,
    required bool isListItem,
  }) {
    final doc = state.document;
    if (doc == null || blockIndex < 0 || blockIndex >= doc.blocks.length) {
      return;
    }
    final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) return;

    final clampedLevel = level.clamp(0, 4);
    final normalizedList = clampedLevel == 0 && isListItem;
    final existing = doc.blocks[blockIndex];
    final updatedBlock = existing.copyWith(
      text: cleaned,
      level: clampedLevel,
      isListItem: normalizedList,
    );

    final nextBlocks = List<DocumentBlock>.of(doc.blocks);
    nextBlocks[blockIndex] = updatedBlock;
    final nextTitle = blockIndex == 0 && clampedLevel == 1
        ? cleaned
        : doc.title;

    setDocument(
      DocumentModel(title: nextTitle, blocks: nextBlocks),
      immediate: true,
      preservePageIndex: true,
    );
  }

  /// Inserts a new block after [afterIndex] (or appends at the end when out of bounds).
  void insertBlockAfter(
    int afterIndex,
    DocumentBlock block, {
    String fallbackTitle = '',
  }) {
    final doc = state.document;
    final cleaned = block.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) return;
    final normalizedBlock = block.copyWith(
      text: cleaned,
      level: block.level.clamp(0, 4),
      isListItem: block.level == 0 && block.isListItem,
    );

    if (doc == null) {
      setDocument(
        DocumentModel(
          title: normalizedBlock.level == 1 ? cleaned : fallbackTitle,
          blocks: <DocumentBlock>[normalizedBlock],
        ),
        immediate: true,
      );
      return;
    }

    final nextBlocks = List<DocumentBlock>.of(doc.blocks);
    final insertAt = (afterIndex + 1).clamp(0, nextBlocks.length);
    nextBlocks.insert(insertAt, normalizedBlock);

    setDocument(
      DocumentModel(title: doc.title, blocks: nextBlocks),
      immediate: true,
      preservePageIndex: true,
    );
  }

  /// Deletes the block at [blockIndex] when at least one other block remains.
  void deleteBlock(int blockIndex) {
    final doc = state.document;
    if (doc == null ||
        blockIndex < 0 ||
        blockIndex >= doc.blocks.length ||
        doc.blocks.length <= 1) {
      return;
    }
    final nextBlocks = List<DocumentBlock>.of(doc.blocks)..removeAt(blockIndex);
    setDocument(
      DocumentModel(title: doc.title, blocks: nextBlocks),
      immediate: true,
      preservePageIndex: true,
    );
  }

  /// Sets the manual X/Y offset (in page points) of a single block from the
  /// preview Move tool, updating preview and exports consistently.
  void setBlockOffset(
    int blockIndex, {
    required double offsetXPt,
    required double offsetYPt,
    bool immediate = false,
  }) {
    final doc = state.document;
    if (doc == null || blockIndex < 0 || blockIndex >= doc.blocks.length) {
      return;
    }
    final clamped = _clampTextOffset(offsetXPt, offsetYPt);

    final existing = doc.blocks[blockIndex];
    if ((existing.offsetXPt - clamped.x).abs() < 0.01 &&
        (existing.offsetYPt - clamped.y).abs() < 0.01) {
      return;
    }

    final nextBlocks = List<DocumentBlock>.of(doc.blocks);
    nextBlocks[blockIndex] = existing.copyWith(
      offsetXPt: clamped.x,
      offsetYPt: clamped.y,
    );
    _emit(
      state.copyWith(
        document: DocumentModel(title: doc.title, blocks: nextBlocks),
      ),
    );
    schedulePreview(immediate: immediate);
  }

  /// Resets the manual position offset of a single block back to `(0, 0)`.
  void resetBlockOffset(int blockIndex) {
    setBlockOffset(
      blockIndex,
      offsetXPt: 0.0,
      offsetYPt: 0.0,
      immediate: true,
    );
  }

  /// Sets the global X/Y offset (in page points) for all text on every page.
  void setGlobalTextOffset({
    required double offsetXPt,
    required double offsetYPt,
    bool immediate = false,
  }) {
    final clamped = _clampTextOffset(offsetXPt, offsetYPt);
    final nextLayout = state.layout.copyWith(
      textOffsetXPt: clamped.x,
      textOffsetYPt: clamped.y,
    );
    if (state.layout == nextLayout) return;
    _emit(state.copyWith(layout: nextLayout));
    schedulePreview(immediate: immediate);
  }

  /// Resets the global text offset back to `(0, 0)`.
  void resetGlobalTextOffset() {
    setGlobalTextOffset(offsetXPt: 0.0, offsetYPt: 0.0, immediate: true);
  }

  /// Clears the currently loaded document and any document import error.
  void clearDocument() {
    _emit(
      state.copyWith(
        importedDocument: null,
        document: null,
        documentError: null,
        documentErrorCode: null,
        pageIndex: 0,
      ),
    );
    schedulePreview(immediate: true);
  }

  /// Toggles whether Markdown italic source notes (`*...*`) are skipped on import.
  void setSkipItalicSourceNotes(bool skip) {
    if (state.skipItalicSourceNotes == skip) return;
    _emit(state.copyWith(skipItalicSourceNotes: skip));
  }

  /// Selects an existing font by [fontId] and loads its cached [FontReport].
  Future<void> selectFont(String fontId) async {
    try {
      final loaded = await _fontRepository.loadFont(fontId);
      final fonts = await _fontRepository.listFonts();
      _emit(
        state.copyWith(
          availableFonts: fonts,
          selectedFont: loaded,
          fontError: null,
        ),
      );
      schedulePreview(immediate: true);
    } catch (error) {
      _emit(state.copyWith(fontError: _toAppError(error)));
    }
  }

  /// Imports and selects a user `.otf`/`.ttf` font from disk.
  Future<void> importCustomFontFile(
    String filePath, {
    String? displayName,
    bool autoApplyRecommendedSize = false,
  }) async {
    try {
      final loaded = await _fontRepository.importFontFile(
        filePath,
        displayName: displayName,
      );
      await _applyImportedFont(
        loaded,
        autoApplyRecommendedSize: autoApplyRecommendedSize,
      );
    } catch (error) {
      _emit(state.copyWith(fontError: _toAppError(error)));
    }
  }

  /// Imports and selects a user `.otf`/`.ttf` font from raw bytes.
  Future<void> importCustomFontBytes(
    Uint8List bytes, {
    required String fileName,
    String? displayName,
    bool autoApplyRecommendedSize = false,
  }) async {
    try {
      final loaded = await _fontRepository.importFontBytes(
        bytes,
        fileName: fileName,
        displayName: displayName,
      );
      await _applyImportedFont(
        loaded,
        autoApplyRecommendedSize: autoApplyRecommendedSize,
      );
    } catch (error) {
      _emit(state.copyWith(fontError: _toAppError(error)));
    }
  }

  Future<void> _applyImportedFont(
    LoadedFont loaded, {
    required bool autoApplyRecommendedSize,
  }) async {
    final fonts = await _fontRepository.listFonts();
    var nextLayout = state.layout;
    if (autoApplyRecommendedSize) {
      final isRuled = state.selectedPaperConfig?.preset == PaperPreset.ruled;
      final recommended = isRuled
          ? loaded.report.recommendedRuledBodySizePt
          : loaded.report.recommendedGridBodySizePt;
      nextLayout = nextLayout.withScaledBodySize(recommended);
    }
    _emit(
      state.copyWith(
        availableFonts: fonts,
        selectedFont: loaded,
        fontError: null,
        layout: nextLayout,
      ),
    );
    schedulePreview(immediate: true);
  }

  /// Deletes a user font and falls back to the first remaining font, if any.
  Future<void> deleteCustomFont(String fontId) async {
    try {
      await _fontRepository.deleteFont(fontId);
      final fonts = await _fontRepository.listFonts();
      LoadedFont? nextFont = state.selectedFont;
      if (nextFont?.entry.id == fontId) {
        nextFont = fonts.isNotEmpty
            ? await _fontRepository.loadFont(fonts.first.id)
            : null;
      }
      _emit(
        state.copyWith(
          availableFonts: fonts,
          selectedFont: nextFont,
          fontError: null,
        ),
      );
      schedulePreview(immediate: true);
    } catch (error) {
      _emit(state.copyWith(fontError: _toAppError(error)));
    }
  }

  /// Selects a paper preset or custom paper by [paperId].
  Future<void> selectPaper(
    String paperId, {
    PaperCalibration? calibrationOverride,
  }) async {
    try {
      final config = await _paperRepository.buildPaperConfig(
        paperId,
        calibrationOverride: calibrationOverride,
      );
      final papers = await _paperRepository.listPapers();
      _emit(
        state.copyWith(
          availablePapers: papers,
          selectedPaperId: paperId,
          selectedPaperConfig: config,
          paperError: null,
          pageIndex: 0,
        ),
      );
      schedulePreview(immediate: true);
    } catch (error) {
      _emit(state.copyWith(paperError: _toAppError(error)));
    }
  }

  /// Imports and selects a custom paper (JPG, PNG, or 1st page of PDF) from disk.
  Future<PaperTemplate?> importCustomPaperFile(
    String filePath, {
    String? displayName,
    PaperCalibration? initialCalibration,
  }) async {
    try {
      final template = await _paperRepository.importCustomPaperFile(
        filePath,
        displayName: displayName,
        initialCalibration: initialCalibration,
      );
      await selectPaper(template.id);
      return template;
    } catch (error) {
      _emit(state.copyWith(paperError: _toAppError(error)));
      return null;
    }
  }

  /// Imports and selects a custom paper (JPG, PNG, or 1st page of PDF) from bytes.
  Future<PaperTemplate?> importCustomPaperBytes(
    Uint8List bytes, {
    required String fileName,
    String? displayName,
    PaperCalibration? initialCalibration,
  }) async {
    try {
      final template = await _paperRepository.importCustomPaperBytes(
        bytes,
        fileName: fileName,
        displayName: displayName,
        initialCalibration: initialCalibration,
      );
      await selectPaper(template.id);
      return template;
    } catch (error) {
      _emit(state.copyWith(paperError: _toAppError(error)));
      return null;
    }
  }

  /// Deletes a user-imported custom paper and falls back to the default paper if active.
  Future<void> deleteCustomPaper(String paperId) async {
    try {
      await _paperRepository.deleteCustomPaper(paperId);
      final papers = await _paperRepository.listPapers();
      if (state.selectedPaperId == paperId) {
        await selectPaper(PaperRepository.defaultPaperId);
      } else {
        _emit(state.copyWith(availablePapers: papers, paperError: null));
      }
    } catch (error) {
      _emit(state.copyWith(paperError: _toAppError(error)));
    }
  }

  /// Updates calibration for an existing custom paper and refreshes preview.
  Future<void> updateCustomPaperCalibration(
    String paperId,
    PaperCalibration calibration, {
    String? displayName,
  }) async {
    try {
      await _paperRepository.updateCustomPaperCalibration(
        paperId,
        calibration,
        displayName: displayName,
      );
      final papers = await _paperRepository.listPapers();
      PaperConfig? updatedConfig = state.selectedPaperConfig;
      if (state.selectedPaperId == paperId) {
        updatedConfig = await _paperRepository.buildPaperConfig(paperId);
      }
      _emit(
        state.copyWith(
          availablePapers: papers,
          selectedPaperConfig: updatedConfig,
          paperError: null,
        ),
      );
      if (state.selectedPaperId == paperId) {
        schedulePreview();
      }
    } catch (error) {
      _emit(state.copyWith(paperError: _toAppError(error)));
    }
  }

  /// Applies the font's Rust-calculated recommended body size for the active paper.
  void applyRecommendedBodySize() {
    final report = state.selectedFont?.report;
    if (report == null) return;
    final isRuled = state.selectedPaperConfig?.preset == PaperPreset.ruled;
    final target = isRuled
        ? report.recommendedRuledBodySizePt
        : report.recommendedGridBodySizePt;
    updateLayout(state.layout.withScaledBodySize(target));
  }

  /// Updates [LayoutConfig] and triggers a debounced preview refresh.
  void updateLayout(LayoutConfig nextLayout) {
    if (state.layout == nextLayout) return;
    _emit(state.copyWith(layout: nextLayout));
    schedulePreview();
  }

  /// Convenience setter for body font size (scales title & heading proportionally).
  void setBodySizePt(double bodySizePt) {
    updateLayout(state.layout.withScaledBodySize(bodySizePt));
  }

  /// Convenience setter for ink color RGB channels.
  void setInkColorRgb(int r, int g, int b) {
    updateLayout(
      state.layout.copyWith(
        inkColor: U8Array3(
          Uint8List.fromList(<int>[
            r.clamp(0, 255),
            g.clamp(0, 255),
            b.clamp(0, 255),
          ]),
        ),
      ),
    );
  }

  /// Updates [HumanizeConfig] (e.g. from live handwriting sliders) with debounced preview.
  void updateHumanize(
    HumanizeConfig nextHumanize, {
    HumanizePreset? preset,
  }) {
    if (state.humanize == nextHumanize &&
        state.activeHumanizePreset == preset) {
      return;
    }
    _emit(
      state.copyWith(
        humanize: nextHumanize,
        activeHumanizePreset: preset,
      ),
    );
    schedulePreview();
  }

  /// Applies a built-in handwriting liveliness preset preserving the current `seed`.
  void applyHumanizePreset(HumanizePreset preset) {
    final next = buildHumanizePreset(preset, seed: state.humanize.seed);
    updateHumanize(next, preset: preset);
  }

  /// Generates a fresh deterministic `seed` and updates the live preview.
  void randomizeSeed() {
    final nextSeed = 1 + _random.nextInt(0x7FFFFFFE);
    updateHumanize(
      state.humanize.copyWith(seed: nextSeed),
      preset: state.activeHumanizePreset,
    );
  }

  /// Resets handwriting parameters back to the default [HumanizePreset.neat] preset.
  void resetHumanize() {
    updateHumanize(
      buildHumanizePreset(HumanizePreset.neat),
      preset: HumanizePreset.neat,
    );
  }

  /// Navigates to [index] (clamped to valid pages when totalPages > 0).
  void setPageIndex(int index) {
    final maxPage = state.totalPages > 0 ? state.totalPages - 1 : 0;
    final clamped = index.clamp(0, maxPage);
    if (state.pageIndex == clamped) return;
    _emit(state.copyWith(pageIndex: clamped));
    schedulePreview(immediate: true);
  }

  void nextPage() => setPageIndex(state.pageIndex + 1);

  void previousPage() => setPageIndex(state.pageIndex - 1);

  /// Sets the preview render scale (e.g. `0.5`..`2.0`) and refreshes preview.
  void setPreviewScale(double scale) {
    final clamped = scale.clamp(0.2, 2.5);
    if (state.previewScale == clamped) return;
    _emit(state.copyWith(previewScale: clamped));
    schedulePreview();
  }

  /// Schedules a preview render using a single-flight / latest-only queue so
  /// rapid slider or drag updates never pile up behind Rust's preview mutex.
  void schedulePreview({bool immediate = false}) {
    if (_disposed) return;
    _previewDebounceTimer?.cancel();
    _previewDebounceTimer = null;
    _hdUpgradeTimer?.cancel();
    _hdUpgradeTimer = null;

    if (!state.canRenderPreview) {
      _previewRequestSeq++;
      _hasPendingPreview = false;
      _emit(
        state.copyWith(
          isPreviewLoading: false,
          previewFrame: null,
          previewError: null,
        ),
      );
      return;
    }

    _previewRequestSeq++;

    // Use a lighter draft scale only during sustained slider/drag streams
    // (multiple non-immediate events within 250 ms) and quietly upgrade to HD
    // once interaction pauses.
    final now = DateTime.now();
    var useDraftScale = false;
    if (!immediate && _previewDebounce > Duration.zero) {
      final prev = _lastInteractiveEventAt;
      if (prev != null &&
          now.difference(prev) < const Duration(milliseconds: 250)) {
        useDraftScale = true;
      }
      _lastInteractiveEventAt = now;
    } else {
      _lastInteractiveEventAt = null;
    }

    if (_isPreviewInFlight) {
      _hasPendingPreview = true;
      _pendingUseDraftScale = useDraftScale;
      _pendingSilent = false;
      return;
    }

    if (immediate || _previewDebounce == Duration.zero) {
      unawaited(_drainPreviewLoop(useDraftScale: false, silent: false));
      return;
    }

    _previewDebounceTimer = Timer(_previewDebounce, () {
      _previewDebounceTimer = null;
      if (_disposed) return;
      if (_isPreviewInFlight) {
        _hasPendingPreview = true;
        _pendingUseDraftScale = useDraftScale;
        _pendingSilent = false;
        return;
      }
      unawaited(_drainPreviewLoop(useDraftScale: useDraftScale, silent: false));
    });
  }

  Future<void> _drainPreviewLoop({
    required bool useDraftScale,
    required bool silent,
  }) async {
    if (_disposed || _isPreviewInFlight) return;
    _isPreviewInFlight = true;
    var currentDraft = useDraftScale;
    var currentSilent = silent;

    try {
      while (!_disposed) {
        _hasPendingPreview = false;
        if (!state.canRenderPreview) break;

        final requestSeq = _previewRequestSeq;
        final snapshot = state;
        if (!currentSilent && !snapshot.isPreviewLoading) {
          _emit(snapshot.copyWith(isPreviewLoading: true, previewError: null));
        }

        final paper = snapshot.selectedPaperConfig!;
        final longestPt = paper.widthPt >= paper.heightPt
            ? paper.widthPt
            : paper.heightPt;
        const maxPreviewSidePx = 2000.0;
        const maxDraftSidePx = 1000.0;
        final fullScale =
            longestPt > 0 && longestPt * snapshot.previewScale > maxPreviewSidePx
            ? maxPreviewSidePx / longestPt
            : snapshot.previewScale;
        final effectiveScale =
            currentDraft &&
                _gateway.usesCachedAssetTokens &&
                longestPt > 0 &&
                longestPt * fullScale > maxDraftSidePx
            ? maxDraftSidePx / longestPt
            : fullScale;

        try {
          final frame = await _invokePreviewRender(
            snapshot: snapshot,
            paper: paper,
            scale: effectiveScale,
          );

          if (_disposed) break;

          if (requestSeq == _previewRequestSeq) {
            _emit(
              state.copyWith(
                previewFrame: frame,
                pageIndex: frame.pageIndex,
                isPreviewLoading: false,
                previewError: null,
              ),
            );
            if (effectiveScale < fullScale - 0.001 && !_hasPendingPreview) {
              _scheduleHdUpgrade();
            }
          }
        } catch (error) {
          if (_disposed) break;
          final errMsg = error.toString();
          final isSuperseded =
              requestSeq != _previewRequestSeq ||
              errMsg.toLowerCase().contains('cancel');
          if (!isSuperseded) {
            _emit(
              state.copyWith(
                isPreviewLoading: false,
                previewError: errMsg,
              ),
            );
          }
        }

        if (_hasPendingPreview) {
          currentDraft = _pendingUseDraftScale;
          currentSilent = _pendingSilent;
          continue;
        }
        break;
      }
    } finally {
      _isPreviewInFlight = false;
      if (!_disposed && _hasPendingPreview && _previewDebounceTimer == null) {
        final nextDraft = _pendingUseDraftScale;
        final nextSilent = _pendingSilent;
        _hasPendingPreview = false;
        unawaited(
          _drainPreviewLoop(useDraftScale: nextDraft, silent: nextSilent),
        );
      }
    }
  }

  void _scheduleHdUpgrade() {
    _hdUpgradeTimer?.cancel();
    _hdUpgradeTimer = Timer(const Duration(milliseconds: 160), () {
      _hdUpgradeTimer = null;
      if (_disposed || !state.canRenderPreview) return;
      if (_isPreviewInFlight) {
        _hasPendingPreview = true;
        _pendingUseDraftScale = false;
        _pendingSilent = true;
        return;
      }
      unawaited(_drainPreviewLoop(useDraftScale: false, silent: true));
    });
  }

  Future<PreviewFrame> _invokePreviewRender({
    required WorkspaceState snapshot,
    required PaperConfig paper,
    required double scale,
  }) async {
    final fullFontBytes = snapshot.selectedFont!.bytes;
    final fullBgBytes = paper.backgroundImage;

    // Preview never uses `backgroundPdf` (HiNote export only); strip it to cut FFI traffic.
    PaperConfig buildPaperArg(Uint8List? bgBytes) {
      if (paper.backgroundPdf == null &&
          identical(bgBytes, paper.backgroundImage)) {
        return paper;
      }
      return PaperConfig(
        preset: paper.preset,
        widthPt: paper.widthPt,
        heightPt: paper.heightPt,
        leftPt: paper.leftPt,
        topPt: paper.topPt,
        baselinePt: paper.baselinePt,
        pitchPt: paper.pitchPt,
        rowsPerPage: paper.rowsPerPage,
        paperColor: paper.paperColor,
        backgroundImage: bgBytes,
      );
    }

    if (!_gateway.usesCachedAssetTokens) {
      return _gateway.renderPreviewPage(
        document: snapshot.document!,
        fontBytes: fullFontBytes,
        paper: buildPaperArg(fullBgBytes),
        layout: snapshot.layout,
        humanize: snapshot.humanize,
        pageIndex: snapshot.pageIndex,
        scale: scale,
      );
    }

    final useFontToken =
        identical(fullFontBytes, _lastUploadedFontBytes) &&
        _lastUploadedFontToken != null;
    final useBgToken =
        fullBgBytes != null &&
        identical(fullBgBytes, _lastUploadedBgBytes) &&
        _lastUploadedBgToken != null;

    var sendFontBytes = useFontToken ? _lastUploadedFontToken! : fullFontBytes;
    var sendBgBytes = useBgToken ? _lastUploadedBgToken : fullBgBytes;

    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final frame = await _gateway.renderPreviewPage(
          document: snapshot.document!,
          fontBytes: sendFontBytes,
          paper: buildPaperArg(sendBgBytes),
          layout: snapshot.layout,
          humanize: snapshot.humanize,
          pageIndex: snapshot.pageIndex,
          scale: scale,
        );
        if (!identical(fullFontBytes, _lastUploadedFontBytes)) {
          _lastUploadedFontBytes = fullFontBytes;
          _lastUploadedFontToken = buildCachedAssetToken(fullFontBytes, 0x46);
        }
        if (fullBgBytes != null &&
            !identical(fullBgBytes, _lastUploadedBgBytes)) {
          _lastUploadedBgBytes = fullBgBytes;
          _lastUploadedBgToken = buildCachedAssetToken(fullBgBytes, 0x42);
        }
        return frame;
      } catch (error) {
        final msg = error.toString();
        if (attempt < 2 && msg.contains('CACHE_MISS_FONT')) {
          _lastUploadedFontBytes = null;
          _lastUploadedFontToken = null;
          sendFontBytes = fullFontBytes;
          continue;
        }
        if (attempt < 2 && msg.contains('CACHE_MISS_BG')) {
          _lastUploadedBgBytes = null;
          _lastUploadedBgToken = null;
          sendBgBytes = fullBgBytes;
          continue;
        }
        rethrow;
      }
    }
    throw StateError('Unreachable preview retry state');
  }

  /// Starts exporting the active document to the configured formats (`PDF`, `.sdocx`, `.hinote`).
  Future<void> startExport(ExportConfig exportConfig) async {
    if (!state.canRenderPreview) {
      _emit(
        state.copyWith(
          exportState: const ExportJobState(
            status: ExportJobStatus.failed,
            error: AppError.exportPrerequisitesMissing(),
          ),
        ),
      );
      return;
    }

    final previousSub = _exportSubscription;
    _exportSubscription = null;
    _exportCancelRequested = false;
    _emit(
      state.copyWith(
        exportState: const ExportJobState(status: ExportJobStatus.running),
      ),
    );
    if (previousSub != null) {
      await previousSub.cancel();
    }

    final completer = Completer<void>();
    final stream = _gateway.exportDocument(
      document: state.document!,
      fontBytes: state.selectedFont!.bytes,
      paper: state.selectedPaperConfig!,
      layout: state.layout,
      humanize: state.humanize,
      exportConfig: exportConfig,
    );

    _exportSubscription = stream.listen(
      (progress) {
        if (_disposed) return;
        if (progress.stage == 'done' && progress.output != null) {
          _exportCancelRequested = false;
          _emit(
            state.copyWith(
              exportState: ExportJobState(
                status: ExportJobStatus.completed,
                progress: progress,
                output: progress.output,
              ),
            ),
          );
        } else if (progress.stage == 'cancelled') {
          _exportCancelRequested = false;
          _emit(
            state.copyWith(
              exportState: ExportJobState(
                status: ExportJobStatus.cancelled,
                progress: state.exportState.progress,
                error: const AppError.exportCancelled(),
              ),
            ),
          );
          if (!completer.isCompleted) completer.complete();
        } else if (progress.stage == 'error') {
          _exportCancelRequested = false;
          _emit(
            state.copyWith(
              exportState: ExportJobState(
                status: ExportJobStatus.failed,
                progress: state.exportState.progress,
                error: _toAppError(progress.message),
              ),
            ),
          );
          if (!completer.isCompleted) completer.complete();
        } else {
          _emit(
            state.copyWith(
              exportState: ExportJobState(
                status: ExportJobStatus.running,
                progress: progress,
              ),
            ),
          );
        }
      },
      onError: (Object error) {
        if (!_disposed) {
          final isCancelled =
              _exportCancelRequested ||
              error.toString().toLowerCase().contains('cancel');
          _exportCancelRequested = false;
          _emit(
            state.copyWith(
              exportState: ExportJobState(
                status: isCancelled
                    ? ExportJobStatus.cancelled
                    : ExportJobStatus.failed,
                progress: state.exportState.progress,
                error: isCancelled
                    ? const AppError.exportCancelled()
                    : _toAppError(error),
              ),
            ),
          );
        }
        if (!completer.isCompleted) completer.complete();
      },
      onDone: () {
        if (!_disposed && state.exportState.isRunning) {
          final wasCancelled = _exportCancelRequested;
          _exportCancelRequested = false;
          _emit(
            state.copyWith(
              exportState: ExportJobState(
                status: wasCancelled
                    ? ExportJobStatus.cancelled
                    : ExportJobStatus.failed,
                progress: state.exportState.progress,
                error: wasCancelled
                    ? const AppError.exportCancelled()
                    : const AppError.unexpected(
                        details: 'Export stream closed unexpectedly',
                      ),
              ),
            ),
          );
        }
        if (!completer.isCompleted) completer.complete();
      },
      cancelOnError: true,
    );

    await completer.future;
  }

  /// Requests cooperative cancellation of the currently running export.
  void cancelActiveExport() {
    if (!state.exportState.isRunning) return;
    _exportCancelRequested = true;
    _gateway.cancelExport();
  }

  ({double x, double y}) _clampTextOffset(double offsetXPt, double offsetYPt) {
    final paper = state.selectedPaperConfig;
    final maxX = (paper?.widthPt ?? 1600.0) * 0.9;
    final maxY = (paper?.heightPt ?? 2560.0) * 0.9;
    return (
      x: double.parse(offsetXPt.clamp(-maxX, maxX).toStringAsFixed(2)),
      y: double.parse(offsetYPt.clamp(-maxY, maxY).toStringAsFixed(2)),
    );
  }

  static AppError _toAppError(Object error) {
    if (error is AppError) return error;
    if (error is DocumentImportException) return error.appError;
    return AppError.unexpected(details: error.toString());
  }

  void _emit(WorkspaceState next) {
    if (_disposed || !ref.mounted) return;
    state = next;
  }
}
