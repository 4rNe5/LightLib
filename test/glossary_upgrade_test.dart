// A glossary an earlier version made, and the translations made with it,
// set right from the book alone: the owner's 준 타로 (the glossary cut
// 純太郎 after 純, his short name) and しずく, which it never had.

// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Package imports:
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/glossary_service.dart';
import 'package:openlib/services/translation/paragraph_text.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/services/translation/translation_repair.dart';
import 'package:openlib/services/translation/translator.dart';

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

/// A model that must not be asked.
class _NoModel implements Translator {
  int asked = 0;
  @override
  String? get deviceLabel => null;
  @override
  int get batchSize => 12;
  @override
  Future<void> load() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<String?> complete(String prompt,
      {required int maxTokens,
      TranslationPriority priority = TranslationPriority.background,
      String? head}) async {
    asked++;
    return null;
  }

  @override
  Future<String> translate(String text,
      {required String targetLanguage,
      String? sourceLanguage,
      String? context,
      String? following,
      TranslationPriority priority = TranslationPriority.background}) async {
    asked++;
    return '';
  }

  @override
  Future<List<String>> translateBatch(List<String> texts,
      {required String targetLanguage,
      String? sourceLanguage,
      List<String> before = const [],
      List<String?> beforeTranslations = const [],
      Map<String, String> readings = const {},
      BookGlossary glossary = BookGlossary.empty,
      TranslationPriority priority = TranslationPriority.background,
      void Function(int index, String translation)? onEach}) async {
    asked++;
    return [for (final _ in texts) ''];
  }
}

