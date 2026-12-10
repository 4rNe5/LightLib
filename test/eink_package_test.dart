// The zip the web makes for the e-ink reader without a network: the
// books' files stored as they are, their covers, and library.json with
// each book's place on the account as the phone wrote it. And the web's
// section that makes it.

// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/sync/eink_package.dart';
import 'package:openlib/services/epub_package.dart';
import 'package:openlib/services/sync/sync_engine.dart';
import 'package:openlib/services/translation/paragraph_text.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/ui/components/eink_export_panel.dart';
import 'package:openlib/web/web_eink_export.dart';

Uint8List _epub() => ZipEncoder().encodeBytes(Archive()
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
          '<p>和希は言った。</p><p>未訳の段落。</p></body></html>')));

RemoteBook _book(String md5, String title,
        {String format = 'epub', bool cover = false, int size = 1000}) =>
    RemoteBook(
      md5: md5,
      bookId: 'local_$md5',
      fileName: '$md5.epub',
      title: title,
      author: 'A',
      format: format,
      sizeBytes: size,
      hasFile: true,
      hasCover: cover,
      addedAt: DateTime.utc(2026, 12, 1),
    );

class _Remote implements SyncRemote {
  _Remote({this.epub, this.translations = const {}});
  final Uint8List? epub;

  /// By `md5|lang|style`.
  final Map<String, Map<String, String>> translations;
  final asked = <String>[];

  @override
  Future<List<RemoteTranslations>> translationIndex() async => [
        for (final k in translations.keys)
          RemoteTranslations(
            md5: k.split('|')[0],
            lang: k.split('|')[1],
            style: k.split('|')[2],
            count: translations[k]!.length,
            updatedAt: DateTime.utc(2026),
          ),
      ];

  @override
  Future<Map<String, String>> translationEntries(
          String md5, String lang, String style) async =>
      translations['$md5|$lang|$style'] ?? const {};

  @override
  Future<List<RemoteProgress>> progress() async => [
        RemoteProgress(
          md5: 'a' * 32,
          position: 'foliate:epubcfi(/6/26!/4/2,/120/1:0,/130/1:12)',
          completed: false,
          updatedAt: DateTime.utc(2026, 12, 5, 8, 8, 8, 993),
          fraction: 0.08,
        ),
      ];

  @override
  Future<Uint8List> downloadBook(String md5, String format,
      {void Function(int received, int? total)? onProgress}) async {
    asked.add('book:$md5');
    return epub ?? Uint8List.fromList(utf8.encode('EPUB of $md5'));
  }

