import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/workspace/domain/model/preview_tool.dart';
import 'package:handwrite_app/src/rust/api.dart';

/// Paints block selection boxes and live drag outlines on top of the preview sheet.
class PreviewToolOverlayPainter extends CustomPainter {
  const PreviewToolOverlayPainter({
    required this.tool,
    required this.moveScope,
    required this.blocks,
    required this.pageWidthPt,
    required this.pageHeightPt,
    required this.selectedBlockIndex,
    required this.activeDragRectPt,
    required this.primaryColor,
    required this.secondaryColor,
  });

  final PreviewTool tool;
  final PreviewMoveScope moveScope;
  final List<PreviewBlockBounds> blocks;
  final double pageWidthPt;
  final double pageHeightPt;
  final int? selectedBlockIndex;
  final Rect? activeDragRectPt;
  final Color primaryColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (pageWidthPt <= 0 || pageHeightPt <= 0 || blocks.isEmpty) return;
    final sx = size.width / pageWidthPt;
    final sy = size.height / pageHeightPt;

    Rect toPx(Rect ptRect) => Rect.fromLTWH(
      ptRect.left * sx,
      ptRect.top * sy,
      ptRect.width * sx,
      ptRect.height * sy,
    );

    if (tool == PreviewTool.moveText && moveScope == PreviewMoveScope.allText) {
      final unionRect = activeDragRectPt ?? computeUnionBounds(blocks)!;
      final pxRect = toPx(unionRect);
      final fill = Paint()
        ..color = secondaryColor.withValues(
          alpha: activeDragRectPt != null ? 0.12 : 0.06,
        );
      final stroke = Paint()
        ..color = secondaryColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(pxRect, const Radius.circular(4)),
        fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(pxRect, const Radius.circular(4)),
        stroke,
      );
      return;
    }

    final accent = tool == PreviewTool.editText ? primaryColor : secondaryColor;

    for (final box in blocks) {
      final isSelected = box.blockIndex == selectedBlockIndex;
      final ptRect = (isSelected && activeDragRectPt != null)
          ? activeDragRectPt!
          : Rect.fromLTWH(box.xPt, box.yPt, box.widthPt, box.heightPt);
      final pxRect = toPx(ptRect);
      final rrect = RRect.fromRectAndRadius(pxRect, const Radius.circular(3));

      final fill = Paint()
        ..color = accent.withValues(alpha: isSelected ? 0.14 : 0.04)
        ..style = PaintingStyle.fill;
      final border = Paint()
        ..color = accent.withValues(alpha: isSelected ? 0.9 : 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 2.0 : 1.0;

      canvas.drawRRect(rrect, fill);
      canvas.drawRRect(rrect, border);

      if (isSelected && tool == PreviewTool.moveText) {
        final handlePaint = Paint()
          ..color = accent
          ..style = PaintingStyle.fill;
        for (final corner in <Offset>[
          pxRect.topLeft,
          pxRect.topRight,
          pxRect.bottomLeft,
          pxRect.bottomRight,
        ]) {
          canvas.drawCircle(corner, 3.5, handlePaint);
        }
      }
    }
  }

  /// Computes the bounding union of all block bounds on the page.
  static Rect? computeUnionBounds(List<PreviewBlockBounds> blocks) {
    if (blocks.isEmpty) return null;
    var minX = blocks.first.xPt;
    var minY = blocks.first.yPt;
    var maxX = blocks.first.xPt + blocks.first.widthPt;
    var maxY = blocks.first.yPt + blocks.first.heightPt;
    for (final box in blocks.skip(1)) {
      if (box.xPt < minX) minX = box.xPt;
      if (box.yPt < minY) minY = box.yPt;
      if (box.xPt + box.widthPt > maxX) maxX = box.xPt + box.widthPt;
      if (box.yPt + box.heightPt > maxY) maxY = box.yPt + box.heightPt;
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  @override
  bool shouldRepaint(covariant PreviewToolOverlayPainter oldDelegate) {
    return oldDelegate.tool != tool ||
        oldDelegate.moveScope != moveScope ||
        oldDelegate.blocks != blocks ||
        oldDelegate.selectedBlockIndex != selectedBlockIndex ||
        oldDelegate.activeDragRectPt != activeDragRectPt ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}

/// Centered placeholder card shown when no font or no document is loaded yet.
class EmptyPreviewCard extends StatelessWidget {
  const EmptyPreviewCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    this.secondaryLabel,
    this.onSecondaryPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimaryPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            elevation: 0,
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 48, color: colors.primary),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: onPrimaryPressed,
                        icon: const Icon(Icons.folder_open),
                        label: Text(primaryLabel),
                      ),
                      if (secondaryLabel != null && onSecondaryPressed != null)
                        OutlinedButton.icon(
                          onPressed: onSecondaryPressed,
                          icon: const Icon(Icons.auto_stories_outlined),
                          label: Text(secondaryLabel!),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
