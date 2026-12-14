// One form for a series: each volume of the owner's series made its own
// glossary and kept its own guesses - エリフ 에리프 / 엘리프, 新条 신조 /
// 신지요, 言万 코토바 / 코토요로즈 / 고토바 (28 words in six volumes of one
// series). Now the series writes each word one way, and what was
// translated with the old form is written anew, its particles fitted.

// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Package imports:
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/series_glossary.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/services/translation/translation_qa.dart';
import 'package:openlib/services/translation/translation_repair.dart';

GlossaryEntry _e(String source, String target,
        {String? reading,
        bool edited = false,
        GlossaryKind kind = GlossaryKind.person}) =>
    GlossaryEntry(
        source: source,
        target: target,
        reading: reading,
        kind: kind,
        edited: edited);

BookGlossary _g(List<GlossaryEntry> entries) =>
    BookGlossary(entries: entries, complete: true);

String _of(BookGlossary g, String source) =>
    g.entries.firstWhere((e) => e.source == source).target;

/// Every volume agreeing with the others, in volume order, as
/// `shareWithinSeries` goes through them.
List<BookGlossary> _agree(List<BookGlossary> volumes) {
  final now = List.of(volumes);
  for (var i = 0; i < now.length; i++) {
    now[i] = agreeWithSeries(now[i], now.take(i), later: now.skip(i + 1));
  }
  return now;
}

Uint8List _epub(List<String> paragraphs) {
  final a = Archive()
    ..add(ArchiveFile.bytes('mimetype', ascii.encode('application/epub+zip')))
    ..add(ArchiveFile.string('META-INF/container.xml',
        '<?xml version="1.0"?><container><rootfiles><rootfile full-path="OEBPS/book.opf"/></rootfiles></container>'))
    ..add(ArchiveFile.string(
        'OEBPS/book.opf',
        '<?xml version="1.0"?><package><metadata><dc:title>テスト</dc:title>'
            '<dc:language>ja</dc:language></metadata>'
            '<manifest><item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/></manifest>'
            '<spine><itemref idref="c1"/></spine></package>'))
    ..add(ArchiveFile.string(
        'OEBPS/c1.xhtml',
        '<?xml version="1.0" encoding="UTF-8"?><html xmlns="http://www.w3.org/1999/xhtml">'
            '<head><title>t</title></head><body>'
            '${paragraphs.map((p) => '<p>$p</p>').join()}'
            '</body></html>'));
  return ZipEncoder().encodeBytes(a);
}

