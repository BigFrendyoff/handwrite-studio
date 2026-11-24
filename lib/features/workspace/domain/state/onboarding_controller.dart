import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/features/workspace/data/onboarding_repository.dart';
import 'package:handwrite_app/features/workspace/domain/model/onboarding_step.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_controller.freezed.dart';
part 'onboarding_controller.g.dart';

/// Optional override for initial onboarding visibility (mainly for tests).
final initialShowOnboardingProvider = Provider<bool?>((ref) => null);

/// Immutable state for the interactive non-blocking onboarding tour.
@freezed
abstract class OnboardingUiState with _$OnboardingUiState {
  const factory OnboardingUiState({
    @Default(false) bool isVisible,
    @Default(0) int stepIndex,
  }) = _OnboardingUiState;
}

/// Manages onboarding visibility, step navigation, and persistence via Riverpod.
@Riverpod(keepAlive: true)
class OnboardingController extends _$OnboardingController {
  OnboardingRepository get _repository =>
      ref.read(onboardingRepositoryProvider);

  @override
  OnboardingUiState build() {
    final override = ref.read(initialShowOnboardingProvider);
    if (override != null) {
      return OnboardingUiState(isVisible: override);
    }
    unawaited(_loadVisibility());
    return const OnboardingUiState();
  }

  Future<void> _loadVisibility() async {
    final shouldShow = await _repository.shouldShowOnLaunch();
    if (!ref.mounted || !shouldShow) return;
    state = state.copyWith(isVisible: true, stepIndex: 0);
  }

  /// Advances to the next tip (or finishes and dismisses on the last step).
  /// Returns the recommended tab index to activate, if any.
  int? nextStep() {
    if (state.stepIndex >= kOnboardingSteps.length - 1) {
      dismiss();
      return null;
    }
    final nextIndex = state.stepIndex + 1;
    state = state.copyWith(stepIndex: nextIndex);
    return kOnboardingSteps[nextIndex].recommendedTabIndex;
  }

  /// Moves back to the previous tip. Returns the recommended tab index, if any.
  int? previousStep() {
    if (state.stepIndex <= 0) return null;
    final prevIndex = state.stepIndex - 1;
    state = state.copyWith(stepIndex: prevIndex);
    return kOnboardingSteps[prevIndex].recommendedTabIndex;
  }

  /// Hides the tour and persists dismissal.
  void dismiss() {
    state = state.copyWith(isVisible: false);
    unawaited(_repository.setDismissed(true));
  }

  /// Toggles visibility from the AppBar help action.
  /// Returns the recommended initial tab index when re-opening, or `null`.
  int? toggleFromAppBar() {
    if (state.isVisible) {
      dismiss();
      return null;
    }
    state = const OnboardingUiState(isVisible: true);
    unawaited(_repository.setDismissed(false));
    return kOnboardingSteps.first.recommendedTabIndex ?? 0;
  }
}
