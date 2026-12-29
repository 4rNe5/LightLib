// A book's glossary: its characters, places and special terms with the
// Korean form every translation uses, and each character's gender. Built
// once per book - candidates found in the text, then sorted and named by
// the translation model in a few short requests - and editable by the
// reader. Only the entries a request's paragraphs contain are sent with
// it. The approach follows Glossarion's glossary system
// (github.com/Shirochi-stack/Glossarion, AGPL-3.0).

// Dart imports:
import 'dart:convert';
import 'dart:math' show max;
import 'dart:typed_data';

// Project imports:
import 'package:openlib/services/epub_package.dart';
import 'package:openlib/services/translation/japanese_names.dart';
import 'package:openlib/services/translation/paragraph_text.dart';

enum GlossaryKind {
  person,
  place,
  term;

  static GlossaryKind? parse(String text) {
    final t = text.trim().toLowerCase();
    if (t.startsWith('person') || t.startsWith('char') || t.contains('인물')) {
      return GlossaryKind.person;
    }
    if (t.startsWith('place') || t.startsWith('loc') || t.contains('장소')) {
      return GlossaryKind.place;
    }
    if (t.startsWith('term') || t.startsWith('word') || t.contains('용어')) {
      return GlossaryKind.term;
    }
    return null;
  }
}

enum GlossaryGender {
  male,
  female,
  unknown;

  static GlossaryGender parse(String text) {
    final t = text.trim().toLowerCase();
    if (t.startsWith('m') || t.contains('남')) return GlossaryGender.male;
    if (t.startsWith('f') || t.contains('여')) return GlossaryGender.female;
    return GlossaryGender.unknown;
  }
}

class GlossaryEntry {
  const GlossaryEntry({
    required this.source,
    required this.target,
    this.reading,
    this.kind = GlossaryKind.person,
    this.gender = GlossaryGender.unknown,
    this.speech,
    this.edited = false,
    this.family,
  });

  /// As written in the book (石井和希, シャーロット).
  final String source;

  /// The Korean every translation uses (이시이 카즈키).
  final String target;

  /// The book's furigana for it, when it has one.
  final String? reading;
  final GlossaryKind kind;
  final GlossaryGender gender;

  /// How a person talks (`polite`, `casual, cheerful`), when known.
  final String? speech;

  /// Changed by the reader: kept when the glossary is made again.
  final bool edited;

  /// The family name this full name starts with (天田 of 天田照人), when
  /// the book shows it is one: the given name is also used alone. Only
  /// then is the Korean written in two words (아마다 테루히토). A short
  /// form of a given name (純 of 純太郎) is not a family name: 준타로.
  /// Empty: two names, cut where [target] has its space, by an engine
  /// that read the whole book (a full name the book never shortens).
  final String? family;

  bool get isName => kind != GlossaryKind.term;

  GlossaryEntry copyWith({
    String? target,
    GlossaryKind? kind,
    GlossaryGender? gender,
    String? speech,
    bool? edited,
    String? Function()? family,
  }) =>
      GlossaryEntry(
        source: source,
        target: target ?? this.target,
        reading: reading,
        kind: kind ?? this.kind,
        gender: gender ?? this.gender,
        speech: speech ?? this.speech,
        edited: edited ?? this.edited,
        family: family == null ? this.family : family(),
      );

  Map<String, Object?> toJson() => {
        'source': source,
        'target': target,
        if (reading != null) 'reading': reading,
        'kind': kind.name,
        'gender': gender.name,
        if (speech != null) 'speech': speech,
        if (edited) 'edited': true,
        if (family != null) 'family': family,
      };

  static GlossaryEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final source = raw['source'];
    final target = raw['target'];
    if (source is! String || target is! String || source.isEmpty) return null;
    return GlossaryEntry(
      source: source,
      target: target,
      reading: raw['reading'] as String?,
      kind: GlossaryKind.values.asNameMap()[raw['kind']] ?? GlossaryKind.term,
      gender: GlossaryGender.values.asNameMap()[raw['gender']] ??
          GlossaryGender.unknown,
      speech: raw['speech'] as String?,
      edited: raw['edited'] == true,
      family: raw['family'] is String ? raw['family'] as String : null,
    );
  }

  /// The line sent with a request: `石井和希 = 이시이 카즈키 (male,
  /// speaks casually)`.
  String get promptLine {
    final notes = <String>[
      if (kind == GlossaryKind.person && gender != GlossaryGender.unknown)
        gender.name,
      if (kind == GlossaryKind.person && speech != null && speech!.isNotEmpty)
        'speaks: $speech',
      if (kind == GlossaryKind.place) 'place',
      if (kind == GlossaryKind.person && !_specific(source))
        'only where it is the name',
    ];
    return notes.isEmpty ? '$source = $target' : '$source = $target (${notes.join(', ')})';
  }
}

/// Who tells the story: a narrator saying 俺 (나), or a narration that
/// follows its hero by name (周は…), where こちら and 自分 are the hero.
enum Narration {
  firstPerson,
  thirdPerson,
  unknown;

  static Narration parse(Object? v) =>
      Narration.values.firstWhere((n) => n.name == v,
          orElse: () => Narration.unknown);
}

/// How one character speaks to another in the book's dialogue: [from]
/// and [to] as the book writes them (Japanese, no honorific), [level]
/// 반말, 존댓말 or 섞임.
class SpeechPair {
  const SpeechPair({required this.from, required this.to, required this.level});
  final String from;
  final String to;
  final String level;

  static const levels = {'반말', '존댓말', '섞임'};

  Map<String, Object?> toJson() => {'from': from, 'to': to, 'level': level};
  static SpeechPair? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final from = '${raw['from'] ?? ''}', to = '${raw['to'] ?? ''}';
    final level = '${raw['level'] ?? ''}';
    if (from.isEmpty || to.isEmpty || !levels.contains(level)) return null;
    return SpeechPair(from: from, to: to, level: level);
  }
}

class BookGlossary {
  const BookGlossary({
    required this.entries,
    this.complete = false,
    this.narration = Narration.unknown,
    this.hero,
    this.version = currentVersion,
    this.speech = const [],
  });

  /// Who speaks to whom how ([speechPairsFrom]): kept to the same 반말 or
  /// 존댓말 over the whole book and its series. On book 3, Sonnet with
  /// such a table read better than without, 42 : 24 (CLAUDE.md, "More
  /// context").
  final List<SpeechPair> speech;

  /// How glossaries are made now. One made before (version 1) may hold a
  /// given name cut in two (준 타로), a school spelled by its reading
  /// (에이가코코) and no name written in hiragana; one of version 2 a
  /// full name or a pet form spelled another way than the name it holds
  /// (結奈 유나, 高森結奈 타카모리 유이나); one of version 3 what
  /// someone is, or is called, as if it were who (魔女 = 푸른마녀, the
  /// heroine's title, and every witch of the book written so; ちゃん =
  /// 찬): [upgradeGlossary] sets that right from the book, without the
  /// model. One of version 4 may list grammar as people (だって = 닷테,
  /// にした = 니시타, さんの = 산노); one of version 5 a name written one
  /// way in one volume of a series and another way in the next (エリフ
  /// 에리프 / 엘리프), each volume keeping its own guess; one of version
  /// 6 katakana slang or a sound as someone (ジジイ = 지지이, ウルウル =
  /// 우루우루). Version 8 changes no entry: it has every book's saved
  /// translations looked at for names still written the old way
  /// (`redoStaleSpellings`); version 9 a full name still starting with
  /// its family name's old form (新条咲奈 신지요 사키나 beside 新条 신조),
  /// and the same look again with a wider net.
  /// Version 10: a place keeps the engine's translation where the book
  /// gives it a reading (庭園 정원, not 테이엔), a person's name takes no
  /// place's noun (不夜城 후야조, not 후야성) and a family's does (羽切家
  /// 하기리 가), a word in brackets is the word (〈庭園〉), a name cut at
  /// its start (夜城瑠璃), a role before a name (後輩彩禍) and an
  /// interjection in kanji (嗚呼) are no entries, and a person's names
  /// agree (羽切臣虎 하기리 오미토라 beside 羽切 하기리, 하기리 나츠미 with
  /// its space, エルルカ・フレエラ in two words, ときわこたろう the
  /// person it reads).
  /// Version 11: a full name the reader wrote has its parts follow it
  /// (樋端温海 히바타 하루미, and 温海 was still 아츠미; 鴇嶋喰良 토키시마
  /// 쿠라라 and 喰良 쿠라), and a name with a part in kanji (愛乃・リュティ)
  /// is cut by its parts' entries - it threw, and every glossary after it
  /// in the library stayed as it was. Terms and the reader's deletions
  /// come from the other volumes of a series too, and saved translations
  /// address people as the book does (さん 씨, くん 군).
  /// Version 12: a family word, a role or a pronoun listed as a person
  /// (俺 = 카즈토, 私 = 아메리아, お嬢様 = 지요사마, 妹 = 여동생) is no entry,
  /// and an honorific spelled by its sound is written in Korean (아야모리
  /// 센파이 → 아야모리 선배, 남동생군 → 남동생 군).
  static const currentVersion = 12;

  /// The version this glossary was made as.
  final int version;

  final List<GlossaryEntry> entries;

  final Narration narration;

  /// The person the narration follows (周), when it is in the third person.
  final String? hero;

  /// The model has sorted and named the candidates; false while only the
  /// book's readings are known.
  final bool complete;

  static const empty = BookGlossary(entries: []);

  bool get isEmpty => entries.isEmpty;

  BookGlossary copyWith({
    List<GlossaryEntry>? entries,
    bool? complete,
    Narration? narration,
    String? hero,
    int? version,
    List<SpeechPair>? speech,
  }) =>
      BookGlossary(
        entries: entries ?? this.entries,
        complete: complete ?? this.complete,
        narration: narration ?? this.narration,
        hero: hero ?? this.hero,
        version: version ?? this.version,
        speech: speech ?? this.speech,
      );

  /// What a request is told of [speech], every name as this glossary
  /// writes it in Korean - never the book's Japanese with an honorific,
  /// which a model then leaves in its answer (歌原さん → 歌原さん은). A
  /// pair one of whose names the glossary has no Korean for is left out.
  /// Null when nothing is left.
  String? get speechNote {
    final korean = {
      for (final e in entries)
        if (e.kind == GlossaryKind.person && e.target.isNotEmpty)
          e.source: e.target,
    };
    final lines = <String>{
      for (final p in speech)
        if (korean[p.from] != null && korean[p.to] != null)
          '${korean[p.from]} → ${korean[p.to]}: ${p.level}',
    };
    if (lines.isEmpty) return null;
    return 'How the characters speak to each other (반말 = plain speech, '
        '존댓말 = polite speech, 섞임 = it changes) - keep each pair so '
        'unless the scene itself changes it:\n${lines.take(60).join('\n')}';
  }

  /// What a request is told about the narration, in its words for Korean.
  String? get narrationNote {
    switch (narration) {
      case Narration.firstPerson:
        return 'The story is told in the first person: the narrator (俺, 僕, '
            '私 in narration) is 나.';
      case Narration.thirdPerson:
        final name = hero == null
            ? null
            : entries
                .where((e) => e.source == hero && e.target.isNotEmpty)
                .map((e) => e.target)
                .firstOrNull;
        if (hero == null || name == null) {
          return 'The story is told in the third person: keep it so, with no '
              '나 in narration (こちら is the one the narration follows, 自分 '
              'is 자신).';
        }
        return 'The story is told in the third person, following $hero '
            '($name): in narration こちら is $name (or $name 쪽) and 自分 is '
            '$name or 자신, never 나.';
      case Narration.unknown:
        return null;
    }
  }

  /// The entries [texts] contain, longest first (石井和希 before 和希), at
  /// most [limit]. A one-kanji entry only when it is a person (周 = 아마네),
  /// marked as a name only: 周 is also "around".
  List<GlossaryEntry> inTexts(Iterable<String> texts, {int limit = 24}) {
    final joined = texts.join('\n');
    final hits = entries
        .where((e) =>
            e.target.isNotEmpty &&
            (_specific(e.source) || e.kind == GlossaryKind.person))
        .where((e) => joined.contains(e.source))
        .toList()
      ..sort((a, b) => b.source.length.compareTo(a.source.length));
    return hits.take(limit).toList();
  }

  /// Every entry a request may be told, the same list in the same order
  /// for the whole book (longest first, as [inTexts]): sent with each
  /// request to an engine that reads long instructions for little, so
  /// that no name is ever out of sight - and so that requests open alike.
  List<GlossaryEntry> forBook({int limit = 160}) {
    final all = entries
        .where((e) =>
            e.target.isNotEmpty &&
            (_specific(e.source) || e.kind == GlossaryKind.person))
        .toList()
      ..sort((a, b) {
        final byLength = b.source.length.compareTo(a.source.length);
        return byLength != 0 ? byLength : a.source.compareTo(b.source);
      });
    return all.take(limit).toList();
  }

  Map<String, Object?> toJson() => {
        'version': version,
        'complete': complete,
        'narration': narration.name,
        if (hero != null) 'hero': hero,
        'entries': [for (final e in entries) e.toJson()],
        if (speech.isNotEmpty) 'speech': [for (final p in speech) p.toJson()],
      };

  static BookGlossary fromJson(Object? raw) {
    if (raw is! Map) return empty;
    final list = raw['entries'];
    return BookGlossary(
      version: raw['version'] is int ? raw['version'] as int : 1,
      complete: raw['complete'] == true,
      narration: Narration.parse(raw['narration']),
      hero: raw['hero'] is String ? raw['hero'] as String : null,
      entries: list is List
          ? list.map(GlossaryEntry.fromJson).whereType<GlossaryEntry>().toList()
          : const [],
      speech: raw['speech'] is List
          ? (raw['speech'] as List)
              .map(SpeechPair.fromJson)
              .whereType<SpeechPair>()
              .toList()
          : const [],
    );
  }

  String encode() => jsonEncode(toJson());
  static BookGlossary decode(String text) {
    try {
      return fromJson(jsonDecode(text));
    } catch (_) {
      return empty;
    }
  }
}

bool _specific(String source) =>
    source.runes.length >= 2 || !_kanjiOnly.hasMatch(source);

// ---------------------------------------------------------------------------
// Candidates
// ---------------------------------------------------------------------------

/// A word from the book worth a glossary entry.
class GlossaryCandidate {
  const GlossaryCandidate({
    required this.source,
    required this.count,
    required this.example,
    this.reading,
    this.boyHonorifics = 0,
    this.girlHonorifics = 0,
    this.familyLength,
  });

  final String source;

  /// How many of [source]'s characters are a family name (2 of 天田照人),
  /// when the book shows the rest is a given name: it is used alone, or
  /// the first part is how a person is formally addressed (天田さん) and
  /// never a pet name (純くん of 純太郎).
  final int? familyLength;

  /// Times the book calls it 〜くん / 〜君 (a boy), and 〜ちゃん (mostly a
  /// girl): the gender the model guesses from one line is often wrong.
  final int boyHonorifics;
  final int girlHonorifics;
  final String? reading;
  final int count;

  /// A short stretch of the book around it.
  final String example;
}

final _kanjiOnly = RegExp(r'^[一-鿿々]+$');
final _smallKanaForCount = RegExp('[ゃゅょャュョぁぃぅぇぉァィゥェォ]');
// (From where the word starts: 4 kanji at most, and no look back, took
// 夜城瑠璃 of 不夜城瑠璃さん, 遠崎彩禍 of 久遠崎彩禍さん.)
final _honorificName = RegExp(r'((?<![一-鿿々])[一-鿿々]{1,6}|'
    r'(?<![ァ-ヴー])[ァ-ヴー]{2,8})(?=さん|くん|君|ちゃん|先輩|先生|様|さま|氏|殿)');
