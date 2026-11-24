import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:handwrite_app/features/import/data/text_utils.dart';
import 'package:handwrite_app/features/import/domain/model/import_exceptions.dart';
import 'package:handwrite_app/shared/domain/app_errors.dart';
import 'package:handwrite_app/src/rust/model.dart';
import 'package:xml/xml.dart';

final RegExp _headingStyleNameRe = RegExp(
  r'^(?:heading|заголовок)\s*([1-6])$',
  caseSensitive: false,
);
final RegExp _headingStyleIdRe = RegExp(
  r'^heading([1-6])$',
  caseSensitive: false,
);
final RegExp _alreadyNumberedRe = RegExp(r'^\d+[.)]\s+');

/// Parses a `.docx` archive into a structured [DocumentModel], preserving
/// heading levels (`1..4`), bullet lists, and numbered lists.
DocumentModel parseDocxBytes(
  Uint8List bytes, {
  required String fallbackTitle,
}) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (error) {
    throw CorruptedDocumentException(
      const AppError.docxUnpackFailed(),
      cause: error,
    );
  }

  final documentXml = _readXmlEntry(archive, 'word/document.xml');
  if (documentXml == null) {
    throw const CorruptedDocumentException(
      AppError.docxMissingDocumentXml(),
    );
  }

  final stylesXml = _readXmlEntry(archive, 'word/styles.xml');
  final numberingXml = _readXmlEntry(archive, 'word/numbering.xml');

  final styleHeadingLevels = _parseStyleHeadingLevels(stylesXml);
  final numberingMap = _parseNumberingDefinitions(numberingXml);

  final body = _findFirstChildByLocalName(documentXml.rootElement, 'body');
  if (body == null) {
    throw const CorruptedDocumentException(AppError.docxMissingBody());
  }

  final paragraphs = _collectBodyParagraphs(body);
  final blocks = <DocumentBlock>[];
  final counters = <String, int>{};
  String? firstH1Title;

  for (final paragraph in paragraphs) {
    final rawText = _extractParagraphText(paragraph);
    final text = normalizeWhitespace(rawText);
    if (text.isEmpty) {
      continue;
    }

    final pPr = _findFirstChildByLocalName(paragraph, 'pPr');
    final headingLevel = _resolveHeadingLevel(pPr, styleHeadingLevels);
    if (headingLevel != null) {
      if (headingLevel == 1 && firstH1Title == null) {
        firstH1Title = text;
      }
      blocks.add(
        DocumentBlock(
          text: text,
          level: headingLevel,
          isListItem: false,
          offsetXPt: 0.0,
          offsetYPt: 0.0,
        ),
      );
      continue;
    }

    final numPr = pPr == null
        ? null
        : _findFirstChildByLocalName(pPr, 'numPr');
    if (numPr != null) {
      final numId = _readValAttribute(
        _findFirstChildByLocalName(numPr, 'numId'),
      );
      final ilvlStr = _readValAttribute(
        _findFirstChildByLocalName(numPr, 'ilvl'),
      );
      final ilvl = int.tryParse(ilvlStr ?? '0') ?? 0;

      if (numId != null && numId != '0') {
        final formatted = _formatListParagraph(
          text: text,
          numId: numId,
          ilvl: ilvl,
          numberingMap: numberingMap,
          counters: counters,
        );
        blocks.add(
          DocumentBlock(
            text: formatted,
            level: 0,
            isListItem: true,
            offsetXPt: 0.0,
            offsetYPt: 0.0,
          ),
        );
        continue;
      }
    }

    if (isListItemLine(text)) {
      blocks.add(
        DocumentBlock(
          text: normalizeListItemPrefix(text),
          level: 0,
          isListItem: true,
          offsetXPt: 0.0,
          offsetYPt: 0.0,
        ),
      );
      continue;
    }

    blocks.add(
      DocumentBlock(
        text: text,
        level: 0,
        isListItem: false,
        offsetXPt: 0.0,
        offsetYPt: 0.0,
      ),
    );
  }

  final title = firstH1Title ?? fallbackTitle.trim();

  return DocumentModel(
    title: title,
    blocks: blocks,
  );
}

