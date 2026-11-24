import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/workspace/domain/model/onboarding_step.dart';

/// Compact, non-blocking floating onboarding card.
///
/// Positioned without any modal barrier so the user can freely interact with
/// tabs, sliders, file import, and preview zooming while reading tips.
class OnboardingOverlayCard extends StatelessWidget {
  const OnboardingOverlayCard({
    super.key,
    required this.stepIndex,
    required this.steps,
    required this.onNext,
    required this.onPrevious,
    required this.onDisable,
    this.compact = false,
  });

  final int stepIndex;
  final List<OnboardingStep> steps;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onDisable;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final total = steps.length;
    final clampedIndex = stepIndex.clamp(0, total - 1);
    final step = steps[clampedIndex];
    final isFirst = clampedIndex == 0;
    final isLast = clampedIndex == total - 1;
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return Material(
      key: const Key('onboarding_card'),
      elevation: 6,
      shadowColor: const Color(0x33000000),
      color: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: compact ? double.infinity : 396),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LinearProgressIndicator(
              value: (clampedIndex + 1) / total,
              minHeight: 3,
              backgroundColor: colors.surfaceContainerHighest,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                14,
                compact ? 10 : 12,
                10,
                compact ? 8 : 10,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(step.icon, size: 18, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step.localizedTitle(l10n),
                          key: const Key('onboarding_step_title'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.onboardingCounter(clampedIndex + 1, total),
                          key: const Key('onboarding_step_counter'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      IconButton(
                        key: const Key('onboarding_close_icon_btn'),
                        tooltip: l10n.onboardingCloseTooltip,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: onDisable,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    step.localizedDescription(l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        TextButton(
                          key: const Key('onboarding_disable_btn'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: onDisable,
                          child: Text(l10n.onboardingDisableButton),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (!isFirst) ...<Widget>[
                              TextButton(
                                key: const Key('onboarding_prev_btn'),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                onPressed: onPrevious,
                                child: Text(l10n.back),
                              ),
                              const SizedBox(width: 4),
                            ],
                            FilledButton.tonalIcon(
                              key: const Key('onboarding_next_btn'),
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              onPressed: onNext,
                              icon: Icon(
                                isLast ? Icons.check : Icons.arrow_forward,
                                size: 16,
                              ),
                              label: Text(isLast ? l10n.done : l10n.next),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
