// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'font_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(fontInspector)
const fontInspectorProvider = FontInspectorProvider._();

final class FontInspectorProvider
    extends
        $FunctionalProvider<FontInspectorFn, FontInspectorFn, FontInspectorFn>
    with $Provider<FontInspectorFn> {
  const FontInspectorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fontInspectorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fontInspectorHash();

  @$internal
  @override
  $ProviderElement<FontInspectorFn> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FontInspectorFn create(Ref ref) {
    return fontInspector(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FontInspectorFn value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FontInspectorFn>(value),
    );
  }
}

String _$fontInspectorHash() => r'3eeea7f552dbf4ae4693614d4dd82d93a5cdb0dc';

@ProviderFor(fontRepository)
const fontRepositoryProvider = FontRepositoryProvider._();

final class FontRepositoryProvider
    extends $FunctionalProvider<FontRepository, FontRepository, FontRepository>
    with $Provider<FontRepository> {
  const FontRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fontRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fontRepositoryHash();

  @$internal
  @override
  $ProviderElement<FontRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FontRepository create(Ref ref) {
    return fontRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FontRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FontRepository>(value),
    );
  }
}

String _$fontRepositoryHash() => r'd7da856fa1db30c829fec3be93e9ff009b25ee96';
