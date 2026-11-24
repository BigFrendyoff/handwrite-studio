import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:handwrite_app/features/import/data/cp1251_decoder.dart';
import 'package:handwrite_app/features/import/data/document_importer.dart';
import 'package:handwrite_app/features/import/domain/model/import_exceptions.dart';
import 'package:handwrite_app/features/import/domain/model/imported_document.dart';

/// Builds a minimal valid 1-page PDF document with no text layer (simulating a scan).
Uint8List _buildBlankSinglePagePdf() {
  final buffer = StringBuffer();
  final offsets = <int>[];

  void writeObj(int id, String body) {
    offsets.add(buffer.length);
    buffer.write('$id 0 obj\n$body\nendobj\n');
  }

  buffer.write('%PDF-1.4\n');
  writeObj(1, '<< /Type /Catalog /Pages 2 0 R >>');
  writeObj(2, '<< /Type /Pages /Kids [3 0 R] /Count 1 >>');
  writeObj(
    3,
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 600 800] /Contents 4 0 R >>',
  );
  writeObj(4, '<< /Length 0 >>\nstream\n\nendstream');

  final xrefOffset = buffer.length;
  buffer.write('xref\n0 ${offsets.length + 1}\n');
  buffer.write('0000000000 65535 f \n');
  for (final off in offsets) {
    buffer.write('${off.toString().padLeft(10, '0')} 00000 n \n');
  }
  buffer.write(
    'trailer\n<< /Size ${offsets.length + 1} /Root 1 0 R >>\n'
    'startxref\n$xrefOffset\n%%EOF\n',
  );
  return Uint8List.fromList(ascii.encode(buffer.toString()));
}