final _katakanaWord = RegExp(r'[ァ-ヴ][ァ-ヴー]{2,9}');

/// A name written in hiragana (しずく) shows only by how it is used: it
/// stands before an honorific, at the start of a word.
/// It starts a word: after a mark, a bracket or a space, never right
/// after a kanji or kana - there it is the end of the word before
/// (驚いた, 気にした, エマちゃんは). And 様 before 子, 々, な, に, だ, で
/// is よう (驚いた様子, 様々), no honorific.
final _hiraganaName = RegExp(
    r'(?<![ぁ-ゖァ-ヺー一-鿿々])([ぁ-ゖ]{2,5})'
    r'(?=さん|くん|君|ちゃん|先輩|先生|様(?![子々なにだで]))');

/// Hiragana before an honorific that is no one's name (たくさん, みなさん,
/// お母さん written out).
const _notHiraganaNames = {
  'たく', 'みな', 'みんな', 'おかあ', 'おとう', 'おにい', 'おねえ', 'おじい',
  'おばあ', 'おじ', 'おば', 'かあ', 'とう', 'にい', 'ねえ', 'じい', 'ばあ',
  'あなた', 'おまえ', 'あんた', 'きみ', 'だれ', 'どなた', 'かれ', 'かのじょ',
  'じぶん', 'おきゃく', 'おじょう', 'おく', 'おかみ', 'だんな', 'むすめ',
  'おれ', 'ぼく', 'わたし', 'あたし', 'わたくし', 'うち', 'おいら', 'わし',
  'わがはい', 'せっしゃ', 'あるじ',
  'むすこ', 'おいしゃ', 'おまわり', 'その', 'この', 'あの', 'どの', 'した',
  'いた', 'いて', 'きた', 'して',
  'れた', 'った', 'ない', 'いる', 'ある', 'する', 'なる', 'という', 'こちら',
  'そちら', 'あちら', 'どちら', 'ごくろう', 'おつかれ', 'おせわ', 'ひと',
  'こども', 'あか', 'ぼっ', 'おぼっ', 'いも', 'あね', 'あに', 'はは', 'ちち',
  // How someone is addressed, not who: ちゃん = 찬 was listed as a person.
  'ちゃん', 'くん', 'さん', 'さま', 'たん', 'ちん', 'りん', 'せんぱい',
  'せんせい',
};

/// Grammar, never a name: conjunctions, the copula and verb endings,
/// demonstratives, answers and interjections, adverbs. Before 君, 先輩
/// or 様子 they looked like names (「だって君は」, 気にした様子): ten
/// books of the owner's had だって = 닷테, にした = 니시타, いた = 이타,
/// さんの = 산노 as people, and the names check wrote 닷테 into 173
/// translated paragraphs.
const _grammarWords = {
  // Conjunctions and what opens a sentence.
  'だって', 'でも', 'けど', 'けれど', 'けれども', 'だけど', 'だが', 'しかし',
  'だから', 'ですから', 'なので', 'なのに', 'それでも', 'それも', 'それで',
  'それに', 'それと', 'それとも', 'それから', 'それなら', 'それなのに',
  'それじゃ', 'それじゃあ', 'それでは', 'それは', 'それが', 'それを', 'それより',
  'それほど', 'それぞれ', 'それどころか', 'それだけ', 'これも', 'これで',
  'これは', 'これが', 'これを', 'これから', 'これまで', 'これだけ', 'あれも',
  'あれは', 'あれが', 'あれから', 'どれも', 'どれだけ', 'そして', 'そしたら',
  'すると', 'ところが', 'ところで', 'ただ', 'ただし', 'つまり', 'または',
  'あるいは', 'もしくは', 'さらに', 'しかも', 'じゃあ', 'じゃ', 'では', 'なら',
  'だったら', 'でしたら', 'とはいえ', 'ちなみに', 'なぜなら', 'まあ', 'まぁ',
  // The copula and verb endings.
  'だった', 'でした', 'です', 'である', 'だろう', 'でしょう', 'でしょ',
  'だろ', 'じゃない', 'ではない', 'ない', 'なかった', 'ました', 'ます',
  'ません', 'ている', 'ていた', 'でいる', 'でいた', 'っている', 'っていた',
  'している', 'していた', 'した', 'して', 'いた', 'いて', 'いる', 'った',
  'って', 'にした', 'とした', 'にして', 'として', 'について', 'によって',
  'までに', 'まった', 'かない', 'そうな', 'ような', 'みたい', 'らしい',
  // Demonstratives, pronouns, questions.
  'これ', 'それ', 'あれ', 'どれ', 'ここ', 'そこ', 'あそこ', 'どこ', 'こっち',
  'そっち', 'あっち', 'どっち', 'こんな', 'そんな', 'あんな', 'どんな', 'こう',
  'そう', 'ああ', 'どう', 'どうして', 'なぜ', 'なんで', 'なに', 'なん', 'いつ',
  'だれ', 'みんな', 'たち',
  // Answers, calls, interjections.
  'はい', 'いいえ', 'いえ', 'うん', 'ううん', 'ええ', 'おい', 'おっ', 'あっ',
  'えっ', 'ほら', 'ねえ', 'ねぇ', 'よし', 'さあ', 'さぁ', 'あの', 'えと',
  'えっと', 'ありがとう', 'ごめん', 'すみません', 'どうぞ', 'おはよう',
  'おやすみ', 'さようなら', 'もしもし',
  // Adverbs.
  'もう', 'まだ', 'また', 'すぐ', 'ずっと', 'もっと', 'きっと', 'ちょっと',
  'とても', 'すごく', 'やっぱり', 'やっぱ', 'やはり', 'たぶん', 'たしか',
  'ほんと', 'ほんとう', 'いつも', 'いま', 'さっき', 'あと', 'まず', 'ちゃんと',
  'しっかり', 'なんか', 'なんて', 'こそ', 'さえ', 'だけ', 'ほど', 'くらい',
  'ぐらい', 'ばかり', 'もちろん', 'さすが', 'とにかく', 'せっかく', 'まさか',
  'まさに', 'かなり', 'ぜんぜん', 'ぜったい', 'いっそ', 'むしろ', 'せめて',
  'どうせ', 'どうも', 'どうやら', 'なるほど', 'よく', 'あまり', 'あんまり',
};

/// A word ending as grammar does (気にした, 固まった, 動かない, 緊張して
/// いる, 嬉しそうな), or that starts where no word does (って, んでいる):
/// a piece of a sentence, whatever stands after it.
final _grammarShape = RegExp(r'^[っんゃゅょぁぃぅぇぉゎー]|'
    r'(?:ている|ていた|でいる|でいた|ない|なかった|ました|ます|ません|でした|'
    r'だった|だって|した|った|いた|んだ|そうな|ような)$');

/// A suffix or an honorific with a particle after it (さんの, ちゃんは,
/// たちの): what follows a name, not one.
final _suffixWithParticle =
    RegExp(r'^(?:さん|くん|ちゃん|さま|たち|ども|ら)[はがのをにともへ]$');

/// Whether [source], a word in kana, is grammar and not a name: in
/// hiragana by the list and by its shape; in katakana (a character who
/// talks so: ダッテ, ソレデモ) by the list alone, and only a word of three
/// letters or more - two (ソウ, ハイ) may well be someone's name.
bool _grammarWord(String source) {
  if (_hiraganaOnly.hasMatch(source)) {
    return _grammarWords.contains(source) ||
        _grammarShape.hasMatch(source) ||
        _suffixWithParticle.hasMatch(source);
  }
  if (_katakanaOnly.hasMatch(source) && source.runes.length >= 3) {
    return _grammarWords.contains(_hiragana(source)) ||
        _katakanaSound.hasMatch(source);
  }
  return false;
}

/// A sound or a look said in katakana, never a name: a word said twice
/// (ウルウル, キラキラ) or cut short (パァッ, ガタッ). A model reading the
/// whole book listed ウルウル as someone (우루우루).
final _katakanaSound =
    RegExp(r'^([ァ-ヺー]{2,3})\1$|^[ァ-ヺー]+ッ$');

/// How one is addressed by family name, or as someone's senior.
const _formalHonorific = 'さん|先生|先輩|様|氏';

/// Katakana words every story uses and no one is named: left to the
/// translation, and out of the way of the names.
const _commonLoanwords = {
  'クラス', 'クラスメイト', 'デート', 'メッセージ', 'ゲーム', 'コーヒー',
  'メニュー', 'ベッド', 'イメージ', 'タイミング', 'スマホ', 'スマートフォン',
  'テーブル', 'カップ', 'カップル', 'ドラマ', 'モデル', 'バイト', 'アルバイト',
  'テスト', 'タイプ', 'プリント', 'スポーツ', 'ホームルーム', 'ルート',
  'ファミレス', 'チーム', 'ボール', 'メンバー', 'プライベート', 'コート',
  'ラーメン', 'シュート', 'カウンター', 'アイコン', 'タクシー', 'ホント',
  'カッコ', 'ポツリ', 'ヒラヒラ', 'ゴールデンウィーク', 'ショッピングモール',
  'サングラス', 'プレイ', 'プレー', 'メール', 'ライン', 'ノート', 'ペン',
  'ドア', 'ソファ', 'ソファー', 'キッチン', 'リビング', 'トイレ', 'シャワー',
  'タオル', 'シャツ', 'スカート', 'ズボン', 'パジャマ', 'コンビニ', 'スーパー',
  'レストラン', 'カフェ', 'ケーキ', 'ジュース', 'パン', 'サラダ', 'カレー',
  'ハンバーグ', 'チョコ', 'チョコレート', 'アイス', 'バス', 'エレベーター',
  'エスカレーター', 'ホテル', 'ビル', 'マンション', 'アパート', 'テレビ',
  'ニュース', 'パソコン', 'カメラ', 'ボタン', 'スイッチ', 'ポケット', 'バッグ',
  'カバン', 'プレゼント', 'パーティー', 'イベント', 'ライブ', 'アイドル',
  'ファン', 'アニメ', 'マンガ', 'ラノベ', 'キャラ', 'キャラクター', 'ヒロイン',
  'ストーリー', 'シーン', 'セリフ', 'レベル', 'スキル', 'ステータス', 'ギルド',
  'パーティ', 'ダンジョン', 'モンスター', 'クエスト', 'アイテム', 'ポーション',
  'ランク', 'スライム', 'ドラゴン', 'ゴブリン', 'エルフ', 'ドワーフ',
  'タイトル', 'ページ', 'サイン', 'ポイント', 'チャンス', 'ピンチ', 'ミス',
  'トラブル', 'ショック', 'ストレス', 'プライド', 'プレッシャー', 'テンション',
  'リズム', 'ペース', 'バランス', 'センス', 'マナー', 'ルール', 'システム',
  'データ', 'グループ', 'ペア', 'リーダー', 'ライバル', 'パートナー', 'コンビ',
  'ママ', 'パパ', 'ベンチ', 'グラウンド', 'プール', 'ジャージ', 'ユニフォーム',
  'チャイム', 'プロ', 'アマ', 'トップ', 'ラスト', 'スタート', 'ゴール', 'アウト',
  'セーフ', 'オーケー', 'オッケー', 'ダメ', 'ムリ', 'バカ', 'アホ', 'ヤバ',
  'ドキドキ', 'ワクワク', 'ニコニコ', 'ニヤニヤ', 'キラキラ', 'フワフワ',
  'イライラ', 'ソワソワ', 'モヤモヤ', 'ジロジロ', 'チラチラ', 'コクリ',
  'ニコリ', 'ニヤリ', 'クスクス', 'クスリ', 'ハッキリ', 'ビックリ', 'ガッカリ',
  'ウットリ', 'スッキリ', 'ゆっくり',
};

/// Whether [source] is a word no glossary lists: what someone is (魔女,
/// 先生) or how someone is addressed (ちゃん), not who.
bool _neverAName(String source) =>
    _notNames.contains(source) ||
    _notHiraganaNames.contains(source) ||
    _grammarWord(source);

/// An honorific of the source and how an engine spelled it in Korean
/// (彩森先輩 = 아야모리 센파이, 弟クン = 남동생군): its Korean word.
const _honorifics = [
  ('先輩', ['센파이', '센빠이'], '선배'),
  ('先生', ['센세이', '센세'], '선생님'),
  ('さん', ['상', '산'], '씨'),
  ('くん', ['쿤', '군'], '군'),
  ('クン', ['쿤', '군'], '군'),
  ('君', ['쿤', '군'], '군'),
  ('様', ['사마'], '님'),
  ('さま', ['사마'], '님'),
  ('殿', ['도노'], '님'),
];

/// A name listed with its honorific, the honorific spelled by its sound
/// (아야모리 센파이 on the owner's account): written as Korean says it -
/// 아야모리 선배, 남동생 군. The reader's own entries stay.
void _honorificsInKorean(Map<String, GlossaryEntry> entries) {
  for (final e in entries.values.toList()) {
    if (e.edited || e.kind != GlossaryKind.person) continue;
    final target = e.target.trim();
    for (final (jp, sounds, ko) in _honorifics) {
      if (!e.source.endsWith(jp) || e.source.length <= jp.length) continue;
      final sound = sounds.where(target.endsWith).firstOrNull;
      if (sound == null) break;
      final base = target.substring(0, target.length - sound.length).trim();
      if (base.isEmpty) break;
      final now = '$base $ko';
      if (now != e.target) entries[e.source] = e.copyWith(target: now);
      break;
    }
  }
}

/// Whether [word] is an ordinary Korean word for a person - family, a
/// role, a pronoun: a glossary entry written so (妹 = 여동생, 俺 = 나) is
/// no name, and taking it out asks for no paragraph to be made again.
bool isOrdinaryKorean(String word) {
  final w = word.replaceAll(RegExp(r'\s+'), '');
  return kinKorean.contains(w) || _pronounsKorean.contains(w);
}

const _pronounsKorean = {
  '나', '저', '너', '그', '그녀', '우리', '저희', '당신', '자네', '너희', '그들',
  '이쪽', '저쪽', '본인', '자기',
};

/// Korean words for family and roles: never given 씨 or 군, whatever
/// the glossary calls them (妹 listed as a person, 여동생).
const kinKorean = {
  '누나', '언니', '형', '오빠', '엄마', '아빠', '어머니', '아버지', '여동생',
  '남동생', '동생', '할머니', '할아버지', '아저씨', '아줌마', '선생님', '선배',
  '후배', '아가씨', '손님', '여러분', '딸', '아들', '이모', '고모', '삼촌',
  '누님', '형님', '오라버니', '언니야', '사장님', '점장님', '부장님', '회장님',
  '집사', '당주', '교장', '황제', '여제', '노파', '노인', '의붓아버지', '양아버지',
  '새아버지', '시아버지', '장인', '의붓어머니', '새어머니', '오라비', '아가',
};

/// Whether [source] is a way of calling someone that is not a name -
/// family (姉, 妹, ねえ), a role (先輩, 店長), a pronoun - even where a
/// glossary lists it as a person: such a word with さん is 누나, 여동생분,
/// never 누나 씨 (`addressInTranslation`).
bool isKinOrRole(String source) {
  final s = source.replaceAll(_honorificTail, '');
  return _neverAName(s) ||
      _rolesBefore.contains(s) ||
      _kin.contains(s);
}