XmlDocument? _readXmlEntry(Archive archive, String targetPath) {
  final lowerTarget = targetPath.toLowerCase();
  for (final file in archive.files) {
    if (!file.isFile) continue;
    final normalizedName = file.name.replaceAll('\\', '/').toLowerCase();
    if (normalizedName == lowerTarget) {
      try {
        final rawBytes = file.content as List<int>;
        final xmlText = utf8.decode(rawBytes, allowMalformed: true);
        return XmlDocument.parse(xmlText);
      } catch (error) {
        throw CorruptedDocumentException(
          AppError.docxInvalidXml(entryPath: targetPath),
          cause: error,
        );
      }
    }
  }
  return null;
}

List<XmlElement> _collectBodyParagraphs(XmlElement body) {
  final result = <XmlElement>[];

  void walk(XmlElement element) {
    for (final child in element.childElements) {
      final local = child.localName;
      if (local == 'p') {
        result.add(child);
      } else if (local == 'tbl' ||
          local == 'tr' ||
          local == 'tc' ||
          local == 'sdt' ||
          local == 'sdtContent') {
        walk(child);
      }
    }
  }

  walk(body);
  return result;
}

String _extractParagraphText(XmlElement paragraph) {
  final buffer = StringBuffer();

  void collect(XmlElement element) {
    for (final child in element.childElements) {
      switch (child.localName) {
        case 't':
          buffer.write(child.innerText);
        case 'tab':
          buffer.write(' ');
        case 'br':
        case 'cr':
          buffer.write(' ');
        case 'noBreakHyphen':
          buffer.write('-');
        case 'r':
        case 'hyperlink':
        case 'ins':
        case 'smartTag':
        case 'sdt':
        case 'sdtContent':
          collect(child);
        default:
          break;
      }
    }
  }

  collect(paragraph);
  return buffer.toString();
}

Map<String, int> _parseStyleHeadingLevels(XmlDocument? stylesXml) {
  if (stylesXml == null) return const <String, int>{};

  final directLevels = <String, int>{};
  final basedOn = <String, String>{};

  for (final style in stylesXml.rootElement.childElements) {
    if (style.localName != 'style') continue;
    final styleId = _readAttributeByLocalName(style, 'styleId');
    if (styleId == null || styleId.isEmpty) continue;

    final basedOnEl = _findFirstChildByLocalName(style, 'basedOn');
    final parentId = _readValAttribute(basedOnEl);
    if (parentId != null && parentId.isNotEmpty) {
      basedOn[styleId] = parentId;
    }

    final pPr = _findFirstChildByLocalName(style, 'pPr');
    final outlineLvlEl = pPr == null
        ? null
        : _findFirstChildByLocalName(pPr, 'outlineLvl');
    final outlineVal = int.tryParse(_readValAttribute(outlineLvlEl) ?? '');
    if (outlineVal != null && outlineVal >= 0 && outlineVal <= 8) {
      directLevels[styleId] = (outlineVal + 1).clamp(1, 4);
      continue;
    }

    final nameEl = _findFirstChildByLocalName(style, 'name');
    final nameVal = _readValAttribute(nameEl) ?? '';
    final inferred =
        _inferHeadingLevelFromName(nameVal) ??
        _inferHeadingLevelFromName(styleId);
    if (inferred != null) {
      directLevels[styleId] = inferred;
    }
  }

  final resolved = <String, int>{...directLevels};
  for (final styleId in basedOn.keys) {
    if (resolved.containsKey(styleId)) continue;
    var cursor = basedOn[styleId];
    final visited = <String>{styleId};
    while (cursor != null && visited.add(cursor)) {
      final level = directLevels[cursor];
      if (level != null) {
        resolved[styleId] = level;
        break;
      }
      cursor = basedOn[cursor];
    }
  }
  return resolved;
}

int? _inferHeadingLevelFromName(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final lower = trimmed.toLowerCase();
  if (lower == 'title' || lower == 'название') return 1;
  if (lower == 'subtitle' || lower == 'подзаголовок') return 2;

  final nameMatch = _headingStyleNameRe.firstMatch(trimmed);
  if (nameMatch != null) {
    return int.parse(nameMatch.group(1)!).clamp(1, 4);
  }
  final idMatch = _headingStyleIdRe.firstMatch(trimmed);
  if (idMatch != null) {
    return int.parse(idMatch.group(1)!).clamp(1, 4);
  }
  return null;
}

