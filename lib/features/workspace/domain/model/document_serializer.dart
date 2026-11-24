import 'package:handwrite_app/features/import/data/parsers/md_parser.dart';
import 'package:handwrite_app/features/workspace/domain/model/workspace_presets.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';
import 'package:handwrite_app/src/rust/model.dart';

/// Converts a [DocumentModel] back to clean editable Markdown text.
String documentModelToMarkdown(DocumentModel document) {
  final buffer = StringBuffer();
  for (var i = 0; i < document.blocks.length; i++) {
    final block = document.blocks[i];
    if (i > 0) {
      buffer.writeln();
    }
    if (block.level >= 1 && block.level <= 4) {
      buffer.writeln('${'#' * block.level} ${block.text}');
    } else if (block.isListItem) {
      final text = block.text.trim();
      final hasPrefix =
          text.startsWith('- ') || RegExp(r'^\d+[.)]\s+').hasMatch(text);
      buffer.writeln(hasPrefix ? text : '- $text');
    } else {
      buffer.writeln(block.text);
    }
  }
  return buffer.toString().trimRight();
}

/// Parses quick-edited Markdown text into a [DocumentModel] with an explicit [title].
DocumentModel markdownToDocumentModel(
  String markdown, {
  required String title,
  required String fallbackTitle,
  bool skipItalicSourceNotes = true,
}) {
  final cleanTitle = title.trim().isEmpty ? fallbackTitle : title.trim();
  final parsed = parseMarkdownString(
    markdown,
    fallbackTitle: cleanTitle,
    skipItalicSourceNotes: skipItalicSourceNotes,
  );
  return DocumentModel(
    title: cleanTitle,
    blocks: parsed.document.blocks,
  );
}

/// Parses [markdown] into a [DocumentModel] while preserving manual per-block
/// X/Y offsets from [previousDocument] whenever the block count matches.
DocumentModel updateDocumentFromMarkdownPreservingOffsets({
  required String markdown,
  required String title,
  required String fallbackTitle,
  required bool skipItalicSourceNotes,
  DocumentModel? previousDocument,
}) {
  final parsed = markdownToDocumentModel(
    markdown,
    title: title,
    fallbackTitle: fallbackTitle,
    skipItalicSourceNotes: skipItalicSourceNotes,
  );
  final prevBlocks = previousDocument?.blocks;
  if (prevBlocks == null || prevBlocks.length != parsed.blocks.length) {
    return parsed;
  }

  final nextBlocks = List<DocumentBlock>.generate(
    parsed.blocks.length,
    (index) {
      final prev = prevBlocks[index];
      return parsed.blocks[index].copyWith(
        offsetXPt: prev.offsetXPt,
        offsetYPt: prev.offsetYPt,
      );
    },
    growable: false,
  );
  return DocumentModel(title: parsed.title, blocks: nextBlocks);
}

/// Builds the localized demo [DocumentModel] for instant preview testing.
DocumentModel buildSampleDocument(AppLocalizations l10n) {
  return parseMarkdownString(
    l10n.sampleDocumentMarkdown,
    fallbackTitle: l10n.sampleDocumentTitle,
  ).document;
}
