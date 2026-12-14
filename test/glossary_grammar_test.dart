// Grammar taken for names: the owner's glossaries listed だって = 닷테,
// にした = 니시타, いた = 이타, さんの = 산노 as people (ten books), from
// 「だって君は」 and 気にした様子 - a hiragana word before 君, 先輩 or 様.
// The names check then wrote 닷테 into 173 translated paragraphs.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';

/// Hiragana and katakana entries of the owner's glossaries (2026-12-14)
/// that are grammar, each listed as a person.
const _grammar = [
  'だって', 'いた', 'にした', 'とした', 'まった', 'そう', 'はい', 'おっ',
  'している', 'かない', 'っている', 'さんの', 'ちゃんは', 'たちの', 'って',
  'までに',
  // What the owner named, and their kin.
  'それでも', 'それも', 'だった', 'ダッテ', 'ソレデモ',
];

/// Names in kana of the same glossaries, and short katakana names.
const _names = [
  'みょん', 'こっとん', 'みっちょん', 'ぽっちー', 'さやっち', 'くぜっち',
  'しずく', 'すみれ', 'ももこ', 'ひかり', 'ゆず', 'ゆずりん', 'かやっち',
  'まるろ', 'なつき', 'ふわり', 'しの', 'とね', 'なつ', 'まや', 'のむ',
  'たいちょ', 'ジャック', 'アリサ', 'ソウ', 'コウ', 'ハイネ', 'ソレイユ',
];

GlossaryEntry _person(String source, {bool edited = false}) => GlossaryEntry(
    source: source,
    target: kanaToHangul(source),
    kind: GlossaryKind.person,
    edited: edited);

void main() {
  test('candidates: a hiragana word before 君, 先輩 or 様子 is no name', () {
    final book = [
      for (var i = 0; i < 5; i++) ...[
        '「だって君は来なかったじゃない」',
        '「それでも先輩は笑った」それでも、彼は来た。',
        '「それも先生のせいだ」それも、仕方ない。',
        '彼は気にした様子もなく、驚いた様子で言った。',
        'エマちゃんは先生に言った。シャーロットさんの様子が変だった。',
        '「はい先輩」はい、と頷いた。',
        '静かだった様な気がした。変だった様子だ。',
        '「しずくちゃん、おはよう」しずくは笑った。しずくの声がした。',
        '「ゆずりんさん」ゆずりんは怒った。',
      ],
      for (var i = 0; i < 6; i++) '「ダッテ、ソレデモ」とロボットは言った。ダッテ。ソレデモ。',
    ];
    final sources = {
      for (final c in glossaryCandidates(book, const {})) c.source,
    };
    expect(sources, containsAll(['しずく', 'ゆずりん']));
    for (final word in [
      'だって', 'それでも', 'それも', 'にした', 'いた', 'さんの', 'ちゃんは',
      'はい', 'だった', 'ダッテ', 'ソレデモ',
    ]) {
      expect(sources, isNot(contains(word)), reason: word);
    }
  });

  test('read by an engine: grammar it calls a person is not kept', () {
    final text = [
      for (var i = 0; i < 3; i++)
        '「だって、しずくちゃんが」それでも、はい。それも。',
    ].join('\n');
    final survey = (
      candidates: <GlossaryCandidate>[],
      places: <GlossaryEntry>[],
      narration: Narration.unknown,
      hero: null,
      text: text,
    );
    final entries = parseBookAnalysis([
      '{"entries": ['
          '{"src": "だって", "kind": "person", "ko": "닷테"},'
          '{"src": "それでも", "kind": "nickname", "ko": "소레데모"},'
          '{"src": "それも", "kind": "term", "ko": "그것도"},'
          '{"src": "はい", "kind": "person", "ko": "하이"},'
          '{"src": "しずく", "kind": "person", "ko": "시즈쿠"}'
          ']}',
    ], survey);
    expect([for (final e in entries) e.source], ['しずく']);
  });

  test('a glossary of version 4: grammar taken out, every name kept, the '
      "reader's own entries too", () {
    final old = BookGlossary(
      entries: [
        for (final w in _grammar) _person(w),
        for (final w in _names) _person(w),
        // The owner set these as terms himself: they stay.
        const GlossaryEntry(
            source: 'いている',
            target: '하고 있다',
            kind: GlossaryKind.term,
            edited: true),
        _person('だった', edited: true),
      ],
      complete: true,
      version: 4,
    );
    final now = upgradeGlossary(old, emptySurvey);
    final sources = {for (final e in now.entries) e.source};
    for (final w in _names) {
      expect(sources, contains(w), reason: w);
    }
    expect(sources, containsAll(['いている', 'だった']));
    for (final w in _grammar.where((w) => w != 'だった')) {
      expect(sources, isNot(contains(w)), reason: w);
    }
    expect(now.version, BookGlossary.currentVersion);
  });

  test('earlier volumes of a series bring no grammar back', () {
    final earlier = BookGlossary(
        entries: [_person('だって'), _person('しずく')], complete: true);
    final now = inheritSeries(
        BookGlossary.empty, [earlier], '「だって、しずくちゃん」');
    expect([for (final e in now.entries) e.source], ['しずく']);
  });

  test('a glossary of version 6: katakana slang and sounds are no one', () {
    // The owner's glossaries (2026-12-14): ジジイ = 지지이 (25 paragraphs of
    // one book), ウルウル = 우루우루, パァッ = 파앗, each a person.
    const katakanaNames = [
      'アリサ', 'マーシャ', 'ミミミ', 'ミーミ', 'アヤノノ', 'ノノア', 'ネコクロ',
      'ロッティー', 'シャル', 'クルル', 'リン', 'ユッキー', 'クッツー',
    ];
    final old = BookGlossary(
      entries: [
        for (final w in ['ジジイ', 'ウルウル', 'パァッ', 'キラキラ', 'ガタッ'])
          _person(w),
        for (final w in katakanaNames) _person(w),
      ],
      complete: true,
      version: 6,
    );
    final now = upgradeGlossary(old, emptySurvey);
    expect({for (final e in now.entries) e.source}, katakanaNames.toSet());
  });
}