/// A family word, a role or a pronoun listed as a person (妹 = 여동생,
/// 俺 = 카즈토, お嬢様 = 지요사마 on the owner's account): no name, and
/// the engine was told to write it one way wherever it stood. Kept only
/// where the book uses it as one person's name with an honorific and the
/// engine wrote the ordinary Korean word (弟クン = 남동생 군).
bool _kinListed(GlossaryEntry e) {
  if (e.kind != GlossaryKind.person || !isKinOrRole(e.source)) return false;
  final honorific = _honorifics.where((h) =>
      e.source.length > h.$1.length && e.source.endsWith(h.$1)).firstOrNull;
  if (honorific == null) return true;
  var base = e.target.trim();
  for (final sound in [...honorific.$2, honorific.$3]) {
    if (base.endsWith(sound)) {
      base = base.substring(0, base.length - sound.length).trim();
      break;
    }
  }
  return !kinKorean.contains(base.replaceAll(' ', ''));
}

final _honorificTail = RegExp(r'(さん|さま|様|くん|クン|君|ちゃん|チャン)$');

/// A family word a name can end with, and its Korean.
const _kinTails = {
  '姉': ['누나', '언니', '누님'],
  '姐': ['누나', '언니', '누님'],
  '兄': ['오빠', '형', '형님', '오라버니'],
};

/// Family and household words _notNames and _rolesBefore leave out.
const _kin = {
  '妹', '弟', '義妹', '義弟', '義兄', '義姉', '息子', '孫', '嫁', '婿', '甥', '姪',
  '従姉', '従兄', '従妹', '従弟', '祖母', '祖父', '叔母', '叔父', '伯母', '伯父',
  '兄貴', '姉貴', '姐', '姐御', '兄様', '姉様', '兄上', '姉上', '義父', '義母',
  '親父', 'お袋', '老婆', '老人', 'ねぇ', 'にぃ', 'ねえね', 'にいに', 'ネエ', 'ニイ', 'ネェ', 'ニィ',
};

/// Words that stand before an honorific without being anyone's name
/// (彼女さん, お母さん, 天使様).
const _notNames = {
  '彼女', '彼氏', '自分', '皆', '皆様', 'あなた', '貴方', 'お前', '先生', '先輩',
  '後輩', 'お母', 'お父', 'お兄', 'お姉', 'お婆', 'お爺', 'お嬢', '母', '父', '兄',
  '姉', '天使', '神', '王', '女王', '王子', '姫', '店員', '女子', '男子', '生徒',
  '友達', '奥', '旦那', 'お客', '客', '皆々', 'みな', 'お医者', '嬢', '坊', '婆',
  '爺', '娘', '叔', '伯', '様', '諸', '貴', '探偵', '助手', '変態', '刑事', '隣',
  'お隣',
  // How someone says "I" or "he" (俺 = 카즈토 and 私 = 아메리아 were on the
  // owner's account, in three and six volumes: the engine read the
  // speaker as the word, and was told to write the name for every 俺).
  '俺', '僕', '私', '彼', '貴女', '貴男', '貴殿', '相手', '先程', '輩', '皇帝', '吾輩', '我輩', '拙者', '我', '妾', '某', '貴様', '汝',
  '主', '朕', 'あっし', 'オイラ', 'ウチ', 'ボクら', '俺たち', '俺達', '僕ら', '私達',
  '私たち',
  // What someone is, said as what they are called (魔女さん, 勇者様): a
  // book has many of them (青の魔女, 花の魔女, 魔女集会), and an engine
  // asked for "the" 魔女 answered with one of them - 푸른마녀 - which was
  // then written for every witch of the book. The word is the
  // translation's to translate.
  '魔女', '魔王', '勇者', '聖女', '賢者', '魔法使い', '女神', '悪魔', '魔物', '竜',
  '龍', 'ドラゴン', '騎士', '王女', '令嬢', 'お嬢様', '主人', 'ご主人', '師匠',
  '団長', '隊長', '会長', '社長', '部長', '店長', '陛下', '殿下', '閣下',
  // Pronouns a character says in katakana (an accent): ワタシ, アナタ.
  'ワタシ', 'アタシ', 'アナタ', 'アンタ', 'ボク', 'オレ', 'キミ', 'オマエ',
  'ワタクシ', 'ワシ',
  // What someone is called in katakana slang: ジジイ (old man) came back
  // a person, 지지이 in every paragraph of the book.
  'ジジイ', 'ジジィ', 'ジジー', 'クソジジイ', 'ババア', 'ババァ', 'クソババア',
  'オヤジ', 'ガキ', 'クソガキ', 'オッサン', 'オバサン', 'オッチャン',
  // Adverbs and everyday words written in kanji, which a model asked
  // one line at a time took for someone (流石 = 사스가).
  '流石', '勿論', '所謂', '矢張り', '兎に角', '折角', '一寸', '素敵', '結構',
  '大丈夫', '普通', '本当', '当然', '一応', '全然', '絶対',
  // Interjections and adverbs written in kanji with a reading, which a
  // book's furigana made candidates: 嗚呼 = 아아 a person in four
  // volumes, 如何 이카, 重畳 (ちょうじょう, "splendid") a term 초조.
  '嗚呼', '如何', '何故', '何処', '此処', '其処', '彼処', '成程', '只今', '一体',
  '何卒', '是非', '左様', '然様', '斯様', '重畳', '御免', '上等', '天晴',
  // What someone is to another (愛弟子 = 마나데시).
  '愛弟子', '弟子', '当主', 'メイド', '執事', '従者', '侍女', '配信者',
};

// What follows a name: a particle, punctuation, an honorific. A verb or
// adjective stem given a reading (瞬 まばた of 瞬く, 呟 つぶや) is followed
// by its okurigana instead.
final _afterName = RegExp(
    r'^(?:[はがのをにともへやかよねで、。」』…─！？!?・）\s]|さん|くん|君|ちゃん|先|様|$)');

/// Candidates from [paragraphs] (the book's text) and its furigana
/// [readings]: names given a reading, words before an honorific, and
/// katakana words used again and again. Most frequent first, at most
/// [limit].
List<GlossaryCandidate> glossaryCandidates(
  List<String> paragraphs,
  Map<String, String> readings, {
  int limit = 48,
}) {
  final text = paragraphs.join('\n');
  int count(String word) {
    var n = 0;
    for (var i = text.indexOf(word); i >= 0; i = text.indexOf(word, i + 1)) {
      n++;
    }
    return n;
  }

  final found = <String, (String?, int)>{};
  readings.forEach((base, reading) {
    // One kanji only with a name-like reading (周 あまね, not 鞄 かばん).
    if (base.runes.length < 2 &&
        reading.replaceAll(_smallKanaForCount, '').length < 3) {
      return;
    }
    var n = 0, named = 0;
    for (var i = text.indexOf(base); i >= 0; i = text.indexOf(base, i + 1)) {
      n++;
      if (_afterName.hasMatch(text.substring(i + base.length,
          (i + base.length + 3).clamp(0, text.length)))) {
        named++;
      }
    }
    if (n > 0 && named * 2 < n) return;
    found[base] = (reading, n);
  });
  final honorific = <String, int>{};
  for (final m in _honorificName.allMatches(text)) {
    final w = m.group(1)!;
    honorific[w] = (honorific[w] ?? 0) + 1;
  }
  honorific.forEach((w, n) {
    // One kanji too (唯ちゃん), but only called so again and again.
    if (n >= (w.runes.length >= 2 ? 3 : 4) &&
        !found.containsKey(w) &&
        !_notNames.contains(w)) {
      found[w] = (null, count(w));
    }
  });
  // A name in hiragana (しずくちゃん): called so again and again, and
  // spoken of like a person (しずくは, しずくの) as often.
  final hiragana = <String, int>{};
  for (final m in _hiraganaName.allMatches(text)) {
    final w = m.group(1)!;
    hiragana[w] = (hiragana[w] ?? 0) + 1;
  }
  hiragana.forEach((w, n) {
    if (n < 3 ||
        found.containsKey(w) ||
        _notHiraganaNames.contains(w) ||
        _grammarWord(w)) {
      return;
    }
    final told = RegExp('(?<![ぁ-ゖ])${RegExp.escape(w)}(?:[はがのをにともへ、。！？!?」』…]|\$)',
            multiLine: true)
        .allMatches(text)
        .length;
    if (told >= 3) found[w] = (null, count(w));
  });
  // Katakana words used again and again may be names (シエスタ) or plain
  // loanwords (クラス, デート): the model tells. Those no one is called by
  // come after every name, and only a few of them, so that they never
  // push a name out.
  final katakana = <String, int>{};
  for (final m in _katakanaWord.allMatches(text)) {
    final w = m.group(0)!;
    katakana[w] = (katakana[w] ?? 0) + 1;
  }
  final plain = <String>{};
  katakana.forEach((w, n) {
    if (n >= 5 &&
        !found.containsKey(w) &&
        !_notNames.contains(w) &&
        !_grammarWord(w) &&
        !_commonLoanwords.contains(w)) {
      found[w] = (null, n);
      plain.add(w);
    }
  });

  // A one-kanji word is a name only if someone is called by it: 「周、」,
  // 唯ちゃん (瞳 ひとみ is only ever an eye).
  final spoken = paragraphs.where((p) => p.startsWith('「')).join('\n');
  found.removeWhere((w, _) =>
      w.runes.length == 1 &&
      !RegExp('(?<![一-鿿々])${RegExp.escape(w)}'
              '(?:[、！？!?]|さん|くん|君|ちゃん)')
          .hasMatch(spoken));

  // A shorter candidate inside a longer one counts on its own only where
  // it appears alone (和希 in 石井和希).
  final frequent = found.entries.where((e) => e.value.$2 >= 2).toList()
    ..sort((a, b) => b.value.$2.compareTo(a.value.$2));
  final names = frequent.where((e) => !plain.contains(e.key)).toList();
  final words = frequent.where((e) => plain.contains(e.key)).toList();
  // Some room is kept for them all the same: a story's people may all
  // have katakana names no one adds さん to.
  final kept = names.take(limit - words.length.clamp(0, 12)).toList();
  final ranked = [
    ...kept,
    ...words.take((limit - kept.length).clamp(0, 24)),
  ]..sort((a, b) => b.value.$2.compareTo(a.value.$2));
  int honorifics(String word, String pattern) =>
      RegExp('${RegExp.escape(word)}(?:$pattern)').allMatches(text).length;
  final picked = [for (final e in ranked) e.key];
  // Where a full name is cut (天田|照人): after a shorter candidate it
  // starts with, when the rest is a name of its own - a candidate, or
  // used alone - or when that first part is how the person is formally
  // addressed and never a pet name (純くん is 純太郎's, not a family).
  int? familyLength(String full) {
    if (!_kanjiOnly.hasMatch(full)) return null;
    for (final first in picked) {
      if (first == full || !full.startsWith(first)) continue;
      final rest = full.substring(first.length);
      if (rest.isEmpty) continue;
      final alone = count(rest) - count(full);
      if (picked.contains(rest) || (rest.runes.length >= 2 && alone >= 2)) {
        return first.length;
      }
      if (honorifics(first, _formalHonorific) >= 2 &&
          honorifics(first, 'くん|君|ちゃん') == 0) {
        return first.length;
      }
    }
    return null;
  }
  // A family name and a given name written together (藤宮周) are one
  // person: how either is addressed tells both's gender.
  final partners = {
    for (final w in picked)
      w: [
        for (final o in picked)
          if (o != w && (text.contains('$w$o') || text.contains('$o$w'))) o,
      ],
  };
  int addressed(String word, String pattern) =>
      honorifics(word, pattern) +
      partners[word]!.fold(0, (n, o) => n + honorifics(o, pattern));
  return [
    for (final e in ranked)
      GlossaryCandidate(
        source: e.key,
        reading: e.value.$1,
        count: e.value.$2,
        example: _exampleOf(paragraphs, e.key),
        boyHonorifics: addressed(e.key, 'くん|君'),
        girlHonorifics: addressed(e.key, 'ちゃん'),
        familyLength: familyLength(e.key),
      ),
  ];
}

/// The well-known places of Japan [paragraphs] name ([japanPlaceNames],
/// [japanPlaceReadings]), as entries: no model is asked about them. One
/// that the book calls like a person (千葉さん, 石川先生) is someone's
/// name and left to the candidates.
List<GlossaryEntry> knownPlaces(List<String> paragraphs, {int limit = 40}) {
  final text = paragraphs.join('\n');
  final hits = <(String, String, int)>[];
  void look(String source, String target) {
    var n = 0;
    for (var i = text.indexOf(source); i >= 0; i = text.indexOf(source, i + 1)) {
      n++;
    }
    if (n < 2) return;
    if (RegExp('${RegExp.escape(source)}(?:さん|くん|君|ちゃん|先生|先輩|様)')
        .hasMatch(text)) {
      return;
    }
    // Spoken of as somewhere one is, goes to or comes from - twice.
    if (RegExp('${RegExp.escape(source)}'
                '(?:[にでへ]|から|まで|駅|行き|方面|出身|あたり|の街|の駅|の近く|県|市|区)')
            .allMatches(text)
            .length <
        2) {
      return;
    }
    hits.add((source, target, n));
  }

  japanPlaceNames.forEach(look);
  japanPlaceReadings.forEach((source, reading) {
    if (!japanPlaceNames.containsKey(source)) look(source, kanaToHangul(reading));
  });
  hits.sort((a, b) => b.$3.compareTo(a.$3));
  return [
    for (final h in hits.take(limit))
      GlossaryEntry(
        source: h.$1,
        target: h.$2,
        reading: japanPlaceReadings[h.$1],
        kind: GlossaryKind.place,
      ),
  ];
}

/// A name's Korean form from the book's [reading] of it: the reading in
/// Hangul, a common noun it ends in translated (栄華高校 えいがこうこう →
/// 에이가 고등학교), and a place Korean names its own way as Korean does
/// (東京 → 도쿄).
/// [reading] (hiragana) and the readings it may stand for, where furigana
/// wrote small kana full size: や/ゆ/よ after a kana of the i row (じよう
/// = じょう), つ before a consonant that doubles (いつしき = いっしき). The
/// reading as written first; at most 16.
List<String> readingVariants(String reading) {
  const iRow = 'きぎしじちぢにひびぴみり';
  const small = {'や': 'ゃ', 'ゆ': 'ゅ', 'よ': 'ょ'};
  const doubles = 'かきくけこがぎぐげごさしすせそざじずぜぞたちつてとだぢづでどぱぴぷぺぽ';
  final chars = reading.split('');
  final spots = <int>[
    for (var i = 1; i < chars.length; i++)
      if ((small.containsKey(chars[i]) && iRow.contains(chars[i - 1])) ||
          (chars[i] == 'つ' &&
              i + 1 < chars.length &&
              doubles.contains(chars[i + 1])))
        i,
  ].take(4).toList();
  final out = <String>[reading];
  for (var mask = 1; mask < 1 << spots.length; mask++) {
    final v = List.of(chars);
    for (var k = 0; k < spots.length; k++) {
      if (mask & (1 << k) == 0) continue;
      final i = spots[k];
      v[i] = v[i] == 'つ' ? 'っ' : small[v[i]] ?? v[i];
    }
    final joined = v.join();
    if (!out.contains(joined)) out.add(joined);
  }
  return out;
}