void main() {
  const importer = DocumentImporter();

  group('DocumentImporter — TXT', () {
    test('parses sample.txt UTF-8 fixture with Cyrillic, Ё/ё and lists', () async {
      final result = await importer.importFile('test_fixtures/sample.txt');

      expect(result.format, DocumentSourceFormat.txt);
      expect(result.detectedEncoding, 'utf-8');
      expect(result.document.blocks, isNotEmpty);

      final texts = result.document.blocks.map((b) => b.text).toList();
      expect(
        texts.any((t) => t.contains('Болезни органов пищеварения')),
        isTrue,
      );
      expect(texts.any((t) => t.contains('отёк')), isTrue);
      expect(texts.any((t) => t.contains('Ёмкость желудка')), isTrue);

      final listItems =
          result.document.blocks.where((b) => b.isListItem).toList();
      expect(listItems.length, 6);
      expect(listItems[0].text, startsWith('- Тупая или жёсткая боль'));
      expect(listItems[2].text, startsWith('- Ёмкость желудка'));
      expect(listItems[3].text, startsWith('1. Сбор анамнеза'));
      expect(listItems[5].text, startsWith('3. Назначение лабораторных'));
    });

    test('auto-detects and decodes Windows-1251 TXT with Ё/ё and dashes', () async {
      const source =
          'Конспект №1 — Патология печени\r\n'
          '\r\n'
          'Жёлчный пузырь и отёк тканей: «проверка».\r\n'
          '- Первый пункт списка\r\n'
          '- Ёмкость органа\r\n'
          '1. Итоговый вывод\r\n';
      final cp1251Bytes = encodeCp1251(source);

      final result = await importer.importBytes(
        cp1251Bytes,
        fileName: 'legacy_cp1251.txt',
      );

      expect(result.format, DocumentSourceFormat.txt);
      expect(result.detectedEncoding, 'windows-1251');
      expect(
        result.document.blocks.first.text,
        'Конспект №1 — Патология печени',
      );
      expect(
        result.document.blocks[1].text,
        'Жёлчный пузырь и отёк тканей: «проверка».',
      );

      final listItems =
          result.document.blocks.where((b) => b.isListItem).toList();
      expect(listItems.length, 3);
      expect(listItems[1].text, '- Ёмкость органа');
      expect(listItems[2].text, '1. Итоговый вывод');
    });
  });

  group('DocumentImporter — Markdown', () {
    test('parses sample.md headings, lists, Ё/ё and skips italic notes', () async {
      final result = await importer.importFile('test_fixtures/sample.md');

      expect(result.format, DocumentSourceFormat.md);
      expect(result.detectedEncoding, 'utf-8');
      expect(result.skippedItalicNotes, 1);
      expect(
        result.document.title,
        'Болезни органов пищеварения: краткий конспект',
      );

      final blocks = result.document.blocks;
      expect(
        blocks.any((b) => b.text.contains('Источник:')),
        isFalse,
      );

      final headings = blocks.where((b) => b.level > 0).toList();
      expect(headings.length, 4);
      expect(headings[0].level, 1);
      expect(headings[0].text, 'Болезни органов пищеварения: краткий конспект');
      expect(headings[1].level, 2);
      expect(headings[1].text, 'Гастрит и особенности его течения');
      expect(headings[2].level, 3);
      expect(headings[2].text, 'Основные клинические признаки');
      expect(headings[3].level, 3);
      expect(headings[3].text, 'Порядок первичного осмотра');

      final listItems = blocks.where((b) => b.isListItem).toList();
      expect(listItems.length, 6);
      expect(listItems[2].text, contains('Ёмкость желудка'));
      expect(listItems[3].text, startsWith('1. Сбор анамнеза'));
    });

    test('preserves italic notes when skipItalicSourceNotes is false', () async {
      final result = await importer.importFile(
        'test_fixtures/sample.md',
        options: const DocumentImportOptions(skipItalicSourceNotes: false),
      );

      expect(result.skippedItalicNotes, 0);
      expect(
        result.document.blocks.any(
          (b) => b.text.contains('Источник: Учебное пособие'),
        ),
        isTrue,
      );
    });

    test('supports level 4 headings and strips inline Markdown markers', () async {
      final mdBytes = Uint8List.fromList(
        utf8.encode(
          '#### Подтема **важная**\n\n'
          '* Пункт со [ссылкой](https://example.com) и `кодом`\n',
        ),
      );
      final result = await importer.importBytes(
        mdBytes,
        fileName: 'extra.md',
      );

      expect(result.document.blocks.length, 2);
      expect(result.document.blocks[0].level, 4);
      expect(result.document.blocks[0].text, 'Подтема важная');
      expect(result.document.blocks[1].isListItem, isTrue);
      expect(result.document.blocks[1].text, '- Пункт со ссылкой и кодом');
    });
  });

  group('DocumentImporter — DOCX', () {
    test('parses sample.docx preserving headings, bullet and numbered lists', () async {
      final result = await importer.importFile('test_fixtures/sample.docx');

      expect(result.format, DocumentSourceFormat.docx);
      expect(
        result.document.title,
        'Болезни органов пищеварения: краткий конспект',
      );

      final blocks = result.document.blocks;
      final headings = blocks.where((b) => b.level > 0).toList();
      expect(headings.length, 4);
      expect(headings[0].level, 1);
      expect(headings[1].level, 2);
      expect(headings[2].level, 3);
      expect(headings[3].level, 3);

      final listItems = blocks.where((b) => b.isListItem).toList();
      expect(listItems.length, 6);
      expect(
        listItems[0].text,
        '- Тупая или жёсткая боль в эпигастральной области после еды.',
      );
      expect(
        listItems[2].text,
        '- Ёмкость желудка при выраженном спазме временно уменьшается.',
      );
      expect(listItems[3].text, startsWith('1. Сбор анамнеза'));
      expect(listItems[4].text, startsWith('2. Пальпация живота'));
      expect(listItems[5].text, startsWith('3. Назначение лабораторных'));
    });

    test('throws CorruptedDocumentException on invalid DOCX bytes', () async {
      await expectLater(
        () => importer.importBytes(
          Uint8List.fromList(utf8.encode('not a zip file')),
          fileName: 'broken.docx',
        ),
        throwsA(isA<CorruptedDocumentException>()),
      );
    });
  });

  group('DocumentImporter — PDF', () {
    test('extracts Cyrillic, Ё/ё and lists from sample.pdf via pdfrx', () async {
      final result = await importer.importFile('test_fixtures/sample.pdf');

      expect(result.format, DocumentSourceFormat.pdf);
      expect(result.sourcePageCount, 1);
      expect(result.document.blocks, isNotEmpty);

      final joined = result.document.blocks.map((b) => b.text).join('\n');
      expect(joined, contains('Болезни органов пищеварения'));
      expect(joined, contains('Гастрит'));
      expect(joined, contains('отёк'));
      expect(joined, contains('Ёмкость желудка'));
      expect(joined, contains('противопоказание'));

      final listItems =
          result.document.blocks.where((b) => b.isListItem).toList();
      expect(listItems.length, greaterThanOrEqualTo(3));
      expect(
        listItems.any((b) => b.text.startsWith('1. Сбор анамнеза')),
        isTrue,
      );
      expect(
        listItems.any((b) => b.text.startsWith('2. Пальпация живота')),
        isTrue,
      );
      expect(listItems.any((b) => b.text.startsWith('3. Назначение')), isTrue);
    });

    test('throws ScannedPdfUnsupportedException on image-only / empty-text PDF', () async {
      final blankPdf = _buildBlankSinglePagePdf();

      await expectLater(
        () => importer.importBytes(
          blankPdf,
          fileName: 'scanned_lecture.pdf',
        ),
        throwsA(
          isA<ScannedPdfUnsupportedException>()
              .having((e) => e.code, 'code', 'ScannedPdfUnsupported')
              .having((e) => e.pageCount, 'pageCount', 1),
        ),
      );
    });
  });

  group('DocumentImporter — format validation', () {
    test('throws UnsupportedDocumentFormatException for unknown extensions', () async {
      await expectLater(
        () => importer.importBytes(
          Uint8List.fromList(<int>[1, 2, 3]),
          fileName: 'notes.rtf',
        ),
        throwsA(isA<UnsupportedDocumentFormatException>()),
      );
    });
  });
}
