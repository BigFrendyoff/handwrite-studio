import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:handwrite_app/l10n/locales/app_localizations.dart';

part 'app_errors.freezed.dart';

/// Structured, localizable domain errors across the application.
///
/// Domain and data layers throw or emit typed [AppError] variants instead of
/// embedding hardcoded UI strings; presentation translates them via [localize].
@freezed
sealed class AppError with _$AppError implements Exception {
  const AppError._();

  const factory AppError.scannedPdf({required int pageCount}) =
      ScannedPdfAppError;

  const factory AppError.unsupportedDocumentFormat({
    required String format,
  }) = UnsupportedDocumentFormatAppError;

  const factory AppError.documentFileNotFound({
    required String filePath,
  }) = DocumentFileNotFoundAppError;

  const factory AppError.docxUnpackFailed() = DocxUnpackFailedAppError;

  const factory AppError.docxMissingDocumentXml() =
      DocxMissingDocumentXmlAppError;

  const factory AppError.docxMissingBody() = DocxMissingBodyAppError;

  const factory AppError.docxInvalidXml({required String entryPath}) =
      DocxInvalidXmlAppError;

  const factory AppError.pdfOpenFailed() = PdfOpenFailedAppError;

  const factory AppError.pdfEmpty() = PdfEmptyAppError;

  const factory AppError.unsupportedFontFormat({required String extension}) =
      UnsupportedFontFormatAppError;

  const factory AppError.emptyFontFile() = EmptyFontFileAppError;

  const factory AppError.unsupportedPaperFormat({required String extension}) =
      UnsupportedPaperFormatAppError;

  const factory AppError.emptyPaperFile() = EmptyPaperFileAppError;

  const factory AppError.invalidPaperImage() = InvalidPaperImageAppError;

  const factory AppError.cannotDeleteBuiltInPaper() =
      CannotDeleteBuiltInPaperAppError;

  const factory AppError.exportPrerequisitesMissing() =
      ExportPrerequisitesMissingAppError;

  const factory AppError.exportCancelled() = ExportCancelledAppError;

  const factory AppError.unexpected({required String details}) =
      UnexpectedAppError;

  /// Resolves a user-facing localized error message.
  String localize(AppLocalizations l10n) {
    return switch (this) {
      ScannedPdfAppError(:final pageCount) => l10n.errorScannedPdf(pageCount),
      UnsupportedDocumentFormatAppError(:final format) =>
        l10n.errorUnsupportedDocumentFormat(format),
      DocumentFileNotFoundAppError(:final filePath) =>
        l10n.errorDocumentFileNotFound(filePath),
      DocxUnpackFailedAppError() => l10n.errorDocxUnpackFailed,
      DocxMissingDocumentXmlAppError() => l10n.errorDocxMissingDocumentXml,
      DocxMissingBodyAppError() => l10n.errorDocxMissingBody,
      DocxInvalidXmlAppError(:final entryPath) =>
        l10n.errorDocxInvalidXml(entryPath),
      PdfOpenFailedAppError() => l10n.errorPdfOpenFailed,
      PdfEmptyAppError() => l10n.errorPdfEmpty,
      UnsupportedFontFormatAppError(:final extension) =>
        l10n.errorUnsupportedFontFormat(extension),
      EmptyFontFileAppError() => l10n.errorEmptyFontFile,
      UnsupportedPaperFormatAppError(:final extension) =>
        l10n.errorUnsupportedPaperFormat(extension),
      EmptyPaperFileAppError() => l10n.errorEmptyPaperFile,
      InvalidPaperImageAppError() => l10n.errorInvalidPaperImage,
      CannotDeleteBuiltInPaperAppError() => l10n.errorCannotDeleteBuiltInPaper,
      ExportPrerequisitesMissingAppError() =>
        l10n.errorExportPrerequisitesMissing,
      ExportCancelledAppError() => l10n.errorExportCancelled,
      UnexpectedAppError(:final details) => details,
    };
  }
}
