import 'dart:async';

import 'package:flutter/services.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx_engine/pdfrx_engine.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pdf_rasterizer_service.freezed.dart';
part 'pdf_rasterizer_service.g.dart';

/// Function signature for rasterizing the first page of a PDF background.
typedef PdfFirstPageRenderer = Future<RenderedPdfPageImage> Function(
  Uint8List pdfBytes, {
  int maxDimensionPx,
  String sourceName,
});

/// Result of rasterizing the first page of a PDF document into PNG bytes.
@freezed
abstract class RenderedPdfPageImage with _$RenderedPdfPageImage {
  const factory RenderedPdfPageImage({
    required Uint8List pngBytes,
    required double pageWidthPt,
    required double pageHeightPt,
    required int pixelWidth,
    required int pixelHeight,
  }) = _RenderedPdfPageImage;
}

@Riverpod(keepAlive: true)
PdfFirstPageRenderer pdfFirstPageRenderer(Ref ref) {
  return renderPdfFirstPageToPng;
}

Future<void>? _pdfrxInitFuture;

/// Safely initializes `pdfrx` once for both Flutter app runtime and headless `flutter test`.
Future<void> ensurePdfrxInitialized() {
  return _pdfrxInitFuture ??= _initPdfrxInternal();
}

Future<void> _initPdfrxInternal() async {
  Pdfrx.loadAsset ??= (name) async {
    final asset = await rootBundle.load(name);
    return asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes);
  };

  String? tmpPath;
  try {
    tmpPath = (await getTemporaryDirectory()).path;
  } on MissingPluginException {
    tmpPath = null;
  } catch (_) {
    tmpPath = null;
  }

  await pdfrxInitialize(tmpPath: tmpPath);
}

/// Renders the first page of [pdfBytes] into an opaque white-backed PNG image.
///
/// The rasterized image is capped so its longer side does not exceed [maxDimensionPx].
Future<RenderedPdfPageImage> renderPdfFirstPageToPng(
  Uint8List pdfBytes, {
  int maxDimensionPx = 2400,
  String sourceName = 'memory:paper.pdf',
}) async {
  await ensurePdfrxInitialized();
  final document = await PdfDocument.openData(
    pdfBytes,
    sourceName: sourceName,
  );
  try {
    if (document.pages.isEmpty) {
      throw const FormatException('PDF document has no pages.');
    }
    final page = document.pages.first;
    final pageWidthPt = page.width;
    final pageHeightPt = page.height;
    if (pageWidthPt <= 0 || pageHeightPt <= 0) {
      throw const FormatException('PDF page has invalid dimensions.');
    }

    final longestPt = pageWidthPt >= pageHeightPt ? pageWidthPt : pageHeightPt;
    final scale = (maxDimensionPx / longestPt).clamp(0.25, 4.0);
    final targetWidth = (pageWidthPt * scale).round().clamp(1, maxDimensionPx);
    final targetHeight = (pageHeightPt * scale).round().clamp(
      1,
      maxDimensionPx,
    );

    final pdfImage = await page.render(
      fullWidth: targetWidth.toDouble(),
      fullHeight: targetHeight.toDouble(),
      width: targetWidth,
      height: targetHeight,
      backgroundColor: 0xFFFFFFFF,
    );
    if (pdfImage == null) {
      throw const FormatException('Failed to render first page of PDF.');
    }

    try {
      final pngBytes = _encodeBgraToPng(
        bgraPixels: pdfImage.pixels,
        width: pdfImage.width,
        height: pdfImage.height,
      );
      return RenderedPdfPageImage(
        pngBytes: pngBytes,
        pageWidthPt: pageWidthPt,
        pageHeightPt: pageHeightPt,
        pixelWidth: pdfImage.width,
        pixelHeight: pdfImage.height,
      );
    } finally {
      pdfImage.dispose();
    }
  } finally {
    await document.dispose();
  }
}

Uint8List _encodeBgraToPng({
  required Uint8List bgraPixels,
  required int width,
  required int height,
}) {
  final rgba = Uint8List(bgraPixels.length);
  for (var i = 0; i < bgraPixels.length; i += 4) {
    rgba[i] = bgraPixels[i + 2]; // R
    rgba[i + 1] = bgraPixels[i + 1]; // G
    rgba[i + 2] = bgraPixels[i]; // B
    rgba[i + 3] = bgraPixels[i + 3]; // A
  }
  final decoded = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: rgba.buffer,
    order: img.ChannelOrder.rgba,
  );
  return Uint8List.fromList(img.encodePng(decoded));
}
