// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rust_workspace_gateway.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(rustWorkspaceGateway)
const rustWorkspaceGatewayProvider = RustWorkspaceGatewayProvider._();

final class RustWorkspaceGatewayProvider
    extends
        $FunctionalProvider<
          RustWorkspaceGateway,
          RustWorkspaceGateway,
          RustWorkspaceGateway
        >
    with $Provider<RustWorkspaceGateway> {
  const RustWorkspaceGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rustWorkspaceGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rustWorkspaceGatewayHash();

  @$internal
  @override
  $ProviderElement<RustWorkspaceGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RustWorkspaceGateway create(Ref ref) {
    return rustWorkspaceGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RustWorkspaceGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RustWorkspaceGateway>(value),
    );
  }
}

String _$rustWorkspaceGatewayHash() =>
    r'c4ee8d44492752dcfc3cbf4eea89a4a8af85e98c';

@ProviderFor(previewDebounce)
const previewDebounceProvider = PreviewDebounceProvider._();

final class PreviewDebounceProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  const PreviewDebounceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'previewDebounceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$previewDebounceHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return previewDebounce(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$previewDebounceHash() => r'32244491aca442312e931f47f34cfb043be9e360';

@ProviderFor(workspaceRandom)
const workspaceRandomProvider = WorkspaceRandomProvider._();

final class WorkspaceRandomProvider
    extends $FunctionalProvider<Random, Random, Random>
    with $Provider<Random> {
  const WorkspaceRandomProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceRandomProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceRandomHash();

  @$internal
  @override
  $ProviderElement<Random> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Random create(Ref ref) {
    return workspaceRandom(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Random value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Random>(value),
    );
  }
}

String _$workspaceRandomHash() => r'c7399537c35b42ad0c73adecdcbee34ae1370c47';