  @override
  Future<Uint8List?> downloadCover(String md5) async {
    asked.add('cover:$md5');
    return Uint8List.fromList([0xFF, 0xD8, 0xFF]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('books, covers and the places, as the reader reads them', () async {
    final remote = _Remote();
    final seen = <String>[];
    final zip = await einkPackage(
      remote,
      [
        _book('a' * 32, '探偵はもう、死んでいる。', cover: true),
        _book('b' * 32, 'Second'),
        _book('c' * 32, 'A PDF', format: 'pdf'),
      ],
      onProgress: (done, total) => seen.add('$done/$total'),
      now: DateTime.utc(2026, 12, 5, 9),
    );
    final archive = ZipDecoder().decodeBytes(zip);
    final names = [for (final f in archive.files) f.name];
    expect(names, containsAll([
      'LightLib/books/${'a' * 32}.epub',
      'LightLib/covers/${'a' * 32}.jpg',
      'LightLib/books/${'b' * 32}.epub',
      'LightLib/library.json',
    ]));
    // No PDF (the reader reads EPUB), no cover where the account has none.
    expect(names.where((n) => n.contains('c' * 32)), isEmpty);
    expect(remote.asked, isNot(contains('cover:${'b' * 32}')));
    // Stored as they are: an EPUB is a zip already.
    final epub = archive.findFile('LightLib/books/${'a' * 32}.epub')!;
    expect(epub.compression, CompressionType.none);
    expect(utf8.decode(epub.content), 'EPUB of ${'a' * 32}');
    expect(seen, ['0/2', '1/2', '2/2']);

    final json = jsonDecode(
            utf8.decode(archive.findFile('LightLib/library.json')!.content))
        as Map<String, dynamic>;
    expect(json['format'], 'lightlib-eink');
    expect(json['version'], einkPackageVersion);
    final books = (json['books'] as List).cast<Map<String, dynamic>>();
    expect(books, hasLength(2));
    final first = books.first;
    expect(first['title'], '探偵はもう、死んでいる。');
    expect(first['file'], 'books/${'a' * 32}.epub');
    expect(first['cover'], 'covers/${'a' * 32}.jpg');
    expect(first['position'], 'foliate:epubcfi(/6/26!/4/2,/120/1:0,/130/1:12)');
    expect(first['fraction'], closeTo(0.08, 1e-9));
    expect(first['completed'], false);
    expect(first['read_at'], '2026-12-05T08:08:08.993Z');
    // A book not read yet has no place.
    expect(books[1].containsKey('position'), isFalse);
    expect(books[1]['cover'], isNull);
  });

  test('a book the account translated goes translated, under its own name',
      () async {
    final epub = _epub();
    final paragraphs = epubReaderParagraphs(epub)!;
    final a = 'a' * 32, b = 'b' * 32;
    final remote = _Remote(epub: epub, translations: {
      '$a|ko|shared': {TranslationCache.keyFor(paragraphs[0]): '카즈키는 말했다.'},
      // Another language, and the other style with less: not taken.
      '$a|en|shared': {TranslationCache.keyFor(paragraphs[0]): 'Kazuki said.'},
      '$a|ko|shared+plain': {},
    });
    final zip = await einkPackage(remote, [_book(a, 'T'), _book(b, 'U')],
        translateTo: 'ko');
    final archive = ZipDecoder().decodeBytes(zip);
    final copy = archive.findFile('LightLib/books/$a.epub')!.content;
    final text = EpubPackage.open(Uint8List.fromList(copy))!
        .text('OEBPS/c1.xhtml')!;
    expect(text, contains('카즈키는 말했다.'));
    expect(text, contains('未訳の段落。'));
    // A book with nothing translated goes as it is.
    expect(archive.findFile('LightLib/books/$b.epub')!.content, epub);

    final books = ((jsonDecode(utf8.decode(
                archive.findFile('LightLib/library.json')!.content))
            as Map)['books'] as List)
        .cast<Map<String, dynamic>>();
    expect(books[0]['translated'], {'lang': 'ko', 'paragraphs': 1, 'of': 2});
    expect(books[0]['size'], copy.length);
    expect(books[1].containsKey('translated'), isFalse);

    // Without a language: the originals.
    final plain = ZipDecoder().decodeBytes(
        await einkPackage(remote, [_book(a, 'T')]));
    expect(plain.findFile('LightLib/books/$a.epub')!.content, epub);
  });

  test('the zip is named so the reader finds it', () {
    expect(einkPackageName(DateTime(2026, 12, 5, 18, 7)),
        'lightlib-eink-20261205-1807.zip');
  });

  test('a book the browser has is not fetched again; its translations go too',
      () async {
    final epub = _epub();
    final paragraphs = epubReaderParagraphs(epub)!;
    final a = 'a' * 32, b = 'b' * 32;
    final remote = _Remote(epub: epub, translations: {
      '$a|ko|shared': {TranslationCache.keyFor(paragraphs[0]): '카즈키는 말했다.'},
    });
    final zip = await einkPackage(remote, [_book(a, 'T'), _book(b, 'U')],
        translateTo: 'ko',
        localFile: (book) async => book.md5 == a ? epub : null,
        localTranslations: (book, lang, style) async => book.md5 == a
            ? {TranslationCache.keyFor(paragraphs[1]): '번역 안 된 문단.'}
            : null);
    // Only the book not here was fetched.
    expect(remote.asked.where((x) => x.startsWith('book:')), ['book:$b']);
    final archive = ZipDecoder().decodeBytes(zip);
    final text = EpubPackage.open(Uint8List.fromList(
            archive.findFile('LightLib/books/$a.epub')!.content))!
        .text('OEBPS/c1.xhtml')!;
    // The account's paragraph and the one translated here only.
    expect(text, contains('카즈키는 말했다.'));
    expect(text, contains('번역 안 된 문단.'));
  });

  testWidgets('many books: a filter, and "All" takes what it shows',
      (tester) async {
    List<String>? asked;
    var shared = 0;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: EinkExportPanel(
            hint: 'hint',
            translatedHint: 'translated',
            books: [
              for (var i = 0; i < 10; i++)
                EinkChoice(
                    id: '$i',
                    title: i < 3 ? 'Spice $i' : 'Book $i',
                    sizeBytes: 1024 * 1024),
            ],
            make: (books, {required onProgress, translateTo, required style}) async {
              asked = [for (final b in books) b.id];
              return EinkMade('saved',
                  missing: const ['Lost'], share: () async => shared++);
            },
          ),
        ),
      ),
    ));
    await tester.enterText(
        find.byKey(const ValueKey('einkUsbFilter')), 'spice');
    await tester.pump();
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    await tester.tap(find.byKey(const ValueKey('einkUsbAll')));
    await tester.pump();
    expect(find.textContaining('Books: 3 · 3 MB'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('einkUsbMake')));
    await tester.pump();
    await tester.pump();
    expect(asked, ['0', '1', '2']);
    expect(find.text('saved'), findsOneWidget);
    expect(find.textContaining('Lost'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('einkUsbShare')));
    await tester.pump();
    expect(shared, 1);
  });

  test('sizes read as people read them', () {
    expect(formatEinkBytes(0), '0 KB');
    expect(formatEinkBytes(300), '1 KB');
    expect(formatEinkBytes(3 * 1024 * 1024), '3 MB');
    expect(formatEinkBytes(2600 * 1024), '2.5 MB');
    expect(formatEinkBytes(1536 * 1024 * 1024), '1.5 GB');
  });

  testWidgets('the web chooses books and saves the zip', (tester) async {
    final library = RemoteLibrary(
      books: [
        _book('a' * 32, 'Reading', size: 3 * 1024 * 1024),
        _book('b' * 32, 'Not started', size: 1024 * 1024),
        _book('c' * 32, 'Finished', size: 1024 * 1024),
      ],
      progress: {
        'a' * 32: RemoteProgress(
            md5: 'a' * 32,
            position: 'foliate:x',
            completed: false,
            updatedAt: DateTime.utc(2026),
            fraction: 0.4),
        'c' * 32: RemoteProgress(
            md5: 'c' * 32,
            position: 'foliate:y',
            completed: true,
            updatedAt: DateTime.utc(2026),
            fraction: 1),
      },
    );
    List<RemoteBook>? asked;
    String? askedLang;
    String? savedName;
    Uint8List? saved;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: WebEinkExport(
            library: library,
            signedIn: true,
            now: () => DateTime(2026, 12, 5, 18, 7),
            translateTo: 'ko',
            counts: (lang, style) async => {'a' * 32: 120},
            make: (books, {onProgress, translateTo, style = 'shared'}) async {
              asked = books;
              askedLang = translateTo;
              onProgress?.call(1, books.length);
              return Uint8List.fromList([1, 2, 3]);
            },
            save: (name, bytes) {
              savedName = name;
              saved = bytes;
            },
          ),
        ),
      ),
    ));
    expect(find.textContaining('Books: 0'), findsOneWidget);
    // "Books being read": the one started and not finished.
    await tester.tap(find.byKey(const ValueKey('einkUsbReading')));
    await tester.pump();
    expect(find.textContaining('Books: 1 · 3 MB'), findsOneWidget);
    // And one more by hand.
    await tester.tap(find.byKey(ValueKey('einkUsbBook:${'b' * 32}')));
    await tester.pump();
    expect(find.textContaining('Books: 2 · 4 MB'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('einkUsbMake')));
    await tester.pump();
    await tester.pump();
    expect([for (final b in asked!) b.title], ['Reading', 'Not started']);
    expect(askedLang, 'ko');
    // The book the account translated says how much.
    expect(find.textContaining('translated: 120 paragraphs'), findsOneWidget);
    expect(savedName, 'lightlib-eink-20261205-1807.zip');
    expect(saved, [1, 2, 3]);
    expect(find.byKey(const ValueKey('einkUsbDone')), findsOneWidget);
  });
}
