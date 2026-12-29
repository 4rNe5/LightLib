// Glossary version 12, from the shapes of entries on the owner's account
// (166 glossaries, 2026-12-29): a pronoun, a family word or a role listed
// as a person (俺 = 카즈토 in three volumes, 私 = 아메리아 in six, お嬢様 =
// 지요사마 in eleven, 妹 = 여동생), an honorific spelled by its sound
// (彩森先輩 = 아야모리 센파이, 弟クン = 남동생군), and names and terms of odd
// shape (three parts with ・, a full-width letter, brackets in the Korean)
// that every step must take without a throw, twice alike.

// Dart imports:
import 'dart:math';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/translation_qa.dart';

BookSurvey _survey(String text) => (
      candidates: const <GlossaryCandidate>[],
      places: <GlossaryEntry>[],
      narration: Narration.unknown,
      hero: null,
      text: text,
    );

BookGlossary _old(List<GlossaryEntry> entries, {int version = 10}) =>
    BookGlossary(entries: entries, complete: true, version: version);

Map<String, String> _targets(BookGlossary g) =>
    {for (final e in g.entries) e.source: e.target};

const _person = GlossaryKind.person;

/// Entries as the account has them.
const _account = [
  GlossaryEntry(source: '俺', target: '카즈토'),
  GlossaryEntry(source: '私', target: '아메리아'),
  GlossaryEntry(source: '彼', target: '그'),
  GlossaryEntry(source: '妹', target: '여동생'),
  GlossaryEntry(source: '姐', target: '누나'),
  GlossaryEntry(source: '嬢様', target: '지요사마'),
  GlossaryEntry(source: '王様', target: '카스'),
  GlossaryEntry(source: '吾輩', target: '와가하이'),
  GlossaryEntry(source: '拙者', target: '세츠시야'),
  GlossaryEntry(source: '主', target: '아루지'),
  GlossaryEntry(source: '弟クン', target: '남동생군'),
  GlossaryEntry(source: '彩森先輩', target: '아야모리 센파이'),
  GlossaryEntry(source: '綿貫先輩', target: '와타누키 센파이'),
  GlossaryEntry(source: 'ファム・ティ・ラン', target: '팜티란'),
  GlossaryEntry(source: 'ベイリン・Ｃ・ゴーティエ', target: '베일린 C 고티에'),
  GlossaryEntry(source: 'モウル・シ・ヨーロウ', target: '모울 시 요로우'),
  GlossaryEntry(source: 'ピッチ上の支配者', target: '피치 위의 지배자'),
  GlossaryEntry(source: '髑髏仮面の男', target: '해골 가면의 남자'),
  GlossaryEntry(source: '月光将軍', target: '겟코쇼군'),
  GlossaryEntry(
      source: '世界の七不思議',
      target: '세븐 원더스 (7 Wonders)',
      kind: GlossaryKind.term),
  GlossaryEntry(
      source: '部決', target: '부결(부수 결정)', kind: GlossaryKind.term),
  GlossaryEntry(source: '佐藤', target: '사토'),
  GlossaryEntry(source: '九', target: '코코노'),
  GlossaryEntry(source: '義父', target: '토'),
  GlossaryEntry(source: '親父', target: '오야지'),
  GlossaryEntry(source: '貴女', target: '아나타'),
  GlossaryEntry(source: '先程', target: '사키호도'),
  GlossaryEntry(source: '執事', target: '집사'),
  GlossaryEntry(source: '雫姉', target: '시즈쿠 누나'),
  GlossaryEntry(source: '想兄', target: '소오빠'),
  GlossaryEntry(source: '佐藤先輩', target: '사토 선배'),
];

const _text = '俺は私に言った。彼は妹と姐を見た。お嬢様と王様。吾輩、拙者、主。'
    '弟クンだいしゅきー。彩森先輩と綿貫先輩。ファム・ティ・ラン。'
    'ベイリン・Ｃ・ゴーティエ。モウル・シ・ヨーロウ。ピッチ上の支配者。'
    '髑髏仮面の男。月光将軍。世界の七不思議。部決。佐藤さん。九さん。'
    '義父、親父、貴女、先程、執事。雫姉と想兄。佐藤先輩。';

