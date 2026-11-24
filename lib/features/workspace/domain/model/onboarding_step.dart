import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';

part 'onboarding_step.freezed.dart';

/// Identifiers for the ordered onboarding tour steps.
enum OnboardingStepId {
  importAndEdit,
  fontAndReport,
  paperAndInk,
  liveHandwriting,
  interactivePreview,
  multiFormatExport,
}

/// A single non-blocking tip in the Handwrite interactive onboarding tour.
@freezed
abstract class OnboardingStep with _$OnboardingStep {
  const factory OnboardingStep({
    required OnboardingStepId id,
    required IconData icon,
    int? recommendedTabIndex,
  }) = _OnboardingStep;

  const OnboardingStep._();

  String localizedTitle(AppLocalizations l10n) {
    return switch (id) {
      OnboardingStepId.importAndEdit => l10n.onboardingStep1Title,
      OnboardingStepId.fontAndReport => l10n.onboardingStep2Title,
      OnboardingStepId.paperAndInk => l10n.onboardingStep3Title,
      OnboardingStepId.liveHandwriting => l10n.onboardingStep4Title,
      OnboardingStepId.interactivePreview => l10n.onboardingStep5Title,
      OnboardingStepId.multiFormatExport => l10n.onboardingStep6Title,
    };
  }

  String localizedDescription(AppLocalizations l10n) {
    return switch (id) {
      OnboardingStepId.importAndEdit => l10n.onboardingStep1Description,
      OnboardingStepId.fontAndReport => l10n.onboardingStep2Description,
      OnboardingStepId.paperAndInk => l10n.onboardingStep3Description,
      OnboardingStepId.liveHandwriting => l10n.onboardingStep4Description,
      OnboardingStepId.interactivePreview => l10n.onboardingStep5Description,
      OnboardingStepId.multiFormatExport => l10n.onboardingStep6Description,
    };
  }
}

/// Ordered onboarding tips introducing all key capabilities of Handwrite.
const List<OnboardingStep> kOnboardingSteps = <OnboardingStep>[
  OnboardingStep(
    id: OnboardingStepId.importAndEdit,
    icon: Icons.upload_file_outlined,
    recommendedTabIndex: 0,
  ),
  OnboardingStep(
    id: OnboardingStepId.fontAndReport,
    icon: Icons.font_download_outlined,
    recommendedTabIndex: 1,
  ),
  OnboardingStep(
    id: OnboardingStepId.paperAndInk,
    icon: Icons.grid_on_outlined,
    recommendedTabIndex: 1,
  ),
  OnboardingStep(
    id: OnboardingStepId.liveHandwriting,
    icon: Icons.gesture,
    recommendedTabIndex: 2,
  ),
  OnboardingStep(
    id: OnboardingStepId.interactivePreview,
    icon: Icons.hd_outlined,
  ),
  OnboardingStep(
    id: OnboardingStepId.multiFormatExport,
    icon: Icons.file_download_outlined,
    recommendedTabIndex: 3,
  ),
];
