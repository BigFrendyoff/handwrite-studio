import 'package:handwrite_app/common/config/app_config.dart';
import 'package:handwrite_app/common/utils/color_utils.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/src/rust/lib.dart';
import 'package:handwrite_app/src/rust/model.dart';

/// Built-in "live handwriting" presets matching Rust `HumanizeConfig`.
enum HumanizePreset {
  neat,
  natural,
  quickNotes,
  zero;

  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      HumanizePreset.neat => l10n.humanizePresetNeat,
      HumanizePreset.natural => l10n.humanizePresetNatural,
      HumanizePreset.quickNotes => l10n.humanizePresetQuickNotes,
      HumanizePreset.zero => l10n.humanizePresetZero,
    };
  }
}

/// Default deterministic seed used across the project.
const int kDefaultHandwritingSeed = 20261116;

/// Builds a [HumanizeConfig] for the requested [preset] and [seed].
HumanizeConfig buildHumanizePreset(
  HumanizePreset preset, {
  int seed = kDefaultHandwritingSeed,
}) {
  switch (preset) {
    case HumanizePreset.zero:
      return HumanizeConfig(
        seed: seed,
        indentRate: 0.0,
        indentMinPt: 5.0,
        indentMaxPt: 13.0,
        leftMarginDriftPt: 0.0,
        rightEdgeRaggednessPt: 0.0,
        lineSpacingJitterPt: 0.0,
        baselineWaveAmpPt: 0.0,
        baselineWavePeriodPt: 240.0,
        charVerticalJitterPt: 0.0,
        baseSlantDeg: 0.0,
        slantJitterDeg: 0.0,
        charRotationDeg: 0.0,
        charScaleJitter: 0.0,
        wordSpacingJitter: 0.0,
        letterSpacingJitterPt: 0.0,
        useSaltAlternation: true,
        strokePressureJitter: 0.0,
        inkOpacityJitter: 0.0,
      );

    case HumanizePreset.neat:
      return HumanizeConfig(
        seed: seed,
        indentRate: 0.15,
        indentMinPt: 5.0,
        indentMaxPt: 13.0,
        leftMarginDriftPt: 1.5,
        rightEdgeRaggednessPt: 4.0,
        lineSpacingJitterPt: 0.4,
        baselineWaveAmpPt: 0.6,
        baselineWavePeriodPt: 260.0,
        charVerticalJitterPt: 0.35,
        baseSlantDeg: 0.0,
        slantJitterDeg: 1.2,
        charRotationDeg: 0.8,
        charScaleJitter: 0.025,
        wordSpacingJitter: 0.08,
        letterSpacingJitterPt: 0.15,
        useSaltAlternation: true,
        strokePressureJitter: 0.06,
        inkOpacityJitter: 0.04,
      );

    case HumanizePreset.natural:
      return HumanizeConfig(
        seed: seed,
        indentRate: 0.22,
        indentMinPt: 5.0,
        indentMaxPt: 14.0,
        leftMarginDriftPt: 3.5,
        rightEdgeRaggednessPt: 10.0,
        lineSpacingJitterPt: 1.0,
        baselineWaveAmpPt: 1.3,
        baselineWavePeriodPt: 220.0,
        charVerticalJitterPt: 0.7,
        baseSlantDeg: 0.0,
        slantJitterDeg: 2.5,
        charRotationDeg: 1.6,
        charScaleJitter: 0.045,
        wordSpacingJitter: 0.15,
        letterSpacingJitterPt: 0.3,
        useSaltAlternation: true,
        strokePressureJitter: 0.12,
        inkOpacityJitter: 0.08,
      );

    case HumanizePreset.quickNotes:
      return HumanizeConfig(
        seed: seed,
        indentRate: 0.35,
        indentMinPt: 4.0,
        indentMaxPt: 16.0,
        leftMarginDriftPt: 6.0,
        rightEdgeRaggednessPt: 18.0,
        lineSpacingJitterPt: 1.8,
        baselineWaveAmpPt: 2.2,
        baselineWavePeriodPt: 190.0,
        charVerticalJitterPt: 1.1,
        baseSlantDeg: 1.5,
        slantJitterDeg: 4.0,
        charRotationDeg: 2.6,
        charScaleJitter: 0.07,
        wordSpacingJitter: 0.22,
        letterSpacingJitterPt: 0.5,
        useSaltAlternation: true,
        strokePressureJitter: 0.18,
        inkOpacityJitter: 0.12,
      );
  }
}

/// Builds the default [LayoutConfig] for Handwrite Studio.
LayoutConfig buildDefaultLayout() {
  final ink = hexToU8Array3(AppConfig.defaultInkColorHex);
  const bodySize = AppConfig.defaultBodySizePt;
  return LayoutConfig(
    bodySizePt: bodySize,
    titleSizePt: bodySize * (65.0 / 54.0),
    headingSizePt: bodySize * (58.0 / 54.0),
    inkColor: ink,
    notebookHighlights: true,
    huaweiSpacing: false,
    hyphenationEnabled: true,
    marginMark: MarginMark.hyphen,
    replaceDashesWithHyphen: false,
    textOffsetXPt: 0.0,
    textOffsetYPt: 0.0,
  );
}

