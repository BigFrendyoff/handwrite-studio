// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_file_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(platformFileService)
const platformFileServiceProvider = PlatformFileServiceProvider._();

final class PlatformFileServiceProvider
    extends
        $FunctionalProvider<
          PlatformFileService,
          PlatformFileService,
          PlatformFileService
        >
    with $Provider<PlatformFileService> {
  const PlatformFileServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'platformFileServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$platformFileServiceHash();

  @$internal
  @override
  $ProviderElement<PlatformFileService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlatformFileService create(Ref ref) {
    return platformFileService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlatformFileService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlatformFileService>(value),
    );
  }
}

String _$platformFileServiceHash() =>
    r'6744f904206a80f47e0d65e7eff746349b021b86';
