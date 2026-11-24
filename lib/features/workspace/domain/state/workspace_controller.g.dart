// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Central Riverpod state controller for the Handwrite workspace.
///
/// Coordinates document import, font and paper repositories, debounced live
/// preview rendering with stale-request cancellation, and cancellable exports.

@ProviderFor(WorkspaceController)
const workspaceControllerProvider = WorkspaceControllerProvider._();

/// Central Riverpod state controller for the Handwrite workspace.
///
/// Coordinates document import, font and paper repositories, debounced live
/// preview rendering with stale-request cancellation, and cancellable exports.
final class WorkspaceControllerProvider
    extends $NotifierProvider<WorkspaceController, WorkspaceState> {
  /// Central Riverpod state controller for the Handwrite workspace.
  ///
  /// Coordinates document import, font and paper repositories, debounced live
  /// preview rendering with stale-request cancellation, and cancellable exports.
  const WorkspaceControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceControllerHash();

  @$internal
  @override
  WorkspaceController create() => WorkspaceController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceState>(value),
    );
  }
}

String _$workspaceControllerHash() =>
    r'ad38ac713060c99d239f1f8fc95aca59fefa5341';

/// Central Riverpod state controller for the Handwrite workspace.
///
/// Coordinates document import, font and paper repositories, debounced live
/// preview rendering with stale-request cancellation, and cancellable exports.

abstract class _$WorkspaceController extends $Notifier<WorkspaceState> {
  WorkspaceState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<WorkspaceState, WorkspaceState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkspaceState, WorkspaceState>,
              WorkspaceState,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
