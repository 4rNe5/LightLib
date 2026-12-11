// The e-ink reader's package made on a phone from its own library: the
// files in the book folder, the translations saved here, the places this
// device keeps - nothing fetched - written to a file as it is made.

// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Package imports:
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/services/epub_package.dart';
import 'package:openlib/services/sync/eink_device_package.dart';
import 'package:openlib/services/translation/paragraph_text.dart';
import 'package:openlib/services/translation/translation_cache.dart';

class _FakePathProvider extends PathProviderPlatform {
  Future<String> _dir(String name) async {
    final dir = Directory('/tmp/openlib_eink_device_test/$name');
    await dir.create(recursive: true);
    return dir.path;
  }

  @override
  Future<String?> getApplicationSupportPath() => _dir('support');
  @override
  Future<String?> getApplicationDocumentsPath() => _dir('documents');
  @override
  Future<String?> getTemporaryPath() => _dir('temp');
  @override
  Future<String?> getLibraryPath() => _dir('library');
}

Uint8List _epub(String title, List<String> paragraphs) =>
    ZipEncoder().encodeBytes(Archive()
      ..add(ArchiveFile.bytes('mimetype', ascii.encode('application/epub+zip')))
      ..add(ArchiveFile.string('META-INF/container.xml',
          '<?xml version="1.0"?><container><rootfiles><rootfile full-path="OEBPS/book.opf"/></rootfiles></container>'))
      ..add(ArchiveFile.string(
          'OEBPS/book.opf',
          '<?xml version="1.0"?><package><metadata><dc:title>$title</dc:title>'
              '<dc:language>ja</dc:language></metadata>'
              '<manifest><item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/></manifest>'
              '<spine><itemref idref="c1"/></spine></package>'))
      ..add(ArchiveFile.string(
          'OEBPS/c1.xhtml',
          '<?xml version="1.0" encoding="UTF-8"?><html xmlns="http://www.w3.org/1999/xhtml">'
              '<head><title>t</title></head><body>'
              '${paragraphs.map((t) => '<p>$t</p>').join()}</body></html>')));

