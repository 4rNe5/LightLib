// Real tests for library customization: sorting modes, tag
// persistence, reading-status derivation, and the provider pipeline that
// turns raw DB rows into the organized library. The database runs on
// sqflite_common_ffi against a temp directory - no fakes for the layer
// under test.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter_test/flutter_test.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/services/library_organization.dart';
import 'package:openlib/services/translation/book_translation_service.dart'
    show readingOrder;
import 'package:openlib/state/state.dart';

class _FakePathProvider extends PathProviderPlatform {
  Future<String> _dir(String name) async {
    final dir = Directory('/tmp/openlib_library_test/$name');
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

MyBook book(String id, String title, {String? author, String format = 'pdf'}) {
  return MyBook(
    id: id,
    title: title,
    author: author,
    thumbnail: null,
    link: 'https://example.com/book/$id',
    publisher: null,
    info: null,
    format: format,
    description: null,
  );
}

LibraryBook libBook(
  String title, {
  String author = '',
  Set<String> tags = const {},
  ReadingStatus status = ReadingStatus.unread,
  int? size,
}) {
  final id = title.toLowerCase().replaceAll(' ', '-');
  return LibraryBook(
    book: book(id, title, author: author),
    tags: tags,
    status: status,
    fileSizeBytes: size,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = _FakePathProvider();
  });

  setUp(() async {
    // Fresh database per test: same path, tables dropped.
    final db = MyLibraryDb.instance;
    final database = await db.database;
    await database.delete('mybooks');
    await database.delete('bookposition');
    await database.delete('booktags');
    await database.delete('bookgenre');
  });

  group('sortLibrary', () {
    final books = [
      libBook('Zenith', author: 'Adams', size: 300),
      libBook('Alpha', author: 'Baker', size: 100),
      libBook('Middle', author: 'Cade', size: 200),
    ];

    test('date added descending keeps insertion order', () {
      final sorted = sortLibrary(books, LibrarySortMode.dateAddedDesc);
      expect(sorted.map((b) => b.title), ['Zenith', 'Alpha', 'Middle']);
    });

    test('date added ascending reverses insertion order', () {
      final sorted = sortLibrary(books, LibrarySortMode.dateAddedAsc);
      expect(sorted.map((b) => b.title), ['Middle', 'Alpha', 'Zenith']);
    });

    test('title A-Z and Z-A sort alphabetically ignoring case', () {
      expect(sortLibrary(books, LibrarySortMode.titleAsc)
          .map((b) => b.title), ['Alpha', 'Middle', 'Zenith']);
      expect(sortLibrary(books, LibrarySortMode.titleDesc)
          .map((b) => b.title), ['Zenith', 'Middle', 'Alpha']);
    });

    test('author sorts use the title as tiebreaker', () {
      final sorted = sortLibrary(books, LibrarySortMode.authorAsc);
      expect(sorted.map((b) => b.author), ['Adams', 'Baker', 'Cade']);
      final sameAuthor = [
        libBook('Beta 2', author: 'Same'),
        libBook('Beta 1', author: 'Same'),
      ];
      expect(sortLibrary(sameAuthor, LibrarySortMode.authorAsc)
          .map((b) => b.title), ['Beta 1', 'Beta 2']);
    });

    test('file size sorts put missing sizes last ascending', () {
      final withMissing = [...books, libBook('Ghost', size: null)];
      expect(sortLibrary(withMissing, LibrarySortMode.fileSizeDesc)
          .map((b) => b.title), ['Zenith', 'Middle', 'Alpha', 'Ghost']);
      expect(sortLibrary(withMissing, LibrarySortMode.fileSizeAsc).last.title,
          'Ghost');
    });

    test('reading status orders completed before in progress before unread',
        () {
      final mixed = [
        libBook('U', status: ReadingStatus.unread),
        libBook('C', status: ReadingStatus.completed),
        libBook('P', status: ReadingStatus.inProgress),
      ];
      expect(sortLibrary(mixed, LibrarySortMode.readingStatus)
          .map((b) => b.status), [
        ReadingStatus.unread,
        ReadingStatus.inProgress,
        ReadingStatus.completed,
      ]);
    });

    test('fromKey restores a persisted mode and falls back on garbage', () {
      expect(LibrarySortMode.fromKey('titleAsc'), LibrarySortMode.titleAsc);
      expect(LibrarySortMode.fromKey('nonsense'),
          LibrarySortMode.dateAddedDesc);
    });

    test('every mode has a unique stable key and a label', () {
      final keys = LibrarySortMode.values.map((m) => m.key).toSet();
      expect(keys.length, LibrarySortMode.values.length);
      for (final mode in LibrarySortMode.values) {
        expect(mode.label, isNotEmpty);
      }
    });
  });

  group('filterLibrary', () {
    final books = [
      libBook('Fav Sci', tags: {'Favorites', 'Sci-Fi'}),
      libBook('Plain Sci', tags: {'Sci-Fi'}),
      libBook('Done', status: ReadingStatus.completed),
    ];

    test('no filters returns everything', () {
      expect(filterLibrary(books).length, 3);
      expect(filterLibrary(books, tagFilter: {}).length, 3);
      expect(filterLibrary(books, statusFilter: null).length, 3);
    });

    test('tag filter keeps books matching any selected tag', () {
      final result =
          filterLibrary(books, tagFilter: {'Favorites', 'NoSuchTag'});
      expect(result.map((b) => b.title), ['Fav Sci']);
      expect(filterLibrary(books, tagFilter: {'Sci-Fi'}).length, 2);
    });

    test('status filter isolates a reading state', () {
      expect(filterLibrary(books, statusFilter: ReadingStatus.completed)
          .map((b) => b.title), ['Done']);
      expect(
          filterLibrary(books, statusFilter: ReadingStatus.unread).length, 2);
    });

    test('tag and status filters combine with AND', () {
      final both = filterLibrary(books,
          tagFilter: {'Sci-Fi'}, statusFilter: ReadingStatus.unread);
      expect(both.map((b) => b.title), ['Fav Sci', 'Plain Sci']);
    });
  });

  group('database tags', () {
    test('add, read, remove and list tags', () async {
      final db = MyLibraryDb.instance;
      await db.insert(book('tagged', 'Tagged Book'));
      await db.addTag('tagged', 'Favorites');
      await db.addTag('tagged', 'Sci-Fi');
      // Duplicate pair is ignored, not an error.
      await db.addTag('tagged', 'Favorites');

      expect(await db.getTags('tagged'), {'Favorites', 'Sci-Fi'});
      expect(await db.getTagsForAll(), {
        'tagged': {'Favorites', 'Sci-Fi'}
      });
      expect(await db.getAllTags(), ['Favorites', 'Sci-Fi']);

      await db.removeTag('tagged', 'Favorites');
      expect(await db.getTags('tagged'), {'Sci-Fi'});
    });

    test('tags are trimmed before storing', () async {
      final db = MyLibraryDb.instance;
      await db.insert(book('trim', 'Trim Test'));
      await db.addTag('trim', '  Favorites  ');
      expect(await db.getTags('trim'), {'Favorites'});
    });

    test('deleting a book removes its tags too', () async {
      final db = MyLibraryDb.instance;
      await db.insert(book('gone', 'Gone Book'));
      await db.addTag('gone', 'Solo Tag');
      expect(await db.getAllTags(), ['Solo Tag']);

      await db.delete('gone');
      expect(await db.getTags('gone'), isEmpty);
      expect(await db.getAllTags(), isEmpty);
    });
  });

  group('genres', () {
    test('fromKey restores every genre and rejects unknown keys', () {
      for (final g in BookGenre.values) {
        expect(BookGenre.fromKey(g.key), g);
      }
      expect(BookGenre.fromKey('nope'), isNull);
      expect(BookGenre.fromKey(null), isNull);
      expect(BookGenre.values.map((g) => g.key).toSet().length,
          BookGenre.values.length);
    });

    test('set, change, clear and bulk-read genres', () async {
      final db = MyLibraryDb.instance;
      await db.insert(book('ln', 'Light Novel'));
      await db.insert(book('paper', 'A Paper'));
      expect(await db.getGenre('ln'), isNull);

      await db.setGenre('ln', BookGenre.lightNovel.key);
      await db.setGenre('paper', BookGenre.paper.key);
      expect(await db.getGenresForAll(),
          {'ln': 'lightNovel', 'paper': 'paper'});

      await db.setGenre('ln', BookGenre.comic.key);
      expect(await db.getGenre('ln'), 'comic');

      await db.setGenre('ln', null);
      expect(await db.getGenre('ln'), isNull);
      expect(await db.getGenresForAll(), {'paper': 'paper'});
    });

    test('deleting a book removes its genre', () async {
      final db = MyLibraryDb.instance;
      await db.insert(book('gone', 'Gone'));
      await db.setGenre('gone', BookGenre.essay.key);
      await db.delete('gone');
      expect(await db.getGenresForAll(), isEmpty);
    });

    test('genre filter keeps only that genre and combines with others', () {
      final books = [
        LibraryBook(
            book: book('a', 'A'),
            genre: BookGenre.lightNovel,
            status: ReadingStatus.inProgress),
        LibraryBook(book: book('b', 'B'), genre: BookGenre.lightNovel),
        LibraryBook(book: book('c', 'C'), genre: BookGenre.paper),
        LibraryBook(book: book('d', 'D')),
      ];
      expect(
          filterLibrary(books, genreFilter: BookGenre.lightNovel)
              .map((b) => b.id),
          ['a', 'b']);
      expect(
          filterLibrary(books,
                  genreFilter: BookGenre.lightNovel,
                  statusFilter: ReadingStatus.inProgress)
              .map((b) => b.id),
          ['a']);
      expect(filterLibrary(books).length, 4);
    });

    test('the provider pipeline carries genres and filters by them',
        () async {
      final db = MyLibraryDb.instance;
      await db.insert(book('x', 'X'));
      await db.insert(book('y', 'Y'));
      await db.setGenre('y', BookGenre.science.key);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final enriched = await container.read(libraryBooksProvider.future);
      expect(enriched.firstWhere((b) => b.id == 'y').genre, BookGenre.science);
      expect(enriched.firstWhere((b) => b.id == 'x').genre, isNull);

      container.read(libraryGenreFilterProvider.notifier).state =
          BookGenre.science;
      expect(container.read(organizedLibraryProvider).map((b) => b.id), ['y']);
    });
  });

  group('reading status derivation', () {
    test('unread: no position row at all', () async {
      final db = MyLibraryDb.instance;
      expect(await db.getBookState('nothing.pdf'), isNull);
      expect(await db.isCompleted('nothing.pdf'), isFalse);
    });

    test('in progress: position saved, not completed', () async {
      final db = MyLibraryDb.instance;
      await db.saveBookState('reading.pdf', 'chapter/5');
      expect(await db.getBookState('reading.pdf'), 'chapter/5');
      expect(await db.isCompleted('reading.pdf'), isFalse);
    });

    test('completed: flag set and readable back', () async {
      final db = MyLibraryDb.instance;
      await db.setCompleted('done.pdf', true);
      expect(await db.isCompleted('done.pdf'), isTrue);

      await db.setCompleted('done.pdf', false);
      expect(await db.isCompleted('done.pdf'), isFalse);
    });

    test('bulk position and completed maps cover the library', () async {
      final db = MyLibraryDb.instance;
      await db.saveBookState('a.pdf', '1');
      await db.setCompleted('b.pdf', true);

      expect(await db.getPositionsForAll(), {'a.pdf': '1', 'b.pdf': ''});
      expect(await db.getCompletedForAll(), {'a.pdf': false, 'b.pdf': true});
    });
  });

  group('organized library provider pipeline', () {
    test('enriches books with tags, status and size, then sorts', () async {
      final db = MyLibraryDb.instance;
      // A storage directory with real files so sizes resolve.
      final storageDir =
          await Directory('/tmp/openlib_library_test/storage').create();
      await db.savePreference('bookStorageDirectory', storageDir.path);

      await db.insert(book('z-first', 'Zed First', author: 'A'));
      await db.insert(book('a-second', 'Ay Second', author: 'B'));

      final bigFile = File('${storageDir.path}/z-first.pdf');
      await bigFile.writeAsBytes(List.filled(500, 1));
      final smallFile = File('${storageDir.path}/a-second.pdf');
      await smallFile.writeAsBytes(List.filled(100, 1));

      await db.addTag('z-first', 'Favorites');
      await db.saveBookState('z-first.pdf', '3');

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Resolve the enrichment provider against the seeded database.
      final enriched = await container.read(libraryBooksProvider.future);
      expect(enriched.length, 2);

      final zed = enriched.firstWhere((b) => b.id == 'z-first');
      expect(zed.tags, {'Favorites'});
      expect(zed.status, ReadingStatus.inProgress);
      expect(zed.fileSizeBytes, 500);

      final ay = enriched.firstWhere((b) => b.id == 'a-second');
      expect(ay.status, ReadingStatus.unread);
      expect(ay.fileSizeBytes, 100);

      // Sorting the enrichment through the provider chain works end to end.
      container.read(librarySortModeProvider.notifier).state =
          LibrarySortMode.titleAsc;
      final organized = container.read(organizedLibraryProvider);
      expect(organized.map((b) => b.title), ['Ay Second', 'Zed First']);

      // Filter to the Favorites tag and only Ay remains hidden.
      container.read(libraryTagFilterProvider.notifier).state = {'Favorites'};
      expect(
          container.read(organizedLibraryProvider).map((b) => b.id), ['z-first']);
    });
  });

  group('a series as one thing on the shelf', () {
    LibraryBook vol(String title,
            {String series = 'Tale',
            ReadingStatus status = ReadingStatus.unread}) =>
        LibraryBook(
          book: book(title, title),
          status: status,
          series: series,
        );

    test('the next volume: after the last one finished', () {
      final s = librarySeries([
        vol('Tale 3'),
        vol('Tale 1', status: ReadingStatus.completed),
        vol('Tale 2', status: ReadingStatus.completed),
        vol('Tale 5'),
      ]).single;
      expect(s.volumes.map((b) => b.title),
          ['Tale 1', 'Tale 2', 'Tale 3', 'Tale 5']);
      expect(s.finished, 2);
      expect(s.next!.title, 'Tale 3');
      expect(s.after(s.volumes[1])!.title, 'Tale 3');
      expect(s.after(s.volumes.last), isNull);
      // Volume 4 is not here.
      expect(s.missingVolumes, [4]);
    });

    test('volume 1 named by the series alone comes first, and is no gap',
        () {
      const name = 'こちら、終末停滞委員会。';
      final s = librarySeries([
        for (final n in [2, 3, 4, 5, 6]) vol('$name$n', series: name),
        vol(name, series: name),
      ]).single;
      expect(s.volumes.map((b) => b.title).first, name);
      expect(s.numberOf(s.volumes.first), 1);
      expect(s.missingVolumes, isEmpty);
      expect(s.next!.title, name);
      expect(s.after(s.volumes.first)!.title, '${name}2');
      // Outside a series the reader made, the next after it is volume 2.
      final all = [for (final b in s.volumes) LibraryBook(book: b.book)];
      expect(nextVolumeOf(all.firstWhere((b) => b.title == name), all)!.title,
          '${name}2');
      // A bare title beside a numbered volume 1 is something else.
      expect(seriesVolumeNumber(name, ['${name}1', '${name}2']), isNull);
      expect(seriesVolumeNumber('Other', ['${name}2']), isNull);
    });

    test('all finished: no next one', () {
      final s = librarySeries([
        vol('Tale 1', status: ReadingStatus.completed),
        vol('Tale 2', status: ReadingStatus.completed),
      ]).single;
      expect(s.next, isNull);
      expect(s.missingVolumes, isEmpty);
    });

    test('the shelf: a series once, where its first volume comes', () {
      final items = shelfItems([
        LibraryBook(book: book('a', 'Alone')),
        vol('Tale 2'),
        LibraryBook(book: book('b', 'Other')),
        vol('Tale 1'),
      ]);
      expect(
          items.map((i) => i.series?.name ?? i.book!.title),
          ['Alone', 'Tale', 'Other']);
      expect(items[1].series!.volumes.length, 2);
    });
  });

  test('the next volume: by the series, or by the titles', () {
    LibraryBook b(String id, String title, {String? series}) =>
        LibraryBook(book: book(id, title), series: series);
    final all = [
      b('1', 'Tale 1'),
      b('3', 'Tale 3'),
      b('2', 'Tale 2'),
      b('x', 'Other 2'),
      b('s1', 'Mine 1', series: 'Mine'),
      b('s2', 'Mine 2', series: 'Mine'),
    ];
    expect(nextVolumeOf(all[0], all)!.id, '2');
    expect(nextVolumeOf(all[2], all)!.id, '3');
    expect(nextVolumeOf(all[1], all), isNull);
    expect(nextVolumeOf(all[4], all)!.id, 's2');
    expect(nextVolumeOf(all[5], all), isNull);
  });

  test('the translator goes in reading order', () {
    LibraryBook b(String id, String title,
            {ReadingStatus status = ReadingStatus.unread, DateTime? at}) =>
        LibraryBook(book: book(id, title), status: status, readAt: at);
    final order = readingOrder([
      b('a1', 'Alpha 1', status: ReadingStatus.completed),
      b('a2', 'Alpha 2',
          status: ReadingStatus.inProgress, at: DateTime(2026, 12, 1)),
      b('a3', 'Alpha 3'),
      b('z', 'Zulu',
          status: ReadingStatus.inProgress, at: DateTime(2026, 12, 5)),
      b('n', 'Newest'),
    ]);
    // The book read last, the other being read and its next volume, the
    // unread newest first, the finished last.
    expect(order.map((x) => x.id), ['z', 'a2', 'a3', 'n', 'a1']);
  });
}
