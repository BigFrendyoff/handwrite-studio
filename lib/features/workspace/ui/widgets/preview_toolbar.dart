import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';

/// Bottom pagination, zoom, and preview render-quality toolbar.
class PreviewToolbar extends StatelessWidget {
  const PreviewToolbar({
    super.key,
    required this.pageIndex,
    required this.totalPages,
    required this.currentZoom,
    required this.previewScale,
    required this.compact,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onZoomOut,
    required this.onResetZoom,
    required this.onZoomIn,
    required this.onScaleChanged,
  });

  final int pageIndex;
  final int totalPages;
  final double currentZoom;
  final double previewScale;
  final bool compact;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final VoidCallback onZoomOut;
  final VoidCallback onResetZoom;
  final VoidCallback onZoomIn;
  final ValueChanged<double> onScaleChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final currentPage = totalPages > 0 ? pageIndex + 1 : 0;

    return Material(
      color: colors.surface,
      elevation: 1,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 16,
          vertical: compact ? 4 : 8,
        ),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  key: const Key('preview_prev_page_btn'),
                  tooltip: l10n.previewPrevPageTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: totalPages > 1 && pageIndex > 0
                      ? onPreviousPage
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  totalPages > 0
                      ? l10n.previewPageIndicator(currentPage, totalPages)
                      : l10n.previewNoPages,
                  key: const Key('preview_page_indicator'),
                  style: theme.textTheme.labelLarge,
                ),
                IconButton(
                  key: const Key('preview_next_page_btn'),
                  tooltip: l10n.previewNextPageTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: totalPages > 1 && pageIndex < totalPages - 1
                      ? onNextPage
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  tooltip: l10n.previewZoomOutTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: onZoomOut,
                  icon: const Icon(Icons.zoom_out, size: 20),
                ),
                TextButton(
                  onPressed: onResetZoom,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(52, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    l10n.valuePercent((currentZoom * 100).round().toString()),
                  ),
                ),
                IconButton(
                  tooltip: l10n.previewZoomInTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: onZoomIn,
                  icon: const Icon(Icons.zoom_in, size: 20),
                ),
                if (!compact) ...<Widget>[
                  const SizedBox(width: 8),
                  SegmentedButton<double>(
                    showSelectedIcon: false,
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                    segments: <ButtonSegment<double>>[
                      ButtonSegment<double>(
                        value: 0.5,
                        label: Text(l10n.previewQualityFast),
                      ),
                      ButtonSegment<double>(
                        value: 0.85,
                        label: Text(l10n.previewQualitySharp),
                      ),
                      ButtonSegment<double>(
                        value: 1.25,
                        label: Text(l10n.previewQualityHd),
                      ),
                    ],
                    selected: <double>{_closestScaleOption(previewScale)},
                    onSelectionChanged: (selected) {
                      if (selected.isNotEmpty) {
                        onScaleChanged(selected.first);
                      }
                    },
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  static double _closestScaleOption(double scale) {
    if (scale < 0.68) return 0.5;
    if (scale < 1.05) return 0.85;
    return 1.25;
  }
}
