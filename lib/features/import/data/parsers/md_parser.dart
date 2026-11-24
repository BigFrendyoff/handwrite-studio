import 'dart:typed_data';

import 'package:handwrite_app/features/import/data/cp1251_decoder.dart';
import 'package:handwrite_app/features/import/data/text_utils.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/src/rust/model.dart';

final RegExp _headingRe = RegExp(r'^(#{1,6})\s+(.+)$');
final RegExp _italicWrapperRe = RegExp(r'^\*([^*]+)\*$');

/// Parses Markdown bytes (`UTF-8` or `Windows-1251`) into headings, paragraphs, and lists.
ParsedMarkdownResult parseMarkdownBytes(
  Uint8List bytes, {
  required String fallbackTitle,
  bool skipItalicSourceNotes = true,
}) {
  final decoded = decodeUtf8OrCp1251(bytes);
  final parsed = parseMarkdownString(
    decoded.text,
    fallbackTitle: fallbackTitle,
    skipItalicSourceNotes: skipItalicSourceNotes,
  );
  return ParsedMarkdownResult(
    document: parsed.document,
    encoding: decoded.encoding,
    skippedItalicNotes: parsed.skippedItalicNotes,
  );
}

/// Parses Markdown text into structured [DocumentBlock] items matching project conventions.
ParsedMarkdownResult parseMarkdownString(
  String markdown, {
  required String fallbackTitle,
  bool skipItalicSourceNotes = true,
}) {
  final normalized = markdown.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final lines = normalized.split('\n');
  final blocks = <DocumentBlock>[];
  var skippedItalicNotes = 0;
  String? firstH1Title;

  for (final rawLine in lines) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty || isHorizontalRule(trimmed)) {
      continue;
    }

    final isItalicSourceNote =
        trimmed.startsWith('*') &&
        !trimmed.startsWith('* ') &&
        !trimmed.startsWith('**');
    if (isItalicSourceNote) {
      if (skipItalicSourceNotes) {
        skippedItalicNotes++;
        continue;
      }
      final unwrapped =
          _italicWrapperRe.firstMatch(trimmed)?.group(1) ?? trimmed;
      final cleanNote = stripInlineMarkdown(unwrapped);
      if (cleanNote.isNotEmpty) {
        blocks.add(
          DocumentBlock(
            text: cleanNote,
            level: 0,
            isListItem: false,
            offsetXPt: 0.0,
            offsetYPt: 0.0,
          ),
        );
      }
      continue;
    }

    final headingMatch = _headingRe.firstMatch(trimmed);
    if (headingMatch != null) {
      final hashes = headingMatch.group(1)!.length;
      final level = hashes > 4 ? 4 : hashes;
      final headingText = stripInlineMarkdown(headingMatch.group(2)!);
      if (headingText.isNotEmpty) {
        if (level == 1 && firstH1Title == null) {
          firstH1Title = headingText;
        }
        blocks.add(
          DocumentBlock(
            text: headingText,
            level: level,
            isListItem: false,
            offsetXPt: 0.0,
            offsetYPt: 0.0,
          ),
        );
      }
      continue;
    }

    if (isListItemLine(trimmed)) {
      final normalizedList = normalizeListItemPrefix(trimmed);
      final cleaned = stripInlineMarkdown(normalizedList);
      if (cleaned.isNotEmpty) {
        blocks.add(
          DocumentBlock(
            text: cleaned,
            level: 0,
            isListItem: true,
            offsetXPt: 0.0,
            offsetYPt: 0.0,
          ),
        );
      }
      continue;
    }

    final cleaned = stripInlineMarkdown(trimmed);
    if (cleaned.isNotEmpty) {
      blocks.add(
        DocumentBlock(
          text: cleaned,
          level: 0,
          isListItem: false,
          offsetXPt: 0.0,
          offsetYPt: 0.0,
        ),
      );
    }
  }

  final title = firstH1Title ?? fallbackTitle.trim();

  return ParsedMarkdownResult(
    document: DocumentModel(
      title: title,
      blocks: blocks,
    ),
    encoding: 'utf-8',
    skippedItalicNotes: skippedItalicNotes,
  );
}
