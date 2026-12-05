// A translated copy of an EPUB, made from its bytes and a map of
// translations: pure work, the same on devices and the web (the web's
// package for the e-ink reader, lib/services/sync/eink_package.dart).
// Saving one from the library is translated_epub.dart.

// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:archive/archive.dart';
import 'package:html/parser.dart' as html_parser;

// Project imports:
import 'package:openlib/services/epub_package.dart';
import 'package:openlib/services/translation/paragraph_text.dart';
import 'package:openlib/services/translation/translation_cache.dart';

class TranslatedEpub {
  const TranslatedEpub(this.bytes, this.translated, this.total);

  final Uint8List bytes;

  /// Paragraphs replaced by a translation, and paragraphs with text.
  final int translated;
  final int total;
}

String _escape(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

/// Horizontal, left to right: a Japanese book is often set vertically.
const _horizontalCss = '<style type="text/css">html, body { '
    'writing-mode: horizontal-tb !important; '
    '-webkit-writing-mode: horizontal-tb !important; '
    '-epub-writing-mode: horizontal-tb !important; }</style>';

/// [xhtml] with each reader paragraph that [translations] (by
/// [TranslationCache.keyFor] of its text) has replaced; counts in
/// [counts] (translated, total).
String translateXhtml(String xhtml, Map<String, String> translations,
    String languageCode, List<int> counts) {
  // The parser's offsets count a CRLF as one character: line ends are
  // made LF first.
  final source = expandSelfClosingTags(
      xhtml.replaceAll('\r\n', '\n').replaceAll('\r', '\n'));
  final doc = html_parser.parse(source, generateSpans: true);
  final body = doc.body;
  if (body == null) return xhtml;
  final edits = <(int, int, String)>[];
  for (final el in body.querySelectorAll(readerParagraphBlocks)) {
    if (el.querySelector(readerParagraphBlocks) != null) continue;
    if (containsImage(el)) continue;
    final text = paragraphText(el);
    if (text.isEmpty || !shouldTranslate(text)) continue;
    counts[1]++;
    final translation = translations[TranslationCache.keyFor(text)];
    final open = el.sourceSpan;
    final close = el.endSourceSpan;
    if (translation == null || open == null || close == null) continue;
    final start = open.end.offset;
    final end = close.start.offset;
    if (start > end) continue;
    edits.add((
      start,
      end,
      _escape(translation.trim()).replaceAll('\n', '<br/>'),
    ));
    counts[0]++;
  }
  var out = source;
  // From the end, so earlier offsets stay right.
  edits.sort((a, b) => b.$1.compareTo(a.$1));
  for (final (start, end, text) in edits) {
    out = out.replaceRange(start, end, text);
  }
  // The document's language, and horizontal writing.
  out = out.replaceFirstMapped(
      RegExp(r'<html\b[^>]*>', caseSensitive: false),
      (m) => m.group(0)!.replaceAllMapped(RegExp(r'(\b(?:xml:)?lang=)"[^"]*"'),
          (l) => '${l.group(1)}"$languageCode"'));
  final head = RegExp(r'</head>', caseSensitive: false).firstMatch(out);
  if (head != null) {
    out = out.replaceRange(head.start, head.start, _horizontalCss);
  }
  return out;
}

/// The package document set for the translation: its language, left to
/// right, horizontal, and [titleSuffix] after the title.
String translateOpf(String opf, String languageCode, String titleSuffix) {
  var out = opf.replaceAllMapped(
      RegExp(r'(<dc:language\b[^>]*>)[^<]*(</dc:language>)'),
      (m) => '${m.group(1)}$languageCode${m.group(2)}');
  out = out.replaceAll(RegExp(r'page-progression-direction="rtl"'),
      'page-progression-direction="ltr"');
  out = out.replaceAllMapped(
      RegExp(r'(<meta\b[^>]*name="primary-writing-mode"[^>]*content=")[^"]*'),
      (m) => '${m.group(1)}horizontal-lr');
  if (titleSuffix.isNotEmpty) {
    out = out.replaceFirstMapped(
        RegExp(r'(<dc:title\b[^>]*>)([^<]*)(</dc:title>)'),
        (m) =>
            '${m.group(1)}${m.group(2)}${_escape(titleSuffix)}${m.group(3)}');
  }
  return out;
}

/// The translated copy of the EPUB in [bytes]; null when it is not an
/// EPUB this can read.
TranslatedEpub? buildTranslatedEpub(
  Uint8List bytes,
  Map<String, String> translations, {
  required String languageCode,
  String titleSuffix = '',
}) {
  final book = EpubPackage.open(bytes);
  if (book == null) return null;
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    return null;
  }
  final spine = book.spine.toSet();
  final counts = [0, 0];
  final out = Archive();
  // The mimetype first and stored, as the format asks.
  out.add(ArchiveFile.bytes('mimetype', ascii.encode('application/epub+zip'))
    ..compression = CompressionType.none);
  for (final f in zip.files) {
    if (!f.isFile || f.name == 'mimetype') continue;
    List<int> data = f.content;
    if (spine.contains(f.name)) {
      final text = const Utf8Codec(allowMalformed: true).decode(data);
      data =
          utf8.encode(translateXhtml(text, translations, languageCode, counts));
    } else if (f.name == book.opfPath) {
      data = utf8.encode(translateOpf(
          const Utf8Codec(allowMalformed: true).decode(data),
          languageCode,
          titleSuffix));
    }
    out.add(ArchiveFile.bytes(f.name, data));
  }
  return TranslatedEpub(ZipEncoder().encodeBytes(out), counts[0], counts[1]);
}
