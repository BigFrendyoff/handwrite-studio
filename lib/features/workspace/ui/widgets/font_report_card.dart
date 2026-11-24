import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/src/rust/font/inspector.dart';

/// Displays Cyrillic coverage, OpenType feature badges, recommended sizes,
/// missing characters, and automatic glyph replacements from Rust [FontReport].
class FontReportCard extends StatelessWidget {
  const FontReportCard({
    super.key,
    required this.report,
  });

  final FontReport report;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;

    final recommendedBase = l10n.fontReportRecommendedSizes(
      report.recommendedGridBodySizePt.toStringAsFixed(1),
      report.recommendedRuledBodySizePt.toStringAsFixed(1),
    );
    final lowercaseOSuffix = report.lowercaseOHeightEm != null
        ? l10n.fontReportLowercaseO(
            (report.lowercaseOHeightEm! * 100).toStringAsFixed(1),
          )
        : '';

    return Material(
      key: const Key('font_report_card'),
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              report.familyName.isNotEmpty
                  ? report.familyName
                  : report.postscriptName,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                _ReportBadge(
                  label: l10n.fontBadgeCyrillic,
                  ok: report.hasFullCyrillic,
                ),
                _ReportBadge(label: l10n.fontBadgeYo, ok: report.hasYo),
                _ReportBadge(label: l10n.fontBadgeDigits, ok: report.hasDigits),
                _ReportBadge(
                  label: l10n.fontBadgeLiga,
                  ok: report.hasLiga,
                  optional: true,
                ),
                _ReportBadge(
                  label: l10n.fontBadgeCalt,
                  ok: report.hasCalt,
                  optional: true,
                ),
                _ReportBadge(
                  label: l10n.fontBadgeSalt,
                  ok: report.hasSalt,
                  optional: true,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$recommendedBase$lowercaseOSuffix',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (report.missingChars.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                l10n.fontReportMissingChars(
                  report.missingChars.length,
                  '${report.missingChars.take(18).join(' ')}'
                  '${report.missingChars.length > 18 ? '…' : ''}',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ],
            if (report.replacements.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 4),
                visualDensity: VisualDensity.compact,
                title: Text(
                  l10n.fontReportReplacementsTitle(report.replacements.length),
                  style: theme.textTheme.labelMedium,
                ),
                children: report.replacements
                    .map(
                      (r) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: <Widget>[
                            Text(
                              l10n.fontReportReplacementPair(
                                r.source,
                                r.replacement,
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                r.reason,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReportBadge extends StatelessWidget {
  const _ReportBadge({
    required this.label,
    required this.ok,
    this.optional = false,
  });

  final String label;
  final bool ok;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final bg = ok
        ? colors.primaryContainer
        : (optional ? colors.surfaceContainerHighest : colors.errorContainer);
    final fg = ok
        ? colors.onPrimaryContainer
        : (optional ? colors.onSurfaceVariant : colors.onErrorContainer);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            ok ? Icons.check_circle_outline : Icons.remove_circle_outline,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
