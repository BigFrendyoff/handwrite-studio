// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_rasterizer_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pdfFirstPageRenderer)
const pdfFirstPageRendererProvider = PdfFirstPageRendererProvider._();

final class PdfFirstPageRendererProvider
    extends
        $FunctionalProvider<
          PdfFirstPageRenderer,
          PdfFirstPageRenderer,
          PdfFirstPageRenderer
        >
    with $Provider<PdfFirstPageRenderer> {
  const PdfFirstPageRendererProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pdfFirstPageRendererProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pdfFirstPageRendererHash();

  @$internal
  @override
  $ProviderElement<PdfFirstPageRenderer> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PdfFirstPageRenderer create(Ref ref) {
    return pdfFirstPageRenderer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfFirstPageRenderer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfFirstPageRenderer>(value),
    );
  }
}

String _$pdfFirstPageRendererHash() =>
    r'22bb7b06b6cde461b6a71bc84daf6f767287de84';
