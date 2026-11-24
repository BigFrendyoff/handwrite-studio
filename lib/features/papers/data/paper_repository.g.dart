// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paper_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(paperRepository)
const paperRepositoryProvider = PaperRepositoryProvider._();

final class PaperRepositoryProvider
    extends
        $FunctionalProvider<PaperRepository, PaperRepository, PaperRepository>
    with $Provider<PaperRepository> {
  const PaperRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paperRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paperRepositoryHash();

  @$internal
  @override
  $ProviderElement<PaperRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PaperRepository create(Ref ref) {
    return paperRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PaperRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PaperRepository>(value),
    );
  }
}

String _$paperRepositoryHash() => r'cb865322308045874ac7207144396233ab2753fe';