/// [source]'s Korean from its furigana [reading]: the reading that
/// matches [engine] (an engine's Korean for it) among those the furigana
/// may stand for ([readingVariants]) - the same sound first, then one
/// that is near it; otherwise the reading as written.
String spellReading(String source, String reading, String? engine,
    {bool person = false}) {
  final literal = spellName(source, reading, person: person);
  final bare = engine?.replaceAll(' ', '') ?? '';
  if (bare.isEmpty || !_hangul.hasMatch(bare)) return literal;
  final spelled = [
    for (final v in readingVariants(_hiragana(reading)))
      spellName(source, v, person: person),
  ];
  for (final s in spelled) {
    if (s.replaceAll(' ', '') == bare) return s;
  }
  if (_soundsLike(bare, literal.replaceAll(' ', ''))) return literal;
  for (final s in spelled.skip(1)) {
    if (_soundsLike(bare, s.replaceAll(' ', ''))) return s;
  }
  return literal;
}

String spellName(String source, String reading, {bool person = false}) {
  final known = japanPlaceNames[source];
  if (known != null) return known;
  final cut = splitNameSuffix(source, _hiragana(reading), person: person);
  if (cut != null) return '${kanaToHangul(cut.reading)} ${cut.korean}';
  return kanaToHangul(reading);
}

String _exampleOf(List<String> paragraphs, String word) {
  // What the person says (a line of dialogue the next sentence gives to
  // them: 「…」 / 真昼は小さく笑った): how they talk. A line that names
  // them, saying more than the word (「シエスタ」 alone does not tell a name
  // from 낮잠): how they are talked to. A line of narration with them as
  // the one who acts: what kind of word it is.
  String line(String p) => p.replaceAll('\n', ' ');
  bool short(String p) => p.length <= 80;
  String? says, named, told;
  for (var i = 0; i + 1 < paragraphs.length && says == null; i++) {
    final p = paragraphs[i];
    if (!p.startsWith('「') || !short(p) || p.contains(word)) continue;
    final next = paragraphs[i + 1];
    if (next.startsWith('「')) continue;
    // 「…」 / 真昼は笑った, or 「…」 / と真昼が言う: the next sentence opens
    // with the speaker.
    if (RegExp('^(?:と|そう|、)?${RegExp.escape(word)}[はがも]').hasMatch(next)) {
      says = line(p);
    }
  }
  for (final p in paragraphs) {
    if (p.startsWith('「') &&
        p.contains(word) &&
        short(p) &&
        p.length >= word.length + 10) {
      named = line(p);
      break;
    }
  }
  String snippet(String p, int i) {
    final start = (i - 16).clamp(0, p.length);
    final end = (i + word.length + 22).clamp(0, p.length);
    return line(p.substring(start, end));
  }

  for (final p in paragraphs) {
    if (p.startsWith('「')) continue;
    var i = p.indexOf('$wordは');
    if (i < 0) i = p.indexOf('$wordが');
    if (i >= 0) {
      told = snippet(p, i);
      break;
    }
  }
  if (told == null) {
    for (final p in paragraphs) {
      final i = p.indexOf(word);
      if (i >= 0 && !p.startsWith('「') && p.length >= word.length + 6) {
        told = snippet(p, i);
        break;
      }
    }
  }
  if (says == null && named == null && told == null) {
    for (final p in paragraphs) {
      final i = p.indexOf(word);
      if (i >= 0) return snippet(p, i);
    }
    return '';
  }
  return [
    if (says != null) 'says: $says',
    if (named != null) 'named: $named',
    if (told != null) 'story: $told',
  ].join(' / ');
}

/// Candidates for the EPUB in [bytes] (for an isolate).
List<GlossaryCandidate> epubGlossaryCandidates(Uint8List bytes) =>
    epubSurvey(bytes).candidates;

/// What a book's text tells about its names, before any model is asked.
typedef BookSurvey = ({
  List<GlossaryCandidate> candidates,
  List<GlossaryEntry> places,
  Narration narration,
  String? hero,

  /// The book's paragraphs, one a line: for an engine that reads the
  /// whole book ([bookAnalysisChunks]), and to tell which names of an
  /// earlier volume this one has.
  String text,
});

const BookSurvey emptySurvey = (
  candidates: <GlossaryCandidate>[],
  places: <GlossaryEntry>[],
  narration: Narration.unknown,
  hero: null,
  text: '',
);

/// The EPUB in [bytes]: its glossary candidates, the well-known places
/// it names, and how it is narrated (for an isolate).
BookSurvey epubSurvey(Uint8List bytes) {
  final book = EpubPackage.open(bytes);
  if (book == null) return emptySurvey;
  final paragraphs = [
    for (final path in book.spine) ...readerParagraphs(book.text(path) ?? ''),
  ];
  final candidates = glossaryCandidates(paragraphs, epubRubyReadings(book));
  final told = bookNarration(paragraphs, [for (final c in candidates) c.source]);
  final taken = {for (final c in candidates) c.source};
  return (
    candidates: candidates,
    places: [
      for (final p in knownPlaces(paragraphs))
        if (!taken.contains(p.source)) p,
    ],
    narration: told.narration,
    hero: told.hero,
    text: paragraphs.join('\n'),
  );
}

// ---------------------------------------------------------------------------
// The whole book read by the engine (Gemini)
// ---------------------------------------------------------------------------

/// How much of the book one request reads.
const bookAnalysisChunk = 30000;

/// [text] (a book, a paragraph a line) in pieces of about
/// [bookAnalysisChunk] characters, cut between paragraphs; at most [most]
/// (a very long book is read from its start).
List<String> bookAnalysisChunks(String text,
    {int size = bookAnalysisChunk, int most = 8}) {
  final chunks = <String>[];
  final now = StringBuffer();
  for (final line in text.split('\n')) {
    if (now.isNotEmpty && now.length + line.length > size) {
      chunks.add(now.toString());
      now.clear();
      if (chunks.length == most) return chunks;
    }
    now.writeln(line);
  }
  if (now.isNotEmpty) chunks.add(now.toString());
  return chunks;
}

/// What an engine that reads the book itself is asked: every name and
/// special term, as the text writes it.
/// What an engine reading the book for how its characters speak is told
/// (a part of the book at a time, as [bookAnalysisChunks]).
const speechPairsInstructions = '''
You are preparing notes for translating a Japanese light novel into Korean.
Read this part of the book and list how its characters speak TO EACH OTHER in dialogue.
For each pair that exchanges at least two lines here, one entry per direction:
- from, to: the names exactly as the book mostly writes them, without an honorific (しずく, not しずくちゃん).
- level: "반말" when from speaks to to in plain forms (だ, だよ, する), "존댓말" when in polite forms (です, ます), "섞임" when it changes.
The narrator counts as a character under the name the others call them. No pairs you are not sure of.''';

const speechPairsSchema = <String, Object?>{
  'type': 'object',
  'properties': {
    'pairs': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'from': {'type': 'string'},
          'to': {'type': 'string'},
          'level': {'type': 'string'},
        },
        'required': ['from', 'to', 'level'],
      },
    },
  },
  'required': ['pairs'],
};

/// The pairs [answers] (one per part of the book) name, each with the
/// level most parts gave it; names with an honorific left on lose it.
List<SpeechPair> speechPairsFrom(Iterable<String> answers) {
  final seen = <(String, String), Map<String, int>>{};
  String bare(String name) {
    final m = _addressedForm.firstMatch(name.trim());
    return (m != null && m.start > 0 ? name.substring(0, m.start) : name)
        .trim();
  }

  for (final answer in answers) {
    try {
      final pairs = (jsonDecode(answer) as Map)['pairs'] as List;
      for (final raw in pairs) {
        if (raw is! Map) continue;
        final from = bare('${raw['from'] ?? ''}');
        final to = bare('${raw['to'] ?? ''}');
        final level = '${raw['level'] ?? ''}'.trim();
        if (from.isEmpty || to.isEmpty || from == to) continue;
        if (!SpeechPair.levels.contains(level)) continue;
        final count = seen[(from, to)] ??= {};
        count[level] = (count[level] ?? 0) + 1;
      }
    } catch (_) {}
  }
  return [
    for (final MapEntry(key: (from, to), value: count) in seen.entries)
      SpeechPair(
          from: from,
          to: to,
          level: (count.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value)))
              .first
              .key),
  ];
}

const bookAnalysisInstructions = """
You are preparing the list of names for translating a Japanese light novel into Korean.
Read this part of the book and list every proper name and every special term the story uses more than once: people (a family name, a given name, a full name and a nickname each as the text writes them), places, schools and organisations, named items, skills and spells. Do not list ordinary words, sound words or everyday loanwords. Never list grammar, in hiragana or katakana: a conjunction, the copula or a verb ending, a particle, a pronoun, an answer or an interjection (だって, それでも, それも, だった, している, はい) is no name, even before 君, 先輩 or 様.
For each one give:
- src: exactly as it is written in the text.
- reading: how it is read, in hiragana (for a word written in katakana, the katakana itself). Read a name the way the text's own furigana or the story shows; where nothing shows it, the most usual reading.
- kind: person, nickname, place, organisation, item, skill or term. A publisher or its imprint, a product, a game or the title of a work is a term, not a place.
- ko: the Korean. A person's or place's name by its reading in Hangul (石井和希 → 이시이 카즈키, 風宮 → 카자미야), without long vowels (ゆうな → 유나); a common noun at the end of a name translated (栄華高校 → 에이가 고등학교, 桜駅 → 사쿠라 역, 羽切家 → 하기리 가); a place called by an ordinary word by its meaning (庭園 → 정원, 喫茶店 → 찻집); a foreign name as Korean writes it (シャーロット → 샬럿); an item, skill, spell or term by its natural Korean.
- gender: male or female for a person the text shows to be one, otherwise -.
- speech: for a person who speaks, polite or casual and their tone in two or three words (polite, gentle); otherwise -.""";

const bookAnalysisSchema = <String, Object?>{
  'type': 'object',
  'properties': {
    'entries': {
      'type': 'array',
      'items': {
        'type': 'object',
        'properties': {
          'src': {'type': 'string'},
          'reading': {'type': 'string'},
          'kind': {'type': 'string'},
          'ko': {'type': 'string'},
          'gender': {'type': 'string'},
          'speech': {'type': 'string'},
        },
        'required': ['src', 'kind', 'ko'],
      },
    },
  },
  'required': ['entries'],
};

final _japanese = RegExp(r'[぀-ヿ一-鿿々]');

/// The entries in an engine's answers to [bookAnalysisInstructions]
/// ([answers]: one JSON text per part of the book), checked against the
/// book ([survey]): a word the text does not have twice is not kept, and
/// a name the book itself spells out - by furigana, or in hiragana - is
/// written as the book has it, whatever the engine answered.
List<GlossaryEntry> parseBookAnalysis(
    Iterable<String> answers, BookSurvey survey) {
  final text = survey.text;
  final candidates = {for (final c in survey.candidates) c.source: c};
  int count(String word) {
    var n = 0;
    for (var i = text.indexOf(word); i >= 0; i = text.indexOf(word, i + 1)) {
      n++;
    }
    return n;
  }

  final out = <String, GlossaryEntry>{};
  // Full names the engine wrote in two words.
  final cut = <String>{};
  for (final answer in answers) {
    final Object? decoded;
    try {
      decoded = jsonDecode(answer);
    } catch (_) {
      continue;
    }
    final list = decoded is Map ? decoded['entries'] : null;
    if (list is! List) continue;
    for (final raw in list) {
      if (raw is! Map) continue;
      // (〈庭園〉 is 庭園: one entry, one Korean.)
      final src = glossarySource('${raw['src'] ?? ''}');
      if (src.isEmpty || src.runes.length > 12 || out.containsKey(src)) {
        continue;
      }
      if (!_japanese.hasMatch(src) ||
          _neverAName(src) ||
          _commonLoanwords.contains(src)) {
        continue;
      }
      // 純くん, 玲子さん: the name is listed on its own, and how くん is
      // said in Korean is the translation's to say, not a name's.
      final addressed = _addressedForm.firstMatch(src);
      if (addressed != null && addressed.start > 0) continue;
      final c = candidates[src];
      final kindText = '${raw['kind'] ?? ''}'.trim().toLowerCase();
      final ko = '${raw['ko'] ?? ''}'.replaceAll(RegExp(r'[*"“”]'), '').trim();
      var kind = kindText.startsWith('person') ||
              kindText.startsWith('nick') ||
              (c != null && _addressedAsPerson(c, ko))
          ? GlossaryKind.person
          : kindText.startsWith('place') || kindText.startsWith('org')
              ? GlossaryKind.place
              : GlossaryKind.term;
      // One kanji is a name only where the book's own use says so.
      if (src.runes.length == 1 && (kind != GlossaryKind.person || c == null)) {
        continue;
      }
      // An everyday word in katakana is the translation's to word.
      if (kind == GlossaryKind.term &&
          kindText.startsWith('term') &&
          _katakanaOnly.hasMatch(src)) {
        continue;
      }
      if (count(src) < 2) continue;
      final reading = '${raw['reading'] ?? ''}'.trim();
      final usable =
          ko.isNotEmpty && _hangul.hasMatch(ko) && !_foreign.hasMatch(ko);
      String? target;
      final title = isTitle(src);
      if (title) {
        // (Its Korean is a translation; the reading tells nothing.)
        target = usable ? ko.replaceAll(RegExp(r'\s+'), ' ') : null;
      } else if (kind != GlossaryKind.term) {
        final engineKo = usable ? ko : null;
        final written = c == null
            ? null
            : kind == GlossaryKind.person
                ? _nameFromBook(c, engineKo, true)
                : _placeFromBook(c, engineKo);
        if (written != null) {
          target = written;
        } else if (_hiraganaOnly.hasMatch(src)) {
          target = kanaToHangul(src);
        } else if (_hiraganaOnly.hasMatch(reading) &&
            !_katakana.hasMatch(src)) {
          // The engine's own reading, written the one way names are
          // written here: always for a person (a name is its sound,
          // whatever Korean came with it), otherwise where its Korean is
          // that sound too. Where that is a translation (宿直室 → 숙직실,
          // not 슈쿠초쿠시츠; a nickname that is an ordinary word), its
          // Korean stands - a place's as a term's, it is no name.
          final person = kind == GlossaryKind.person;
          final spelled = spellName(src, reading, person: person);
          final bare = ko.replaceAll(' ', '');
          // (A school's or a station's name is its first part: 栄華 of
          // 栄華高校, whatever word the engine has for 高校.)
          final ending = splitNameSuffix(src, reading, person: person);
          final alike = ending == null
              ? _soundsLike(bare, spelled.replaceAll(' ', ''))
              : _startsLike(bare, kanaToHangul(ending.reading));
          if (!usable || alike || kindText.startsWith('person')) {
            target = spelled;
          } else if (kind == GlossaryKind.place) {
            kind = GlossaryKind.term;
          }
        }
        // Family and given name, cut where the engine cut them.
        if (target != null &&
            RegExp(r'^\S+ \S+$').hasMatch(ko) &&
            ko.replaceAll(' ', '') == target.replaceAll(' ', '')) {
          target = ko;
          if (kindText.startsWith('person') && src.runes.length >= 4) {
            cut.add(src);
          }
        }
      }
      target ??= ko;
      if (target.isEmpty || !_hangul.hasMatch(target) || _foreign.hasMatch(target)) {
        continue;
      }
      var gender = GlossaryGender.parse('${raw['gender'] ?? ''}');
      if (c != null) {
        if (c.boyHonorifics >= 2 && c.boyHonorifics > c.girlHonorifics) {
          gender = GlossaryGender.male;
        } else if (c.girlHonorifics >= 2 &&
            c.girlHonorifics > c.boyHonorifics) {
          gender = GlossaryGender.female;
        }
      }
      final speechText = '${raw['speech'] ?? ''}'.trim();
      out[src] = GlossaryEntry(
        source: src,
        target: target,
        reading: c?.reading ??
            (_hiraganaOnly.hasMatch(reading) && src != reading ? reading : null),
        kind: kind,
        gender: kind == GlossaryKind.person ? gender : GlossaryGender.unknown,
        speech: kind == GlossaryKind.person &&
                RegExp(r'polite|casual|formal|rough|blunt|gentle',
                        caseSensitive: false)
                    .hasMatch(speechText)
            ? speechText.toLowerCase()
            : null,
        family: c == null || title ? null : _familyOf(c),
      );
    }
  }
  // Which full names are two names: one that starts with another name
  // of the list and goes on with a name used by itself (神坂 + しずく),
  // or, for a name the book never shortens, where the engine cut it.
  // 純太郎 after 純 is neither.
  final people = {
    for (final e in out.values)
      if (e.kind == GlossaryKind.person) e.source: e,
  };
  for (final e in people.values) {
    if (e.family != null || isTitle(e.source)) continue;
    String? family;
    final bare = e.target.replaceAll(' ', '');
    for (var k = e.source.length - 1; k >= 1 && family == null; k--) {
      final first = people[e.source.substring(0, k)];
      final rest = e.source.substring(k);
      if (first == null) continue;
      final head = first.target.replaceAll(' ', '');
      if (!bare.startsWith(head) || bare.length == head.length) continue;
      if (people.containsKey(rest) ||
          candidates.containsKey(rest) ||
          (rest.runes.length >= 2 && count(rest) - count(e.source) >= 2)) {
        family = first.source;
      }
    }
    family ??= cut.contains(e.source) ? '' : null;
    if (family != null) out[e.source] = e.copyWith(family: () => family);
  }
  _dropRoleNames(out);
  _honorificsInKorean(out);
  _dropFragments(out, text);
  _onePersonOneSpelling(out, candidates);
  _namesAgree(out);
  _partsAgree(out);
  return out.values.toList();
}