void main() {
  group('what someone is, listed as a person', () {
    final now = _targets(upgradeGlossary(_old(_account), _survey(_text)));

    test('a pronoun, a family word or a role is taken out', () {
      for (final s in [
        '俺', '私', '彼', '妹', '姐', '嬢様', '王様', '吾輩', '拙者', '主', '義父',
        '親父', '貴女', '先程', '執事',
      ]) {
        expect(now.containsKey(s), isFalse, reason: s);
      }
    });

    test('a nickname with an honorific and an ordinary word stays, spaced',
        () {
      expect(now['弟クン'], '남동생 군');
    });

    test('a name with a family word or an honorific in Korean keeps its space',
        () {
      expect(now['雫姉'], '시즈쿠 누나');
      expect(now['想兄'], '소 오빠');
      expect(now['佐藤先輩'], '사토 선배');
    });

    test('an honorific spelled by its sound is written in Korean', () {
      expect(now['彩森先輩'], '아야모리 선배');
      expect(now['綿貫先輩'], '와타누키 선배');
    });

    test('names of odd shape and terms keep their Korean', () {
      expect(now['ファム・ティ・ラン'], '팜티란');
      expect(now['ベイリン・Ｃ・ゴーティエ'], '베일린 C 고티에');
      expect(now['モウル・シ・ヨーロウ'], '모울 시 요로우');
      expect(now['ピッチ上の支配者'], '피치 위의 지배자');
      expect(now['月光将軍'], '겟코쇼군');
      expect(now['世界の七不思議'], '세븐 원더스 (7 Wonders)');
      expect(now['部決'], '부결(부수 결정)');
      expect(now['佐藤'], '사토');
    });

    test('what the reader set stays, whatever the word', () {
      final mine = _targets(upgradeGlossary(
          _old(const [
            GlossaryEntry(source: '俺', target: '카즈토', edited: true),
            GlossaryEntry(source: '妹', target: '유키', edited: true),
            GlossaryEntry(
                source: '彩森先輩', target: '아야모리 센파이', edited: true),
          ]),
          _survey(_text)));
      expect(mine, {'俺': '카즈토', '妹': '유키', '彩森先輩': '아야모리 센파이'});
    });

    test('an ordinary Korean word asks for no paragraph to be made again',
        () {
      for (final w in ['나', '그', '그녀', '여동생', '누나', '아가씨', '집사']) {
        expect(isOrdinaryKorean(w), isTrue, reason: w);
      }
      for (final w in ['카즈토', '아메리아', '지요사마', '남동생군']) {
        expect(isOrdinaryKorean(w), isFalse, reason: w);
      }
    });
  });

  group('every version upgrades to the same glossary', () {
    test('from 1, 4, 9, 10 and 11 alike, and again changes nothing', () {
      final results = [
        for (final v in [1, 4, 9, 10, 11])
          _targets(
              upgradeGlossary(_old(_account, version: v), _survey(_text))),
      ];
      for (final r in results.skip(1)) {
        expect(r, results.first);
      }
      final once = upgradeGlossary(_old(_account), _survey(_text));
      final twice = upgradeGlossary(once, _survey(_text));
      expect(_targets(twice), _targets(once));
      expect(twice.version, BookGlossary.currentVersion);
    });
  });

  group('saved translations with entries of odd shape', () {
    final glossary =
        upgradeGlossary(_old(_account), _survey(_text));

    test('brackets and a letter in the Korean are taken as text', () {
      const source = '世界の七不思議と部決。ベイリン・Ｃ・ゴーティエ。';
      const text = '세븐 원더스 (7 Wonders)와 부결(부수 결정). 베일린 C 고티에.';
      expect(enforceGlossary(source, text, glossary), text);
    });

    test('a pronoun is never given 씨, nor a name ending in 군 another', () {
      expect(
          enforceGlossary('俺は月光将軍に言った。', '나는 겟코쇼군에게 말했다.',
              glossary),
          '나는 겟코쇼군에게 말했다.');
      expect(
          addressInTranslation('姐さんが来た。', '누나가 왔다.', const [
            GlossaryEntry(source: '姐', target: '누나'),
          ]),
          '누나가 왔다.');
    });

    test('君 as "you" beside a name is no honorific', () {
      const sato = GlossaryEntry(source: '佐藤', target: '사토');
      expect(addressInTranslation('佐藤、君は何をしている？', '사토, 너는 뭘 하고 있어?',
          const [sato]), '사토, 너는 뭘 하고 있어?');
    });

    test('a nickname with its honorific in its entry gets no second one', () {
      expect(
          enforceGlossary('弟クンだいしゅきー', '남동생 군 정말 좋아~', glossary),
          '남동생 군 정말 좋아~');
    });
  });

  test('every step takes random entries without a throw, twice alike', () {
    const sources = [
      '佐藤', '佐藤一', '一', 'ファム', 'ファム・ティ', '・', 'ティ・ラン', '愛乃・リュティ',
      '愛乃', 'リュティ', 'Ｃ', '俺', '妹さん', '弟クン', '王様', '先輩', '彩森先輩', '(',
      '〈庭園〉', '庭園', '部決', 'の', '月光将軍', 'ゆな', '結奈', '高森結奈', '結奈りん',
    ];
    const targets = [
      '사토', '사토 하지메', '하지메', '팜', '팜 티', '', ' ', '티 란', '아이노 류티',
      '아이노', '류티', 'C', '나', '여동생', '남동생군', '카스', '선배', '아야모리 센파이',
      '(', '정원', '테이엔', '부결(부수 결정)', '노', '겟코쇼군', '유나', '유이나',
      '타카모리 유이나', '유이나린', '[a-z]+', r'\1', r'$1',
    ];
    final random = Random(12);
    for (var round = 0; round < 300; round++) {
      final entries = <String, GlossaryEntry>{};
      for (var i = random.nextInt(9); i >= 0; i--) {
        final s = sources[random.nextInt(sources.length)];
        entries[s] = GlossaryEntry(
          source: s,
          target: targets[random.nextInt(targets.length)],
          kind: random.nextInt(4) == 0 ? GlossaryKind.term : _person,
          family: random.nextInt(5) == 0 ? s.substring(0, 1) : null,
          edited: random.nextInt(6) == 0,
        );
      }
      final list = entries.values.toList();
      final text = sources.join('さん。');
      final reason = '$list';
      final once = upgradeGlossary(_old(list), _survey(text));
      final twice = upgradeGlossary(once, _survey(text));
      expect(_targets(twice), _targets(once), reason: reason);
      inheritSeries(_old(list), [once], text);
      for (final e in list.where((e) => e.edited)) {
        partsOfEdited(list, e);
        wholesOfEdited(list, e);
      }
      enforceGlossary(text, targets.join(' '), once);
      addressInTranslation(text, targets.join('는 '), list);
    }
  });
}
