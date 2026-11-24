import 'dart:io';
import 'dart:typed_data';

import 'package:handwrite_app/features/import/data/parsers/docx_parser.dart';
import 'package:handwrite_app/features/import/data/parsers/md_parser.dart';
import 'package:handwrite_app/features/import/data/parsers/pdf_parser.dart';
import 'package:handwrite_app/features/import/data/parsers/txt_parser.dart';
import 'package:handwrite_app/features/import/data/text_utils.dart';
import 'package:handwrite_app/features/import/domain/model/import_exceptions.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_importer.g.dart';

@Riverpod(keepAlive: true)
DocumentImporter documentImporter(Ref ref) {
  return const DocumentImporter();
}

/// Imports `.txt`, `.md`, `.docx`, and text-based `.pdf` files into [ImportedDocument].
class DocumentImporter {
  const DocumentImporter();

  /// Supported file extensions (without leading dot).
  static const List<String> supportedExtensions = <String>[
    'txt',
    'md',
    'markdown',
    'docx',
    'pdf',
  ];

  /// Detects [DocumentSourceFormat] from a filename or path.
  static DocumentSourceFormat detectFormat(String fileNameOrPath) {
    final ext = p.extension(fileNameOrPath).replaceFirst('.', '').toLowerCase();
    switch (ext) {
      case 'txt':
        return DocumentSourceFormat.txt;
      case 'md':
      case 'markdown':
        return DocumentSourceFormat.md;
      case 'docx':
        return DocumentSourceFormat.docx;
      case 'pdf':
        return DocumentSourceFormat.pdf;
      default:
        throw UnsupportedDocumentFormatException(
          ext.isEmpty ? p.basename(fileNameOrPath) : '.$ext',
        );
    }
  }

  /// Imports a document from a file on disk.
  Future<ImportedDocument> importFile(
    String filePath, {
    DocumentImportOptions options = const DocumentImportOptions(),
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw CorruptedDocumentException(
        AppError.documentFileNotFound(filePath: filePath),
      );
    }
    final bytes = await file.readAsBytes();
    final imported = await importBytes(
      bytes,
      fileName: p.basename(filePath),
      options: options,
    );
    return imported.copyWith(sourcePath: filePath);
  }

  /// Imports a document from raw in-memory bytes and a [fileName] (used to determine format).
  Future<ImportedDocument> importBytes(
    Uint8List bytes, {
    required String fileName,
    DocumentSourceFormat? formatOverride,
    DocumentImportOptions options = const DocumentImportOptions(),
  }) async {
    final format = formatOverride ?? detectFormat(fileName);
    final fallbackTitle = options.fallbackTitle ?? titleFromFileName(fileName);

    switch (format) {
      case DocumentSourceFormat.txt:
        final parsed = parseTxtBytes(
          bytes,
          fallbackTitle: fallbackTitle,
        );
        return ImportedDocument(
          document: parsed.document,
          format: DocumentSourceFormat.txt,
          detectedEncoding: parsed.encoding,
        );

      case DocumentSourceFormat.md:
        final parsed = parseMarkdownBytes(
          bytes,
          fallbackTitle: fallbackTitle,
          skipItalicSourceNotes: options.skipItalicSourceNotes,
        );
        return ImportedDocument(
          document: parsed.document,
          format: DocumentSourceFormat.md,
          detectedEncoding: parsed.encoding,
          skippedItalicNotes: parsed.skippedItalicNotes,
        );

      case DocumentSourceFormat.docx:
        final doc = parseDocxBytes(
          bytes,
          fallbackTitle: fallbackTitle,
        );
        return ImportedDocument(
          document: doc,
          format: DocumentSourceFormat.docx,
          detectedEncoding: 'docx-xml',
        );

      case DocumentSourceFormat.pdf:
        final parsed = await parsePdfBytes(
          bytes,
          fallbackTitle: fallbackTitle,
          sourceName: 'memory:$fileName',
        );
        return ImportedDocument(
          document: parsed.document,
          format: DocumentSourceFormat.pdf,
          detectedEncoding: 'pdf',
          sourcePageCount: parsed.pageCount,
        );
    }
  }
}
