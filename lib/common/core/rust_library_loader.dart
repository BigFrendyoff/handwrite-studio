import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:path/path.dart' as p;

/// Resolves the native `handwrite_core` library bundled alongside the running
/// desktop executable (for example `build/windows/x64/runner/Debug/handwrite_core.dll`).
///
/// By default, `flutter_rust_bridge` probes `rust/target/release/` under
/// [Directory.current] before falling back to the executable directory. During
/// `flutter run -d windows` that causes the app to silently load a stale manual
/// Cargo artifact instead of the fresh library compiled by cargokit next to
/// `handwrite_app.exe`.
String? resolveBundledRustLibraryPath({
  String? resolvedExecutable,
  bool? isWindows,
  bool? isLinux,
  bool Function(String path)? fileExists,
}) {
  if (kIsWeb) return null;

  final exePath = resolvedExecutable ?? Platform.resolvedExecutable;
  if (exePath.isEmpty) return null;

  final exeDir = p.dirname(exePath);
  final exists = fileExists ?? (String path) => File(path).existsSync();
  final windows = isWindows ?? Platform.isWindows;
  final linux = isLinux ?? Platform.isLinux;

  final List<String> candidates;
  if (windows) {
    candidates = <String>[
      p.join(exeDir, 'handwrite_core.dll'),
    ];
  } else if (linux) {
    candidates = <String>[
      p.join(exeDir, 'lib', 'libhandwrite_core.so'),
      p.join(exeDir, 'libhandwrite_core.so'),
    ];
  } else {
    return null;
  }

  for (final candidate in candidates) {
    if (exists(candidate)) {
      return candidate;
    }
  }
  return null;
}

/// Opens the bundled desktop `handwrite_core` library when present, or returns
/// `null` so `RustLib.init()` uses its standard platform loader on mobile/web.
ExternalLibrary? loadBundledRustLibrary() {
  final bundledPath = resolveBundledRustLibraryPath();
  if (bundledPath == null) return null;
  return ExternalLibrary.open(bundledPath);
}
