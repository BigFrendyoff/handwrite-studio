import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'platform_file_service.freezed.dart';
part 'platform_file_service.g.dart';

/// A file selected by the user via system file picker or drag-and-drop.
@freezed
abstract class PickedPlatformFile with _$PickedPlatformFile {
  const factory PickedPlatformFile({
    required String name,
    String? path,
    Uint8List? bytes,
  }) = _PickedPlatformFile;
}

@Riverpod(keepAlive: true)
PlatformFileService platformFileService(Ref ref) {
  return const PlatformFileService();
}

/// Platform abstraction for file picking, directory selection, saving, sharing,
/// and revealing exported files in the OS file manager.
class PlatformFileService {
  const PlatformFileService();

  bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  bool get isWindows => !kIsWeb && Platform.isWindows;

  bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Picks a single file filtered by [allowedExtensions] (dot-less, e.g. `['txt', 'md']`).
  Future<PickedPlatformFile?> pickSingleFile({
    required String dialogTitle,
    required List<String> allowedExtensions,
  }) async {
    final picked = await FilePicker.pickFile(
      dialogTitle: dialogTitle,
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (picked == null) return null;

    final path = picked.path;
    if (path != null && path.isNotEmpty) {
      return PickedPlatformFile(name: picked.name, path: path);
    }

    final bytes = await picked.readAsBytes();
    return PickedPlatformFile(name: picked.name, bytes: bytes);
  }

  /// Lets the user choose an output directory on desktop (returns local path or `null`).
  Future<String?> pickExportDirectory({
    required String dialogTitle,
    String? initialDirectory,
  }) async {
    final uri = await FilePicker.pickDirectory(
      dialogTitle: dialogTitle,
      initialDirectory: initialDirectory,
    );
    if (uri == null) return null;
    if (uri.scheme == 'file') {
      return uri.toFilePath();
    }
    return null;
  }

  /// Resolves a sensible writable default export directory on the active platform.
  Future<String> resolveDefaultExportDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final folderName = isDesktop ? 'Handwrite Exports' : 'exports';
    final outDir = Directory(p.join(docs.path, folderName));
    if (!await outDir.exists()) {
      await outDir.create(recursive: true);
    }
    return outDir.path;
  }

  /// Saves an already exported local file through the system save dialog / Android SAF.
  Future<bool> saveExportedFileWithDialog(
    String localFilePath, {
    required String dialogTitle,
  }) async {
    final file = File(localFilePath);
    if (!await file.exists()) return false;
    final bytes = await file.readAsBytes();
    final fileName = p.basename(localFilePath);
    final savedUri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeTypeForPath(localFilePath),
      dialogTitle: dialogTitle,
    );
    return savedUri != null;
  }

  /// Shares one or more exported files via native share sheet (primarily Android).
  Future<void> shareFiles(
    List<String> filePaths, {
    String? subject,
    String? text,
  }) async {
    final existing = <XFile>[];
    for (final path in filePaths) {
      if (await File(path).exists()) {
        existing.add(XFile(path, mimeType: mimeTypeForPath(path)));
      }
    }
    if (existing.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(
        files: existing,
        subject: subject,
        text: text,
      ),
    );
  }

  /// Opens [directoryPath] in Windows Explorer when running on Windows.
  Future<void> openDirectoryInExplorer(String directoryPath) async {
    if (!isWindows) return;
    if (!await Directory(directoryPath).exists()) return;
    await Process.start(
      'explorer.exe',
      <String>[directoryPath],
      mode: ProcessStartMode.detached,
    );
  }

  /// Maps exported file extensions to MIME types for SAF / share intents.
  static String mimeTypeForPath(String filePath) {
    final ext = p.extension(filePath).replaceFirst('.', '').toLowerCase();
    switch (ext) {
      case 'pdf':
        return 'application/pdf';
      case 'zip':
        return 'application/zip';
      case 'sdocx':
      case 'hinote':
      default:
        return 'application/octet-stream';
    }
  }
}