/// What someone is, which a description ends in: オコジョ教授, 入間の魔法使い.
const _roleEndings = [
  '教授', '博士', '魔女', '魔法使い', '魔術師', '魔王', '勇者', '聖女', '賢者',
  '騎士', '団長', '隊長', '会長', '社長', '部長', '店長', '師匠', '女王', '王女',
];
final _ofPhrase = RegExp(r'[一-龯々ァ-ヶー]の[一-龯々ァ-ヶー]');

/// Whether [source] is a description someone goes by - 青の魔女,
/// オコジョ教授, 八王子の魔女 - and not a name. It is words: written as
/// the engine translated it, with its spaces, never spelled from its
/// reading (하치오지노마조) and never joined into one (푸른마녀).
bool isTitle(String source) =>
    _ofPhrase.hasMatch(source) ||
    _roleEndings.any((r) => source.length > r.length && source.endsWith(r));

/// What a name is called for short or for fun: 結奈りん, 沙羅ちん.
final _petSuffix = RegExp(r'(りん|ちん|っち|ぴょん|ぴ|ぽん|にゃん|たそ|やん|はん)$');

/// One person, one spelling. An engine reads each entry on its own, and
/// can read a name one way alone and another way inside a longer one
/// (結奈 ゆな as the book spells it, 高森結奈 たかもりゆいな, 結奈りん
/// ゆいなりん): two spellings of one girl in front of the translator,
/// which then writes either. So a longer entry is written with the names
/// of its parts where the list has them - a full name as its family and
/// given names, a pet form as the name and its tail - unless the book
/// itself spells the longer one, and then the part follows that. The
/// reader's own entries are never changed, and are followed.
void _onePersonOneSpelling(
    Map<String, GlossaryEntry> out, Map<String, GlossaryCandidate> candidates) {
  bool fromBook(String source) {
    final c = candidates[source];
    return c != null && _nameFromBook(c) != null;
  }

  GlossaryEntry? person(String source) {
    final e = out[source];
    return e != null && e.kind == GlossaryKind.person && e.target.isNotEmpty
        ? e
        : null;
  }

  // A word written exactly as a longer entry that ends with it is that
  // entry's translation, not its own (魔女 = 푸른 마녀 beside 青の魔女 =
  // 푸른 마녀): the longer one stays.
  for (final e in out.values.toList()) {
    if (e.edited) continue;
    final bare = e.target.replaceAll(' ', '');
    if (out.values.any((o) =>
        o.source != e.source &&
        o.source.endsWith(e.source) &&
        o.target.replaceAll(' ', '') == bare)) {
      out.remove(e.source);
    }
  }
  for (final e in out.values.toList()) {
    // (What the reader set stands, and is what the others follow.)
    if (e.kind != GlossaryKind.person ||
        e.edited ||
        isTitle(e.source) ||
        fromBook(e.source)) {
      continue;
    }
    // 結奈りん: the name, and how its tail sounds. (神坂しずく is a full
    // name: しずく is someone's name, not a tail.)
    final pet = _petSuffix.firstMatch(e.source);
    if (pet != null && pet.start > 0) {
      final name = person(e.source.substring(0, pet.start));
      if (name != null &&
          !_hiraganaOnly.hasMatch(name.source) &&
          person(pet.group(0)!) == null) {
        out[e.source] = e.copyWith(
            target:
                name.target.replaceAll(' ', '') + kanaToHangul(pet.group(0)!),
            family: () => null);
        continue;
      }
    }
    // A full name: the family name the book shows, or - for a name the
    // engine cut itself - the longest listed name it starts with.
    GlossaryEntry? first;
    final family = e.family;
    if (family != null &&
        family.isNotEmpty &&
        e.source.startsWith(family) &&
        e.source.length > family.length) {
      first = person(family);
    } else if (family == '') {
      for (var k = e.source.length - 1; k >= 2 && first == null; k--) {
        first = person(e.source.substring(0, k));
      }
    }
    if (first == null) continue;
    final given = person(e.source.substring(first.source.length));
    final parts = e.target.trim().split(RegExp(r'\s+'));
    final tail = given != null
        ? given.target.replaceAll(' ', '')
        : parts.length == 2
            ? parts[1]
            : null;
    // (Written in one word, and no entry for the rest: where the given
    // name starts is not known.)
    if (tail == null) continue;
    final composed = '${first.target.replaceAll(' ', '')} $tail';
    if (composed != e.target) out[e.source] = e.copyWith(target: composed);
  }
  // The other way: a full name the book spells tells how its given name
  // is written, where the book does not spell that on its own.
  for (final e in out.values.toList()) {
    if (e.kind != GlossaryKind.person || !fromBook(e.source)) continue;
    final family = e.family;
    if (family == null || family.isEmpty || !e.source.startsWith(family)) {
      continue;
    }
    final first = person(family);
    final rest = e.source.substring(family.length);
    final given = person(rest);
    if (first == null || given == null || given.edited || fromBook(rest)) {
      continue;
    }
    final bare = e.target.replaceAll(' ', '');
    final head = first.target.replaceAll(' ', '');
    if (bare.startsWith(head) && bare.length > head.length) {
      out[rest] = given.copyWith(target: bare.substring(head.length));
    }
  }
}

/// Whether [korean] opens with the sound [spelled], give or take a
/// syllable.
bool _startsLike(String korean, String spelled) {
  for (final n in [spelled.length, spelled.length - 1, spelled.length + 1]) {
    if (n >= 1 &&
        n <= korean.length &&
        _soundsLike(korean.substring(0, n), spelled)) {
      return true;
    }
  }
  return false;
}

/// A name with how it is addressed after it (純くん, 玲子さん, 立川先生).
final _addressedForm = RegExp(
    r'(くん|君|ちゃん|さん|様|さま|先輩|せんぱい|センパイ|先生|氏|殿|たん)$');

/// The candidates an engine is still asked about after it read the book
/// ([read]: what the reading named; empty when it did not answer): those
/// it left unnamed - without the words in katakana nobody is addressed
/// by, which it read in their place and did not take for names (イルカ
/// of a dolphin show; asked one line at a time, a model calls it someone).
List<GlossaryCandidate> unnamedCandidates(
    BookSurvey survey, Iterable<GlossaryEntry> read) {
  final named = {for (final e in read) e.source};
  return [
    for (final c in survey.candidates)
      if (!named.contains(c.source) &&
          !(named.isNotEmpty &&
              c.reading == null &&
              c.boyHonorifics + c.girlHonorifics == 0 &&
              _katakanaOnly.hasMatch(c.source)))
        c,
  ];
}

/// A word a glossary writes another way now: [from] was its Korean, [to]
/// is.
typedef GlossaryRename = ({String source, String from, String to});

/// The glossaries of a book's series around it, in the order of their
/// volumes: those before it and those after.
typedef SeriesGlossaries = ({
  List<BookGlossary> before,
  List<BookGlossary> after,
});

/// [glossary] with what the other volumes of its series settled
/// ([earlier]: the volumes before it, [later]: those after): a name this
/// book has that it has no entry for is taken over, and every word it has
/// is written as the series writes it - one form for the series, chosen
/// as [_seriesForm] does (the reader's word, then the form a book's own
/// reading gives, then the form most volumes have, then the earliest
/// volume's). Each volume once made its own guesses and kept them: エリフ
/// was 에리프 in one volume and 엘리프 in the next, 新条 신조 and 신지요,
/// 明人 아키토 and 아키히토. The reader's own entries here stay.
BookGlossary inheritSeries(
    BookGlossary glossary, Iterable<BookGlossary> earlier, String text,
    {Iterable<BookGlossary> later = const []}) {
  final entries = {for (final e in glossary.entries) e.source: e};
  final before = earlier.toList(), after = later.toList();
  var changed = false;
  // Words this book has and no entry here holds - names and terms alike
  // (塩対応 was 소금 대응 in the volumes that listed it and 염대응 in one
  // that did not), the reader's as the reader's; and what the reader
  // took out of another volume goes here too.
  final added = <String>{};
  for (final other in [...before, ...after]) {
    for (final e in other.entries) {
      if (!text.contains(e.source)) continue;
      if (e.target.isEmpty) {
        final mine = entries[e.source];
        if (e.edited && mine != null && !mine.edited) {
          entries[e.source] = mine.copyWith(target: '', edited: true);
          changed = true;
        }
        continue;
      }
      // (A volume not gone through again yet may still list ちゃん.)
      if (!e.edited && _neverAName(e.source)) continue;
      if (entries.containsKey(e.source)) continue;
      entries[e.source] = e;
      added.add(e.source);
      changed = true;
    }
  }
  if (before.isNotEmpty || after.isNotEmpty) {
    for (final source in entries.keys.toList()) {
      final mine = entries[source]!;
      if (mine.edited) continue;
      final pick = _seriesForm(source, added.contains(source) ? null : mine,
          before, after,
          version: glossary.version);
      if (pick == null || pick.target == mine.target) continue;
      // (The reader's word is the reader's here too, as an edit passed
      // on is; and a word is one kind of word across the series.)
      entries[source] = mine.copyWith(
          target: pick.target,
          kind: pick.kind,
          edited: pick.edited,
          family: () => pick.family);
      changed = true;
    }
  }
  // (Each run settles these the same way: so only what they change.)
  final settled = Map.of(entries);
  _mergeBracketed(entries);
  _namesAgree(entries);
  _partsAgree(entries);
  if (entries.length != settled.length ||
      entries.entries.any((e) {
        final was = settled[e.key];
        return was == null ||
            was.target != e.value.target ||
            was.kind != e.value.kind ||
            was.family != e.value.family;
      })) {
    changed = true;
  }
  // How two people speak to each other carries over where this volume
  // does not say.
  final pairs = [...glossary.speech];
  for (final other in [...before, ...after]) {
    for (final p in other.speech) {
      if (!text.contains(p.from) || !text.contains(p.to)) continue;
      if (pairs.any((q) => q.from == p.from && q.to == p.to)) continue;
      pairs.add(p);
      changed = true;
    }
  }
  return changed
      ? glossary.copyWith(
          entries: tidyNames(entries.values.toList()), speech: pairs)
      : glossary;
}

/// The entry [source] is written as across a series: of [before] (the
/// volumes before this one, in order), this volume's own [mine] (null:
/// it has no entry of its own) and [after], the one the reader set; else
/// the one a book's own reading (furigana) spells - first a spelling
/// with a large や/ゆ/よ/つ read small, which only an engine's answer
/// chose (誠秀 せいしゆう: 세이슈, not 세이시유 as written), then the
/// reading as written; else the form most volumes have; else the
/// earliest volume's. Null when no volume has it.
GlossaryEntry? _seriesForm(String source, GlossaryEntry? mine,
    List<BookGlossary> before, List<BookGlossary> after,
    {int version = BookGlossary.currentVersion}) {
  final found = <(GlossaryEntry, int, int)>[];
  void add(GlossaryEntry? e, int at, int made) {
    if (e == null || e.target.trim().isEmpty) return;
    if (!e.edited && _neverAName(e.source)) return;
    found.add((e, at, made));
  }

  GlossaryEntry? of(BookGlossary g) =>
      g.entries.where((e) => e.source == source).firstOrNull;
  for (var i = 0; i < before.length; i++) {
    add(of(before[i]), i, before[i].version);
  }
  add(mine, before.length, version);
  for (var i = 0; i < after.length; i++) {
    add(of(after[i]), before.length + 1 + i, after[i].version);
  }
  if (found.isEmpty) return null;
  // A volume set right by newer rules outweighs those not gone through
  // yet: the library's volumes are upgraded in order, and the first one
  // set right (庭園 정원) was outvoted by the four still spelling it
  // (테이엔).
  if (!found.any((f) => f.$1.edited)) {
    final newest = found.map((f) => f.$3).reduce(max);
    found.retainWhere((f) => f.$3 == newest);
  }
  final votes = <String, int>{};
  for (final (e, _, _) in found) {
    votes[e.target] = (votes[e.target] ?? 0) + 1;
  }
  final readings = {
    for (final (e, _, _) in found)
      if (e.reading != null && e.reading!.isNotEmpty) _hiragana(e.reading!),
  };
  final asWritten = {
    for (final r in readings)
      spellName(source, r, person: true).replaceAll(' ', ''),
  };
  final readSmall = <String>{
    for (final r in readings)
      for (final v in readingVariants(r).skip(1))
        if (spellName(source, v, person: true) !=
            spellName(source, r, person: true))
          spellName(source, v, person: true).replaceAll(' ', ''),
  };
  int spelled(GlossaryEntry e) {
    // (A place or a term may be a translation: no reading outweighs it.)
    if (e.kind != GlossaryKind.person) return 0;
    final bare = e.target.replaceAll(' ', '');
    return readSmall.contains(bare) ? 2 : asWritten.contains(bare) ? 1 : 0;
  }

  int rank((GlossaryEntry, int, int) a, (GlossaryEntry, int, int) b) {
    int flag(bool x, bool y) => (x ? 1 : 0) - (y ? 1 : 0);
    final edited = flag(a.$1.edited, b.$1.edited);
    if (edited != 0) return edited;
    final read = spelled(a.$1).compareTo(spelled(b.$1));
    if (read != 0) return read;
    final more = votes[a.$1.target]!.compareTo(votes[b.$1.target]!);
    if (more != 0) return more;
    return b.$2.compareTo(a.$2);
  }

  return found.reduce((a, b) => rank(a, b) >= 0 ? a : b).$1;
}

// ---------------------------------------------------------------------------
// The model's part
// ---------------------------------------------------------------------------

/// How many candidates one request takes.
const glossaryRequestSize = 12;

