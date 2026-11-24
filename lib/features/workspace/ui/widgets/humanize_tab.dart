import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/shared/widgets/labeled_slider.dart';
import 'package:handwrite_app/shared/widgets/section_card.dart';
import 'package:handwrite_app/src/rust/model.dart';

/// Tab 3: Real-time "live handwriting" presets, seed shuffle/reset,
/// and all margin/line/letter/pen randomization sliders.
class HumanizeTab extends ConsumerWidget {
  const HumanizeTab({
    super.key,
    this.scrollController,
  });

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final notifier = ref.read(workspaceControllerProvider.notifier);
    final h = state.humanize;
    final layout = state.layout;
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        SectionCard(
          icon: Icons.auto_awesome,
          title: l10n.humanizePresetsTitle,
          headerSpacing: 10,
          trailing: Text(
            l10n.humanizeSeedLabel(h.seed),
            key: const Key('humanize_seed_label'),
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontFamily: 'monospace',
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _presetChip(
                    key: const Key('preset_neat_chip'),
                    label: HumanizePreset.neat.localizedLabel(l10n),
                    preset: HumanizePreset.neat,
                    active: state.activeHumanizePreset,
                    onSelected: notifier.applyHumanizePreset,
                  ),
                  _presetChip(
                    key: const Key('preset_natural_chip'),
                    label: HumanizePreset.natural.localizedLabel(l10n),
                    preset: HumanizePreset.natural,
                    active: state.activeHumanizePreset,
                    onSelected: notifier.applyHumanizePreset,
                  ),
                  _presetChip(
                    key: const Key('preset_quick_chip'),
                    label: HumanizePreset.quickNotes.localizedLabel(l10n),
                    preset: HumanizePreset.quickNotes,
                    active: state.activeHumanizePreset,
                    onSelected: notifier.applyHumanizePreset,
                  ),
                  _presetChip(
                    key: const Key('preset_zero_chip'),
                    label: HumanizePreset.zero.localizedLabel(l10n),
                    preset: HumanizePreset.zero,
                    active: state.activeHumanizePreset,
                    onSelected: notifier.applyHumanizePreset,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    key: const Key('humanize_shuffle_seed_btn'),
                    onPressed: notifier.randomizeSeed,
                    icon: const Icon(Icons.shuffle, size: 18),
                    label: Text(l10n.humanizeShuffleSeedButton),
                  ),
                  OutlinedButton.icon(
                    key: const Key('humanize_reset_btn'),
                    onPressed: notifier.resetHumanize,
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: Text(l10n.reset),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Section 1: Margins & indents
        SectionCard(
          icon: Icons.format_indent_increase,
          title: l10n.humanizeMarginsSectionTitle,
          headerSpacing: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LabeledSlider(
                sliderKey: const Key('slider_indent_rate'),
                label: l10n.humanizeIndentRateLabel,
                valueText: l10n.valuePercent(
                  (h.indentRate * 100).round().toString(),
                ),
                value: h.indentRate.clamp(0.0, 1.0),
                min: 0.0,
                max: 1.0,
                divisions: 100,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(indentRate: v)),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.humanizeIndentRangeLabel,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      l10n.humanizeIndentRangeValue(
                        h.indentMinPt.toStringAsFixed(1),
                        h.indentMaxPt.toStringAsFixed(1),
                      ),
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              RangeSlider(
                key: const Key('slider_indent_range'),
                values: RangeValues(
                  h.indentMinPt.clamp(0.0, 30.0),
                  h.indentMaxPt.clamp(h.indentMinPt.clamp(0.0, 30.0), 30.0),
                ),
                max: 30.0,
                divisions: 60,
                labels: RangeLabels(
                  l10n.valueInPt(h.indentMinPt.toStringAsFixed(1)),
                  l10n.valueInPt(h.indentMaxPt.toStringAsFixed(1)),
                ),
                onChanged: (range) => notifier.updateHumanize(
                  h.copyWith(
                    indentMinPt: range.start,
                    indentMaxPt: range.end,
                  ),
                ),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_left_drift'),
                label: l10n.humanizeLeftDriftLabel,
                valueText: l10n.valueInPt(
                  h.leftMarginDriftPt.toStringAsFixed(1),
                ),
                value: h.leftMarginDriftPt.clamp(-15.0, 15.0),
                min: -15.0,
                max: 15.0,
                divisions: 60,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(leftMarginDriftPt: v)),
              ),
              const Divider(height: 20),
              SwitchListTile(
                key: const Key('switch_right_margin_manual'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.humanizeRightMarginManualTitle),
                subtitle: Text(
                  layout.rightMarginOverridePt == null
                      ? l10n.humanizeRightMarginAutoSubtitle
                      : l10n.humanizeRightMarginManualSubtitle(
                          layout.rightMarginOverridePt!.toStringAsFixed(1),
                        ),
                ),
                value: layout.rightMarginOverridePt != null,
                onChanged: (manual) => notifier.updateLayout(
                  layout.copyWith(
                    rightMarginOverridePt: manual ? 16.0 : null,
                  ),
                ),
              ),
              if (layout.rightMarginOverridePt != null)
                LabeledSlider(
                  sliderKey: const Key('slider_right_margin'),
                  label: l10n.humanizeRightMarginLabel,
                  valueText: l10n.valueInPt(
                    layout.rightMarginOverridePt!.toStringAsFixed(1),
                  ),
                  value: layout.rightMarginOverridePt!.clamp(4.0, 120.0),
                  min: 4.0,
                  max: 120.0,
                  divisions: 116,
                  onChanged: (v) => notifier.updateLayout(
                    layout.copyWith(rightMarginOverridePt: v),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        l10n.humanizeMarginMarkLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.humanizeMarginMarkHyphen),
                        selected: layout.marginMark == MarginMark.hyphen,
                        onSelected: (_) => notifier.updateLayout(
                          layout.copyWith(marginMark: MarginMark.hyphen),
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.humanizeMarginMarkEnDash),
                        selected: layout.marginMark == MarginMark.enDash,
                        onSelected: (_) => notifier.updateLayout(
                          layout.copyWith(marginMark: MarginMark.enDash),
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.humanizeMarginMarkEmDash),
                        selected: layout.marginMark == MarginMark.emDash,
                        onSelected: (_) => notifier.updateLayout(
                          layout.copyWith(marginMark: MarginMark.emDash),
                        ),
                      ),
                    ],
                  ),
                ),
              LabeledSlider(
                sliderKey: const Key('slider_right_raggedness'),
                label: l10n.humanizeRightRaggednessLabel,
                valueText: l10n.valueInPt(
                  h.rightEdgeRaggednessPt.toStringAsFixed(1),
                ),
                value: h.rightEdgeRaggednessPt.clamp(0.0, 40.0),
                min: 0.0,
                max: 40.0,
                divisions: 80,
                onChanged: (v) => notifier.updateHumanize(
                  h.copyWith(rightEdgeRaggednessPt: v),
                ),
              ),
              SwitchListTile(
                key: const Key('switch_hyphenation'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.humanizeHyphenationTitle),
                subtitle: Text(l10n.humanizeHyphenationSubtitle),
                value: layout.hyphenationEnabled,
                onChanged: (v) => notifier.updateLayout(
                  layout.copyWith(hyphenationEnabled: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Section 2: Lines & baseline
        SectionCard(
          icon: Icons.waves,
          title: l10n.humanizeLinesSectionTitle,
          headerSpacing: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LabeledSlider(
                sliderKey: const Key('slider_line_spacing_jitter'),
                label: l10n.humanizeLineSpacingJitterLabel,
                valueText: l10n.valuePlusMinusPt(
                  h.lineSpacingJitterPt.toStringAsFixed(2),
                ),
                value: h.lineSpacingJitterPt.clamp(0.0, 5.0),
                min: 0.0,
                max: 5.0,
                divisions: 100,
                onChanged: (v) => notifier.updateHumanize(
                  h.copyWith(lineSpacingJitterPt: v),
                ),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_baseline_wave_amp'),
                label: l10n.humanizeBaselineWaveAmpLabel,
                valueText: l10n.valuePlusMinusPt(
                  h.baselineWaveAmpPt.toStringAsFixed(2),
                ),
                value: h.baselineWaveAmpPt.clamp(0.0, 6.0),
                min: 0.0,
                max: 6.0,
                divisions: 120,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(baselineWaveAmpPt: v)),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_baseline_wave_period'),
                label: l10n.humanizeBaselineWavePeriodLabel,
                valueText: l10n.valueInPt(
                  h.baselineWavePeriodPt.round().toString(),
                ),
                value: h.baselineWavePeriodPt.clamp(80.0, 500.0),
                min: 80.0,
                max: 500.0,
                divisions: 84,
                onChanged: (v) => notifier.updateHumanize(
                  h.copyWith(baselineWavePeriodPt: v),
                ),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_char_vertical_jitter'),
                label: l10n.humanizeCharVerticalJitterLabel,
                valueText: l10n.valuePlusMinusPt(
                  h.charVerticalJitterPt.toStringAsFixed(2),
                ),
                value: h.charVerticalJitterPt.clamp(0.0, 3.0),
                min: 0.0,
                max: 3.0,
                divisions: 60,
                onChanged: (v) => notifier.updateHumanize(
                  h.copyWith(charVerticalJitterPt: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Section 3: Letters & pen
        SectionCard(
          icon: Icons.draw_outlined,
          title: l10n.humanizeLettersSectionTitle,
          headerSpacing: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LabeledSlider(
                sliderKey: const Key('slider_base_slant'),
                label: l10n.humanizeBaseSlantLabel,
                valueText: l10n.valueDegrees(
                  h.baseSlantDeg.toStringAsFixed(1),
                ),
                value: h.baseSlantDeg.clamp(-12.0, 12.0),
                min: -12.0,
                max: 12.0,
                divisions: 96,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(baseSlantDeg: v)),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_slant_jitter'),
                label: l10n.humanizeSlantJitterLabel,
                valueText: l10n.valuePlusMinusDegrees(
                  h.slantJitterDeg.toStringAsFixed(1),
                ),
                value: h.slantJitterDeg.clamp(0.0, 8.0),
                min: 0.0,
                max: 8.0,
                divisions: 80,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(slantJitterDeg: v)),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_char_rotation'),
                label: l10n.humanizeCharRotationLabel,
                valueText: l10n.valuePlusMinusDegrees(
                  h.charRotationDeg.toStringAsFixed(1),
                ),
                value: h.charRotationDeg.clamp(0.0, 6.0),
                min: 0.0,
                max: 6.0,
                divisions: 60,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(charRotationDeg: v)),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_char_scale'),
                label: l10n.humanizeCharScaleLabel,
                valueText: l10n.valuePlusMinusPercent(
                  (h.charScaleJitter * 100).toStringAsFixed(1),
                ),
                value: h.charScaleJitter.clamp(0.0, 0.15),
                min: 0.0,
                max: 0.15,
                divisions: 60,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(charScaleJitter: v)),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_word_spacing'),
                label: l10n.humanizeWordSpacingLabel,
                valueText: l10n.valuePlusMinusPercent(
                  (h.wordSpacingJitter * 100).round().toString(),
                ),
                value: h.wordSpacingJitter.clamp(0.0, 0.4),
                min: 0.0,
                max: 0.4,
                divisions: 80,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(wordSpacingJitter: v)),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_letter_spacing'),
                label: l10n.humanizeLetterSpacingLabel,
                valueText: l10n.valuePlusMinusPt(
                  h.letterSpacingJitterPt.toStringAsFixed(2),
                ),
                value: h.letterSpacingJitterPt.clamp(0.0, 1.5),
                min: 0.0,
                max: 1.5,
                divisions: 60,
                onChanged: (v) => notifier.updateHumanize(
                  h.copyWith(letterSpacingJitterPt: v),
                ),
              ),
              SwitchListTile(
                key: const Key('switch_salt_alternation'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.humanizeSaltTitle),
                subtitle: Text(l10n.humanizeSaltSubtitle),
                value: h.useSaltAlternation,
                onChanged: (v) => notifier.updateHumanize(
                  h.copyWith(useSaltAlternation: v),
                ),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_stroke_pressure'),
                label: l10n.humanizeStrokePressureLabel,
                valueText: l10n.valuePlusMinusPercent(
                  (h.strokePressureJitter * 100).round().toString(),
                ),
                value: h.strokePressureJitter.clamp(0.0, 0.4),
                min: 0.0,
                max: 0.4,
                divisions: 80,
                onChanged: (v) => notifier.updateHumanize(
                  h.copyWith(strokePressureJitter: v),
                ),
              ),
              LabeledSlider(
                sliderKey: const Key('slider_ink_opacity'),
                label: l10n.humanizeInkOpacityLabel,
                valueText: l10n.valuePlusMinusPercent(
                  (h.inkOpacityJitter * 100).round().toString(),
                ),
                value: h.inkOpacityJitter.clamp(0.0, 0.25),
                min: 0.0,
                max: 0.25,
                divisions: 50,
                onChanged: (v) =>
                    notifier.updateHumanize(h.copyWith(inkOpacityJitter: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _presetChip({
    required Key key,
    required String label,
    required HumanizePreset preset,
    required HumanizePreset? active,
    required ValueChanged<HumanizePreset> onSelected,
  }) {
    return ChoiceChip(
      key: key,
      label: Text(label),
      selected: active == preset,
      onSelected: (_) => onSelected(preset),
    );
  }
}
