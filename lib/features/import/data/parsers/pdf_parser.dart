import 'dart:typed_data';

import 'package:handwrite_app/common/services/pdf_rasterizer_service.dart';
import 'package:handwrite_app/features/import/data/text_utils.dart';
import 'package:handwrite_app/features/import/domain/model/import_exceptions.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:pdfrx_engine/pdfrx_engine.dart';

final RegExp _alnumRe = RegExp(r'[\p{L}\p{N}]', unicode: true);
final RegExp _lowercaseStartRe = RegExp(r'^[a-zа-яё]', unicode: true);
final RegExp _sentenceEndRe = RegExp(r'[.!?;:]$');

class _VisualPdfLine {
  _VisualPdfLine({
    required this.text,
    required this.top,
    required this.bottom,
    required this.left,
    required this.height,
  });

  final String text;
  final double top;
  final double bottom;
  final double left;
  final double height;
}

/// Extracts structured blocks from a text-bearing PDF using `pdfrx` (PDFium).
///
/// Throws [ScannedPdfUnsupportedException] when the PDF has pages but contains
/// no usable text layer (scanned or image-only PDF).
Future<ParsedPdfResult> parsePdfBytes(
  Uint8List bytes, {
  required String fallbackTitle,
  String sourceName = 'memory:document.pdf',
}) async {
  await ensurePdfrxInitialized();

  final PdfDocument pdf;
  try {
    pdf = await PdfDocument.openData(
      bytes,
      sourceName: sourceName,
    );
  } catch (error) {
    throw CorruptedDocumentException(
      const AppError.pdfOpenFailed(),
      cause: error,
    );
  }

  try {
    final pageCount = pdf.pages.length;
    if (pageCount == 0) {
      throw const CorruptedDocumentException(AppError.pdfEmpty());
    }

    final pageLines = <List<_VisualPdfLine>>[];
    var totalAlnumChars = 0;

    for (final page in pdf.pages) {
      final structured = await page.loadStructuredText();
      final lines = _extractLinesFromPage(structured);
      if (lines.isEmpty) {
        final raw = await page.loadText();
        final rawText = raw?.fullText ?? '';
        for (final rawLine in rawText.split(RegExp(r'\r?\n'))) {
          final clean = normalizeWhitespace(rawLine);
          if (clean.isEmpty) continue;
          lines.add(
            _VisualPdfLine(
              text: clean,
              top: 0,
              bottom: 0,
              left: 0,
              height: 12.0,
            ),
          );
        }
      }

      for (final line in lines) {
        totalAlnumChars += _alnumRe.allMatches(line.text).length;
      }
      pageLines.add(lines);
    }

    if (totalAlnumChars < 3) {
      throw ScannedPdfUnsupportedException(pageCount: pageCount);
    }

    final medianHeight = _computeMedianLineHeight(pageLines);
    final blocks = _assembleBlocks(pageLines, medianHeight);
    if (blocks.isEmpty) {
      throw ScannedPdfUnsupportedException(pageCount: pageCount);
    }

    final firstH1 = blocks.where((b) => b.level == 1).firstOrNull?.text;
    final title = firstH1 ?? fallbackTitle.trim();

    return ParsedPdfResult(
      document: DocumentModel(
        title: title,
        blocks: blocks,
      ),
      pageCount: pageCount,
    );
  } finally {
    await pdf.dispose();
  }
}