MyBook _book(String file, String title, {String format = 'epub'}) => MyBook(
      id: 'id_$file',
      title: title,
      author: 'A',
      thumbnail: null,
      link: 'https://example.com/$file',
      publisher: null,
      info: null,
      format: format,
      description: null,
      fileName: file,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = MyLibraryDb.instance;
  late Directory books;
  late Directory out;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = _FakePathProvider();
  });

  setUp(() async {
    books = Directory.systemTemp.createTempSync('eink_books');
    out = Directory.systemTemp.createTempSync('eink_out');
    final database = await db.database;
    for (final t in ['mybooks', 'bookposition', 'syncstate']) {
      await database.delete(t);
    }
    await db.savePreference('bookStorageDirectory', books.path);
  });

  tearDown(() {
    books.deleteSync(recursive: true);
    out.deleteSync(recursive: true);
  });

  Future<Uint8List> add(String file, String title,
      {List<String> paragraphs = const ['和希は言った。', '未訳の段落。'],
      String format = 'epub'}) async {
    final bytes = _epub(title, paragraphs);
    File('${books.path}/$file').writeAsBytesSync(bytes);
    await db.insert(_book(file, title, format: format));
    return bytes;
  }

  test('the books here, from their files, with what was read and translated',
      () async {
    final one = await add('one.epub', '一巻');
    final two = await add('two.epub', '二巻');
    // Listed in the library but not here (only on the account).
    await db.insert(_book('gone.epub', 'Gone'));
    await add('doc.pdf', 'A PDF', format: 'pdf');

    // Read a third of the first book here.
    await db.saveBookState('one.epub', 'foliate:epubcfi(/6/2!/4/2/1:0)');
    await db.setSyncState('frac:one.epub', '0.33');
    final readAt = int.parse((await db.getSyncState('pos:one.epub'))!);

    // A paragraph of the first book translated here, in the style asked
    // for; the second only in the other style.
    final paragraphs = epubReaderParagraphs(one)!;
    final ln = await TranslationCache.open(
        bookFileName: 'one.epub', targetLanguage: 'ko', modelId: 'shared');
    ln.store(paragraphs[0], '카즈키는 말했다.');
    await ln.flush();
    ln.forget();
    final plain = await TranslationCache.open(
        bookFileName: 'two.epub',
        targetLanguage: 'ko',
        modelId: 'shared+plain');
    plain.store(paragraphs[1], '번역되지 않은 문단.');
    await plain.flush();
    plain.forget();

    final listed = await einkDeviceBooks();
    // The book read first, then the others.
    expect([for (final b in listed) b.book.fileName], ['one.epub', 'two.epub']);
    expect(listed.first.sizeBytes, one.length);
    expect(listed.first.reading.started, isTrue);
    expect(listed.first.reading.fraction, closeTo(0.33, 1e-9));
    final counts = await einkDeviceTranslatedCounts(listed, 'ko', 'shared');
    expect(counts, {'id_one.epub': 1, 'id_two.epub': 1});

    final seen = <String>[];
    final made = await einkPackageOnDevice(
      [for (final b in listed) b.book],
      translateTo: 'ko',
      onProgress: (done, total) => seen.add('$done/$total'),
      now: DateTime(2026, 12, 10, 16, 5),
      into: out,
    );
    expect(made.file.path, '${out.path}/lightlib-eink-20261210-1605.zip');
    expect(made.inDownloads, isFalse);
    expect(out.listSync().map((f) => f.path.split('/').last),
        ['lightlib-eink-20261210-1605.zip'], reason: 'no part left behind');
    expect(made.report.books, 2);
    expect(made.report.missing, isEmpty);
    expect(seen, ['0/2', '1/2', '2/2']);

    final zip = ZipDecoder().decodeBytes(made.file.readAsBytesSync());
    final md5One = md5.convert(one).toString();
    final md5Two = md5.convert(two).toString();
    // Books stored as they are: an EPUB is a zip already.
    for (final f in zip.files.where((f) => f.name.endsWith('.epub'))) {
      expect(f.compression, CompressionType.none, reason: f.name);
    }
    final copy = zip.findFile('LightLib/books/$md5One.epub')!.content;
    final text =
        EpubPackage.open(Uint8List.fromList(copy))!.text('OEBPS/c1.xhtml')!;
    expect(text, contains('카즈키는 말했다.'));
    expect(text, contains('未訳の段落。'));
    // The other style, where the one asked for has nothing.
    final copyTwo = zip.findFile('LightLib/books/$md5Two.epub')!.content;
    expect(
        EpubPackage.open(Uint8List.fromList(copyTwo))!.text('OEBPS/c1.xhtml'),
        contains('번역되지 않은 문단.'));

    final json = jsonDecode(
            utf8.decode(zip.findFile('LightLib/library.json')!.content))
        as Map<String, dynamic>;
    expect(json['format'], 'lightlib-eink');
    final entries = {
      for (final b in (json['books'] as List).cast<Map<String, dynamic>>())
        b['md5']: b,
    };
    expect(entries.keys, unorderedEquals([md5One, md5Two]));
    final first = entries[md5One]!;
    expect(first['title'], '一巻');
    expect(first['position'], 'foliate:epubcfi(/6/2!/4/2/1:0)');
    expect(first['fraction'], closeTo(0.33, 1e-9));
    expect(first['completed'], false);
    expect(first['read_at'],
        DateTime.fromMillisecondsSinceEpoch(readAt).toUtc().toIso8601String());
    expect(first['translated'], {'lang': 'ko', 'paragraphs': 1, 'of': 2});
    expect(first['size'], copy.length);
    // Not read here: no place.
    expect(entries[md5Two]!.containsKey('position'), isFalse);

    // Without a language: the files as they are.
    final originals = await einkPackageOnDevice([listed.first.book],
        now: DateTime(2026, 12, 10, 16, 6), into: out);
    final plainZip = ZipDecoder().decodeBytes(originals.file.readAsBytesSync());
    expect(plainZip.findFile('LightLib/books/$md5One.epub')!.content, one);
  });

  test('a place saved before the time was kept goes as the oldest', () async {
    await add('old.epub', 'Old');
    await db.saveBookState('old.epub', 'foliate:x');
    await db.setSyncState('pos:old.epub', null);
    final listed = await einkDeviceBooks();
    final made = await einkPackageOnDevice([listed.single.book],
        now: DateTime(2026, 12, 10), into: out);
    final zip = ZipDecoder().decodeBytes(made.file.readAsBytesSync());
    final book = ((jsonDecode(utf8.decode(
                zip.findFile('LightLib/library.json')!.content)) as Map)['books']
            as List)
        .single as Map;
    expect(book['position'], 'foliate:x');
    // Later than nothing, earlier than any place the reader saved.
    expect(book['read_at'], '1970-01-01T00:00:00.001Z');
  });

  test('a book whose file went away is left out and named', () async {
    await add('kept.epub', 'Kept');
    await add('lost.epub', 'Lost');
    final listed = await einkDeviceBooks();
    // The MD5 known from before; the file gone since the list was read.
    for (final b in listed) {
      await db.setSyncState('md5:${b.book.fileName}', b.book.fileName * 2);
    }
    File('${books.path}/lost.epub').deleteSync();
    final made = await einkPackageOnDevice([for (final b in listed) b.book],
        now: DateTime(2026, 12, 10), into: out);
    expect(made.report.books, 1);
    expect(made.report.missing, ['Lost']);
    final zip = ZipDecoder().decodeBytes(made.file.readAsBytesSync());
    final json = jsonDecode(
        utf8.decode(zip.findFile('LightLib/library.json')!.content)) as Map;
    expect([for (final b in json['books'] as List) b['title']], ['Kept']);
  });
}
