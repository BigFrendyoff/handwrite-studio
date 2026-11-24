import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/services/platform_file_service.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/common/utils/file_utils.dart';
import 'package:handwrite_app/features/workspace/domain/model/export_job_state.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/shared/widgets/handwrite_loader.dart';
import 'package:handwrite_app/shared/widgets/section_card.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:path/path.dart' as p;

/// Tab 4: Multi-format export (`PDF`, `.sdocx` + `parts`, `.hinote`),
/// trace mode (`Fast` / `HighAccuracy`), Samsung pen profile (`Windows` / `Android`),
/// live per-page progress + cancellation, and platform-native save/share actions.
class ExportTab extends ConsumerStatefulWidget {
  const ExportTab({
    super.key,
    this.scrollController,
  });

  final ScrollController? scrollController;

  @override
  ConsumerState<ExportTab> createState() => _ExportTabState();
}

class _ExportTabState extends ConsumerState<ExportTab> {
  bool _exportPdf = true;
  bool _exportSdocx = false;
  bool _exportHinote = false;

  bool _sdocxGenerateParts = true;
  int _sdocxPagesPerPart = 3;
  int _sdocxPartMaxKb = 900;

  TraceMode _traceMode = TraceMode.fast;
  SamsungPenProfile _samsungPenProfile = SamsungPenProfile.windowsCalibrated;

  final TextEditingController _fileStemController = TextEditingController();
  String? _outputDir;
  String? _lastDocumentTitle;

  PlatformFileService get _platformFiles =>
      ref.read(platformFileServiceProvider);

  @override
  void initState() {
    super.initState();
    if (_platformFiles.isAndroid) {
      _samsungPenProfile = SamsungPenProfile.androidPressure;
    }
    _initDefaultOutputDir();
  }

  void _syncStemFromDocument(AppLocalizations l10n) {
    final docTitle = ref.read(workspaceControllerProvider).document?.title;
    if (docTitle != null && docTitle != _lastDocumentTitle) {
      _lastDocumentTitle = docTitle;
      _fileStemController.text = sanitizeFileStem(
        docTitle,
        fallbackStem: l10n.defaultDocumentTitle,
      );
    } else if (_fileStemController.text.isEmpty) {
      _fileStemController.text = l10n.defaultDocumentTitle;
    }
  }

  Future<void> _initDefaultOutputDir() async {
    try {
      final dir = await _platformFiles.resolveDefaultExportDirectory();
      if (mounted && _outputDir == null) {
        setState(() {
          _outputDir = dir;
        });
      }
    } catch (_) {
      // Fallback handled on export click if directory resolution fails in tests.
    }
  }

  List<ExportFormat> _selectedFormats() {
    return <ExportFormat>[
      if (_exportPdf) ExportFormat.pdf,
      if (_exportSdocx) ExportFormat.sdocx,
      if (_exportHinote) ExportFormat.hinote,
    ];
  }

  Future<void> _pickOutputDirectory() async {
    final picked = await _platformFiles.pickExportDirectory(
      dialogTitle: context.l10n.dialogPickExportDirTitle,
      initialDirectory: _outputDir,
    );
    if (picked != null && mounted) {
      setState(() {
        _outputDir = picked;
      });
    }
  }

  Future<void> _runExport() async {
    final formats = _selectedFormats();
    if (formats.isEmpty) return;

    var targetDir = _outputDir;
    if (targetDir == null || targetDir.trim().isEmpty) {
      targetDir = await _platformFiles.resolveDefaultExportDirectory();
      if (mounted) {
        setState(() => _outputDir = targetDir);
      }
    }

    final stem = sanitizeFileStem(
      _fileStemController.text,
      fallbackStem: context.l10n.defaultDocumentTitle,
    );
    final config = ExportConfig(
      formats: formats,
      outputDir: targetDir,
      fileStem: stem,
      traceMode: _traceMode,
      samsungPenProfile: _samsungPenProfile,
      sdocxGenerateParts: _sdocxGenerateParts,
      sdocxPagesPerPart: _sdocxPagesPerPart,
      sdocxPartMaxKb: _sdocxPartMaxKb,
    );
    await ref.read(workspaceControllerProvider.notifier).startExport(config);
  }

  @override
  void dispose() {
    _fileStemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workspaceControllerProvider);
    final exportState = state.exportState;
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final formats = _selectedFormats();
    final needsTracing = _exportSdocx || _exportHinote;
    final canStartExport =
        state.canRenderPreview && formats.isNotEmpty && !exportState.isRunning;

