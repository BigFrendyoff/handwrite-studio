import 'package:handwrite_app/shared/domain/app_errors.dart';

/// Base exception for all document import errors.
class DocumentImportException implements Exception {
  const DocumentImportException({
    required this.appError,
    required this.code,
    this.cause,
  });

  final AppError appError;
  final String code;
  final Object? cause;

  @override
  String toString() => 'DocumentImportException($code): $appError';
}

/// Thrown when a PDF contains pages without an extractable text layer (scanned / image-only PDF).
class ScannedPdfUnsupportedException extends DocumentImportException {
  ScannedPdfUnsupportedException({
    required this.pageCount,
  }) : super(
         appError: AppError.scannedPdf(pageCount: pageCount),
         code: 'ScannedPdfUnsupported',
       );

  final int pageCount;
}

/// Thrown when the file extension or format is not one of `txt`, `md`, `docx`, `pdf`.
class UnsupportedDocumentFormatException extends DocumentImportException {
  UnsupportedDocumentFormatException(this.extensionOrName)
    : super(
        appError: AppError.unsupportedDocumentFormat(format: extensionOrName),
        code: 'UnsupportedDocumentFormat',
      );

  final String extensionOrName;
}

/// Thrown when an input file is malformed or cannot be decoded.
class CorruptedDocumentException extends DocumentImportException {
  const CorruptedDocumentException(
    AppError appError, {
    super.cause,
  }) : super(appError: appError, code: 'CorruptedDocument');
}
