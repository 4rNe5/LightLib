// Glossary version 10, from the owner's glossaries of 王様のプロポーズ and
// あそびのかんけい (2026-12-19): places spelled from their furigana (庭園
// 테이엔 beside 〈庭園〉 정원), a castle's noun on a person (不夜城 후야성),
// names cut at their start (夜城瑠璃), roles and interjections as people
// (後輩彩禍, 嗚呼), and a person's names that did not agree (羽切臣虎
// 하네키리 오미토라 beside 羽切 하기리, 하기리나츠미, エルルカ・フレエラ in one
// word, ときわこたろう a term).

// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Package imports:
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/japanese_names.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/services/translation/translation_repair.dart';
import 'package:openlib/ui/components/glossary_sheet.dart';

BookSurvey _survey(String text, List<GlossaryCandidate> candidates) => (
      candidates: candidates,
      places: <GlossaryEntry>[],
      narration: Narration.unknown,
      hero: null,
      text: text,
    );

GlossaryCandidate _c(String source, String? reading) =>
    GlossaryCandidate(source: source, count: 5, example: '', reading: reading);

BookGlossary _old(List<GlossaryEntry> entries) =>
    BookGlossary(entries: entries, complete: true, version: 9);

Map<String, GlossaryEntry> _bySource(BookGlossary g) =>
    {for (final e in g.entries) e.source: e};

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
  group('places', () {
    test('a place the engine translated keeps its translation', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(
                source: '喫茶店',
                target: '찻집',
                reading: 'きっさてん',
                kind: GlossaryKind.place),
            GlossaryEntry(
                source: '丹礼島',
                target: '니라이토',
                reading: 'にらいとう',
                kind: GlossaryKind.place),
          ]),
          _survey('喫茶店に行った。丹礼島は遠い。',
              [_c('喫茶店', 'きっさてん'), _c('丹礼島', 'にらいとう')])));
      expect(now['喫茶店']!.target, '찻집');
      // (Its Korean is the reading's sound: spelled, the island its noun.)
      expect(now['丹礼島']!.target, '니라이 섬');
    });

    test('a description is never spelled from its reading', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(
                source: '空隙の庭園',
                target: '공극의 정원',
                reading: 'くうげきのていえん',
                kind: GlossaryKind.place),
          ]),
          _survey('空隙の庭園', [_c('空隙の庭園', 'くうげきのていえん')])));
      expect(now['空隙の庭園']!.target, '공극의 정원');
    });

    test('a word in brackets is the word: the translation stays', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(
                source: '〈庭園〉', target: '정원', kind: GlossaryKind.term),
            GlossaryEntry(
                source: '庭園',
                target: '테이엔',
                reading: 'ていえん',
                kind: GlossaryKind.place),
            GlossaryEntry(
                source: '【烈煌刃】', target: '열황인', kind: GlossaryKind.term),
          ]),
          _survey('〈庭園〉の庭園', [_c('庭園', 'ていえん')])));
      expect(now.keys, unorderedEquals(['庭園', '烈煌刃']));
      expect(now['庭園']!.target, '정원');
      expect(now['烈煌刃']!.target, '열황인');
      expect(glossarySource('〈a〉〈b〉'), '〈a〉〈b〉');
      expect(glossarySource('〈空隙の庭園〉'), '空隙の庭園');
    });

    test('the engine reading the book: a translated place stands', () {
      final survey = _survey('喫茶店に行った。喫茶店で待つ。',
          [_c('喫茶店', 'きっさてん')]);
      final entries = {
        for (final e in parseBookAnalysis([
          jsonEncode({
            'entries': [
              {'src': '喫茶店', 'reading': 'きっさてん', 'kind': 'place', 'ko': '찻집'},
              {'src': '〈喫茶店〉', 'reading': 'きっさてん', 'kind': 'place', 'ko': '찻집'},
            ]
          })
        ], survey))
          e.source: e,
      };
      expect(entries.keys, ['喫茶店']);
      expect(entries['喫茶店']!.target, '찻집');
    });
  });

  group('suffixes', () {
    test('a person takes a family noun, never a castle', () {
      expect(spellName('不夜城', 'ふやじょう', person: true), '후야조');
      expect(spellName('不夜城', 'ふやじょう'), '후야 성');
      expect(spellName('不夜城家', 'ふやじょうけ', person: true), '후야조 가');
      expect(spellName('羽切邸', 'はぎりてい'), '하기리 저택');
      expect(spellName('羽切本家', 'はぎりほんけ'), '하기리 본가');
      expect(spellName('江ノ島', 'えのしま'), '에노시마');
      expect(splitNameSuffix('羽切邸', 'はぎりてい', person: true), isNull);
    });

    test('upgrade spells a person called 不夜城 as a name', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(
                source: '不夜城',
                target: '후야 성',
                reading: 'ふやじょう',
                kind: GlossaryKind.person),
          ]),
          _survey('不夜城さん', [_c('不夜城', 'ふやじょう')])));
      expect(now['不夜城']!.target, '후야조');
    });
  });

  group('what is no entry', () {
    test('a name before an honorific is read from where it starts', () {
      final text = List.filled(4, '不夜城瑠璃さんが来た。').join('\n');
      final found = {
        for (final c in glossaryCandidates(text.split('\n'), const {}))
          c.source
      };
      expect(found, contains('不夜城瑠璃'));
      expect(found, isNot(contains('夜城瑠璃')));
    });

    test('a name cut at its start, a role before a name, an interjection',
        () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(source: '不夜城瑠璃', target: '후야조 루리'),
            GlossaryEntry(source: '夜城瑠璃', target: '야조루리'),
            GlossaryEntry(source: '彩禍', target: '사이카'),
            GlossaryEntry(source: '後輩彩禍', target: '코하이사이카'),
            GlossaryEntry(source: '配信者クララ', target: '배신자클라라'),
            GlossaryEntry(source: 'クララ', target: '클라라'),
            GlossaryEntry(source: '嗚呼', target: '아아'),
            GlossaryEntry(
                source: '重畳', target: '초조', kind: GlossaryKind.term),
            // (The reader's own fragment, saying what the full name says.)
            GlossaryEntry(source: '士萌々愛', target: '타케시 모모아', edited: true),
            GlossaryEntry(source: '武士萌々愛', target: '타케시 모모아'),
          ]),
          _survey('不夜城瑠璃と彩禍、後輩彩禍。配信者クララとクララ。嗚呼、重畳。武士萌々愛',
              const [])));
      expect(
          now.keys,
          unorderedEquals(
              ['不夜城瑠璃', '彩禍', 'クララ', '武士萌々愛']));
    });

    test('a shorter name used on its own stays', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(source: '天田照人', target: '아마다 테루히토', family: '天田'),
            GlossaryEntry(source: '照人', target: '테루히토'),
          ]),
          _survey('天田照人と照人', const [])));
      expect(now.keys, unorderedEquals(['天田照人', '照人']));
    });
  });

  group('one person, one spelling', () {
    test('a full name follows its family name, with its space', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(
                source: '羽切',
                target: '하기리',
                reading: 'はぎり',
                kind: GlossaryKind.place),
            GlossaryEntry(
                source: '羽切菜摘',
                target: '하기리나츠미',
                reading: 'はぎりなつみ',
                family: '羽切'),
            GlossaryEntry(source: '菜摘', target: '나츠미'),
            GlossaryEntry(source: '臣虎', target: '오미토라'),
            GlossaryEntry(
                source: '羽切臣虎',
                target: '하네키리 오미토라',
                reading: 'はねきりおみとら',
                family: ''),
            GlossaryEntry(source: '羽切巌', target: '하기리이와오'),
          ]),
          _survey('羽切菜摘、羽切臣虎、羽切巌、羽切', const [])));
      expect(now['羽切']!.kind, GlossaryKind.person);
      expect(now['羽切菜摘']!.target, '하기리 나츠미');
      expect(now['羽切臣虎']!.target, '하기리 오미토라');
      expect(now['羽切巌']!.target, '하기리 이와오');
    });

    test('a family read with small kana in the full name: the family follows',
        () {
      // (As the series is gone through: a volume's own glossary says the
      // full name with the family read small.)
      final now = _bySource(inheritSeries(
          _old(const [
            GlossaryEntry(source: '新条', target: '신지요', reading: 'しんじよう'),
            GlossaryEntry(
                source: '新条咲奈', target: '신조 사키나', family: '新条'),
          ]),
          const [],
          '新条咲奈と新条'));
      expect(now['新条']!.target, '신조');
      expect(now['新条咲奈']!.target, '신조 사키나');
    });

    test('a name with a ・ is its parts', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(source: 'エルルカ・フレエラ', target: '엘루카프레에라'),
            GlossaryEntry(source: 'ダグ・ウィローズ', target: '다그윌로즈'),
            GlossaryEntry(source: 'ウィローズ', target: '윌로스'),
            GlossaryEntry(source: 'アン・ヴィ', target: '안 비'),
          ]),
          _survey('エルルカ・フレエラ、ダグ・ウィローズ、ウィローズ、アン・ヴィ',
              const [])));
      expect(now['エルルカ・フレエラ']!.target, '엘루카 프레에라');
      expect(now['ダグ・ウィローズ']!.target, '다그 윌로스');
      expect(now['アン・ヴィ']!.target, '안 비');
    });

    test('a full name in hiragana is the person it reads', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(
                source: '常盤孤太郎',
                target: '토키와 코타로',
                reading: 'ときわこたろう',
                family: '常盤'),
            GlossaryEntry(source: '常盤', target: '토키와'),
            GlossaryEntry(
                source: 'ときわこたろう',
                target: '토키와코타로',
                kind: GlossaryKind.term),
          ]),
          _survey('常盤孤太郎、ときわこたろう', const [])));
      expect(now['ときわこたろう']!.kind, GlossaryKind.person);
      expect(now['ときわこたろう']!.target, '토키와 코타로');
    });

    test('a longer place follows its first part', () {
      final now = _bySource(upgradeGlossary(
          _old(const [
            GlossaryEntry(source: 'ハンズ', target: '핸즈', kind: GlossaryKind.place),
            GlossaryEntry(
                source: 'ハンズのボドゲコーナー',
                target: '한즈 보드게임 코너',
                kind: GlossaryKind.place),
          ]),
          _survey('ハンズのボドゲコーナー', const [])));
      expect(now['ハンズのボドゲコーナー']!.target, '핸즈 보드게임 코너');
    });
  });

  test('a series: a volume set right outweighs those not gone through yet',
      () {
    BookGlossary volume(String target, int version) => BookGlossary(
        entries: [
          GlossaryEntry(
              source: '庭園',
              target: target,
              reading: 'ていえん',
              kind: GlossaryKind.place),
        ],
        complete: true,
        version: version);
    final mine = volume('테이엔', BookGlossary.currentVersion);
    final settled = inheritSeries(
        mine, [volume('정원', BookGlossary.currentVersion)], '庭園',
        later: [volume('테이엔', 9), volume('테이엔', 9), volume('테이엔', 9)]);
    expect(settled.entries.single.target, '정원');
  });

  test('how someone talks, in Korean for a Korean reader', () {
    expect(GlossarySheet.speechLabel('polite, gentle', 'ko'), '존댓말, 부드러움');
    expect(GlossarySheet.speechLabel('polite, gentle', 'en'), 'polite, gentle');
    expect(GlossarySheet.speechLabel('casual, odd', 'ko'), '반말, odd');
  });

  group('an edit', () {
    late Directory dir;
    late String book;
    const usa = '宇佐樹は笑った。';
    const other = '今日はいい天気だった。';

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('edit');
      book = '${dir.path}/book.epub';
      File(book).writeAsBytesSync(_epub([usa, other]));
      final cache = await TranslationCache.open(
          bookFileName: 'book.epub',
          targetLanguage: 'ko',
          modelId: TranslationCache.sharedModelId(lightNovel: true),
          directory: dir);
      cache
        ..store(usa, '우사잇키는 웃었다.')
        ..store(other, '오늘은 날씨가 좋았다.');
      await cache.flush();
    });

    tearDown(() => dir.deleteSync(recursive: true));

    test('writes the new form into what was translated at once', () async {
      final changed = await renameEdited(
          'book.epub',
          const GlossaryEntry(source: '宇佐樹', target: '우사 이츠키'),
          '우사잇키',
          pathOf: (_) async => book,
          directory: dir);
      expect(changed, 1);
      final cache = await TranslationCache.open(
          bookFileName: 'book.epub',
          targetLanguage: 'ko',
          modelId: TranslationCache.sharedModelId(lightNovel: true),
          directory: dir);
      expect(cache.lookup(usa), '우사 이츠키는 웃었다.');
      expect(cache.lookup(other), '오늘은 날씨가 좋았다.');
    });

    test('nothing for an entry taken out or a form of one syllable',
        () async {
      expect(
          await renameEdited(
              'book.epub', const GlossaryEntry(source: '宇佐樹', target: ''),
              '우사잇키',
              pathOf: (_) async => book, directory: dir),
          0);
      expect(
          await renameEdited('book.epub',
              const GlossaryEntry(source: '宇佐樹', target: '우사'), '우',
              pathOf: (_) async => book, directory: dir),
          0);
    });
  });
}
