// The owner's account after the series were made one (2026-12-14): 136
// paragraphs still said 아리야 and 16 신지요 where the glossary said 아랴
// and 신조 - paragraphs whose Japanese has アリサ or a pronoun, not the
// word, so renaming never reached them.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';

void main() {
  test('furigana read as written, katakana small kana read large', () {
    expect(
        staleSpellings(const GlossaryEntry(
            source: '新条',
            target: '신조',
            reading: 'しんじよう',
            kind: GlossaryKind.person)),
        {'신지요'});
    expect(
        staleSpellings(const GlossaryEntry(
            source: 'アーリャ', target: '아랴', kind: GlossaryKind.person)),
        {'아리야'});
    expect(
        staleSpellings(const GlossaryEntry(
            source: '春一郎',
            target: '슌이치로',
            reading: 'しゆんいちろう',
            kind: GlossaryKind.person)),
        {'시윤이치로'});
     // Every volume misread it: the right form is not an old one.
    expect(
        staleSpellings(const GlossaryEntry(
            source: '春一郎',
            target: '시윤이치로',
            reading: 'しゆんいちろう',
            kind: GlossaryKind.person)),
        isEmpty);
  });

  test('nothing for a term, a form taken by another entry, one syllable',
      () {
    expect(
        staleSpellings(const GlossaryEntry(
            source: '新条',
            target: '신조',
            reading: 'しんじよう',
            kind: GlossaryKind.term)),
        isEmpty);
    expect(
        staleSpellings(
            const GlossaryEntry(
                source: 'アーリャ', target: '아랴', kind: GlossaryKind.person),
            taken: {'아리야'}),
        isEmpty);
    expect(
        staleSpellings(const GlossaryEntry(
            source: 'リョウ', target: '료', kind: GlossaryKind.person)),
        {'리요'});
    expect(
        staleSpellings(const GlossaryEntry(
            source: 'アリサ', target: '아리사', kind: GlossaryKind.person)),
        isEmpty);
  });
}