    _syncStemFromDocument(l10n);

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SectionCard(
          icon: Icons.file_download_outlined,
          title: l10n.exportFormatsTitle,
          headerSpacing: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CheckboxListTile(
                key: const Key('export_format_pdf'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.exportPdfTitle),
                subtitle: Text(l10n.exportPdfSubtitle),
                value: _exportPdf,
                onChanged: exportState.isRunning
                    ? null
                    : (v) => setState(() => _exportPdf = v ?? false),
              ),
              CheckboxListTile(
                key: const Key('export_format_sdocx'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.exportSdocxTitle),
                subtitle: Text(l10n.exportSdocxSubtitle),
                value: _exportSdocx,
                onChanged: exportState.isRunning
                    ? null
                    : (v) => setState(() => _exportSdocx = v ?? false),
              ),
              if (_exportSdocx) _buildSdocxOptions(context, exportState),
              CheckboxListTile(
                key: const Key('export_format_hinote'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.exportHinoteTitle),
                subtitle: Text(l10n.exportHinoteSubtitle),
                value: _exportHinote,
                onChanged: exportState.isRunning
                    ? null
                    : (v) => setState(() => _exportHinote = v ?? false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (needsTracing) ...<Widget>[
          SectionCard(
            icon: Icons.gesture,
            title: l10n.exportTraceModeTitle,
            headerSpacing: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SegmentedButton<TraceMode>(
                  key: const Key('export_trace_mode'),
                  segments: <ButtonSegment<TraceMode>>[
                    ButtonSegment<TraceMode>(
                      value: TraceMode.fast,
                      label: Text(l10n.exportTraceModeFast),
                      icon: const Icon(Icons.bolt, size: 16),
                    ),
                    ButtonSegment<TraceMode>(
                      value: TraceMode.highAccuracy,
                      label: Text(l10n.exportTraceModeHighAccuracy),
                      icon: const Icon(Icons.high_quality, size: 16),
                    ),
                  ],
                  selected: <TraceMode>{_traceMode},
                  onSelectionChanged: exportState.isRunning
                      ? null
                      : (s) => setState(() => _traceMode = s.first),
                ),
                const SizedBox(height: 8),
                Text(
                  _traceMode == TraceMode.fast
                      ? l10n.exportTraceModeFastDescription
                      : l10n.exportTraceModeHighAccuracyDescription,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        SectionCard(
          icon: Icons.folder_outlined,
          title: l10n.exportDestinationTitle,
          headerSpacing: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                key: const Key('export_file_stem_field'),
                controller: _fileStemController,
                enabled: !exportState.isRunning,
                decoration: InputDecoration(
                  labelText: l10n.exportFileStemLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              if (_platformFiles.isDesktop)
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _outputDir ?? l10n.exportDefaultDirLabel,
                        key: const Key('export_output_dir_label'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      key: const Key('export_pick_dir_btn'),
                      onPressed: exportState.isRunning
                          ? null
                          : _pickOutputDirectory,
                      icon: const Icon(Icons.folder_open, size: 18),
                      label: Text(l10n.exportPickDirButton),
                    ),
                  ],
                )
              else
                Text(
                  l10n.exportAndroidHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (!exportState.isRunning)
          FilledButton.icon(
            key: const Key('export_start_btn'),
            onPressed: canStartExport ? _runExport : null,
            icon: const Icon(Icons.download_done),
            label: Text(
              formats.isEmpty
                  ? l10n.exportSelectFormatHint
                  : l10n.exportStartButton(
                      formats.map((f) => f.name.toUpperCase()).join(', '),
                    ),
            ),
          )
        else
          _buildProgressCard(context, exportState),

        if (!state.canRenderPreview) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            l10n.exportPrerequisitesHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],

        if (exportState.status == ExportJobStatus.failed ||
            exportState.status == ExportJobStatus.cancelled) ...<Widget>[
          const SizedBox(height: 12),
          _buildErrorStatusBanner(context, exportState),
        ],

        if (exportState.status == ExportJobStatus.completed &&
            exportState.output != null) ...<Widget>[
          const SizedBox(height: 14),
          _buildCompletedCard(context, exportState.output!),
        ],
      ],
    );
  }

  Widget _buildSdocxOptions(BuildContext context, ExportJobState exportState) {
    final theme = context.theme;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CheckboxListTile(
            key: const Key('export_sdocx_parts'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l10n.exportSdocxPartsTitle),
            value: _sdocxGenerateParts,
            onChanged: exportState.isRunning
                ? null
                : (v) => setState(() => _sdocxGenerateParts = v ?? false),
          ),
          if (_sdocxGenerateParts) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.exportSdocxPagesPerPart(_sdocxPagesPerPart),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: Slider(
                    key: const Key('export_sdocx_pages_per_part'),
                    value: _sdocxPagesPerPart.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: exportState.isRunning
                        ? null
                        : (v) =>
                              setState(() => _sdocxPagesPerPart = v.round()),
                  ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.exportSdocxMaxPartSize(_sdocxPartMaxKb),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: Slider(
                    key: const Key('export_sdocx_max_kb'),
                    value: _sdocxPartMaxKb.toDouble(),
                    min: 300,
                    max: 3000,
                    divisions: 27,
                    onChanged: exportState.isRunning
                        ? null
                        : (v) => setState(() => _sdocxPartMaxKb = v.round()),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Text(
            l10n.exportSamsungPenProfileTitle,
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: 6),
          SegmentedButton<SamsungPenProfile>(
            key: const Key('export_samsung_pen_profile'),
            segments: <ButtonSegment<SamsungPenProfile>>[
              ButtonSegment<SamsungPenProfile>(
                value: SamsungPenProfile.windowsCalibrated,
                label: Text(l10n.exportPenProfileWindows),
                icon: const Icon(Icons.desktop_windows, size: 16),
              ),
              ButtonSegment<SamsungPenProfile>(
                value: SamsungPenProfile.androidPressure,
                label: Text(l10n.exportPenProfileAndroid),
                icon: const Icon(Icons.tablet_android, size: 16),
              ),
            ],
            selected: <SamsungPenProfile>{_samsungPenProfile},
            onSelectionChanged: exportState.isRunning
                ? null
                : (s) => setState(() => _samsungPenProfile = s.first),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorStatusBanner(
    BuildContext context,
    ExportJobState exportState,
  ) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final isCancelled = exportState.status == ExportJobStatus.cancelled;

    return Container(
      key: const Key('export_status_error_banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCancelled
            ? colors.surfaceContainerHighest
            : colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isCancelled ? Icons.cancel_outlined : Icons.error_outline,
            color: isCancelled
                ? colors.onSurfaceVariant
                : colors.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              exportState.error?.localize(l10n) ??
                  l10n.exportIncompleteFallback,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isCancelled
                    ? colors.onSurfaceVariant
                    : colors.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context, ExportJobState exportState) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final progress = exportState.progress;
    final fraction = progress?.fraction.clamp(0.0, 1.0);

    return Card(
      key: const Key('export_progress_card'),
      elevation: 0,
      color: colors.primaryContainer.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const HandwriteLoader.compact(size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    progress == null
                        ? l10n.exportPreparing
                        : l10n.exportStageProgress(
                            _stageLabel(progress.stage, l10n),
                            progress.currentPage,
                            progress.totalPages,
                          ),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (fraction != null)
                  Text(
                    l10n.valuePercent((fraction * 100).round().toString()),
                    style: theme.textTheme.labelMedium,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: fraction),
            if (progress != null && progress.message.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                progress.message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                key: const Key('export_cancel_btn'),
                onPressed: ref
                    .read(workspaceControllerProvider.notifier)
                    .cancelActiveExport,
                icon: const Icon(Icons.stop_circle_outlined, size: 18),
                label: Text(l10n.exportCancelButton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedCard(BuildContext context, ExportOutput output) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final producedPaths = <String>[
      if (output.pdfPath != null) output.pdfPath!,
      if (output.sdocxPath != null) output.sdocxPath!,
      if (output.sdocxPartsZipPath != null) output.sdocxPartsZipPath!,
      if (output.hinotePath != null) output.hinotePath!,
    ];

    return Card(
      key: const Key('export_completed_card'),
      elevation: 0,
      color: colors.secondaryContainer.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.secondary.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.check_circle_outline, color: colors.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.exportCompletedTitle(output.pageCount),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...producedPaths.map((filePath) {
              final fileName = p.basename(filePath);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.insert_drive_file_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            fileName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            formatFileSize(filePath, l10n),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.exportSaveAsTooltip,
                      visualDensity: VisualDensity.compact,
                      onPressed: () =>
                          _platformFiles.saveExportedFileWithDialog(
                            filePath,
                            dialogTitle: l10n.dialogSaveFileTitle(fileName),
                          ),
                      icon: const Icon(Icons.save_as_outlined, size: 18),
                    ),
                    IconButton(
                      tooltip: l10n.exportShareTooltip,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _platformFiles.shareFiles(
                        <String>[filePath],
                        subject: fileName,
                      ),
                      icon: const Icon(Icons.share_outlined, size: 18),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                if (_platformFiles.isWindows && _outputDir != null)
                  FilledButton.tonalIcon(
                    key: const Key('export_open_folder_btn'),
                    onPressed: () =>
                        _platformFiles.openDirectoryInExplorer(_outputDir!),
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: Text(l10n.exportOpenFolderButton),
                  ),
                if (producedPaths.isNotEmpty)
                  OutlinedButton.icon(
                    key: const Key('export_share_all_btn'),
                    onPressed: () => _platformFiles.shareFiles(
                      producedPaths,
                      subject: _fileStemController.text.trim(),
                    ),
                    icon: const Icon(Icons.share, size: 18),
                    label: Text(l10n.exportShareAllButton),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _stageLabel(String stage, AppLocalizations l10n) {
    return switch (stage) {
      'layout' => l10n.exportStageLayout,
      'pdf' => l10n.exportStagePdf,
      'trace' => l10n.exportStageTrace,
      'sdocx' => l10n.exportStageSdocx,
      'sdocx_parts' => l10n.exportStageSdocxParts,
      'hinote' => l10n.exportStageHinote,
      'done' => l10n.exportStageDone,
      _ => stage,
    };
  }
}
