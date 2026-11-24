import 'dart:io';

import 'package:handwrite_app/l10n/locales/app_localizations.dart';

final RegExp _invalidFilenameCharsRe = RegExp(r'[<>:"/\\|?*\x00-\x1F]');
final RegExp _multiWhitespaceRe = RegExp(r'\s+');
final RegExp _trailingDotsOrSpacesRe = RegExp(r'[. ]+$');

/// Sanitizes a document title into a safe cross-platform filename stem.
String sanitizeFileStem(
  String rawTitle, {
  String fallbackStem = 'document',
}) {
  final cleaned = rawTitle
      .replaceAll(_invalidFilenameCharsRe, ' ')
      .replaceAll(_multiWhitespaceRe, ' ')
      .trim()
      .replaceAll(_trailingDotsOrSpacesRe, '');
  return cleaned.isEmpty ? fallbackStem : cleaned;
}

/// Formats a local file size using localized byte / kilobyte / megabyte units.
String formatFileSize(String filePath, AppLocalizations l10n) {
  final file = File(filePath);
  if (!file.existsSync()) return filePath;
  final bytes = file.lengthSync();
  if (bytes < 1024) {
    return l10n.unitBytes(bytes);
  }
  if (bytes < 1024 * 1024) {
    return l10n.unitKilobytes((bytes / 1024).toStringAsFixed(1));
  }
  return l10n.unitMegabytes((bytes / (1024 * 1024)).toStringAsFixed(2));
}
