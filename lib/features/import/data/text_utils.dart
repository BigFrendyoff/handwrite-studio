final RegExp _whitespaceRe = RegExp(r'\s+');
final RegExp _numberedListRe = RegExp(r'^(\d+)([.)])\s+(.*)$');
final RegExp _bulletListRe = RegExp(r'^[-*•▪◦‣]\s+(.*)$');
final RegExp _markdownLinkRe = RegExp(r'\[([^\]]+)\]\([^)]+\)');
final RegExp _markdownBoldRe = RegExp(r'(\*\*|__)(.+?)\1');
final RegExp _markdownInlineCodeRe = RegExp(r'`([^`]+)`');
final RegExp _horizontalRuleRe = RegExp(r'^([-*_])(?:\s*\1){2,}$');

/// Collapses runs of whitespace (including NBSP) into single ASCII spaces and trims.
String normalizeWhitespace(String input) {
  return input
      .replaceAll('\u00A0', ' ')
      .replaceAll('\u00AD', '')
      .replaceAll(_whitespaceRe, ' ')
      .trim();
}

/// Returns `true` if [line] represents a bullet or numbered list item.
bool isListItemLine(String line) {
  return _bulletListRe.hasMatch(line) || _numberedListRe.hasMatch(line);
}

/// Normalizes bullet prefixes (`• `, `* `, `▪ `) to `- ` while keeping numbered items intact.
String normalizeListItemPrefix(String line) {
  final bulletMatch = _bulletListRe.firstMatch(line);
  if (bulletMatch != null) {
    final rest = normalizeWhitespace(bulletMatch.group(1) ?? '');
    return rest.isEmpty ? '' : '- $rest';
  }
  final numMatch = _numberedListRe.firstMatch(line);
  if (numMatch != null) {
    final digits = numMatch.group(1)!;
    final sep = numMatch.group(2)!;
    final rest = normalizeWhitespace(numMatch.group(3) ?? '');
    return rest.isEmpty ? '' : '$digits$sep $rest';
  }
  return normalizeWhitespace(line);
}

/// Returns `true` if [trimmedLine] is a Markdown horizontal rule (`---`, `***`, `___`).
bool isHorizontalRule(String trimmedLine) {
  return _horizontalRuleRe.hasMatch(trimmedLine);
}

/// Strips basic inline Markdown markers (`**bold**`, `__bold__`, `` `code` ``, `[text](url)`)
/// while preserving Cyrillic, numbers, and punctuation intact.
String stripInlineMarkdown(String input) {
  var result = input;
  result = result.replaceAllMapped(
    _markdownLinkRe,
    (match) => match.group(1) ?? '',
  );
  result = result.replaceAllMapped(
    _markdownBoldRe,
    (match) => match.group(2) ?? '',
  );
  result = result.replaceAllMapped(
    _markdownInlineCodeRe,
    (match) => match.group(1) ?? '',
  );
  return normalizeWhitespace(result);
}

/// Extracts a clean document title from a file path or filename.
String titleFromFileName(
  String fileName, {
  String fallbackTitle = '',
}) {
  final normalized = fileName.replaceAll('\\', '/');
  final base = normalized.split('/').last;
  final dot = base.lastIndexOf('.');
  final stem = dot > 0 ? base.substring(0, dot) : base;
  final clean = normalizeWhitespace(stem.replaceAll('_', ' '));
  return clean.isEmpty ? fallbackTitle : clean;
}