/// The instructions every glossary request opens with.
String glossaryPromptHead() {
  final b = StringBuffer()
    ..writeln('You are preparing a glossary for translating a Japanese light '
        'novel into Korean.')
    ..writeln('For each numbered entry (a word from the book, its reading if '
        'known, and where it appears) answer exactly one line:')
    ..writeln('[number] Korean | kind | gender | speech')
    ..writeln('- kind: person, place, or term (an ordinary word or thing; '
        'also a nickname, code name or form of address that is an ordinary '
        'word: コウモリ → 박쥐, マーム → 마담). Judge by how the examples use '
        'it: a word that names someone who talks and acts is a person, even '
        'if it is also an ordinary word; a word for a kind of person (ファン, '
        'アイドル, 刑事) is a term')
    ..writeln('- Korean: for a person or a place, the name written by its '
        'Japanese reading in Hangul (石井和希 → 이시이 카즈키, シャーロット → '
        '샬럿); for a term, its natural Korean translation')
    ..writeln('- gender: male or female, from the examples (彼女, how they '
        'talk and are talked to, a girl\'s or boy\'s name); - only for a person '
        'nothing tells, and for places and terms')
    ..writeln('- speech: for a person whose own words appear (after "says:"), '
        'how they talk in a few words: polite or casual, and their tone '
        '(polite, gentle; casual, teasing); otherwise -. A line after '
        '"named:" may be someone else talking to them.')
    ..writeln();
  return b.toString().trimRight();
}

/// One request: sort [candidates] into people, places and terms, give
/// each its Korean form and each person a gender. Opens with
/// [glossaryPromptHead], the same for every request.
String glossaryPrompt(List<GlossaryCandidate> candidates) {
  final b = StringBuffer(glossaryPromptHead())
    ..writeln()
    ..writeln()
    ..writeln('Entries:');
  for (var i = 0; i < candidates.length; i++) {
    final c = candidates[i];
    final reading = c.reading == null ? '' : ' (${c.reading})';
    b.writeln('[${i + 1}] ${c.source}$reading — ${c.example}');
  }
  return b.toString().trimRight();
}

final _answerLine = RegExp(r'^\s*\[(\d+)\]\s*(.+)$');
final _hangul = RegExp(r'[가-힣]');
final _foreign = RegExp(r'[぀-ヿ一-鿿]');
final _katakana = RegExp(r'[ァ-ヴ]');
final _katakanaOnly = RegExp(r'^[ァ-ヴー]+$');

/// The entries in the model's answer to [glossaryPrompt]. A person's or
/// place's name keeps the model's Hangul only when it is close to the
/// reading the book gives; otherwise the reading, transliterated, wins.
List<GlossaryEntry> parseGlossaryAnswer(
    String answer, List<GlossaryCandidate> candidates) {
  final out = <GlossaryEntry>[];
  final seen = <int>{};
  for (final line in answer.split('\n')) {
    final m = _answerLine.firstMatch(line);
    if (m == null) continue;
    final n = int.parse(m.group(1)!);
    if (n < 1 || n > candidates.length || !seen.add(n)) continue;
    final parts = m.group(2)!.split('|').map((p) => p.trim()).toList();
    if (parts.isEmpty) continue;
    final c = candidates[n - 1];
    var target = parts[0].replaceAll(RegExp(r'[*"“”]'), '').trim();
    final kind = parts.length > 1 ? GlossaryKind.parse(parts[1]) : null;
    var gender = parts.length > 2
        ? GlossaryGender.parse(parts[2])
        : GlossaryGender.unknown;
    // How the book addresses the person outweighs the model's guess.
    if (c.boyHonorifics >= 2 && c.boyHonorifics > c.girlHonorifics) {
      gender = GlossaryGender.male;
    } else if (c.girlHonorifics >= 2 && c.girlHonorifics > c.boyHonorifics) {
      gender = GlossaryGender.female;
    }
    // So does how it is addressed: しずく is "a drop" to the model, and
    // the girl everyone calls しずくちゃん to the book.
    final resolvedKind =
        (kind ?? GlossaryKind.term) == GlossaryKind.term &&
                _addressedAsPerson(c, target)
            ? GlossaryKind.person
            : kind ?? GlossaryKind.term;
    final speechText = parts.length > 3 ? parts[3].trim() : '';
    final speech = resolvedKind == GlossaryKind.person &&
            RegExp(r'polite|casual|formal|rough|blunt|gentle',
                    caseSensitive: false)
                .hasMatch(speechText)
        ? speechText.toLowerCase()
        : null;
    if (resolvedKind != GlossaryKind.term) {
      final person = resolvedKind == GlossaryKind.person;
      final written = _nameFromBook(c, target, person);
      if (written != null) {
        // The book says how it is read: that, written the one way names
        // are written here, and not the model's own spelling of it
        // (유우나 for ゆうな, 에이카 for えいが). Where the model spells
        // it the same, the space it put between family and given name
        // comes along ([tidyNames] keeps it only where the book shows
        // two names). A place the engine translated (庭園 정원) keeps
        // its translation.
        if ((person || _readAsWritten(c, target, written)) &&
            target.replaceAll(' ', '') != written.replaceAll(' ', '')) {
          target = written;
        }
      } else if (c.reading != null) {
        // A reading in katakana is a foreign word (聖剣 エクスカリバー):
        // the model's Korean for it, unless it is far from the reading.
        final spelled = spellName(c.source, c.reading!);
        final bare = target.replaceAll(' ', '');
        if (!_hangul.hasMatch(target) ||
            _foreign.hasMatch(target) ||
            !_soundsLike(bare, spelled.replaceAll(' ', ''))) {
          target = spelled;
        }
      }
    }
    if (target.isEmpty || _foreign.hasMatch(target)) continue;
    if (_notNames.contains(c.source)) continue;
    // A term is fixed only where the book reads it its own way (脇役 read
    // モブ); a loanword, a sound word or a word given its usual reading
    // (眼差 まなざ) is left to the translation.
    // A katakana word that is not a name (a loanword: タッパー, リビング)
    // is left to the translation: fixing one form for it turned out wrong
    // as often as right (タッパー → 뚜껑).
    if (resolvedKind != GlossaryKind.person &&
        c.reading == null &&
        _katakanaOnly.hasMatch(c.source)) {
      continue;
    }
    if (resolvedKind == GlossaryKind.term &&
        (c.reading == null || !_katakana.hasMatch(c.reading!))) {
      continue;
    }
    out.add(GlossaryEntry(
      source: c.source,
      target: target,
      reading: c.reading,
      kind: resolvedKind,
      gender: resolvedKind == GlossaryKind.person
          ? gender
          : GlossaryGender.unknown,
      speech: speech,
      family: _familyOf(c),
    ));
  }
  return out;
}

final _hiraganaOnly = RegExp(r'^[ぁ-ゖー]+$');

/// The Korean of a name the book itself spells out: one it gives a
/// hiragana reading (結奈 ゆな), or writes in hiragana (しずく). Null for
/// a name only the model can put in Korean (凜 without a reading, a
/// katakana name such as シャーロット).
///
/// Furigana write small kana full size (新条 しんじよう for しんじょう,
/// 純那 じゆんな for じゅんな): spelled as written that is 신지요, 지윤나.
/// Given [engine] - the Korean an engine wrote for the word - the
/// reading that matches it is spelled ([readingVariants]); without one,
/// or when none matches, the reading as written.
String? _nameFromBook(GlossaryCandidate c,
    [String? engine, bool person = false]) {
  final reading = c.reading;
  if (reading != null && _hiraganaOnly.hasMatch(reading)) {
    return spellReading(c.source, reading, engine, person: person);
  }
  if (reading == null && _hiraganaOnly.hasMatch(c.source)) {
    return kanaToHangul(c.source);
  }
  return null;
}

/// Whether [engine] - an engine's Korean for [c] - is the sound of
/// [written], the word as the book reads it (no Korean to go by: yes).
/// A place named by an ordinary word is translated: spelled from its
/// furigana, 庭園 (〈庭園〉 = 정원 in the same book) read 테이엔, 喫茶店
/// 킷사텐, 廊下 로카.
bool _readAsWritten(GlossaryCandidate c, String? engine, String written) {
  final bare = engine?.replaceAll(' ', '') ?? '';
  if (bare.isEmpty || !_hangul.hasMatch(bare) || _foreign.hasMatch(bare)) {
    return true;
  }
  final spelled = written.replaceAll(' ', '');
  if (bare == spelled) return true;
  final reading = c.reading;
  final ending = reading == null
      ? null
      : splitNameSuffix(c.source, _hiragana(reading));
  return ending == null
      ? _soundsLike(bare, spelled)
      : _startsLike(bare, kanaToHangul(ending.reading));
}

/// A place's Korean from the book: spelled as [_nameFromBook] does where
/// [engine]'s Korean is that sound; null where it is a translation, which
/// stands.
String? _placeFromBook(GlossaryCandidate c, String? engine) {
  final written = _nameFromBook(c, engine);
  return written != null && _readAsWritten(c, engine, written)
      ? written
      : null;
}

/// Whether the book shows [c] to be someone, whatever kind of word a
/// model took it for: it is written in hiragana (which only a word the
/// book calls 〜くん / 〜ちゃん is a candidate for), or it is so called
/// and [korean] - the model's word for it - is its sound and not a
/// translation (아키라 for アキラ, not 밝음).
bool _addressedAsPerson(GlossaryCandidate c, String korean) {
  if (c.reading == null && _hiraganaOnly.hasMatch(c.source)) return true;
  if (c.boyHonorifics + c.girlHonorifics < 2) return false;
  final spelled = _nameFromBook(c, korean, true) ??
      (_katakanaOnly.hasMatch(c.source) ? kanaToHangul(c.source) : null);
  return spelled != null &&
      _soundsLike(korean.replaceAll(' ', ''), spelled.replaceAll(' ', ''));
}

/// The names [survey]'s book writes in hiragana (a word in hiragana is
/// a candidate only where the book calls it 〜くん / 〜ちゃん), written
/// as the book has them: there whether or not a model answers about
/// them.
List<GlossaryEntry> hiraganaNames(BookSurvey survey) => [
      for (final c in survey.candidates)
        if (c.reading == null && _hiraganaOnly.hasMatch(c.source))
          GlossaryEntry(
            source: c.source,
            target: kanaToHangul(c.source),
            gender: c.boyHonorifics >= 2 && c.boyHonorifics > c.girlHonorifics
                ? GlossaryGender.male
                : c.girlHonorifics >= 2 && c.girlHonorifics > c.boyHonorifics
                    ? GlossaryGender.female
                    : GlossaryGender.unknown,
          ),
    ];

String? _familyOf(GlossaryCandidate c) => c.familyLength == null
    ? null
    : c.source.substring(0, c.familyLength!.clamp(0, c.source.length));

/// Whether the model's [name] is the [spelled] reading, give or take a
/// long vowel or a syllable (후우비 for 후비, not 풍미 for 후비).
bool _soundsLike(String name, String spelled) {
  if ((name.length - spelled.length).abs() > 1) return false;
  final left = spelled.split('');
  var shared = 0;
  for (final ch in name.split('')) {
    if (left.remove(ch)) shared++;
  }
  return shared * 2 >= spelled.length + 1 || shared == spelled.length;
}

/// A person's name in Korean is one word, or two where the book shows a
/// family name and a given name ([GlossaryEntry.family]): 天田照人 →
/// 아마다 테루히토, after the family name another entry gives (天田 =
/// 아마다) or where the model put the space. Without that it is never
/// cut: 純 is 純太郎's short form, not his family, and 준타로 stays whole
/// whatever the model wrote.
///
/// A family name also takes the gender of the one full name it starts
/// (氷高 of 氷高命: female), and none when several people share it.
List<GlossaryEntry> tidyNames(List<GlossaryEntry> entries) {
  final names = {
    for (final e in entries)
      if (e.kind == GlossaryKind.person)
        e.source: e.target.replaceAll(' ', ''),
  };
  final people = entries.where((e) => e.kind == GlossaryKind.person).toList();
  return [
    for (final e in entries)
      if (e.kind == GlossaryKind.person && !e.edited)
        _familyGender(_spaced(e, names), people)
      else
        e,
  ];
}

GlossaryEntry _familyGender(GlossaryEntry e, List<GlossaryEntry> people) {
  final full = people
      .where((o) => o.source != e.source && o.source.startsWith(e.source))
      .toList();
  if (full.isEmpty) return e;
  final genders = {for (final o in full) o.gender};
  return e.copyWith(
      gender: genders.length == 1 ? genders.first : GlossaryGender.unknown);
}

GlossaryEntry _spaced(GlossaryEntry e, Map<String, String> names) {
  // A description is words (푸른 마녀), not one name.
  if (isTitle(e.source)) {
    return e.copyWith(target: e.target.trim().replaceAll(RegExp(r'\s+'), ' '));
  }
  // So is a name with a ・ (エルルカ・フレエラ = 엘루카 프레에라).
  if (e.source.contains('・')) {
    return e.copyWith(target: e.target.trim().replaceAll(RegExp(r'\s+'), ' '));
  }
  // A name listed with its honorific, written in Korean (아야모리 선배,
  // 남동생 군): the honorific is a word of its own.
  final ko = _honorifics
      .where((h) =>
          e.source.length > h.$1.length &&
          e.source.endsWith(h.$1))
      .firstOrNull
      ?.$3;
  final words = e.target.trim().split(RegExp(r'\s+'));
  if (ko != null && words.length >= 2 && words.last == ko) {
    return e.copyWith(target: words.join(' '));
  }
  final bare = e.target.replaceAll(' ', '');
  // A name with a family word after it (雫姉 = 시즈쿠 누나, 想兄 = 소
  // 오빠): the family word is a word of its own too.
  final core = e.source.replaceAll(_honorificTail, '');
  final kin = core.length > 1 ? _kinTails[core[core.length - 1]] : null;
  final tail = kin?.where((k) => bare.length > k.length && bare.endsWith(k))
      .firstOrNull;
  if (tail != null) {
    final base = e.target.trim();
    return e.copyWith(
        target: '${base.substring(0, base.length - tail.length).trim()} '
            '$tail');
  }
  final family = e.family;
  if (family == null || bare.isEmpty) return e.copyWith(target: bare);
  final hangul = names[family];
  if (hangul != null &&
      hangul.isNotEmpty &&
      bare.startsWith(hangul) &&
      bare.length > hangul.length) {
    return e.copyWith(target: '$hangul ${bare.substring(hangul.length)}');
  }
  // No entry for the family name: the model's own cut, if it made one.
  final parts = e.target.trim().split(RegExp(r'\s+'));
  return e.copyWith(target: parts.length == 2 ? parts.join(' ') : bare);
}

/// A glossary made before [BookGlossary.currentVersion], set right from
/// what the book's text tells ([survey]) - no model is asked: names cut
/// where the book shows no family name are joined again, names the book
/// gives a reading are spelled from it (a school's last word translated),
/// names written in hiragana and well-known places are added. What the
/// reader changed stays as it is.
BookGlossary upgradeGlossary(BookGlossary old, BookSurvey survey) {
  final bySource = {for (final c in survey.candidates) c.source: c};
  final entries = <String, GlossaryEntry>{};
  for (final e in old.entries) {
    // (What the reader set stands, whatever the word.)
    if (!e.edited && (_neverAName(e.source) || _kinListed(e))) continue;
    final c = bySource[e.source];
    if (e.edited || c == null || e.target.isEmpty) {
      entries[e.source] = e;
      continue;
    }
    // Spelled from the book's reading, the Korean it has now telling
    // which way small kana are read; a place only where that Korean is
    // the reading's sound (庭園 = 정원 is a translation, not 테이엔), and
    // a description never (空隙の庭園).
    String? written;
    if (e.isName && !isTitle(e.source)) {
      final person = e.kind == GlossaryKind.person;
      final spelled = _nameFromBook(c, e.target, person);
      if (spelled != null &&
          (person || _readAsWritten(c, e.target, spelled))) {
        written = spelled;
      }
    }
    entries[e.source] = e.copyWith(
      target: written ?? e.target,
      // (A full name the engine cut itself stays cut where the book
      // shows no family name of its own.)
      family: () => _familyOf(c) ?? (e.family == '' ? '' : null),
    );
  }
  for (final name in hiraganaNames(survey)) {
    entries.putIfAbsent(name.source, () => name);
  }
  for (final place in survey.places) {
    entries.putIfAbsent(place.source, () => place);
  }
  _mergeBracketed(entries);
  _dropRoleNames(entries);
  _honorificsInKorean(entries);
  _dropFragments(entries, survey.text);
  _onePersonOneSpelling(entries, bySource);
  _namesAgree(entries);
  _partsAgree(entries);
  return old.copyWith(
    entries: tidyNames(entries.values.toList()),
    version: BookGlossary.currentVersion,
  );
}