void main() {
  test('guesses: the form most volumes have, on a tie the earlier volume',
      () {
    final volumes = _agree([
      _g([_e('エリフ', '엘리프'), _e('フィドラ', '피들러')]),
      _g([_e('エリフ', '에리프'), _e('フィドラ', '피들라')]),
      _g([_e('エリフ', '엘리프')]),
    ]);
    for (final v in volumes) {
      expect(_of(v, 'エリフ'), '엘리프');
    }
    // One each: volume 1's.
    expect(_of(volumes[1], 'フィドラ'), '피들러');
  });

  test('the reader\'s word wins, and stays the reader\'s', () {
    final volumes = _agree([
      _g([_e('シャル', '샤르')]),
      _g([_e('シャル', '샬', edited: true)]),
      _g([_e('シャル', '샤르')]),
    ]);
    for (final v in volumes) {
      final e = v.entries.single;
      expect(e.target, '샬');
      expect(e.edited, isTrue);
    }
  });

  test('the book\'s own reading wins over guesses, and a reading with its '
      'small kana set right over the reading as written', () {
    // 新条 しんじよう: furigana write じょ as じよ; three volumes spelled it
    // 신지요 as written, six 신조.
    final volumes = _agree([
      _g([_e('新条', '신지요', reading: 'しんじよう')]),
      _g([_e('新条', '신조', reading: 'しんじょう')]),
      _g([_e('新条', '신지요', reading: 'しんじよう')]),
    ]);
    for (final v in volumes) {
      expect(_of(v, '新条'), '신조');
    }
    // 誠秀: one volume as written from せいしゆう, one the engine's 세이슈.
    final seishu = _agree([
      _g([_e('誠秀', '세이슈')]),
      _g([_e('誠秀', '세이시유', reading: 'せいしゆう')]),
    ]);
    expect([for (final v in seishu) _of(v, '誠秀')], ['세이슈', '세이슈']);
    // A guess loses to a reading even when more volumes guess.
    final kazamiya = _agree([
      _g([_e('風宮', '후자미')]),
      _g([_e('風宮', '후자미')]),
      _g([_e('風宮', '카자미야', reading: 'かざみや')]),
    ]);
    expect([for (final v in kazamiya) _of(v, '風宮')],
        ['카자미야', '카자미야', '카자미야']);
  });

  test('terms are one across the series too, and one kind of word', () {
    final volumes = _agree([
      _g([_e('囁き屋', '속삭임 가게', kind: GlossaryKind.term)]),
      _g([_e('囁き屋', '속삭이는 자', kind: GlossaryKind.term)]),
      _g([_e('囁き屋', '속삭임 가게', kind: GlossaryKind.term)]),
      _g([_e('砂と風', '모래와바람')]),
      _g([_e('砂と風', '모래와 바람', kind: GlossaryKind.term)]),
      _g([_e('砂と風', '모래와 바람', kind: GlossaryKind.term)]),
    ]);
    expect(_of(volumes[1], '囁き屋'), '속삭임 가게');
    final sand = volumes[3].entries.single;
    expect(sand.target, '모래와 바람');
    expect(sand.kind, GlossaryKind.term);
  });

  test('grammar another volume still lists casts no vote', () {
    final volumes = _agree([
      _g([_e('だって', '닷테'), _e('しずく', '시즈쿠')]),
      _g([_e('しずく', '시즈쿠')]),
    ]);
    expect(volumes[1].entries.map((e) => e.source), ['しずく']);
  });

  test('a name renamed in a translation, its particles fitted', () {
    expect(renameInTranslation('샬은 웃었다. 샬이 말했다. 샬을 봤다.', '샬', '샤르'),
        '샤르는 웃었다. 샤르가 말했다. 샤르를 봤다.');
    expect(renameInTranslation('샤르는 샤르와 샤르로', '샤르', '샬'),
        '샬은 샬과 샬로');
    expect(renameInTranslation('에리프는 에리프에게 갔다', '에리프', '엘리프'),
        '엘리프는 엘리프에게 갔다');
    expect(renameInTranslation('아키히토야, 아키히토랑', '아키히토', '아키톤'),
        '아키톤아, 아키톤이랑');
    expect(renameInTranslation('신지요 씨와 신지요가', '신지요', '신조'),
        '신조 씨와 신조가');
    // Only the whole word: 에리 is not changed inside 에리프, nor 샬 in
    // 샬럿.
    expect(renameInTranslation('에리프와 에리는', '에리', '엘리'), '에리프와 엘리는');
    expect(renameInTranslation('샬럿과 샬이', '샬', '샤르'), '샬럿과 샤르가');
  });

  test('what was translated: only paragraphs with the word, no engine',
      () async {
    final dir = Directory.systemTemp.createTempSync('series_rename');
    addTearDown(() => dir.deleteSync(recursive: true));
    const withIt = 'エリフは笑った。';
    const without = '彼は笑った。';
    final book = File('${dir.path}/book.epub')
      ..writeAsBytesSync(_epub([withIt, without]));
    final cache = await TranslationCache.open(
        bookFileName: 'v2.epub',
        targetLanguage: 'ko',
        modelId: TranslationCache.sharedModelId(lightNovel: true),
        directory: dir);
    cache
      ..store(withIt, '에리프는 웃었다.')
      // A paragraph without the word keeps even a look-alike.
      ..store(without, '그는 에리프처럼 웃었다.');
    await cache.flush();
    final changed = await renameTranslatedNames(
        bookFile: 'v2.epub',
        bookPath: book.path,
        renames: [(source: 'エリフ', from: '에리프', to: '엘리프')],
        directory: dir);
    expect(changed, 1);
    expect(cache.lookup(withIt), '엘리프는 웃었다.');
    expect(cache.lookup(without), '그는 에리프처럼 웃었다.');
  });

  test('volumes in the order of their numbers', () {
    expect(
        volumeOrder([
          'c.epub', 'a.epub', 'b.epub', 'x.epub',
        ], {
          'a.epub': '物語 2',
          'b.epub': '物語 10',
          'c.epub': '物語',
          'x.epub': '物語 1',
        }),
        ['x.epub', 'a.epub', 'b.epub', 'c.epub']);
  });
}
