import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/features/papers/domain/model/paper_calibration.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/src/rust/model.dart';

part 'paper_template.freezed.dart';
part 'paper_template.g.dart';

/// Built-in or user-imported paper template entry.
@freezed
abstract class PaperTemplate with _$PaperTemplate {
  const factory PaperTemplate({
    required String id,
    required String displayName,
    @Default(PaperPreset.customImage) PaperPreset preset,
    @Default(false) bool isBuiltIn,
    required PaperCalibration calibration,
    String? imageAssetPath,
    String? pdfAssetPath,
    String? imageFilePath,
    String? pdfFilePath,
    String? sourceFileName,
  }) = _PaperTemplate;

  const PaperTemplate._();

  factory PaperTemplate.fromJson(Map<String, dynamic> json) =>
      _$PaperTemplateFromJson(json);

  /// Returns a localized display name for built-in presets, or the user's custom name.
  String localizedDisplayName(AppLocalizations l10n) {
    if (!isBuiltIn) return displayName;
    switch (preset) {
      case PaperPreset.grid:
        return l10n.paperPresetGrid;
      case PaperPreset.ruled:
        return l10n.paperPresetRuled;
      case PaperPreset.plain:
        return l10n.paperPresetPlain;
      case PaperPreset.customImage:
        return displayName;
    }
  }
}
