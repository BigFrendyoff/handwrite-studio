import 'dart:typed_data';

import 'package:handwrite_app/features/import/data/cp1251_decoder.dart';
import 'package:handwrite_app/features/import/data/text_utils.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/src/rust/model.dart';

/// Parses plain text (`UTF-8` or `Windows-1251`) into paragraphs and list items.
ParsedTxtResult parseTxtBytes(
  Uint8List bytes, {
  required String fallbackTitle,
}) {
  final decoded = decodeUtf8OrCp1251(bytes);
  final document = parseTxtString(
    decoded.text,
    fallbackTitle: fallbackTitle,
  );
  return ParsedTxtResult(
    document: document,
    encoding: decoded.encoding,
  );
}

/// Parses already-decoded plain text into structured [DocumentBlock] entries.
DocumentModel parseTxtString(
  String text, {
  required String fallbackTitle,
}) {
  final normalizedText = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final lines = normalizedText.split('\n');
  final blocks = <DocumentBlock>[];
  final paragraphBuffer = <String>[];

  void flushParagraph() {
    if (paragraphBuffer.isEmpty) return;
    final combined = normalizeWhitespace(paragraphBuffer.join(' '));
    paragraphBuffer.clear();
    if (combined.isNotEmpty) {
      blocks.add(
        DocumentBlock(
          text: combined,
          level: 0,
          isListItem: false,
          offsetXPt: 0.0,
          offsetYPt: 0.0,
        ),
      );
    }
  }

  for (final rawLine in lines) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty) {
      flushParagraph();
      continue;
    }

    if (isListItemLine(trimmed)) {
      flushParagraph();
      final listText = normalizeListItemPrefix(trimmed);
      if (listText.isNotEmpty) {
        blocks.add(
          DocumentBlock(
            text: listText,
            level: 0,
            isListItem: true,
            offsetXPt: 0.0,
            offsetYPt: 0.0,
          ),
        );
      }
      continue;
    }

    paragraphBuffer.add(trimmed);
  }

  flushParagraph();

  final title = fallbackTitle.trim().isNotEmpty
      ? fallbackTitle.trim()
      : (blocks.isNotEmpty ? blocks.first.text : '');

  return DocumentModel(
    title: title,
    blocks: blocks,
  );
}