/// A longer entry that starts with a listed one written the way that one
/// was written before it was set right, or as its reading spells it
/// where the entry is written otherwise: 新条咲奈 = 신지요 사키나 beside
/// 新条 = 신조 (the series settled 新条, and nothing told the full name),
/// ハンズのボドゲコーナー = 한즈 보드게임 코너 beside ハンズ = 핸즈. The
/// longer one takes the part's form; a description (空隙の庭園) only where
/// the part is a word of its own there. Whether anything changed.
bool _partsAgree(Map<String, GlossaryEntry> entries) {
  var changed = false;
  final parts = [
    for (final e in entries.values)
      if (e.target.isNotEmpty && e.source.runes.length >= 2) e,
  ];
  for (final source in entries.keys.toList()) {
    for (final part in parts) {
      final e = entries[source]!;
      if (e.edited || e.target.isEmpty) break;
      if (part.source == e.source || !e.source.startsWith(part.source)) {
        continue;
      }
      final now = part.target.replaceAll(' ', '');
      final olds = {
        for (final o in {...staleSpellings(part), ..._rawSpellings(part)})
          o.replaceAll(' ', ''),
      }..removeWhere((o) => o == now || o.runes.length < 2);
      // (A description's first word only where it is a word of its own:
      // 쿠게키노 테이엔 is not 공극노 테이엔.)
      final title = isTitle(e.source);
      for (final old in olds) {
        if (!e.target.startsWith(old) || e.target.startsWith(now)) continue;
        if (title &&
            e.target.length > old.length &&
            e.target[old.length] != ' ') {
          continue;
        }
        entries[source] =
            e.copyWith(target: now + e.target.substring(old.length));
        changed = true;
        break;
      }
    }
  }
  return changed;
}

/// How [e]'s word is spelled with nothing but its letters: a katakana
/// word letter by letter, a word with a reading by its reading.
Set<String> _rawSpellings(GlossaryEntry e) {
  final reading = e.reading == null ? null : _hiragana(e.reading!);
  return {
    if (_katakanaOnly.hasMatch(e.source)) kanaToHangul(e.source),
    if (reading != null &&
        _hiraganaOnly.hasMatch(reading) &&
        !_katakanaOnly.hasMatch(e.source))
      spellName(e.source, reading,
          person: e.kind == GlossaryKind.person),
  };
}

const _brackets = {
  '〈': '〉', '《': '》', '【': '】', '『': '』', '「': '」', '〔': '〕',
  '［': '］', '＜': '＞', '<': '>',
};

/// [source] without the brackets a book sets a term in (〈庭園〉,
/// 【烈煌刃】): the same word, which as two entries had two Koreans
/// (〈庭園〉 정원, 庭園 테이엔).
String glossarySource(String source) {
  final s = source.trim();
  if (s.length < 3) return s;
  final close = _brackets[s[0]];
  if (close == null || !s.endsWith(close)) return s;
  final inner = s.substring(1, s.length - 1).trim();
  if (inner.isEmpty ||
      inner
          .split('')
          .any((ch) => _brackets.containsKey(ch) || _brackets.containsValue(ch))) {
    return s;
  }
  return inner;
}

GlossaryEntry _withSource(GlossaryEntry e, String source) => GlossaryEntry(
      source: source,
      target: e.target,
      reading: e.reading,
      kind: e.kind,
      gender: e.gender,
      speech: e.speech,
      edited: e.edited,
      family: e.family,
    );

/// Entries of a word in brackets made one with the word's own: the
/// reader's, else a translation over a spelling of the reading (〈庭園〉
/// 정원 over 庭園 테이엔), else the plain word's.
void _mergeBracketed(Map<String, GlossaryEntry> entries) {
  for (final e in entries.values.toList()) {
    final bare = glossarySource(e.source);
    if (bare == e.source) continue;
    entries.remove(e.source);
    final plain = entries[bare];
    if (plain == null) {
      entries[bare] = _withSource(e, bare);
      continue;
    }
    if (plain.edited != e.edited) {
      if (e.edited) entries[bare] = _withSource(e, bare);
      continue;
    }
    final reading = plain.reading ?? e.reading;
    bool spelled(GlossaryEntry x) => _rawSpellings(GlossaryEntry(
            source: bare, target: x.target, reading: reading, kind: x.kind))
        .map((r) => r.replaceAll(' ', ''))
        .contains(x.target.replaceAll(' ', ''));

    if (plain.kind != GlossaryKind.person &&
        e.target.isNotEmpty &&
        spelled(plain) &&
        !spelled(e)) {
      entries[bare] = _withSource(e, bare);
    }
  }
}

/// What someone is, said before a name (配信者クララ, 後輩彩禍, 騎士不夜城):
/// the name is listed on its own, and the description is the
/// translation's to word.
const _rolesBefore = {
  '配信者', '後輩', '先輩', '騎士', '師匠', '弟子', '愛弟子', '当主', 'メイド',
  '執事', '従者', '侍女', '少女', '少年', '妹', '姉', '兄', '弟', '義妹', '義姉',
  '教授', '博士', '担任', '新人', '親友', '幼馴染', '同級生', '先代', '新米',
};

/// Entries that are such a description before a listed person's name.
/// The reader's own entries stay.
void _dropRoleNames(Map<String, GlossaryEntry> entries) {
  for (final e in entries.values.toList()) {
    if (e.edited || e.kind != GlossaryKind.person) continue;
    if (_kinListed(e)) {
      entries.remove(e.source);
      continue;
    }
    final s = e.source;
    for (var k = 1; k < s.length - 1; k++) {
      final role = s.substring(0, k);
      if (!_rolesBefore.contains(role) && !_notNames.contains(role)) continue;
      final name = entries[s.substring(k)];
      if (name != null &&
          name.kind == GlossaryKind.person &&
          name.target.isNotEmpty &&
          name.source.length >= 2) {
        entries.remove(s);
        break;
      }
    }
  }
}

/// A person's name cut short at its start (夜城瑠璃 of 不夜城瑠璃, 士萌々愛
/// of 武士萌々愛: a name before さん was taken four letters at most): an
/// entry the book's [text] has only inside longer names that end with
/// it. A reader's entry goes only where a longer one says the same.
void _dropFragments(Map<String, GlossaryEntry> entries, String text) {
  if (text.isEmpty) return;
  for (final e in entries.values.toList()) {
    if (e.kind != GlossaryKind.person || e.source.runes.length < 2) continue;
    final longer = [
      for (final o in entries.values)
        if (o.kind == GlossaryKind.person &&
            o.source != e.source &&
            o.source.endsWith(e.source) &&
            o.target.isNotEmpty)
          o,
    ];
    if (longer.isEmpty) continue;
    var rest = text;
    for (final o in longer) {
      rest = rest.replaceAll(o.source, '');
    }
    if (rest.contains(e.source)) continue;
    final bare = e.target.replaceAll(' ', '');
    if (e.edited &&
        !longer.any((o) => o.target.replaceAll(' ', '') == bare)) {
      continue;
    }
    entries.remove(e.source);
  }
}

/// A person's names agreeing with each other:
/// - a full name's family name is someone's name (羽切 of 羽切菜摘 was
///   listed as a place, and 하기리나츠미 lost its space);
/// - a full name with no family name known has one where it starts with
///   another full name's family (羽切臣虎 beside 羽切菜摘), or with a
///   listed name followed by another;
/// - a full name's family part is written as the family name's entry
///   (하네키리 오미토라 beside 羽切 = 하기리), unless the full name has the
///   family read with small kana where the entry has it as written;
/// - a name with a ・ (エルルカ・フレエラ) is its parts' words, each as
///   its own entry writes it (다그윌로즈 beside ウィローズ = 윌로스);
/// - a full name in hiragana (ときわこたろう) is the person it reads.
/// The reader's own entries are not changed.
void _namesAgree(Map<String, GlossaryEntry> entries) {
  const person = GlossaryKind.person;
  GlossaryEntry? named(String source) {
    final e = entries[source];
    return e != null && e.kind == person && e.target.isNotEmpty ? e : null;
  }

  final families = {
    for (final e in entries.values)
      if (e.kind == person &&
          (e.family ?? '').isNotEmpty &&
          e.source.length > e.family!.length &&
          e.source.startsWith(e.family!))
        e.family!,
  };
  for (final f in families) {
    final e = entries[f];
    if (e != null && !e.edited && e.kind != person && e.target.isNotEmpty) {
      entries[f] = e.copyWith(kind: person);
    }
  }
  for (final e in entries.values.toList()) {
    if (e.kind != person ||
        e.edited ||
        (e.family ?? '').isNotEmpty ||
        isTitle(e.source) ||
        !_kanjiOnly.hasMatch(e.source)) {
      continue;
    }
    for (var k = e.source.length - 1; k >= 2; k--) {
      final first = e.source.substring(0, k);
      if (named(first) == null) continue;
      if (families.contains(first) || named(e.source.substring(k)) != null) {
        entries[e.source] = e.copyWith(family: () => first);
        break;
      }
    }
  }
  for (final source in entries.keys.toList()) {
    final e = entries[source]!;
    final f = e.family;
    if (e.kind != person ||
        e.edited ||
        f == null ||
        f.isEmpty ||
        e.source.length <= f.length ||
        !e.source.startsWith(f)) {
      continue;
    }
    final first = named(f);
    if (first == null) continue;
    final head = first.target.replaceAll(' ', '');
    if (e.target.replaceAll(' ', '').startsWith(head)) continue;
    final words = e.target.trim().split(RegExp(r'\s+'));
    final rest = words.length == 2
        ? words[1]
        : named(e.source.substring(f.length))?.target.replaceAll(' ', '');
    if (rest == null) continue;
    final readSmall = staleSpellings(first.copyWith(target: words.first))
        .map((o) => o.replaceAll(' ', ''));
    if (words.length == 2 && readSmall.contains(head)) {
      if (!first.edited) entries[f] = first.copyWith(target: words.first);
      continue;
    }
    entries[source] = e.copyWith(target: '$head $rest');
  }
  for (final source in entries.keys.toList()) {
    final e = entries[source]!;
    if (e.kind != person || e.edited || !e.source.contains('・')) continue;
    final parts = e.source.split('・').where((p) => p.isNotEmpty).toList();
    if (parts.length < 2) continue;
    final own = [for (final p in parts) named(p)?.target.replaceAll(' ', '')];
    var words = e.target.trim().split(RegExp(r'\s+'));
    if (words.length != parts.length) {
      final cut = parts.length == 2 && words.length == 1
          ? _cutByEntry(words.first, own) ??
              _cutBySound(words.first, parts)
          : null;
      if (cut != null) {
        words = cut;
      } else if (own.any((w) => w == null)) {
        continue;
      } else {
        words = [for (final w in own) w!];
      }
    }
    final target = [
      for (var i = 0; i < parts.length; i++) own[i] ?? words[i],
    ].join(' ');
    if (target != e.target) entries[source] = e.copyWith(target: target);
  }
  // A full name the reader wrote: its parts as its words; a name the
  // reader wrote: the full names it is part of.
  for (final e in entries.values.toList()) {
    if (!e.edited) continue;
    for (final part in [
      ...partsOfEdited(entries.values.toList(), e),
      ...wholesOfEdited(entries.values.toList(), e),
    ]) {
      final now = entries[part.source];
      if (now != null && !now.edited) entries[part.source] = part;
    }
  }
  final byReading = <String, GlossaryEntry>{};
  for (final e in entries.values) {
    final r = e.reading;
    if (e.kind == person &&
        e.target.isNotEmpty &&
        r != null &&
        !_hiraganaOnly.hasMatch(e.source)) {
      byReading.putIfAbsent(_hiragana(r), () => e);
    }
  }
  for (final source in entries.keys.toList()) {
    final e = entries[source]!;
    if (e.edited || source.length < 4 || !_hiraganaOnly.hasMatch(source)) {
      continue;
    }
    final who = byReading[source];
    if (who == null || (e.kind == person && e.target == who.target)) continue;
    entries[source] = e.copyWith(
        kind: person,
        target: who.target,
        gender: who.gender,
        family: () => who.target.contains(' ') ? '' : null);
  }
}

/// The entries of [entries] that are parts of the person the reader
/// just wrote as [edited], written as its two words: the family name and
/// the given name (樋端温海 = 히바타 하루미 → 樋端 = 히바타, 温海 = 하루미),
/// marked as the reader's too. The parts are its [GlossaryEntry.family]
/// and the rest, or a listed person its source ends with and what is
/// before that. Entries the reader set themselves are left alone.
List<GlossaryEntry> partsOfEdited(
    List<GlossaryEntry> entries, GlossaryEntry edited) {
  const person = GlossaryKind.person;
  final words = edited.target.trim().split(RegExp(r'\s+'));
  if (edited.kind != person || words.length != 2) return const [];
  final bySource = {
    for (final e in entries)
      if (e.source != edited.source) e.source: e,
  };
  final source = edited.source;
  String? cut;
  final family = edited.family;
  final dotted = source.split('・');
  if (dotted.length == 2) {
    // (Its words are its parts: ラン is not the end of バオラン.)
    final parts = [dotted[0], dotted[1]];
    final out = <GlossaryEntry>[];
    for (var i = 0; i < 2; i++) {
      final e = bySource[parts[i]];
      if (e == null ||
          e.edited ||
          e.kind != person ||
          e.target.isEmpty ||
          e.target == words[i]) {
        continue;
      }
      out.add(e.copyWith(target: words[i], edited: true));
    }
    return out;
  }
  if (source.contains('・')) return const [];
  if (family != null &&
      family.isNotEmpty &&
      source.length > family.length &&
      source.startsWith(family)) {
    cut = family;
  } else {
    for (var k = 1; k < source.length; k++) {
      final rest = bySource[source.substring(k)];
      if (rest != null && rest.kind == person && rest.target.isNotEmpty) {
        cut = source.substring(0, k);
        break;
      }
    }
  }
  if (cut == null) return const [];
  final out = <GlossaryEntry>[];
  for (final (part, word) in [
    (cut, words[0]),
    (source.substring(cut.length), words[1]),
  ]) {
    final e = bySource[part];
    if (e == null ||
        e.edited ||
        e.kind != person ||
        e.target.isEmpty ||
        e.target == word) {
      continue;
    }
    out.add(e.copyWith(target: word, edited: true));
  }
  return out;
}