List<_VisualPdfLine> _extractLinesFromPage(PdfPageText structured) {
  final fragments = structured.fragments
      .where((f) => normalizeWhitespace(f.text).isNotEmpty)
      .toList();
  if (fragments.isEmpty) return <_VisualPdfLine>[];

  final sorted = List<PdfPageTextFragment>.from(fragments)
    ..sort((a, b) {
      final midA = (a.bounds.top + a.bounds.bottom) * 0.5;
      final midB = (b.bounds.top + b.bounds.bottom) * 0.5;
      final dy = midB.compareTo(midA);
      if (dy != 0) return dy;
      return a.bounds.left.compareTo(b.bounds.left);
    });

  final groups = <List<PdfPageTextFragment>>[];
  final groupMids = <double>[];
  final groupHeights = <double>[];

  for (final frag in sorted) {
    final h = (frag.bounds.top - frag.bounds.bottom).abs().clamp(4.0, 200.0);
    final mid = (frag.bounds.top + frag.bounds.bottom) * 0.5;

    var matchedIndex = -1;
    for (var i = 0; i < groups.length; i++) {
      final tol = (groupHeights[i] > h ? groupHeights[i] : h) * 0.5;
      if ((mid - groupMids[i]).abs() <= tol) {
        matchedIndex = i;
        break;
      }
    }

    if (matchedIndex >= 0) {
      groups[matchedIndex].add(frag);
      final count = groups[matchedIndex].length;
      groupMids[matchedIndex] =
          ((groupMids[matchedIndex] * (count - 1)) + mid) / count;
      if (h > groupHeights[matchedIndex]) {
        groupHeights[matchedIndex] = h;
      }
    } else {
      groups.add(<PdfPageTextFragment>[frag]);
      groupMids.add(mid);
      groupHeights.add(h);
    }
  }

  final lines = <_VisualPdfLine>[];
  for (final group in groups) {
    group.sort((a, b) => a.bounds.left.compareTo(b.bounds.left));
    final buffer = StringBuffer();
    var top = group.first.bounds.top;
    var bottom = group.first.bounds.bottom;
    final left = group.first.bounds.left;
    var maxHeight = 0.0;
    double? prevRight;

    for (final frag in group) {
      final fragText = frag.text.replaceAll(RegExp(r'[\r\n]+'), ' ');
      if (fragText.trim().isEmpty) continue;

      if (prevRight != null) {
        final gap = frag.bounds.left - prevRight;
        final h = (frag.bounds.top - frag.bounds.bottom).abs().clamp(
          4.0,
          200.0,
        );
        final needsSpace =
            gap > h * 0.15 &&
            buffer.isNotEmpty &&
            !buffer.toString().endsWith(' ') &&
            !fragText.startsWith(' ');
        if (needsSpace) {
          buffer.write(' ');
        }
      }
      buffer.write(fragText);
      prevRight = frag.bounds.right;
      if (frag.bounds.top > top) top = frag.bounds.top;
      if (frag.bounds.bottom < bottom) bottom = frag.bounds.bottom;
      final h = (frag.bounds.top - frag.bounds.bottom).abs();
      if (h > maxHeight) maxHeight = h;
    }

    final clean = normalizeWhitespace(buffer.toString());
    if (clean.isEmpty) continue;
    lines.add(
      _VisualPdfLine(
        text: clean,
        top: top,
        bottom: bottom,
        left: left,
        height: maxHeight > 0 ? maxHeight : 12.0,
      ),
    );
  }

  lines.sort((a, b) => b.top.compareTo(a.top));
  return lines;
}

double _computeMedianLineHeight(List<List<_VisualPdfLine>> pages) {
  final heights = <double>[];
  for (final page in pages) {
    for (final line in page) {
      if (line.height > 0) {
        heights.add(line.height);
      }
    }
  }
  if (heights.isEmpty) return 12.0;
  heights.sort();
  return heights[heights.length ~/ 2];
}

List<DocumentBlock> _assembleBlocks(
  List<List<_VisualPdfLine>> pages,
  double medianHeight,
) {
  final blocks = <DocumentBlock>[];

  for (final lines in pages) {
    String? currentText;
    var currentIsList = false;
    _VisualPdfLine? prevLine;

    void flush() {
      if (currentText == null) return;
      final cleaned = normalizeWhitespace(currentText!);
      if (cleaned.isNotEmpty) {
        blocks.add(
          DocumentBlock(
            text: currentIsList ? normalizeListItemPrefix(cleaned) : cleaned,
            level: 0,
            isListItem: currentIsList,
            offsetXPt: 0.0,
            offsetYPt: 0.0,
          ),
        );
      }
      currentText = null;
      currentIsList = false;
    }

    for (final line in lines) {
      final isTallHeading =
          line.height >= medianHeight * 1.25 &&
          line.text.length <= 120 &&
          !isListItemLine(line.text);

      if (isTallHeading) {
        flush();
        final level = line.height >= medianHeight * 1.5 ? 1 : 2;
        blocks.add(
          DocumentBlock(
            text: line.text,
            level: level,
            isListItem: false,
            offsetXPt: 0.0,
            offsetYPt: 0.0,
          ),
        );
        prevLine = line;
        continue;
      }

      if (isListItemLine(line.text)) {
        flush();
        currentText = normalizeListItemPrefix(line.text);
        currentIsList = true;
        prevLine = line;
        continue;
      }

      if (currentText != null && prevLine != null) {
        final verticalGap = prevLine.bottom - line.top;
        final isSmallGap =
            verticalGap >= -medianHeight * 0.5 &&
            verticalGap <= medianHeight * 1.25;
        final prevEndedSentence = _sentenceEndRe.hasMatch(currentText!.trim());
        final startsLowercase = _lowercaseStartRe.hasMatch(line.text);
        final prevHyphenated =
            currentText!.endsWith('-') &&
            !currentText!.endsWith(' -') &&
            startsLowercase;

        final shouldJoin =
            prevHyphenated ||
            (isSmallGap &&
                (!prevEndedSentence || startsLowercase) &&
                (!currentIsList || line.left >= prevLine.left - 2.0));

        if (shouldJoin) {
          if (prevHyphenated) {
            currentText =
                '${currentText!.substring(0, currentText!.length - 1)}${line.text}';
          } else {
            currentText = '$currentText ${line.text}';
          }
          prevLine = line;
          continue;
        }
      }

      flush();
      currentText = line.text;
      currentIsList = false;
      prevLine = line;
    }

    flush();
  }

  return blocks;
}