const Object _unset = Object();

extension DocumentBlockCopyWith on DocumentBlock {
  DocumentBlock copyWith({
    String? text,
    int? level,
    bool? isListItem,
    double? offsetXPt,
    double? offsetYPt,
  }) {
    return DocumentBlock(
      text: text ?? this.text,
      level: level ?? this.level,
      isListItem: isListItem ?? this.isListItem,
      offsetXPt: offsetXPt ?? this.offsetXPt,
      offsetYPt: offsetYPt ?? this.offsetYPt,
    );
  }
}

extension LayoutConfigCopyWith on LayoutConfig {
  LayoutConfig copyWith({
    double? bodySizePt,
    double? titleSizePt,
    double? headingSizePt,
    U8Array3? inkColor,
    bool? notebookHighlights,
    bool? huaweiSpacing,
    bool? hyphenationEnabled,
    MarginMark? marginMark,
    Object? rightMarginOverridePt = _unset,
    bool? replaceDashesWithHyphen,
    double? textOffsetXPt,
    double? textOffsetYPt,
  }) {
    return LayoutConfig(
      bodySizePt: bodySizePt ?? this.bodySizePt,
      titleSizePt: titleSizePt ?? this.titleSizePt,
      headingSizePt: headingSizePt ?? this.headingSizePt,
      inkColor: inkColor ?? this.inkColor,
      notebookHighlights: notebookHighlights ?? this.notebookHighlights,
      huaweiSpacing: huaweiSpacing ?? this.huaweiSpacing,
      hyphenationEnabled: hyphenationEnabled ?? this.hyphenationEnabled,
      marginMark: marginMark ?? this.marginMark,
      rightMarginOverridePt: identical(rightMarginOverridePt, _unset)
          ? this.rightMarginOverridePt
          : rightMarginOverridePt as double?,
      replaceDashesWithHyphen:
          replaceDashesWithHyphen ?? this.replaceDashesWithHyphen,
      textOffsetXPt: textOffsetXPt ?? this.textOffsetXPt,
      textOffsetYPt: textOffsetYPt ?? this.textOffsetYPt,
    );
  }

  /// Scales body, title, and heading sizes proportionally to [newBodySizePt].
  LayoutConfig withScaledBodySize(double newBodySizePt) {
    if (bodySizePt <= 0 || newBodySizePt <= 0) return this;
    final ratio = newBodySizePt / bodySizePt;
    return copyWith(
      bodySizePt: newBodySizePt,
      titleSizePt: titleSizePt * ratio,
      headingSizePt: headingSizePt * ratio,
    );
  }
}

extension HumanizeConfigCopyWith on HumanizeConfig {
  HumanizeConfig copyWith({
    int? seed,
    double? indentRate,
    double? indentMinPt,
    double? indentMaxPt,
    double? leftMarginDriftPt,
    double? rightEdgeRaggednessPt,
    double? lineSpacingJitterPt,
    double? baselineWaveAmpPt,
    double? baselineWavePeriodPt,
    double? charVerticalJitterPt,
    double? baseSlantDeg,
    double? slantJitterDeg,
    double? charRotationDeg,
    double? charScaleJitter,
    double? wordSpacingJitter,
    double? letterSpacingJitterPt,
    bool? useSaltAlternation,
    double? strokePressureJitter,
    double? inkOpacityJitter,
  }) {
    return HumanizeConfig(
      seed: seed ?? this.seed,
      indentRate: indentRate ?? this.indentRate,
      indentMinPt: indentMinPt ?? this.indentMinPt,
      indentMaxPt: indentMaxPt ?? this.indentMaxPt,
      leftMarginDriftPt: leftMarginDriftPt ?? this.leftMarginDriftPt,
      rightEdgeRaggednessPt:
          rightEdgeRaggednessPt ?? this.rightEdgeRaggednessPt,
      lineSpacingJitterPt: lineSpacingJitterPt ?? this.lineSpacingJitterPt,
      baselineWaveAmpPt: baselineWaveAmpPt ?? this.baselineWaveAmpPt,
      baselineWavePeriodPt: baselineWavePeriodPt ?? this.baselineWavePeriodPt,
      charVerticalJitterPt: charVerticalJitterPt ?? this.charVerticalJitterPt,
      baseSlantDeg: baseSlantDeg ?? this.baseSlantDeg,
      slantJitterDeg: slantJitterDeg ?? this.slantJitterDeg,
      charRotationDeg: charRotationDeg ?? this.charRotationDeg,
      charScaleJitter: charScaleJitter ?? this.charScaleJitter,
      wordSpacingJitter: wordSpacingJitter ?? this.wordSpacingJitter,
      letterSpacingJitterPt:
          letterSpacingJitterPt ?? this.letterSpacingJitterPt,
      useSaltAlternation: useSaltAlternation ?? this.useSaltAlternation,
      strokePressureJitter: strokePressureJitter ?? this.strokePressureJitter,
      inkOpacityJitter: inkOpacityJitter ?? this.inkOpacityJitter,
    );
  }
}
