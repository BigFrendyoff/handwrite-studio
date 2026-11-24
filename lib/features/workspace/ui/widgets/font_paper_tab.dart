import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:handwrite_app/common/utils/color_utils.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_template.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_state.dart';
import 'package:handwrite_app/features/workspace/domain/state/workspace_controller.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/font_report_card.dart';
import 'package:handwrite_app/features/workspace/ui/widgets/ink_color_picker_dialog.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/shared/widgets/inline_error_banner.dart';
import 'package:handwrite_app/shared/widgets/section_card.dart';
import 'package:handwrite_app/src/rust/model.dart';

enum _InkPresetId { blue, black, darkBlue, graphite, teal, purple }

class _InkColorPreset {
  const _InkColorPreset({
    required this.id,
    required this.hex,
    required this.color,
  });

  final _InkPresetId id;
  final String hex;
  final Color color;

  String label(AppLocalizations l10n) {
    return switch (id) {
      _InkPresetId.blue => l10n.inkPresetBlue,
      _InkPresetId.black => l10n.inkPresetBlack,
      _InkPresetId.darkBlue => l10n.inkPresetDarkBlue,
      _InkPresetId.graphite => l10n.inkPresetGraphite,
      _InkPresetId.teal => l10n.inkPresetTeal,
      _InkPresetId.purple => l10n.inkPresetPurple,
    };
  }
}

const List<_InkColorPreset> _kInkPresets = <_InkColorPreset>[
  _InkColorPreset(
    id: _InkPresetId.blue,
    hex: '#1447FF',
    color: Color(0xFF1447FF),
  ),
  _InkColorPreset(
    id: _InkPresetId.black,
    hex: '#000000',
    color: Color(0xFF000000),
  ),
  _InkColorPreset(
    id: _InkPresetId.darkBlue,
    hex: '#1B3B8C',
    color: Color(0xFF1B3B8C),
  ),
  _InkColorPreset(
    id: _InkPresetId.graphite,
    hex: '#374151',
    color: Color(0xFF374151),
  ),
  _InkColorPreset(
    id: _InkPresetId.teal,
    hex: '#0F766E',
    color: Color(0xFF0F766E),
  ),
  _InkColorPreset(
    id: _InkPresetId.purple,
    hex: '#5B21B6',
    color: Color(0xFF5B21B6),
  ),
];

/// Tab 2: Font selection + [FontReportCard], paper selection + custom grid import &
/// calibration trigger, ink color, font size auto-fit, and notebook highlights.
class FontPaperTab extends ConsumerWidget {
  const FontPaperTab({
    super.key,
    required this.onImportFont,
    required this.onImportCustomPaper,
    required this.onCalibratePaper,
    this.scrollController,
  });