int? _resolveHeadingLevel(
  XmlElement? pPr,
  Map<String, int> styleHeadingLevels,
) {
  if (pPr == null) return null;

  final outlineLvlEl = _findFirstChildByLocalName(pPr, 'outlineLvl');
  final outlineVal = int.tryParse(_readValAttribute(outlineLvlEl) ?? '');
  if (outlineVal != null && outlineVal >= 0 && outlineVal <= 8) {
    return (outlineVal + 1).clamp(1, 4);
  }

  final pStyleEl = _findFirstChildByLocalName(pPr, 'pStyle');
  final styleId = _readValAttribute(pStyleEl);
  if (styleId == null || styleId.isEmpty) return null;
  return styleHeadingLevels[styleId] ?? _inferHeadingLevelFromName(styleId);
}

class _NumberingLevelDef {
  const _NumberingLevelDef({
    required this.isBullet,
    required this.start,
  });

  final bool isBullet;
  final int start;
}

Map<String, Map<int, _NumberingLevelDef>> _parseNumberingDefinitions(
  XmlDocument? numberingXml,
) {
  if (numberingXml == null) {
    return const <String, Map<int, _NumberingLevelDef>>{};
  }

  final abstractDefs = <String, Map<int, _NumberingLevelDef>>{};
  final numToAbstract = <String, String>{};

  for (final child in numberingXml.rootElement.childElements) {
    if (child.localName == 'abstractNum') {
      final absId = _readAttributeByLocalName(child, 'abstractNumId');
      if (absId == null) continue;
      final levels = <int, _NumberingLevelDef>{};
      for (final lvl in child.childElements) {
        if (lvl.localName != 'lvl') continue;
        final ilvl = int.tryParse(
          _readAttributeByLocalName(lvl, 'ilvl') ?? '',
        );
        if (ilvl == null) continue;
        final numFmt =
            _readValAttribute(_findFirstChildByLocalName(lvl, 'numFmt')) ??
            'bullet';
        final start =
            int.tryParse(
              _readValAttribute(_findFirstChildByLocalName(lvl, 'start')) ??
                  '1',
            ) ??
            1;
        levels[ilvl] = _NumberingLevelDef(
          isBullet:
              numFmt.toLowerCase() == 'bullet' ||
              numFmt.toLowerCase() == 'none',
          start: start,
        );
      }
      abstractDefs[absId] = levels;
    } else if (child.localName == 'num') {
      final numId = _readAttributeByLocalName(child, 'numId');
      final absRef = _readValAttribute(
        _findFirstChildByLocalName(child, 'abstractNumId'),
      );
      if (numId != null && absRef != null) {
        numToAbstract[numId] = absRef;
      }
    }
  }

  final resolved = <String, Map<int, _NumberingLevelDef>>{};
  for (final entry in numToAbstract.entries) {
    final levels = abstractDefs[entry.value];
    if (levels != null) {
      resolved[entry.key] = levels;
    }
  }
  return resolved;
}

String _formatListParagraph({
  required String text,
  required String numId,
  required int ilvl,
  required Map<String, Map<int, _NumberingLevelDef>> numberingMap,
  required Map<String, int> counters,
}) {
  final levelDef = numberingMap[numId]?[ilvl];
  final isBullet = levelDef?.isBullet ?? true;

  if (isBullet) {
    if (isListItemLine(text)) {
      return normalizeListItemPrefix(text);
    }
    return '- $text';
  }

  final keysToRemove = <String>[];
  for (final key in counters.keys) {
    if (key.startsWith('$numId:')) {
      final level = int.tryParse(key.substring(numId.length + 1));
      if (level != null && level > ilvl) {
        keysToRemove.add(key);
      }
    }
  }
  for (final key in keysToRemove) {
    counters.remove(key);
  }

  final counterKey = '$numId:$ilvl';
  final nextValue = counters.containsKey(counterKey)
      ? counters[counterKey]! + 1
      : (levelDef?.start ?? 1);
  counters[counterKey] = nextValue;

  if (_alreadyNumberedRe.hasMatch(text)) {
    return text;
  }
  return '$nextValue. $text';
}

XmlElement? _findFirstChildByLocalName(XmlElement parent, String localName) {
  for (final child in parent.childElements) {
    if (child.localName == localName) {
      return child;
    }
  }
  return null;
}

String? _readValAttribute(XmlElement? element) {
  if (element == null) return null;
  return _readAttributeByLocalName(element, 'val');
}

String? _readAttributeByLocalName(XmlElement element, String localName) {
  for (final attr in element.attributes) {
    if (attr.localName == localName) {
      return attr.value;
    }
  }
  return null;
}
