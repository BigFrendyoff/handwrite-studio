import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/workspace/domain/model/preview_tool.dart';

/// Top interactive tool selector strip above the live preview canvas
/// (View / Edit Text / Move Text + contextual controls).
class PreviewToolStrip extends StatelessWidget {
  const PreviewToolStrip({
    super.key,
    required this.activeTool,
    required this.moveScope,
    required this.currentOffsetXPt,
    required this.currentOffsetYPt,
    required this.canResetOffset,
    required this.compact,
    required this.onSelectTool,
    required this.onSelectMoveScope,
    required this.onOpenFullTextEditor,
    required this.onAddBlock,
    required this.onResetOffset,
  });

  final PreviewTool activeTool;
  final PreviewMoveScope moveScope;
  final double currentOffsetXPt;
  final double currentOffsetYPt;
  final bool canResetOffset;
  final bool compact;
  final ValueChanged<PreviewTool> onSelectTool;
  final ValueChanged<PreviewMoveScope> onSelectMoveScope;
  final VoidCallback onOpenFullTextEditor;
  final VoidCallback onAddBlock;
  final VoidCallback onResetOffset;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return Material(
      color: colors.surface,
      elevation: 0.5,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 14,
          vertical: compact ? 6 : 8,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                SegmentedButton<PreviewTool>(
                  key: const Key('preview_tool_selector'),
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: WidgetStateProperty.all(
                      EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 12,
                        vertical: 4,
                      ),
                    ),
                  ),
                  segments: <ButtonSegment<PreviewTool>>[
                    ButtonSegment<PreviewTool>(
                      value: PreviewTool.view,
                      icon: const Icon(Icons.pan_tool_alt_outlined, size: 16),
                      label: Text(
                        l10n.previewToolView,
                        key: const Key('preview_tool_view'),
                      ),
                      tooltip: l10n.previewToolViewTooltip,
                    ),
                    ButtonSegment<PreviewTool>(
                      value: PreviewTool.editText,
                      icon: const Icon(Icons.edit_note, size: 17),
                      label: Text(
                        l10n.previewToolEditText,
                        key: const Key('preview_tool_edit_text'),
                      ),
                      tooltip: l10n.previewToolEditTextTooltip,
                    ),
                    ButtonSegment<PreviewTool>(
                      value: PreviewTool.moveText,
                      icon: const Icon(Icons.open_with, size: 16),
                      label: Text(
                        l10n.previewToolMoveText,
                        key: const Key('preview_tool_move_text'),
                      ),
                      tooltip: l10n.previewToolMoveTextTooltip,
                    ),
                  ],
                  selected: <PreviewTool>{activeTool},
                  onSelectionChanged: (selected) {
                    if (selected.isNotEmpty) {
                      onSelectTool(selected.first);
                    }
                  },
                ),
                if (activeTool == PreviewTool.editText)
                  _buildEditControls(context)
                else if (activeTool == PreviewTool.moveText)
                  _buildMoveControls(context),
              ],
            ),
            if (activeTool == PreviewTool.editText)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.previewEditHint,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else if (activeTool == PreviewTool.moveText)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  moveScope == PreviewMoveScope.block
                      ? l10n.previewMoveBlockHint
                      : l10n.previewMoveAllHint,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditControls(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        OutlinedButton.icon(
          key: const Key('preview_edit_full_text_btn'),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
          onPressed: onOpenFullTextEditor,
          icon: const Icon(Icons.article_outlined, size: 16),
          label: Text(l10n.previewEditFullTextButton),
        ),
        const SizedBox(width: 6),
        FilledButton.tonalIcon(
          key: const Key('preview_add_block_btn'),
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
          onPressed: onAddBlock,
          icon: const Icon(Icons.add, size: 16),
          label: Text(l10n.previewAddBlockButton),
        ),
      ],
    );
  }

  Widget _buildMoveControls(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;

    String fmtSigned(double v) {
      final rounded = v.round();
      return rounded > 0 ? '+$rounded' : '$rounded';
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: <Widget>[
        SegmentedButton<PreviewMoveScope>(
          key: const Key('preview_move_scope_selector'),
          showSelectedIcon: false,
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            ),
          ),
          segments: <ButtonSegment<PreviewMoveScope>>[
            ButtonSegment<PreviewMoveScope>(
              value: PreviewMoveScope.block,
              label: Text(
                l10n.previewMoveScopeBlock,
                key: const Key('preview_move_scope_block'),
              ),
            ),
            ButtonSegment<PreviewMoveScope>(
              value: PreviewMoveScope.allText,
              label: Text(
                l10n.previewMoveScopeAll,
                key: const Key('preview_move_scope_all'),
              ),
            ),
          ],
          selected: <PreviewMoveScope>{moveScope},
          onSelectionChanged: (selected) {
            if (selected.isNotEmpty) {
              onSelectMoveScope(selected.first);
            }
          },
        ),
        Container(
          key: const Key('preview_move_coords_label'),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            l10n.previewMoveCoords(
              fmtSigned(currentOffsetXPt),
              fmtSigned(currentOffsetYPt),
            ),
            style: theme.textTheme.labelSmall?.copyWith(
              fontFamily: 'monospace',
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        TextButton.icon(
          key: const Key('preview_move_reset_btn'),
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
          onPressed: canResetOffset ? onResetOffset : null,
          icon: const Icon(Icons.restart_alt, size: 16),
          label: Text(l10n.reset),
        ),
      ],
    );
  }
}