  final VoidCallback onImportFont;
  final VoidCallback onImportCustomPaper;
  final ValueChanged<PaperTemplate> onCalibratePaper;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceControllerProvider);
    final notifier = ref.read(workspaceControllerProvider.notifier);

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        _buildFontSection(context, state, notifier),
        const SizedBox(height: 16),
        _buildPaperSection(context, state, notifier),
        const SizedBox(height: 16),
        _buildInkAndSizeSection(context, state, notifier),
      ],
    );
  }

  Widget _buildFontSection(
    BuildContext context,
    WorkspaceState state,
    WorkspaceController notifier,
  ) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final selectedId = state.selectedFont?.entry.id;

    return SectionCard(
      icon: Icons.font_download_outlined,
      title: l10n.fontSectionTitle,
      trailing: FilledButton.tonalIcon(
        key: const Key('font_import_btn'),
        onPressed: onImportFont,
        icon: const Icon(Icons.add, size: 18),
        label: Text(l10n.add),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (state.fontError != null) ...<Widget>[
            InlineErrorBanner(message: state.fontError!.localize(l10n)),
            const SizedBox(height: 8),
          ],
          if (state.availableFonts.isEmpty)
            Text(
              l10n.fontEmptyListHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.availableFonts.map((font) {
                final isSelected = font.id == selectedId;
                return InputChip(
                  key: Key('font_chip_${font.id}'),
                  selected: isSelected,
                  avatar: const Icon(
                    Icons.text_fields,
                    size: 16,
                  ),
                  label: Text(font.displayName),
                  onPressed: () => notifier.selectFont(font.id),
                  onDeleted: () => notifier.deleteCustomFont(font.id),
                  deleteButtonTooltipMessage: l10n.fontDeleteTooltip,
                );
              }).toList(growable: false),
            ),
          if (state.selectedFont != null) ...<Widget>[
            const SizedBox(height: 12),
            FontReportCard(report: state.selectedFont!.report),
          ],
        ],
      ),
    );
  }

  Widget _buildPaperSection(
    BuildContext context,
    WorkspaceState state,
    WorkspaceController notifier,
  ) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final selectedPaper = state.selectedPaperTemplate;

    return SectionCard(
      icon: Icons.grid_on_outlined,
      title: l10n.paperSectionTitle,
      trailing: FilledButton.tonalIcon(
        key: const Key('paper_import_custom_btn'),
        onPressed: onImportCustomPaper,
        icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
        label: Text(l10n.paperImportCustomButton),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (state.paperError != null) ...<Widget>[
            InlineErrorBanner(message: state.paperError!.localize(l10n)),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.availablePapers.map((paper) {
              final isSelected = paper.id == state.selectedPaperId;
              return ChoiceChip(
                key: Key('paper_chip_${paper.id}'),
                selected: isSelected,
                avatar: Icon(_iconForPaper(paper.preset), size: 16),
                label: Text(paper.localizedDisplayName(l10n)),
                onSelected: (_) => notifier.selectPaper(paper.id),
              );
            }).toList(growable: false),
          ),
          if (selectedPaper != null) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.paperMetricsLine1(
                      selectedPaper.calibration.widthPt.toStringAsFixed(0),
                      selectedPaper.calibration.heightPt.toStringAsFixed(0),
                      selectedPaper.calibration.pitchPt.toStringAsFixed(2),
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.paperMetricsLine2(
                      selectedPaper.calibration.baselinePt.toStringAsFixed(2),
                      selectedPaper.calibration.leftPt.toStringAsFixed(1),
                      selectedPaper.calibration.rowsPerPage,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (!selectedPaper.isBuiltIn) ...<Widget>[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        FilledButton.tonalIcon(
                          key: const Key('paper_calibrate_btn'),
                          onPressed: () => onCalibratePaper(selectedPaper),
                          icon: const Icon(Icons.straighten, size: 18),
                          label: Text(l10n.paperCalibrateButton),
                        ),
                        OutlinedButton.icon(
                          key: const Key('paper_delete_custom_btn'),
                          onPressed: () =>
                              notifier.deleteCustomPaper(selectedPaper.id),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: Text(l10n.delete),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInkAndSizeSection(
    BuildContext context,
    WorkspaceState state,
    WorkspaceController notifier,
  ) {
    final theme = context.theme;
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final layout = state.layout;
    final currentHex = u8Array3ToHex(layout.inkColor);
    final currentColor = u8Array3ToColor(layout.inkColor);
    final report = state.selectedFont?.report;
    final isRuled = state.selectedPaperConfig?.preset == PaperPreset.ruled;
    final recommendedPt = report == null
        ? null
        : (isRuled
              ? report.recommendedRuledBodySizePt
              : report.recommendedGridBodySizePt);
    final sliderValue = layout.bodySizePt.clamp(12.0, 240.0);

    return SectionCard(
      icon: Icons.brush_outlined,
      title: l10n.inkSectionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(l10n.inkColorLabel, style: theme.textTheme.labelLarge),
              const SizedBox(width: 8),
              Text(
                currentHex,
                key: const Key('ink_color_hex_label'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ..._kInkPresets.map((preset) {
                final isSelected = preset.hex == currentHex;
                return Tooltip(
                  message: l10n.inkPresetTooltip(preset.label(l10n), preset.hex),
                  child: InkWell(
                    key: Key('ink_preset_${preset.hex}'),
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => notifier.setInkColorRgb(
                      (preset.color.r * 255).round(),
                      (preset.color.g * 255).round(),
                      (preset.color.b * 255).round(),
                    ),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: preset.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? colors.primary
                              : colors.outlineVariant,
                          width: isSelected ? 3 : 1.5,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                );
              }),
              OutlinedButton.icon(
                key: const Key('ink_custom_color_btn'),
                onPressed: () async {
                  final picked = await showDialog<Color>(
                    context: context,
                    builder: (_) => InkColorPickerDialog(
                      initialColor: currentColor,
                    ),
                  );
                  if (picked != null) {
                    notifier.setInkColorRgb(
                      (picked.r * 255).round(),
                      (picked.g * 255).round(),
                      (picked.b * 255).round(),
                    );
                  }
                },
                icon: const Icon(Icons.colorize, size: 18),
                label: Text(l10n.inkCustomColorButton),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.bodySizeLabel(layout.bodySizePt.toStringAsFixed(1)),
                  key: const Key('body_size_label'),
                  style: theme.textTheme.labelLarge,
                ),
              ),
            ],
          ),
          Slider(
            key: const Key('body_size_slider'),
            value: sliderValue,
            min: 12.0,
            max: 240.0,
            divisions: 456,
            label: l10n.valueInPt(sliderValue.toStringAsFixed(1)),
            onChanged: notifier.setBodySizePt,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              key: const Key('auto_body_size_btn'),
              onPressed: report == null
                  ? null
                  : notifier.applyRecommendedBodySize,
              icon: const Icon(Icons.auto_fix_high, size: 18),
              label: Text(
                recommendedPt == null
                    ? l10n.autoBodySizePlaceholder
                    : l10n.autoBodySizeForPaper(
                        isRuled ? l10n.paperKindRuled : l10n.paperKindGrid,
                        recommendedPt.toStringAsFixed(1),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          SwitchListTile(
            key: const Key('notebook_highlights_switch'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.notebookHighlightsTitle),
            subtitle: Text(l10n.notebookHighlightsSubtitle),
            value: layout.notebookHighlights,
            onChanged: (value) => notifier.updateLayout(
              layout.copyWith(notebookHighlights: value),
            ),
          ),
          SwitchListTile(
            key: const Key('huawei_spacing_switch'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.huaweiSpacingTitle),
            subtitle: Text(l10n.huaweiSpacingSubtitle),
            value: layout.huaweiSpacing,
            onChanged: (value) => notifier.updateLayout(
              layout.copyWith(huaweiSpacing: value),
            ),
          ),
          SwitchListTile(
            key: const Key('replace_dashes_switch'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.replaceDashesTitle),
            subtitle: Text(l10n.replaceDashesSubtitle),
            value: layout.replaceDashesWithHyphen,
            onChanged: (value) => notifier.updateLayout(
              layout.copyWith(replaceDashesWithHyphen: value),
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconForPaper(PaperPreset preset) {
    switch (preset) {
      case PaperPreset.grid:
        return Icons.grid_4x4;
      case PaperPreset.ruled:
        return Icons.format_align_justify;
      case PaperPreset.plain:
        return Icons.crop_portrait;
      case PaperPreset.customImage:
        return Icons.image_outlined;
    }
  }
}
