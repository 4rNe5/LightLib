// The library page end to end on a real (ffi) database: header, bento
// panel, cover grid, choosing books by a long press (a genre for one,
// a series of several).

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/translation/translation_readiness.dart';
import 'package:openlib/state/state.dart' show libraryBooksProvider;
import 'package:openlib/ui/components/library_recap.dart'
    show libraryRecapOpenPref;
import 'package:openlib/ui/mylibrary_page.dart';

class _FakePathProvider extends PathProviderPlatform {
  Future<String> _dir(String name) async {
    final dir = Directory('/tmp/openlib_mylibrary_test/$name');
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

MyBook _book(String id, String title) => MyBook(
      id: id,
      title: title,
      author: 'Writer',
      thumbnail: null,
      link: 'https://example.com/$id',
      publisher: null,
      info: null,
      format: 'pdf',
      description: null,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = _FakePathProvider();
  });
  // (Nothing counted from book files, nothing saved after.)
  setUp(() => TranslationReadiness.instance.debugSet({}));

  testWidgets('library shows header, bento and grid; long-press sets genre',
      (tester) async {
    final db = MyLibraryDb.instance;
    await tester.runAsync(() async {
      final database = await db.database;
      for (final t in [
        'mybooks',
        'bookposition',
        'booktags',
        'bookgenre',
        'bookseries'
      ]) {
        await database.delete(t);
      }
      await db.savePreference(libraryRecapOpenPref, 0);
      await db.insert(_book('a', 'First Book'));
      await db.insert(_book('b', 'Second Book'));
      await db.insert(_book('c', 'A third book with a very long title'));
      await db.saveBookState('b.pdf', '5');
    });

    // Tall enough for header, bento, reading record and the first grid
    // row without scrolling (scrolling to the end on desktop syncs the
    // library with the storage folder, which drops these file-less
    // books).
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(body: MyLibraryPage()),
      ),
    ));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }

    expect(tester.takeException(), isNull);
    expect(find.text('My Library'), findsOneWidget);
    expect(find.text('3 books'), findsOneWidget);
    expect(find.byKey(const ValueKey('libraryBento')), findsOneWidget);
    expect(find.text('Continue reading'), findsOneWidget);
    // The reading record is folded on a phone: the books come first.
    expect(find.byKey(const ValueKey('libraryRecap')), findsOneWidget);
    expect(find.byKey(const ValueKey('recapMilestone')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('libraryRecapToggle')));
    await tester.pump();
    expect(find.byKey(const ValueKey('recapMilestone')), findsOneWidget);
    expect(find.byKey(const ValueKey('recapStreak')), findsOneWidget);
    for (final id in ['a', 'b', 'c']) {
      expect(find.byKey(ValueKey('libraryBook-$id')), findsOneWidget);
    }

    // Long-press a cover: the book is chosen, and with one book chosen
    // its sheet can be opened. The sheet sets the genre, which then
    // shows as a filter chip.
    expect(find.byKey(const ValueKey('librarySelectionBar')), findsNothing);
    await tester.longPress(find.byKey(const ValueKey('libraryBook-a')));
    await tester.pump();
    expect(find.byKey(const ValueKey('librarySelectionBar')), findsOneWidget);
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('librarySelectionTags')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('librarySelectionBar')), findsNothing);
    expect(find.text('Genre'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('genreChoice-lightNovel')));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(await tester.runAsync(() => db.getGenre('a')), 'lightNovel');

    Navigator.of(tester.element(find.text('Genre'))).pop();
    // The library reloads from the database: on a busy machine (CI) 0.3 s
    // was once not enough, so up to ten seconds until the chip is there.
    final chip = find.byKey(const ValueKey('genreFilter-lightNovel'));
    for (var i = 0; i < 200 && (i < 6 || chip.evaluate().isEmpty); i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(chip, findsOneWidget);

    // Filtering by the genre hides the bento and the other books.
    await tester.tap(find.byKey(const ValueKey('genreFilter-lightNovel')));
    await tester.pump();
    expect(find.byKey(const ValueKey('libraryBento')), findsNothing);
    expect(find.byKey(const ValueKey('libraryBook-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('libraryBook-b')), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'books chosen by a long press become a series: one tile for '
      'its volumes on the shelf, its page with them in order', (tester) async {
    final db = MyLibraryDb.instance;
    await tester.runAsync(() async {
      final database = await db.database;
      for (final t in [
        'mybooks',
        'bookposition',
        'booktags',
        'bookgenre',
        'bookseries'
      ]) {
        await database.delete(t);
      }
      await db.insert(_book('v2', 'A Tale 2'));
      await db.insert(_book('v1', 'A Tale 1'));
      await db.insert(_book('x', 'Another Book'));
    });
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // A second of real time for the database, and on a busy machine (CI
    // runs test files side by side) up to ten until [until] holds: the
    // library reloads after the write, and a second was once not enough.
    Future<void> settle({bool Function()? until}) async {
      for (var i = 0; i < 200; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
        if (i >= 19 && (until == null || until())) return;
      }
    }

    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(body: MyLibraryPage()),
      ),
    ));
    await settle();
    expect(find.text('Series'), findsNothing);

    // The first by a long press, the next by a tap.
    await tester.longPress(find.byKey(const ValueKey('libraryBook-v2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('libraryBook-v1')));
    await tester.pump();
    expect(find.text('2 selected'), findsOneWidget);
    // One book only has a sheet of its own; nothing to take out yet.
    expect(find.byKey(const ValueKey('librarySelectionTags')), findsNothing);
    expect(find.byKey(const ValueKey('seriesUngroup')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('seriesGroup')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // The name their titles give is offered.
    expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('seriesName')))
            .controller!
            .text,
        'A Tale');
    await tester.tap(find.byKey(const ValueKey('seriesNameSave')));
    const tile = ValueKey('librarySeries-A Tale');
    await settle(until: () => find.byKey(tile).evaluate().isNotEmpty);

    expect(await tester.runAsync(db.getSeriesForAll),
        {'v1': 'A Tale', 'v2': 'A Tale'});
    expect(find.byKey(const ValueKey('librarySelectionBar')), findsNothing);
    // One tile for the series, the other book beside it; the volumes
    // are not on the shelf on their own.
    expect(find.byKey(tile), findsOneWidget);
    expect(find.descendant(of: find.byKey(tile), matching: find.text('2 volumes')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('libraryBook-v1')), findsNothing);
    expect(find.byKey(const ValueKey('libraryBook-x')), findsOneWidget);

    // Its page: the glossary without opening a volume, volume 1 before
    // volume 2 whatever order they were added in.
    await tester.tap(find.byKey(tile));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(
        until: () =>
            find.byKey(const ValueKey('seriesPage-A Tale')).evaluate().isNotEmpty);
    expect(find.byKey(const ValueKey('seriesGlossary-A Tale')), findsOneWidget);
    expect(find.byKey(const ValueKey('seriesContinue')), findsOneWidget);
    final first = find.byKey(const ValueKey('libraryBook-v1'));
    final second = find.byKey(const ValueKey('libraryBook-v2'));
    expect(tester.getTopLeft(first).dx, lessThan(tester.getTopLeft(second).dx));

    // Undone from its page: back on the shelf, each book on its own.
    await tester.tap(find.byKey(const ValueKey('seriesMenu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const ValueKey('seriesDissolve')));
    await settle(until: () => find.byKey(tile).evaluate().isEmpty &&
        find.byKey(const ValueKey('seriesPage-A Tale')).evaluate().isEmpty);
    expect(await tester.runAsync(db.getSeriesForAll), isEmpty);
    expect(find.byKey(tile), findsNothing);
    expect(find.byKey(const ValueKey('libraryBook-v1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('how far books were read, and the pane beside the shelf', () {
    Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
          final db = MyLibraryDb.instance;
          final database = await db.database;
          for (final t in [
            'mybooks',
            'bookposition',
            'booktags',
            'bookgenre',
            'bookseries',
            'syncstate',
            'completions'
          ]) {
            await database.delete(t);
          }
          // (Stored oldest first: the library lists the newest first.)
          await db.insert(_book('old', 'Volume 3'));
          await db.insert(_book('new', 'Volume 4'));
          await db.insert(_book('none', 'Unopened'));
          // Volume 4 was added last and read a week ago; volume 3 is
          // what is being read now.
          await db.saveBookState('new.pdf', '3');
          await db.setSyncState('frac:new.pdf', '0.0800');
          await db.setSyncState('pos:new.pdf', '1794000000000');
          await db.saveBookState('old.pdf', '120');
          await db.setSyncState('frac:old.pdf', '0.6200');
          await db.setSyncState('pos:old.pdf', '1795000000000');
        });

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
    }

    Widget app() => ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: const Scaffold(body: MyLibraryPage()),
          ),
        );

    testWidgets('a phone: the book read last leads, with how far',
        (tester) async {
      await seed(tester);
      tester.view.physicalSize = const Size(1080, 4200);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      await settle(tester);
      expect(tester.takeException(), isNull);
      // The large card is volume 3 (read last), not volume 4 (added
      // last).
      final hero = find.byKey(const ValueKey('bentoHero'));
      expect(find.descendant(of: hero, matching: find.text('62%')),
          findsOneWidget);
      // Under each cover on the shelf: how far, or the writer of a book
      // not opened yet.
      final shelfOld = find.byKey(const ValueKey('libraryBook-old'));
      expect(find.descendant(of: shelfOld, matching: find.text('62%')),
          findsOneWidget);
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('libraryBook-new')),
              matching: find.text('8%')),
          findsOneWidget);
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('libraryBook-none')),
              matching: find.text('Writer')),
          findsOneWidget);
      // No pane on a phone.
      expect(find.byKey(const ValueKey('libraryPane')), findsNothing);
    });

    testWidgets('a reader left, a book finished: the shelf shows it at once',
        (tester) async {
      await seed(tester);
      tester.view.physicalSize = const Size(1080, 4200);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      await settle(tester);
      final shelfOld = find.byKey(const ValueKey('libraryBook-old'));
      expect(find.descendant(of: shelfOld, matching: find.text('Completed')),
          findsNothing);
      // (The page says how the library hears of it; the library page
      // listens with the app's shell, which this test stands in for.)
      final container =
          ProviderScope.containerOf(tester.element(find.byType(MyLibraryPage)));
      void heard() => container.invalidate(libraryBooksProvider);
      MyLibraryDb.readingChanged.addListener(heard);
      addTearDown(() => MyLibraryDb.readingChanged.removeListener(heard));
      await tester
          .runAsync(() => MyLibraryDb.instance.setCompleted('old.pdf', true));
      await settle(tester);
      expect(find.descendant(of: shelfOld, matching: find.text('Completed')),
          findsOneWidget);
      // What is being read now is the other book.
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('bentoHero')),
              matching: find.text('8%')),
          findsOneWidget);
    });

    testWidgets('unfolded: the shelf and a book side by side', (tester) async {
      await seed(tester);
      tester.view.physicalSize = const Size(750, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      await settle(tester);
      expect(tester.takeException(), isNull);
      // The pane starts with what is being read and the reading record.
      final pane = find.byKey(const ValueKey('libraryPane'));
      expect(pane, findsOneWidget);
      expect(find.descendant(of: pane, matching: find.text('Reading now')),
          findsOneWidget);
      expect(
          find.descendant(
              of: pane, matching: find.byKey(const ValueKey('libraryBento'))),
          findsOneWidget);
      expect(
          find.descendant(
              of: pane, matching: find.byKey(const ValueKey('libraryRecap'))),
          findsOneWidget);
      // The shelf is beside it, to its left.
      final tile = find.byKey(const ValueKey('libraryBook-none'));
      expect(tester.getRect(tile).right, lessThan(tester.getRect(pane).left));

      // A tap on the shelf changes the pane: no page comes over.
      await tester.tap(tile);
      await settle(tester);
      expect(find.byKey(const ValueKey('paneBook-none')), findsOneWidget);
      expect(find.byKey(const ValueKey('libraryOverview')), findsNothing);
      expect(
          find.descendant(
              of: pane, matching: find.byKey(const ValueKey('bookDetailRead'))),
          findsOneWidget);
      expect(find.byKey(const ValueKey('libraryBook-none')), findsOneWidget);

      // Another book: the pane follows.
      await tester.tap(find.byKey(const ValueKey('libraryBook-old')));
      await settle(tester);
      expect(find.byKey(const ValueKey('paneBook-old')), findsOneWidget);
      expect(find.descendant(of: pane, matching: find.text('62% read')),
          findsOneWidget);

      // "Back" (and the pane's own button) returns to the overview.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byKey(const ValueKey('libraryOverview')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    Future<void> seedSeries(WidgetTester tester) => tester.runAsync(() =>
        MyLibraryDb.instance.setSeries(['old', 'new'], 'Volume'));

    testWidgets('unfolded: a series and its volumes open in the pane',
        (tester) async {
      await seed(tester);
      await seedSeries(tester);
      tester.view.physicalSize = const Size(750, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      await settle(tester);
      final pane = find.byKey(const ValueKey('libraryPane'));
      const tile = ValueKey('librarySeries-Volume');

      // The series: in the pane, the shelf still beside it.
      await tester.tap(find.byKey(tile));
      await settle(tester);
      expect(
          find.descendant(
              of: pane,
              matching: find.byKey(const ValueKey('seriesPage-Volume'))),
          findsOneWidget);
      expect(find.byKey(tile), findsOneWidget);
      expect(find.byKey(const ValueKey('libraryBook-none')), findsOneWidget);
      expect(tester.takeException(), isNull);

      // A volume of it: the pane shows the book, and goes back to the
      // series - by its button and by "back".
      await tester.tap(find.descendant(
          of: pane, matching: find.byKey(const ValueKey('libraryBook-old'))));
      await settle(tester);
      expect(find.byKey(const ValueKey('paneBook-old')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('libraryPaneBackToSeries')));
      await settle(tester);
      expect(find.byKey(const ValueKey('seriesPage-Volume')), findsOneWidget);
      await tester.tap(find.descendant(
          of: pane, matching: find.byKey(const ValueKey('libraryBook-new'))));
      await settle(tester);
      expect(find.byKey(const ValueKey('paneBook-new')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byKey(const ValueKey('seriesPage-Volume')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byKey(const ValueKey('libraryOverview')), findsOneWidget);

      // A book of the shelf, with the series open, is no volume of it:
      // its pane closes instead of going back to the series.
      await tester.tap(find.byKey(tile));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('libraryBook-none')));
      await settle(tester);
      expect(find.byKey(const ValueKey('paneBook-none')), findsOneWidget);
      expect(find.byKey(const ValueKey('libraryPaneClose')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a series opened folded steps into the pane when unfolded',
        (tester) async {
      await seed(tester);
      await seedSeries(tester);
      tester.view.physicalSize = const Size(1080, 4200);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('librarySeries-Volume')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
      expect(find.byKey(const ValueKey('seriesPage-Volume')), findsOneWidget);
      expect(find.byKey(const ValueKey('libraryPane')), findsNothing);

      tester.view.physicalSize = const Size(750, 2400);
      tester.view.devicePixelRatio = 1;
      await settle(tester);
      final pane = find.byKey(const ValueKey('libraryPane'));
      expect(
          find.descendant(
              of: pane,
              matching: find.byKey(const ValueKey('seriesPage-Volume'))),
          findsOneWidget);
      expect(find.byKey(const ValueKey('seriesPage-Volume')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
