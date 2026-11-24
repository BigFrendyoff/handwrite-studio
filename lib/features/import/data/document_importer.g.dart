// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_importer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(documentImporter)
const documentImporterProvider = DocumentImporterProvider._();

final class DocumentImporterProvider
    extends
        $FunctionalProvider<
          DocumentImporter,
          DocumentImporter,
          DocumentImporter
        >
    with $Provider<DocumentImporter> {
  const DocumentImporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentImporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentImporterHash();

  @$internal
  @override
  $ProviderElement<DocumentImporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DocumentImporter create(Ref ref) {
    return documentImporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentImporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentImporter>(value),
    );
  }
}

String _$documentImporterHash() => r'9490ff4091ad43ce4722b782b649e5f38bf7892a';
