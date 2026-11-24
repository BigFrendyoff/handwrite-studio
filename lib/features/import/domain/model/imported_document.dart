import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/src/rust/model.dart';

part 'imported_document.freezed.dart';

/// Supported input file formats for document import.
enum DocumentSourceFormat { txt, md, docx, pdf }

/// Options controlling how source documents are parsed.
@freezed
abstract class DocumentImportOptions with _$DocumentImportOptions {
  const factory DocumentImportOptions({
    @Default(true) bool skipItalicSourceNotes,
    String? fallbackTitle,
  }) = _DocumentImportOptions;
}

/// Imported document along with metadata useful for UI display and diagnostics.
@freezed
abstract class ImportedDocument with _$ImportedDocument {
  const factory ImportedDocument({
    required DocumentModel document,
    required DocumentSourceFormat format,
    required String detectedEncoding,
    String? sourcePath,
    int? sourcePageCount,
    @Default(0) int skippedItalicNotes,
    @Default(<String>[]) List<String> warnings,
  }) = _ImportedDocument;
}

/// Result returned by Markdown parsing.
@freezed
abstract class ParsedMarkdownResult with _$ParsedMarkdownResult {
  const factory ParsedMarkdownResult({
    required DocumentModel document,
    required String encoding,
    required int skippedItalicNotes,
  }) = _ParsedMarkdownResult;
}

/// Result returned by PDF parsing.
@freezed
abstract class ParsedPdfResult with _$ParsedPdfResult {
  const factory ParsedPdfResult({
    required DocumentModel document,
    required int pageCount,
  }) = _ParsedPdfResult;
}

/// Result returned by plain-text parsing.
@freezed
abstract class ParsedTxtResult with _$ParsedTxtResult {
  const factory ParsedTxtResult({
    required DocumentModel document,
    required String encoding,
  }) = _ParsedTxtResult;
}
