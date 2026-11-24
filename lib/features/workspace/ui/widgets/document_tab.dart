import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/features/workspace/domain/model/document_serializer.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_state.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/shared/widgets/section_card.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:path/path.dart' as p;

/// Tab 1: Document import (`txt`/`md`/`docx`/`pdf`), drag-and-drop prompt,
/// scanned PDF status, metadata summary, and quick inline text editing.
class DocumentTab extends ConsumerStatefulWidget {
  const DocumentTab({
    super.key,
    required this.onPickDocument,
    required this.isDesktop,
    this.scrollController,
  });

  final VoidCallback onPickDocument;
  final bool isDesktop;
  final ScrollController? scrollController;

  @override
  ConsumerState<DocumentTab> createState() => _DocumentTabState();
}

class _DocumentTabState extends ConsumerState<DocumentTab> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  DocumentModel? _lastSyncedDocument;
  Timer? _editDebounce;
  bool _isInternalUpdate = false;

  @override
  void initState() {
    super.initState();
    _syncFromDocument(ref.read(workspaceControllerProvider).document);
  }

  void _syncFromDocument(DocumentModel? doc) {
    _lastSyncedDocument = doc;
    _isInternalUpdate = true;
    try {
      if (doc == null) {
        _titleController.text = '';
        _bodyController.text = '';
      } else {
        _titleController.text = doc.title;
        _bodyController.text = documentModelToMarkdown(doc);
      }
    } finally {
      _isInternalUpdate = false;
    }
  }

  void _onEditorChanged() {
    if (_isInternalUpdate) return;
    _editDebounce?.cancel();
    _editDebounce = Timer(const Duration(milliseconds: 220), _applyEditorText);
  }

  void _applyEditorText() {
    _editDebounce?.cancel();
    final markdown = _bodyController.text;
    if (markdown.trim().isEmpty) return;

    final l10n = context.l10n;
    final notifier = ref.read(workspaceControllerProvider.notifier);
    notifier.applyEditedMarkdown(
      title: _titleController.text,
      markdown: markdown,
      fallbackTitle: l10n.defaultDocumentTitle,
    );
    _lastSyncedDocument = ref.read(workspaceControllerProvider).document;
  }

  void _loadSample() {
    final sample = buildSampleDocument(context.l10n);
    ref
        .read(workspaceControllerProvider.notifier)
        .setDocument(sample, immediate: true);
    _syncFromDocument(sample);
  }

  @override
  void dispose() {
    _editDebounce?.cancel();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workspaceControllerProvider);
    final notifier = ref.read(workspaceControllerProvider.notifier);
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;

    if (!identical(state.document, _lastSyncedDocument)) {
      _syncFromDocument(state.document);
    }

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        _buildImportCard(context, state, notifier),
        const SizedBox(height: 12),
        if (state.documentError != null) ...<Widget>[
          _buildErrorCard(context, state),
          const SizedBox(height: 12),
        ],
        SwitchListTile(
          key: const Key('doc_skip_italic_switch'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(l10n.docSkipItalicTitle),
          subtitle: Text(l10n.docSkipItalicSubtitle),
          value: state.skipItalicSourceNotes,
          onChanged: (value) async {
            notifier.setSkipItalicSourceNotes(value);
            final imported = state.importedDocument;
            if (imported != null &&
                imported.format == DocumentSourceFormat.md &&
                imported.sourcePath != null) {
              await notifier.importDocumentFromFile(
                imported.sourcePath!,
                fallbackTitle: l10n.defaultDocumentTitle,
              );
            }
          },
        ),
        if (state.importedDocument != null) ...<Widget>[
          const SizedBox(height: 8),
          _buildMetadataSummary(context, state.importedDocument!),
        ],
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Text(
              l10n.docTextSectionTitle,
              style: theme.textTheme.titleSmall,
            ),
            const Spacer(),
            TextButton.icon(
              key: const Key('doc_apply_edits_btn'),
              onPressed: _applyEditorText,
              icon: const Icon(Icons.check, size: 18),
              label: Text(l10n.apply),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('doc_title_field'),
          controller: _titleController,
          decoration: InputDecoration(
            labelText: l10n.docTitleFieldLabel,
            hintText: l10n.docTitleFieldHint,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: (_) => _onEditorChanged(),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('doc_body_field'),
          controller: _bodyController,
          minLines: 8,
          maxLines: 18,
          decoration: InputDecoration(
            labelText: l10n.docBodyFieldLabel,
            hintText: l10n.docBodyFieldHint,
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
            fillColor: colors.surfaceContainerLowest,
            filled: true,
          ),
          onChanged: (_) => _onEditorChanged(),
        ),
        if (state.document != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            l10n.docBlockStats(
              state.document!.blocks.length,
              state.document!.blocks.where((b) => b.level > 0).length,
              state.document!.blocks.where((b) => b.isListItem).length,
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImportCard(
    BuildContext context,
    WorkspaceState state,
    WorkspaceController notifier,
  ) {
    final l10n = context.l10n;
    final theme = context.theme;
    final colors = context.colorScheme;
    final hasDocument = state.document != null;

    return SectionCard(
      icon: Icons.upload_file_outlined,
      title: l10n.docImportCardTitle,
      headerSpacing: 6,
      trailing: hasDocument
          ? IconButton(
              key: const Key('doc_clear_btn'),
              tooltip: l10n.docClearTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: notifier.clearDocument,
              icon: const Icon(Icons.delete_outline, size: 20),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            widget.isDesktop
                ? l10n.docImportHintDesktop
                : l10n.docImportHintMobile,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                key: const Key('doc_pick_file_btn'),
                onPressed: widget.onPickDocument,
                icon: const Icon(Icons.folder_open),
                label: Text(l10n.docOpenFileButton),
              ),
              OutlinedButton.icon(
                key: const Key('doc_load_sample_btn'),
                onPressed: _loadSample,
                icon: const Icon(Icons.auto_stories_outlined),
                label: Text(l10n.docLoadSampleButton),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, WorkspaceState state) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final isScanned = state.isScannedPdfError;
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isScanned
        ? (isDark ? const Color(0xFF3A2810) : const Color(0xFFFFF4E5))
        : colors.errorContainer;
    final borderColor = isScanned
        ? (isDark ? const Color(0xFFF59E0B) : const Color(0xFFE67E22))
        : colors.error;
    final fgColor = isScanned
        ? (isDark ? const Color(0xFFFFD8A8) : const Color(0xFF7A3E00))
        : colors.onErrorContainer;

    return Container(
      key: Key(isScanned ? 'doc_scanned_pdf_banner' : 'doc_error_banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isScanned ? Icons.document_scanner_outlined : Icons.error_outline,
            color: fgColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isScanned
                      ? l10n.docScannedPdfBannerTitle
                      : l10n.docImportErrorBannerTitle,
                  style: theme.textTheme.titleSmall?.copyWith(color: fgColor),
                ),
                const SizedBox(height: 4),
                Text(
                  state.documentError!.localize(l10n),
                  style: theme.textTheme.bodySmall?.copyWith(color: fgColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataSummary(
    BuildContext context,
    ImportedDocument imported,
  ) {
    final l10n = context.l10n;
    final chips = <Widget>[
      _MetaChip(label: imported.format.name.toUpperCase()),
      _MetaChip(label: imported.detectedEncoding),
      if (imported.sourcePageCount != null)
        _MetaChip(label: l10n.docMetaPdfPages(imported.sourcePageCount!)),
      if (imported.skippedItalicNotes > 0)
        _MetaChip(
          label: l10n.docMetaSkippedNotes(imported.skippedItalicNotes),
        ),
      if (imported.sourcePath != null)
        _MetaChip(label: p.basename(imported.sourcePath!)),
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: chips,
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
