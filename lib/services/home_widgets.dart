// Android home-screen widgets: the library's bento cards (the book being
// read, the reading record) as widgets. The app writes what they show -
// already worded in the app's language - and Android draws it; a tap
// opens the book or the library.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/book_covers.dart';
import 'package:openlib/services/hidden_covers.dart';
import 'package:openlib/services/library_organization.dart';
import 'package:openlib/services/local_book_import.dart'
    show isLocalImagePath, localImageFilePath;
import 'package:openlib/services/reading_recap.dart';
import 'package:openlib/services/translation/translation_readiness.dart';
import 'package:openlib/ui/components/book_card_widget.dart'
    show coverHeadersFor;

/// What a widget tap (or an app shortcut) asks the app to show.
@immutable
class WidgetAction {
  /// [read]: straight into the reader (its page under it), not the
  /// book's page.
  const WidgetAction.openBook(String this.bookId, {this.read = false})
      : library = false,
        shortcut = null;
  const WidgetAction.openLibrary()
      : bookId = null,
        library = true,
        read = false,
        shortcut = null;

  /// The app icon's shortcuts: [shortcutContinue], [shortcutSearch],
  /// [shortcutWords].
  const WidgetAction.shortcut(String this.shortcut)
      : bookId = null,
        library = false,
        read = false;

  static const shortcutContinue = 'continue';
  static const shortcutSearch = 'search';
  static const shortcutWords = 'words';

  final String? bookId;
  final bool library;
  final bool read;
  final String? shortcut;

  static WidgetAction? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['bookId'];
    if (id is String && id.isNotEmpty) {
      return WidgetAction.openBook(id, read: raw['read'] == true);
    }
    final shortcut = raw['shortcut'];
    if (shortcut is String && shortcut.isNotEmpty) {
      return WidgetAction.shortcut(shortcut);
    }
    if (raw['library'] == true) return const WidgetAction.openLibrary();
    return null;
  }
}

/// The shelf widget's books, six at most: those being read (read last
/// first), then the newest added.
List<LibraryBook> shelfBooks(List<LibraryBook> books) {
  final reading = continueReading(books);
  final ids = {for (final b in reading) b.id};
  return [
    ...reading,
    for (final b in books.reversed)
      if (!ids.contains(b.id) && b.status != ReadingStatus.completed) b,
  ].take(6).toList();
}

/// Everything the widgets show, as the JSON Android reads.
@visibleForTesting
Map<String, Object?> widgetSnapshot({
  required List<LibraryBook> books,
  required ReadingRecap? recap,
  required AppLocalizations l10n,
  required String localeTag,
  required Map<String, String?> covers,
  Map<String, Readiness> translations = const {},
  DateTime? now,
}) {
  // The book read last comes first, as in the library.
  final reading = continueReading(books);
  final continuing = reading.isNotEmpty;
  final featured = continuing ? reading : books;
  Map<String, Object?>? book(LibraryBook? b) {
    if (b == null) return null;
    // How far it was read: a percent for the bar and what stands beside
    // it. A book not opened has neither.
    final int? percent = switch (b.status) {
      ReadingStatus.completed => 100,
      ReadingStatus.inProgress =>
        b.fraction == null ? null : (b.fraction! * 100).round().clamp(1, 99),
      ReadingStatus.unread => null,
    };
    // How much is translated, where the translator has counted it.
    final t = translations[b.book.getFileName()];
    final String? translation = t == null || t.done <= 0
        ? null
        : t.complete
            ? l10n.translationReadyDone
            : l10n.translationReadyPercent(t.percent);
    final read = percent == null
        ? null
        : b.status == ReadingStatus.completed
            ? l10n.statusCompleted
            : '$percent%';
    return {
      'id': b.id,
      'title': b.title,
      'author': b.author,
      'cover': covers[b.id],
      if (percent != null) 'percent': percent,
      if (read != null)
        'progressText': translation == null ? read : '$read · $translation',
      if (translation != null) 'translation': translation,
    };
  }

  final finished =
      books.where((b) => b.status == ReadingStatus.completed).length;
  final r = recap;
  final m = r?.milestone;
  return {
    'version': 1,
    'updatedAt': (now ?? DateTime.now()).millisecondsSinceEpoch,
    'total': books.length,
    'finished': finished,
    'hero': book(featured.isEmpty ? null : featured.first),
    'next': book(featured.length > 1 ? featured[1] : null),
    // The shelf widget: the books being read, then the newest.
    'shelf': [for (final b in shelfBooks(books)) book(b)],
    'labels': {
      'hero': continuing ? l10n.libraryContinueReading : l10n.libraryRecentlyAdded,
      'empty': l10n.widgetEmptyLibrary,
      'nextUp': l10n.widgetNextUp,
      'count': l10n.libraryFinishedCount(finished),
      'books': l10n.libraryAllBooks,
      'shelf': l10n.widgetShelfTitle,
    },
    'recap': r == null || m == null
        ? null
        : {
            'completed': '${r.completed}${l10n.recapBooksUnit}',
            'checkpoints': l10n.recapCheckpoints,
            'toNext': m.next == null
                ? l10n.recapAllCheckpoints
                : l10n.recapToNextCheckpoint(m.remaining(r.completed), m.next!),
            'progress': m.progress(r.completed),
            'streak': '${r.currentStreak}${l10n.recapDaysUnit}',
            'streakOn': r.currentStreak > 0,
            'streakLabel':
                r.currentStreak > 0 ? l10n.recapStreak : l10n.recapStreakStart,
            'longest': l10n.recapLongestStreak(r.longestStreak),
            'weeks': l10n.recapLastFourWeeks,
            'days': r.recentDays,
            'readingDays': l10n.recapReadingDays(r.recentReadingDays),
            'month': l10n.recapMonthTitle(
                DateFormat.MMMM(localeTag).format(DateTime(2000, r.month))),
            'monthCompleted': '${r.completedThisMonth}${l10n.recapBooksUnit}',
            'monthLabel': l10n.recapFinishedThisMonth,
          },
  };
}

