// Glossary version 11, from the owner's 塩対応の佐藤さんが俺にだけ甘い
// (2026-12-27): a full name the reader set right left its given name as
// it was (樋端温海 히바타 하루미, 温海 아츠미 in 24 paragraphs), a full
// name with a listed family but no listed given name went its own way
// (小彼郁実 코카노 이쿠미 beside 小彼 오카레), and a name with a part in
// kanji (愛乃・リュティ) threw where the library's glossaries were set
// right, so none after it ever was.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/series_glossary.dart';
import 'package:openlib/services/translation/translation_qa.dart';

BookSurvey _survey(String text) => (
      candidates: const <GlossaryCandidate>[],
      places: <GlossaryEntry>[],
      narration: Narration.unknown,
      hero: null,
      text: text,
    );

BookGlossary _old(List<GlossaryEntry> entries) =>
    BookGlossary(entries: entries, complete: true, version: 10);

Map<String, GlossaryEntry> _bySource(BookGlossary g) =>
    {for (final e in g.entries) e.source: e};

void main() {
  group('a full name the reader wrote', () {
    const given = GlossaryEntry(source: '温海', target: '아츠미', reading: 'あつみ');
    const family = GlossaryEntry(source: '樋端', target: '히바타');
    const full = GlossaryEntry(
        source: '樋端温海',
        target: '히바타 하루미',
        family: '樋端',
        edited: true);

    test('its given name follows it, marked as the reader\'s', () {
      final parts = partsOfEdited(const [given, family, full], full);
      expect(parts.map((e) => (e.source, e.target, e.edited)),
          [('温海', '하루미', true)]);
    });

    test('with no family known, a listed name it ends with is the given name',
        () {
      final parts = partsOfEdited(const [
        GlossaryEntry(source: '京香', target: '쿄카'),
      ], const GlossaryEntry(
          source: '須藤京香', target: '스도우 쿄우카', edited: true));
      expect(parts.single.target, '쿄우카');
    });

    test('a part the reader set, a title, one word: nothing changes', () {
      expect(
          partsOfEdited(
              [given.copyWith(edited: true), family, full], full),
          isEmpty);
      expect(
          partsOfEdited(const [
            GlossaryEntry(source: '佐藤', target: '사토'),
          ], const GlossaryEntry(
              source: '小悪魔佐藤', target: '소악마 사토', edited: true)),
          isEmpty);
      expect(
          partsOfEdited(const [
            given
          ], const GlossaryEntry(
              source: '樋端温海', target: '히바타하루미', edited: true)),
          isEmpty);
    });

    test('a name the reader wrote: the full names it is part of follow', () {
      final wholes = wholesOfEdited(const [
        GlossaryEntry(source: '樋端', target: '히바타'),
        GlossaryEntry(
            source: '樋端温海', target: '히바타 아츠미', family: '樋端'),
        GlossaryEntry(source: '温海', target: '하루미', edited: true),
      ], const GlossaryEntry(source: '温海', target: '하루미', edited: true));
      expect(wholes.single.target, '히바타 하루미');
      // (Where the cut is not known, nothing.)
      expect(
          wholesOfEdited(const [
            GlossaryEntry(source: '須藤京香', target: '스도 쿄카'),
          ], const GlossaryEntry(source: '京香', target: '쿄우카', edited: true)),
          isEmpty);
    });

    test('a glossary set right has the parts follow', () {
      final now = _bySource(upgradeGlossary(
          _old(const [given, family, full]), _survey('樋端温海、温海、樋端')));
      expect(now['温海']!.target, '하루미');
      expect(now['樋端温海']!.target, '히바타 하루미');
    });
  });

  test('a name with a ・: its words are its parts, never a tail of one', () {
    final parts = partsOfEdited(const [
      GlossaryEntry(source: 'ラン', target: '란'),
      GlossaryEntry(source: 'シモン', target: '시몽'),
    ], const GlossaryEntry(
        source: 'グエン・バオラン', target: '구옌 바오란', edited: true));
    expect(parts, isEmpty);
    final simon = partsOfEdited(const [
      GlossaryEntry(source: 'シモン', target: '시몽'),
    ], const GlossaryEntry(
        source: 'フォン・シモン', target: '폰 시몬', edited: true));
    expect(simon.single.target, '시몬');
  });

  test('a name with a part in kanji: cut by its parts, never a throw', () {
    final now = _bySource(upgradeGlossary(
        _old(const [
          GlossaryEntry(source: '愛乃', target: '아이노'),
          GlossaryEntry(source: '愛乃・リュティ', target: '아이노류티'),
          GlossaryEntry(source: '乔治・克雷因', target: '조지크레인'),
          GlossaryEntry(source: '熱狂者・ゴール', target: '열광자골'),
        ]),
        _survey('愛乃・リュティ、愛乃、乔治・克雷因、熱狂者・ゴール')));
    expect(now['愛乃・リュティ']!.target, '아이노 류티');
    // (Nothing to cut by: left as it was.)
    expect(now['乔治・克雷因']!.target, '조지크레인');
  });

  group('one form of address (the owner\'s word: さん 씨, くん 군)', () {
    const sato = GlossaryEntry(source: '佐藤', target: '사토');
    const oshio = GlossaryEntry(source: '押尾', target: '오시오');
    const ren = GlossaryEntry(source: '蓮', target: '렌');

    test('さん is 씨 in narration, 양 too; particles fitted', () {
      expect(
          addressInTranslation('佐藤さんは笑った。佐藤さんを見た。',
              '사토는 웃었다. 사토 양을 보았다.', const [sato]),
          '사토 씨는 웃었다. 사토 씨를 보았다.');
    });

    test('くん is 군, where 씨 was written', () {
      expect(
          addressInTranslation('押尾くんが好き。', '오시오 씨가 좋아.', const [oshio]),
          '오시오 군이 좋아.');
    });

    test('left alone: no honorific, two forms, a longer name, called to',
        () {
      expect(addressInTranslation('佐藤は来た。', '사토는 왔다.', const [sato]),
          '사토는 왔다.');
      expect(
          addressInTranslation('佐藤さんと佐藤が。', '사토랑 사토가.', const [sato]),
          '사토랑 사토가.');
      expect(
          addressInTranslation(
              '佐藤こはるさん。', '사토 코하루 씨.', const [sato]),
          '사토 코하루 씨.');
      expect(addressInTranslation('佐藤さん！', '사토야!', const [sato]),
          '사토야!');
      // (A name of one syllable is part of too many words.)
      expect(addressInTranslation('蓮さん。', '렌.', const [ren]), '렌.');
    });

    test('a family word or a role is never given 씨, listed or not', () {
      for (final (src, tr, entry) in const [
        ('妹さんが来た。', '여동생이 왔다.', GlossaryEntry(source: '妹', target: '여동생')),
        ('姉さん。', '누나.', GlossaryEntry(source: '姉', target: '누나')),
        ('お姉さんが。', '언니가.', GlossaryEntry(source: '姉', target: '언니')),
        ('ねえさん！', '누나!', GlossaryEntry(source: 'ねえ', target: '누나')),
        ('店長さん。', '점장님.', GlossaryEntry(source: '店長', target: '점장님')),
        ('弟クンが。', '남동생 군이.', GlossaryEntry(source: '弟クン', target: '남동생 군')),
        // (A family word the glossary spells as if a name: by the Korean.)
        ('ばあばさん。', '할머니.', GlossaryEntry(source: 'ばあば', target: '할머니')),
      ]) {
        expect(addressInTranslation(src, tr, [entry]), tr, reason: src);
      }
      // A name beside them still takes its 씨.
      expect(
          addressInTranslation('佐藤さんのお父さんが来た。', '사토의 아버지가 오셨다.',
              const [sato]),
          '사토 씨의 아버지가 오셨다.');
      expect(
          addressInTranslation('父さん、母さん、皆さん、お客さん。',
              '아빠, 엄마, 여러분, 손님.', const [sato]),
          '아빠, 엄마, 여러분, 손님.');
    });

    test('the glossary check writes it on every translation', () {
      final glossary =
          BookGlossary(entries: const [sato], complete: true, version: 11);
      expect(enforceGlossary('佐藤さんが来た。', '사토가 왔다.', glossary),
          '사토 씨가 왔다.');
    });
  });

  group('a series shares every word', () {
    BookGlossary vol(List<GlossaryEntry> entries) =>
        BookGlossary(entries: entries, complete: true, version: 11);

    test('a term another volume lists is taken, the reader\'s as theirs',
        () {
      final now = _bySource(inheritSeries(
          vol(const []),
          [
            vol(const [
              GlossaryEntry(
                  source: '塩対応', target: '소금 대응', kind: GlossaryKind.term),
              GlossaryEntry(
                  source: 'コスプレ喫茶',
                  target: '코스프레 카페',
                  kind: GlossaryKind.term,
                  edited: true),
            ])
          ],
          '塩対応の佐藤さん、コスプレ喫茶'));
      expect(now['塩対応']!.target, '소금 대응');
      expect(now['コスプレ喫茶']!.edited, isTrue);
    });

    test('what the reader took out of one volume goes from the others', () {
      final now = _bySource(inheritSeries(
          vol(const [GlossaryEntry(source: 'よそ', target: '요소')]),
          [
            vol(const [GlossaryEntry(source: 'よそ', target: '', edited: true)])
          ],
          'よそ'));
      expect(now['よそ']!.target, '');
      expect(now['よそ']!.edited, isTrue);
    });

    test('an edit reaches a volume with the word and no entry for it', () {
      const edit = GlossaryEntry(
          source: 'コスプレ喫茶',
          target: '코스프레 카페',
          kind: GlossaryKind.term,
          edited: true);
      expect(withSeriesEdit(vol(const []), edit), isNull);
      expect(withSeriesEdit(vol(const []), edit, text: '別の本'), isNull);
      final next =
          withSeriesEdit(vol(const []), edit, text: 'コスプレ喫茶をやる')!;
      expect(next.entries.single.target, '코스프레 카페');
    });
  });
}
