import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/workspace/domain/model/preview_tool.dart';
import 'package:handwrite_app/src/rust/model.dart';

/// Opens a keyboard-safe modal bottom sheet to edit a single text block directly
/// from the live preview canvas.
Future<PreviewBlockEditResult?> showPreviewBlockEditor(
  BuildContext context, {
  required DocumentBlock block,
  required int blockIndex,
  required bool canDelete,
  bool isNewBlock = false,
}) {
  return showModalBottomSheet<PreviewBlockEditResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => _PreviewBlockEditorSheet(
      block: block,
      blockIndex: blockIndex,
      canDelete: canDelete,
      isNewBlock: isNewBlock,
    ),
  );
}

/// Opens a keyboard-safe modal bottom sheet to edit the entire document Markdown
/// directly from the preview without leaving the canvas.
Future<PreviewFullTextEditResult?> showPreviewFullTextEditor(
  BuildContext context, {
  required String initialTitle,
  required String initialMarkdown,
}) {
  return showModalBottomSheet<PreviewFullTextEditResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => _PreviewFullTextEditorSheet(
      initialTitle: initialTitle,
      initialMarkdown: initialMarkdown,
    ),
  );
}

enum _BlockKind { paragraph, h1, h2, h3, listItem }

class _PreviewBlockEditorSheet extends StatefulWidget {
  const _PreviewBlockEditorSheet({
    required this.block,
    required this.blockIndex,
    required this.canDelete,
    required this.isNewBlock,
  });

  final DocumentBlock block;
  final int blockIndex;
  final bool canDelete;
  final bool isNewBlock;

  @override
  State<_PreviewBlockEditorSheet> createState() =>
      _PreviewBlockEditorSheetState();
}

class _PreviewBlockEditorSheetState extends State<_PreviewBlockEditorSheet> {
  late final TextEditingController _textController;
  late _BlockKind _kind;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.block.text);
    _kind = _kindFromBlock(widget.block);
  }

  static _BlockKind _kindFromBlock(DocumentBlock block) {
    if (block.level == 1) return _BlockKind.h1;
    if (block.level == 2) return _BlockKind.h2;
    if (block.level >= 3) return _BlockKind.h3;
    if (block.isListItem) return _BlockKind.listItem;
    return _BlockKind.paragraph;
  }

  int get _resolvedLevel {
    switch (_kind) {
      case _BlockKind.h1:
        return 1;
      case _BlockKind.h2:
        return 2;
      case _BlockKind.h3:
        return 3;
      case _BlockKind.paragraph:
      case _BlockKind.listItem:
        return 0;
    }
  }

  bool get _resolvedIsList => _kind == _BlockKind.listItem;

  void _save() {
    final trimmed = _textController.text.trim();
    if (trimmed.isEmpty) return;
    Navigator.of(context).pop(
      PreviewBlockEditResult.save(
        text: trimmed,
        level: _resolvedLevel,
        isListItem: _resolvedIsList,
      ),
    );
  }

  void _insertBelow() {
    final trimmed = _textController.text.trim();
    Navigator.of(context).pop(
      PreviewBlockEditResult.insertBelow(
        text: trimmed,
        level: _resolvedLevel,
        isListItem: _resolvedIsList,
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final bottomInset = context.viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.edit_note, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.isNewBlock
                        ? l10n.blockEditorNewTitle
                        : l10n.blockEditorEditTitle(widget.blockIndex + 1),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (!widget.isNewBlock && widget.canDelete)
                  IconButton(
                    key: const Key('preview_block_delete_btn'),
                    tooltip: l10n.blockEditorDeleteTooltip,
                    onPressed: () => Navigator.of(
                      context,
                    ).pop(const PreviewBlockEditResult.delete()),
                    icon: Icon(Icons.delete_outline, color: colors.error),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <(_BlockKind, String)>[
                (_BlockKind.paragraph, l10n.blockKindParagraph),
                (_BlockKind.h1, l10n.blockKindH1),
                (_BlockKind.h2, l10n.blockKindH2),
                (_BlockKind.h3, l10n.blockKindH3),
                (_BlockKind.listItem, l10n.blockKindList),
              ].map((entry) {
                final (kind, label) = entry;
                return ChoiceChip(
                  key: Key('preview_block_kind_${kind.name}'),
                  label: Text(label),
                  selected: _kind == kind,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _kind = kind),
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('preview_block_text_field'),
              controller: _textController,
              autofocus: true,
              minLines: 3,
              maxLines: 8,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                labelText: l10n.blockEditorTextLabel,
                hintText: l10n.blockEditorTextHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: <Widget>[
                if (!widget.isNewBlock)
                  OutlinedButton.icon(
                    key: const Key('preview_block_insert_below_btn'),
                    onPressed: _insertBelow,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.blockEditorInsertBelow),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
                FilledButton.icon(
                  key: const Key('preview_block_save_btn'),
                  onPressed: _textController.text.trim().isEmpty ? null : _save,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(widget.isNewBlock ? l10n.add : l10n.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewFullTextEditorSheet extends StatefulWidget {
  const _PreviewFullTextEditorSheet({
    required this.initialTitle,
    required this.initialMarkdown,
  });

  final String initialTitle;
  final String initialMarkdown;

  @override
  State<_PreviewFullTextEditorSheet> createState() =>
      _PreviewFullTextEditorSheetState();
}

class _PreviewFullTextEditorSheetState
    extends State<_PreviewFullTextEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _bodyController = TextEditingController(text: widget.initialMarkdown);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    final markdown = _bodyController.text;
    if (markdown.trim().isEmpty) return;
    Navigator.of(context).pop(
      PreviewFullTextEditResult(
        title: _titleController.text,
        markdown: markdown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final bottomInset = context.viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.article_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.fullTextEditorTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('preview_full_title_field'),
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.docTitleFieldLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('preview_full_body_field'),
              controller: _bodyController,
              minLines: 7,
              maxLines: 14,
              decoration: InputDecoration(
                labelText: l10n.fullTextEditorBodyLabel,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  key: const Key('preview_full_save_btn'),
                  onPressed: _bodyController.text.trim().isEmpty ? null : _save,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(l10n.apply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
