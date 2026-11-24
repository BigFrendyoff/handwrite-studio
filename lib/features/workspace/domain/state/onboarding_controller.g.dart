// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages onboarding visibility, step navigation, and persistence via Riverpod.

@ProviderFor(OnboardingController)
const onboardingControllerProvider = OnboardingControllerProvider._();

/// Manages onboarding visibility, step navigation, and persistence via Riverpod.
final class OnboardingControllerProvider
    extends $NotifierProvider<OnboardingController, OnboardingUiState> {
  /// Manages onboarding visibility, step navigation, and persistence via Riverpod.
  const OnboardingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingControllerHash();

  @$internal
  @override
  OnboardingController create() => OnboardingController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingUiState>(value),
    );
  }
}

String _$onboardingControllerHash() =>
    r'bb89346ae22b71655f811e5bd0708a8e270a5270';

/// Manages onboarding visibility, step navigation, and persistence via Riverpod.

abstract class _$OnboardingController extends $Notifier<OnboardingUiState> {
  OnboardingUiState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<OnboardingUiState, OnboardingUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OnboardingUiState, OnboardingUiState>,
              OnboardingUiState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