class HomeWidgets {
  HomeWidgets._();
  static final instance = HomeWidgets._();

  static const _channel = MethodChannel('lightlib/widgets');

  bool get supported => !kIsWeb && Platform.isAndroid;

  /// The last tap on a widget that the app has not acted on yet.
  final ValueNotifier<WidgetAction?> pending = ValueNotifier(null);

  bool _listening = false;

  /// Hears taps while the app runs, and the one that started it.
  Future<void> init() async {
    if (!supported || _listening) return;
    _listening = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'widgetAction') {
        pending.value = WidgetAction.fromMap(call.arguments);
      }
    });
    try {
      final first = await _channel.invokeMethod<Object?>('takeLaunchAction');
      final action = WidgetAction.fromMap(first);
      if (action != null) pending.value = action;
    } catch (_) {}
  }

  String? _lastJson;
  Timer? _debounce;

  /// Writes what the widgets show; repeated calls within a moment and
  /// unchanged content are folded into one update.
  void update({
    required List<LibraryBook> books,
    required ReadingRecap? recap,
    required AppLocalizations l10n,
    required String localeTag,
  }) {
    if (!supported) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () async {
      try {
        final shown = _shownBooks(books);
        final covers = {
          for (final b in shown) b.id: await _coverFile(b),
        };
        final snapshot = widgetSnapshot(
          books: books,
          recap: recap,
          l10n: l10n,
          localeTag: localeTag,
          covers: covers,
          translations: {
            for (final b in books)
              if (TranslationReadiness.instance.of(b.book.getFileName())
                  case final r?)
                b.book.getFileName(): r,
          },
        );
        final key = jsonEncode({...snapshot, 'updatedAt': 0});
        if (key == _lastJson) return;
        _lastJson = key;
        await _channel.invokeMethod('update', {'snapshot': jsonEncode(snapshot)});
      } catch (e) {
        debugPrint('Home widgets not updated: $e');
      }
    });
  }

  List<LibraryBook> _shownBooks(List<LibraryBook> books) {
    final reading = continueReading(books);
    return {
      ...(reading.isNotEmpty ? reading : books).take(2),
      ...shelfBooks(books),
    }.toList();
  }

  /// A local file of [book]'s cover: the full-quality one read from the
  /// book, an imported book's picture, or the online cover fetched once.
  Future<String?> _coverFile(LibraryBook book) async {
    // A hidden cover is not drawn on the home screen either.
    await HiddenCovers.instance.load();
    if (HiddenCovers.instance.isHidden(book.id)) return null;
    final saved = BookCovers.instance.coverFor(book.id);
    if (saved != null && isLocalImagePath(saved)) {
      return localImageFilePath(saved);
    }
    final thumb = book.book.thumbnail;
    if (thumb == null || thumb.isEmpty) return null;
    if (isLocalImagePath(thumb)) return localImageFilePath(thumb);
    try {
      final dir = Directory(
          p.join((await getApplicationSupportDirectory()).path, 'widget_covers'));
      if (!await dir.exists()) await dir.create(recursive: true);
      final file = File(p.join(dir.path,
          '${book.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.img'));
      if (await file.exists() && await file.length() > 0) return file.path;
      final response = await http
          .get(Uri.parse(thumb), headers: coverHeadersFor(thumb))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) return null;
      await file.writeAsBytes(response.bodyBytes, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }
}
