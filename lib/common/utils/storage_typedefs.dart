import 'dart:io';

import 'package:flutter/services.dart';

/// Function signature for loading bundled Flutter assets as raw bytes.
typedef AssetBytesLoader = Future<Uint8List> Function(String assetPath);

/// Function signature for resolving the writable local storage directory.
typedef StorageDirectoryProvider = Future<Directory> Function();

/// Default Flutter asset loader backed by [rootBundle].
Future<Uint8List> defaultAssetBytesLoader(String assetPath) async {
  final data = await rootBundle.load(assetPath);
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}