void main() {
  test('opened again: the glossary and the translations are set right, '
      'no model asked', () async {
    final dir = Directory.systemTemp.createTempSync('glossary_upgrade');
    addTearDown(() => dir.deleteSync(recursive: true));
    final service = GlossaryService.instance..directory = () async => dir;
    const jun = '<ruby>純太郎<rt>じゅんたろう</rt></ruby>';
    final book = File('${dir.path}/book.epub')
      ..writeAsBytesSync(_epub([
        for (var i = 0; i < 4; i++) ...[
          '「純くん、おはよう」と言われて$junは笑った。',
          '「しずくちゃん」と呼ぶと、しずくは振り向いた。しずくの髪が揺れた。',
          '$junは店を出た。',
        ],
        '空は青かった。',
      ]));
    final paragraphs = epubReaderParagraphs(book.readAsBytesSync())!;
    expect(paragraphs, contains('純太郎は店を出た。'));

    // As the version before left it.
    File('${dir.path}/upgrade.epub.json').writeAsStringSync(jsonEncode({
      'version': 1,
      'complete': true,
      'narration': 'thirdPerson',
      'entries': [
        {'source': '純', 'target': '준', 'kind': 'person', 'gender': 'male'},
        {
          'source': '純太郎',
          'target': '준 타로',
          'reading': 'じゅんたろう',
          'kind': 'person',
          'gender': 'male',
        },
      ],
    }));
    final cache = await TranslationCache.open(
        bookFileName: 'upgrade.epub',
        targetLanguage: 'ko',
        modelId: TranslationCache.sharedModelId(lightNovel: true),
        directory: dir);
    cache
      ..store('純太郎は店を出た。', '준 타로는 가게를 나왔다.')
      ..store('「しずくちゃん」と呼ぶと、しずくは振り向いた。しずくの髪が揺れた。',
          '“시즈크.” 하고 부르자 시즈크는 돌아보았다. 시즈쿠의 머리카락이 흔들렸다.')
      ..store('空は青かった。', '하늘은 파랬다.');
    await cache.flush();

    final repaired = <int>[];
    GlossaryService.onUpgraded = (bookFile, bookPath, glossary) async {
      repaired.add(await repairTranslatedNames(
          bookFile: bookFile,
          bookPath: bookPath,
          glossary: glossary,
          directory: dir));
    };
    addTearDown(() => GlossaryService.onUpgraded = null);

    final model = _NoModel();
    final glossary = await service.ensure(
        bookFile: 'upgrade.epub', bookPath: book.path, translator: model);
    // The upgrade's listener works on after the glossary is handed back.
    for (var i = 0; i < 50 && repaired.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(model.asked, 0);
    expect(glossary.version, BookGlossary.currentVersion);
    final target = {for (final e in glossary.entries) e.source: e.target};
    expect(target['純太郎'], '준타로');
    expect(target['純'], '준');
    expect(target['しずく'], '시즈쿠');
    expect(glossary.entries.firstWhere((e) => e.source == 'しずく').gender,
        GlossaryGender.female);
    // Kept as it was otherwise, and saved in the new form.
    expect(glossary.narration, Narration.thirdPerson);
    expect(
        BookGlossary.decode(
                File('${dir.path}/upgrade.epub.json').readAsStringSync())
            .version,
        BookGlossary.currentVersion);

    expect(repaired, [2]);
    expect(cache.lookup('純太郎は店を出た。'), '준타로는 가게를 나왔다.');
    expect(
        cache.lookup('「しずくちゃん」と呼ぶと、しずくは振り向いた。しずくの髪が揺れた。'),
        '“시즈쿠.” 하고 부르자 시즈쿠는 돌아보았다. 시즈쿠의 머리카락이 흔들렸다.');
    expect(cache.lookup('空は青かった。'), '하늘은 파랬다.');

    // Opened once more: nothing left to do.
    repaired.clear();
    await service.ensure(
        bookFile: 'upgrade.epub', bookPath: book.path, translator: model);
    expect(model.asked, 0);
    expect(repaired, isEmpty);
  });

  test('grammar a glossary of version 4 had as a name: taken out, and '
      'what was translated with it made again', () async {
    final dir = Directory.systemTemp.createTempSync('glossary_grammar');
    addTearDown(() => dir.deleteSync(recursive: true));
    final service = GlossaryService.instance..directory = () async => dir;
    const withIt = '「だって、しずくちゃんが来ないから」';
    const alsoIt = '「だって君は来なかった」';
    const without = 'しずくは振り向いた。しずくの髪が揺れた。';
    final book = File('${dir.path}/book.epub')
      ..writeAsBytesSync(_epub([
        for (var i = 0; i < 4; i++) ...[withIt, alsoIt, without],
      ]));
    File('${dir.path}/grammar.epub.json').writeAsStringSync(jsonEncode({
      'version': 4,
      'complete': true,
      'entries': [
        {'source': 'だって', 'target': '닷테', 'kind': 'person'},
        {'source': 'って', 'target': '테', 'kind': 'person'},
        {'source': 'しずく', 'target': '시즈쿠', 'kind': 'person'},
      ],
    }));
    final cache = await TranslationCache.open(
        bookFileName: 'grammar.epub',
        targetLanguage: 'ko',
        modelId: TranslationCache.sharedModelId(lightNovel: true),
        directory: dir);
    cache
      ..store(withIt, '“닷테, 시즈쿠가 안 오니까.”')
      // Translated well in spite of the entry: left alone.
      ..store(alsoIt, '“하지만 넌 안 왔잖아.”')
      ..store(without, '시즈쿠는 돌아보았다. 시즈쿠의 머리카락이 흔들렸다.');
    await cache.flush();

    final marked = <int>[];
    GlossaryService.onDropped = (bookFile, bookPath, dropped) async {
      marked.add(await redoDroppedEntries(
          bookFile: bookFile,
          bookPath: bookPath,
          dropped: dropped,
          directory: dir));
    };
    addTearDown(() => GlossaryService.onDropped = null);

    final glossary = await service.ensure(
        bookFile: 'grammar.epub', bookPath: book.path, translator: _NoModel());
    for (var i = 0; i < 50 && marked.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect([for (final e in glossary.entries) e.source], ['しずく']);
    // 테 (of って) is in too many words to tell: only 닷테 is looked for.
    expect(marked, [1]);
    final after = await TranslationCache.open(
        bookFileName: 'grammar.epub',
        targetLanguage: 'ko',
        modelId: TranslationCache.sharedModelId(lightNovel: true),
        directory: dir);
    expect(after.lookup(withIt), isNull);
    expect(after.lookup(alsoIt), '“하지만 넌 안 왔잖아.”');
    expect(after.lookup(without), '시즈쿠는 돌아보았다. 시즈쿠의 머리카락이 흔들렸다.');
  });

  test('opened again: a name the series writes another way is written so, '
      'in the glossary and in what was translated', () async {
    final dir = Directory.systemTemp.createTempSync('glossary_series');
    addTearDown(() => dir.deleteSync(recursive: true));
    final service = GlossaryService.instance..directory = () async => dir;
    const line = '「新条さん」と呼ぶと、新条は振り向いた。';
    final book = File('${dir.path}/book.epub')
      ..writeAsBytesSync(_epub([for (var i = 0; i < 3; i++) line]));
    File('${dir.path}/v3.epub.json').writeAsStringSync(jsonEncode({
      'version': 5,
      'complete': true,
      'entries': [
        {
          'source': '新条',
          'target': '신지요',
          'reading': 'しんじよう',
          'kind': 'person',
        },
      ],
    }));
    GlossaryService.seriesOf = (file) async => (
          before: [
            const BookGlossary(complete: true, entries: [
              GlossaryEntry(
                  source: '新条',
                  target: '신조',
                  reading: 'しんじょう',
                  kind: GlossaryKind.person),
            ]),
          ],
          after: <BookGlossary>[],
        );
    addTearDown(() => GlossaryService.seriesOf = null);
    final cache = await TranslationCache.open(
        bookFileName: 'v3.epub',
        targetLanguage: 'ko',
        modelId: TranslationCache.sharedModelId(lightNovel: true),
        directory: dir);
    cache.store(line, '“신지요 씨.” 하고 부르자 신지요는 돌아보았다.');
    await cache.flush();
    final renamed = <int>[];
    GlossaryService.onRenamed = (bookFile, bookPath, renames) async {
      renamed.add(await renameTranslatedNames(
          bookFile: bookFile,
          bookPath: bookPath,
          renames: renames,
          directory: dir));
    };
    addTearDown(() => GlossaryService.onRenamed = null);

    final glossary = await service.ensure(
        bookFile: 'v3.epub', bookPath: book.path, translator: _NoModel());
    for (var i = 0; i < 50 && renamed.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(glossary.entries.single.target, '신조');
    expect(renamed, [1]);
    expect(cache.lookup(line), '“신조 씨.” 하고 부르자 신조는 돌아보았다.');
  });
}
