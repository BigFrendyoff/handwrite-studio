import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:handwrite_app/src/rust/api.dart' as rust_api;
import 'package:handwrite_app/src/rust/model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rust_workspace_gateway.g.dart';

/// Function signature for rendering a single preview page (defaults to Rust FFI).
typedef PreviewRendererFn = Future<rust_api.PreviewFrame> Function({
  required DocumentModel document,
  required List<int> fontBytes,
  required PaperConfig paper,
  required LayoutConfig layout,
  required HumanizeConfig humanize,
  required int pageIndex,
  required double scale,
});

/// Function signature for exporting a document with progress stream (defaults to Rust FFI).
typedef DocumentExporterFn = Stream<ExportProgress> Function({
  required DocumentModel document,
  required List<int> fontBytes,
  required PaperConfig paper,
  required LayoutConfig layout,
  required HumanizeConfig humanize,
  required ExportConfig exportConfig,
});

/// Builds a 12-byte cache token (`HWCF` for fonts, `HWCB` for paper backgrounds)
/// matching `fast_asset_sig` in `rust/src/pipeline.rs` so Flutter avoids copying
/// multi-megabyte font/paper buffers over FFI on every preview tick.
Uint8List buildCachedAssetToken(Uint8List bytes, int tagByte) {
  final len = bytes.length;
  var hash = 0x811c9dc5;
  final step = len >= 64 ? (len ~/ 64) : 1;
  for (var i = 0; i < len; i += step) {
    hash ^= bytes[i];
    hash = (((hash & 0xFF) << 24) + hash * 0x0193) & 0xFFFFFFFF;
  }
  if (len > 0) {
    hash ^= bytes[len - 1];
    hash = (((hash & 0xFF) << 24) + hash * 0x0193) & 0xFFFFFFFF;
  }
  final out = Uint8List(12);
  out[0] = 0x48; // 'H'
  out[1] = 0x57; // 'W'
  out[2] = 0x43; // 'C'
  out[3] = tagByte;
  final bd = ByteData.sublistView(out);
  bd.setUint32(4, len & 0xFFFFFFFF, Endian.little);
  bd.setUint32(8, hash & 0xFFFFFFFF, Endian.little);
  return out;
}

/// Clean Architecture gateway decoupling workspace state logic from Rust FFI.
class RustWorkspaceGateway {
  const RustWorkspaceGateway({
    this.renderPreviewPage = rust_api.renderPreviewPage,
    this.exportDocument = rust_api.exportDocument,
    this.cancelExport = rust_api.cancelExport,
    this.supportsCachedAssetTokens,
  });

  final PreviewRendererFn renderPreviewPage;
  final DocumentExporterFn exportDocument;
  final VoidCallback cancelExport;
  final bool? supportsCachedAssetTokens;

  /// `true` when backed by the real Rust FFI preview renderer which understands
  /// 12-byte `HWCF`/`HWCB` cached asset tokens.
  bool get usesCachedAssetTokens =>
      supportsCachedAssetTokens ??
      identical(renderPreviewPage, rust_api.renderPreviewPage);
}

@Riverpod(keepAlive: true)
RustWorkspaceGateway rustWorkspaceGateway(Ref ref) {
  return const RustWorkspaceGateway();
}

@Riverpod(keepAlive: true)
Duration previewDebounce(Ref ref) {
  return const Duration(milliseconds: 24);
}

@Riverpod(keepAlive: true)
Random workspaceRandom(Ref ref) {
  return Random();
}
