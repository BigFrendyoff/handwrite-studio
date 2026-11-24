import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';

/// Four-tab selector for Document, Font & Paper, Handwriting, and Export.
class WorkspaceTabSelector extends StatelessWidget {
  const WorkspaceTabSelector({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.compact = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final theme = context.theme;

    final tabs = <({String label, IconData icon})>[
      (label: l10n.tabDocument, icon: Icons.description_outlined),
      (label: l10n.tabFontAndPaper, icon: Icons.font_download_outlined),
      (label: l10n.tabHandwriting, icon: Icons.gesture),
      (label: l10n.tabExport, icon: Icons.file_download_outlined),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 8,
      ),
      child: Row(
        children: List<Widget>.generate(tabs.length, (index) {
          final tab = tabs[index];
          final selected = index == selectedIndex;
          return Expanded(
            child: InkWell(
              key: Key('workspace_tab_$index'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => onSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding: EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: compact ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      tab.icon,
                      size: compact ? 18 : 20,
                      color: selected
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