/// The other way: the full names of [entries] that hold [edited], a name
/// the reader just wrote, as their family or their given name - each
/// written with the reader's word in its place (温海 = 하루미 → 樋端温海
/// 히바타 하루미). Only full names in two words whose cut is known (their
/// [GlossaryEntry.family], or the other part listed); the reader's own
/// stay as they are.
List<GlossaryEntry> wholesOfEdited(
    List<GlossaryEntry> entries, GlossaryEntry edited) {
  const person = GlossaryKind.person;
  final word = edited.target.trim();
  if (edited.kind != person || word.isEmpty || word.contains(' ')) {
    return const [];
  }
  final bySource = {for (final e in entries) e.source: e};
  final out = <GlossaryEntry>[];
  for (final e in entries) {
    if (e.edited ||
        e.kind != person ||
        e.source == edited.source ||
        e.source.contains('・')) {
      continue;
    }
    final words = e.target.trim().split(RegExp(r'\s+'));
    if (words.length != 2) continue;
    final family = e.family;
    String? cut;
    if (family != null && family.isNotEmpty && e.source.startsWith(family)) {
      cut = family;
    } else if (e.source.startsWith(edited.source) &&
        bySource[e.source.substring(edited.source.length)]?.kind == person) {
      cut = edited.source;
    } else if (e.source.endsWith(edited.source) &&
        bySource[e.source.substring(
                0, e.source.length - edited.source.length)]
            ?.kind ==
            person) {
      cut = e.source.substring(0, e.source.length - edited.source.length);
    }
    if (cut == null || cut.isEmpty || cut.length >= e.source.length) continue;
    final next = cut == edited.source
        ? '$word ${words[1]}'
        : e.source.substring(cut.length) == edited.source
            ? '${words[0]} $word'
            : null;
    if (next == null || next == e.target) continue;
    out.add(e.copyWith(target: next));
  }
  return out;
}

/// [bare], one word for a name of two parts, cut where one part's own
/// entry ([own], null where none) starts or ends it (애노류티 beside
/// 愛乃 = 애노); null where neither does.
List<String>? _cutByEntry(String bare, List<String?> own) {
  final a = own[0], b = own[1];
  if (a != null && a.isNotEmpty && a.length < bare.length &&
      bare.startsWith(a)) {
    return [a, bare.substring(a.length)];
  }
  if (b != null && b.isNotEmpty && b.length < bare.length &&
      bare.endsWith(b)) {
    return [bare.substring(0, bare.length - b.length), b];
  }
  return null;
}

/// [bare], one word for a name of two [parts] (ダグ・ウィローズ =
/// 다그윌로즈), cut where the second part's sound starts; null where no
/// cut sounds right.
List<String>? _cutBySound(String bare, List<String> parts) {
  if (bare.length < 2) return null;
  int letters(String kana) =>
      kana.replaceAll(RegExp('[ァィゥェォャュョッーぁぃぅぇぉゃゅょっ]'), '').length;
  final a = letters(parts[0]), b = letters(parts[1]);
  if (a == 0 || b == 0) return null;
  final head = kanaToHangul(parts[0]), tail = kanaToHangul(parts[1]);
  // A part in kanji (愛乃・リュティ) has no sound to go by.
  if (head.isEmpty || tail.isEmpty) return null;
  int shared(String x, String y) {
    final left = y.split('');
    var n = 0;
    for (final ch in x.split('')) {
      if (left.remove(ch)) n++;
    }
    return n;
  }

  final guess = (bare.length * a / (a + b)).round().clamp(1, bare.length - 1);
  int? best;
  var score = -1;
  for (final k in [guess, guess - 1, guess + 1]) {
    if (k < 1 || k >= bare.length) continue;
    final h = bare.substring(0, k), t = bare.substring(k);
    if (!_soundsLike(h, head) && !_soundsLike(t, tail)) continue;
    var n = shared(h, head) + shared(t, tail);
    if (h[h.length - 1] == head[head.length - 1]) n++;
    if (t[0] == tail[0]) n++;
    if (n > score) {
      score = n;
      best = k;
    }
  }
  return best == null ? null : [bare.substring(0, best), bare.substring(best)];
}

/// The glossary before the model has looked at it: the book's furigana
/// for words it gives one, as a hint (not yet a fixed form).
BookGlossary readingsGlossary(Map<String, String> readings) => BookGlossary(
      entries: [
        for (final e in readings.entries)
          if (e.key.runes.length >= 2)
            GlossaryEntry(
              source: e.key,
              target: '',
              reading: e.value,
              kind: GlossaryKind.term,
            ),
      ],
    );

/// [fresh] entries over [old] ones, the reader's edits kept as they are
/// (an entry a request failed to bring back stays as it was).
BookGlossary mergeGlossary(BookGlossary old, List<GlossaryEntry> fresh) {
  final merged = <String, GlossaryEntry>{
    for (final e in old.entries) e.source: e,
  };
  for (final e in fresh) {
    if (merged[e.source]?.edited ?? false) continue;
    merged[e.source] = e;
  }
  _dropNameScraps(merged);
  _mergeBracketed(merged);
  _dropRoleNames(merged);
  _namesAgree(merged);
  _partsAgree(merged);
  return old.copyWith(
      entries: tidyNames(merged.values.toList()),
      complete: true,
      version: BookGlossary.currentVersion);
}

/// A name cut out of the text with a scrap of what stood beside it (様隼人
/// of 〜様隼人, 藍那同 of 藍那同様): an entry that is another person's
/// entry with an honorific before it or such a word after it. The
/// reader's own entries stay.
void _dropNameScraps(Map<String, GlossaryEntry> entries) {
  const before = ['様', '殿', 'さん', 'くん', '君'];
  const after = ['同', '達', '等', '様', '殿'];
  bool person(String source) =>
      entries[source]?.kind == GlossaryKind.person;
  for (final e in entries.values.toList()) {
    if (e.edited) continue;
    final s = e.source;
    final scrap = before.any((b) =>
            s.length > b.length && s.startsWith(b) && person(s.substring(b.length))) ||
        after.any((a) =>
            s.length > a.length &&
            s.endsWith(a) &&
            person(s.substring(0, s.length - a.length)));
    if (scrap) entries.remove(s);
  }
}

/// How [paragraphs] narrate: in the first person when the narration says
/// 俺, 僕 or 私 often (more than once in 15 paragraphs), otherwise in the
/// third person. Its hero is the [names] candidate the narration sees
/// things through (周としては, 周にとって, 周自身) clearly more than anyone
/// else's; the heroine may well be named more often.
({Narration narration, String? hero}) bookNarration(
    List<String> paragraphs, Iterable<String> names) {
  final told = paragraphs
      .where((p) => !RegExp(r'^[「『（(“]').hasMatch(p))
      .toList();
  if (told.length < 30) return (narration: Narration.unknown, hero: null);
  final text = told.join('\n');
  final self = RegExp(r'俺|僕|(?<!私立)私(?!立)').allMatches(text).length;
  if (self * 15 > told.length) {
    return (narration: Narration.firstPerson, hero: null);
  }
  String? hero;
  var best = 0, second = 0;
  for (final n in names) {
    final c = RegExp('${RegExp.escape(n)}(?:としては|としても|にとって|自身|の方から)')
        .allMatches(text)
        .length;
    if (c > best) {
      second = best;
      best = c;
      hero = n;
    } else if (c > second) {
      second = c;
    }
  }
  if (best < 5 || best < second * 2) hero = null;
  return (narration: Narration.thirdPerson, hero: hero);
}

// ---------------------------------------------------------------------------
// Kana to Hangul (names)
// ---------------------------------------------------------------------------

const _row = {
  'あ': '아', 'い': '이', 'う': '우', 'え': '에', 'お': '오',
  'か': '카', 'き': '키', 'く': '쿠', 'け': '케', 'こ': '코',
  'が': '가', 'ぎ': '기', 'ぐ': '구', 'げ': '게', 'ご': '고',
  'さ': '사', 'し': '시', 'す': '스', 'せ': '세', 'そ': '소',
  'ざ': '자', 'じ': '지', 'ず': '즈', 'ぜ': '제', 'ぞ': '조',
  'た': '타', 'ち': '치', 'つ': '츠', 'て': '테', 'と': '토',
  'だ': '다', 'ぢ': '지', 'づ': '즈', 'で': '데', 'ど': '도',
  'な': '나', 'に': '니', 'ぬ': '누', 'ね': '네', 'の': '노',
  'は': '하', 'ひ': '히', 'ふ': '후', 'へ': '헤', 'ほ': '호',
  'ば': '바', 'び': '비', 'ぶ': '부', 'べ': '베', 'ぼ': '보',
  'ぱ': '파', 'ぴ': '피', 'ぷ': '푸', 'ぺ': '페', 'ぽ': '포',
  'ま': '마', 'み': '미', 'む': '무', 'め': '메', 'も': '모',
  'や': '야', 'ゆ': '유', 'よ': '요',
  'ら': '라', 'り': '리', 'る': '루', 'れ': '레', 'ろ': '로',
  'わ': '와', 'ゐ': '이', 'ゑ': '에', 'を': '오', 'ゔ': '부',
  'ぁ': '아', 'ぃ': '이', 'ぅ': '우', 'ぇ': '에', 'ぉ': '오',
};

const _youon = {
  'きゃ': '캬', 'きゅ': '큐', 'きょ': '쿄',
  'ぎゃ': '갸', 'ぎゅ': '규', 'ぎょ': '교',
  'しゃ': '샤', 'しゅ': '슈', 'しょ': '쇼',
  'じゃ': '자', 'じゅ': '주', 'じょ': '조',
  'ちゃ': '차', 'ちゅ': '추', 'ちょ': '초',
  'にゃ': '냐', 'にゅ': '뉴', 'にょ': '뇨',
  'ひゃ': '햐', 'ひゅ': '휴', 'ひょ': '효',
  'びゃ': '뱌', 'びゅ': '뷰', 'びょ': '뵤',
  'ぴゃ': '퍄', 'ぴゅ': '퓨', 'ぴょ': '표',
  'みゃ': '먀', 'みゅ': '뮤', 'みょ': '묘',
  'りゃ': '랴', 'りゅ': '류', 'りょ': '료',
  'てぃ': '티', 'でぃ': '디', 'ふぁ': '파', 'ふぃ': '피', 'ふぇ': '페',
  'ふぉ': '포', 'うぃ': '위', 'うぇ': '웨', 'うぉ': '워', 'しぇ': '셰',
  'ちぇ': '체', 'じぇ': '제', 'つぁ': '차',
  'ぢゃ': '자', 'ぢゅ': '주', 'ぢょ': '조', 'でゅ': '듀', 'てゅ': '튜',
  'とぅ': '투', 'どぅ': '두', 'すぃ': '시', 'ずぃ': '지', 'いぇ': '예',
  'ゔぁ': '바', 'ゔぃ': '비', 'ゔぇ': '베', 'ゔぉ': '보', 'くぁ': '콰',
  'ぐぁ': '과', 'つぃ': '치', 'つぇ': '체', 'つぉ': '초',
};

String _hiragana(String s) => String.fromCharCodes(s.runes.map(
    (r) => r >= 0x30A1 && r <= 0x30F6 ? r - 0x60 : r));

/// [syllable] with a final consonant added (ㄴ = 4, ㅅ = 19).
String _withFinal(String syllable, int finalIndex) {
  final code = syllable.codeUnitAt(0);
  if (code < 0xAC00 || code > 0xD7A3 || (code - 0xAC00) % 28 != 0) {
    return syllable;
  }
  return String.fromCharCode(code + finalIndex);
}

/// A name's kana reading in Hangul the way Korean light-novel editions
/// spell names: かずき → 카즈키, しょうた → 쇼타, いっせい → 잇세이,
/// けんた → 켄타. Long vowels after o and u are dropped, as names are
/// usually written.
String kanaToHangul(String kana) {
  final s = _hiragana(kana.trim());
  final out = <String>[];
  String? previousVowelRow;
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    final pair = i + 1 < s.length ? s.substring(i, i + 2) : null;
    if (pair != null && _youon.containsKey(pair)) {
      out.add(_youon[pair]!);
      previousVowelRow = _vowelOf(pair[1]);
      i++;
      continue;
    }
    if (ch == 'ー') continue;
    if (ch == 'ん') {
      if (out.isNotEmpty) {
        out[out.length - 1] = _withFinal(out.last, 4);
      } else {
        out.add('은');
      }
      previousVowelRow = null;
      continue;
    }
    if (ch == 'っ') {
      if (out.isNotEmpty) out[out.length - 1] = _withFinal(out.last, 19);
      previousVowelRow = null;
      continue;
    }
    // おう, こう, ゆう ... : the second vowel is the long mark of the first.
    if (ch == 'う' &&
        (previousVowelRow == 'o' || previousVowelRow == 'u') &&
        out.isNotEmpty) {
      continue;
    }
    final h = _row[ch];
    if (h == null) {
      if (RegExp(r'\s').hasMatch(ch)) out.add(' ');
      previousVowelRow = null;
      continue;
    }
    out.add(h);
    previousVowelRow = _vowelOf(ch);
  }
  return out.join().replaceAll(RegExp(r'\s+'), ' ').trim();
}

String? _vowelOf(String kana) {
  const rows = {
    'a': 'あかがさざただなはばぱまやらわぁゃ',
    'i': 'いきぎしじちぢにひびぴみりぃ',
    'u': 'うくぐすずつづぬふぶぷむゆるぅゅ',
    'e': 'えけげせぜてでねへべぺめれぇ',
    'o': 'おこごそぞとどのほぼぽもよろをぉょ',
  };
  for (final e in rows.entries) {
    if (e.value.contains(kana)) return e.key;
  }
  return null;
}

/// Korean spellings [entry] may have been written with before its form
/// was set right, from the way the book writes it: its furigana read as
/// written where the form is now read with small kana (新条 しんじよう:
/// 신지요 beside 신조), and katakana with its small ャ, ュ, ョ read large (アーリャ:
/// 아리야). Its own form, forms of one syllable and [taken] (other
/// entries' forms) are left out. A translation that still has one wrote
/// the name the old way where the book's text does not have the word
/// itself (アリサ, a pronoun), which no renaming reaches.
Set<String> staleSpellings(GlossaryEntry entry, {Set<String> taken = const {}}) {
  if (entry.kind != GlossaryKind.person) return const {};
  final own = entry.target.replaceAll(' ', '');
  final spellings = <String>{};
  final reading = entry.reading;
  if (reading != null && reading.isNotEmpty) {
    // Only where the form now is one with small kana read small: a form
    // spelled as the furigana is written (春一郎 시윤이치로, the same in
    // every volume) may be the misreading itself, and its right form is
    // not to be taken for an old one.
    // (A reading kept with small kana already, しんじょう, is looked at
    // as furigana write it, しんじよう.)
    const large = {'ゃ': 'や', 'ゅ': 'ゆ', 'ょ': 'よ', 'っ': 'つ'};
    final written =
        _hiragana(reading).split('').map((c) => large[c] ?? c).join();
    final variants = readingVariants(written);
    final readSmall = {
      for (final v in variants.skip(1))
        spellName(entry.source, v, person: true).replaceAll(' ', ''),
    };
    if (readSmall.contains(own)) {
      spellings.add(spellName(entry.source, variants.first, person: true));
    }
  }
  if (_katakanaOnly.hasMatch(entry.source)) {
    const large = {'ャ': 'ヤ', 'ュ': 'ユ', 'ョ': 'ヨ'};
    final read = entry.source.split('').map((c) => large[c] ?? c).join();
    if (read != entry.source) spellings.add(kanaToHangul(read));
  }
  return {
    for (final s in spellings)
      if (s.replaceAll(' ', '') != own &&
          s.replaceAll(' ', '').runes.length >= 2 &&
          !taken.contains(s) &&
          !taken.contains(s.replaceAll(' ', '')))
        s,
  };
}
