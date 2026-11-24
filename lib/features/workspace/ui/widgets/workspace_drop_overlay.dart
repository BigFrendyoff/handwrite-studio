import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';

/// Visual drop-zone overlay displayed while dragging files over the desktop window.
class WorkspaceDropOverlay extends StatelessWidget {
  const WorkspaceDropOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(
          color: colors.primary.withValues(alpha: 0.14),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.primary, width: 2),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x30000000),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.file_upload, size: 42, color: colors.primary),
                  const SizedBox(height: 10),
                  Text(
                    l10n.dropOverlayTitle,
                    style: context.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.dropOverlaySubtitle,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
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
