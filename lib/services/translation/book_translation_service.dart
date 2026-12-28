// Translating whole library books, a little at a time, while the app runs.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/widgets.dart';

// Package imports:
// ignore: implementation_imports
import 'package:epub_view/src/data/epub_parser.dart'
    show parseChapters, parseParagraphs;
import 'package:epubx/epubx.dart' show EpubReader;
import 'package:path/path.dart' as p;

// Project imports:
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/glossary_service.dart';
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/epub_package.dart';
import 'package:openlib/services/files.dart' show getFilePath;
import 'package:openlib/services/library_organization.dart'
    show LibraryBook, ReadingStatus, continueReading, nextVolumeOf;
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/storage/app_files.dart';
import 'package:openlib/services/translation/background_translation_notice.dart';
import 'package:openlib/services/translation/paragraph_text.dart';
import 'package:openlib/services/translation/translation_model_store.dart';
import 'package:openlib/services/translation/translation_models.dart';
import 'package:openlib/services/translation/reader_translation_controller.dart'
    show precedingContext;
import 'package:openlib/services/translation/gemini/cloud_translator.dart';
import 'package:openlib/services/translation/gemini/gemini_api.dart'
    show GeminiError;
import 'package:openlib/services/translation/translation_engine.dart';
import 'package:openlib/services/translation/translation_readiness.dart';
import 'package:openlib/services/translation/translation_repair.dart';
import 'package:openlib/services/translation/series_glossary.dart'
    show inVolumeOrder;
import 'package:openlib/services/translation/translator.dart';

/// Preference: the books whose marked paragraphs are being made again
/// (file names, JSON), kept so the work goes on after the app is closed.
const redoTranslationBooksPref = 'redoTranslationBooks';

/// Preference: translate library books in the background (off unless
/// turned on).
const autoTranslateLibraryPref = 'autoTranslateLibrary';

/// Preference: library books only while the phone charges.
const translateLibraryChargingOnlyPref = 'translateLibraryChargingOnly';

/// Preference: the book to translate first, to the end (its file name).
const priorityTranslationBookPref = 'priorityTranslationBook';

/// Heat ([DeviceLoad.heat]) at which translation stops for a while -
/// severe throttling ahead - and the heat it then waits to fall below.
const hotHeat = 1.0;
const cooledHeat = 0.9;

/// Why library translation is waiting.
enum BookTranslationWait {
  none,

  /// A book is open: the reader gets the engine and the GPU.
  reading,

  /// The app is in the background without its notification service.
  appClosed,

  /// The phone is hot (severe throttling ahead).
  warm,
  batteryLow,
  powerSave,

  /// "Only while charging" is on and no charger is connected.
  needsCharger,
}

/// Whether library translation may run now, and if not why.
///
/// Warmth only slows it down ([backgroundRest]); it stops when the phone
/// is about to throttle hard, and once stopped ([cooling]) waits until it
/// has cooled a little, so it does not stop and start every few seconds.
/// A [priority] book goes on while a book is open (the reader's requests
/// still come first), on battery saver, without a charger and down to 10%;
/// with the app open ([fullSpeed]) it runs like the reader does, whatever
/// the heat and battery, and stops only when the phone is about to shut
/// itself down for heat (status critical).
BookTranslationWait backgroundWaitReason({
  required DeviceLoad load,
  required bool reading,
  required bool canRunNow,
  required bool chargingOnly,
  bool priority = false,
  bool fullSpeed = false,
  bool cooling = false,
  bool cloud = false,
}) {
  // Gemini works elsewhere: the phone's heat, battery and reader do not
  // matter, only that the app runs (and the charger, when asked for).
  if (cloud) {
    if (!canRunNow) return BookTranslationWait.appClosed;
    return !priority && chargingOnly && !load.charging
        ? BookTranslationWait.needsCharger
        : BookTranslationWait.none;
  }
  if (reading && !priority) return BookTranslationWait.reading;
  if (!canRunNow) return BookTranslationWait.appClosed;
  if (priority && fullSpeed) {
    return load.thermal >= 4
        ? BookTranslationWait.warm
        : BookTranslationWait.none;
  }
  if (load.heat >= (cooling ? cooledHeat : hotHeat)) {
    return BookTranslationWait.warm;
  }
  if (priority) {
    return !load.charging && load.battery < 10
        ? BookTranslationWait.batteryLow
        : BookTranslationWait.none;
  }
  if (chargingOnly && !load.charging) return BookTranslationWait.needsCharger;
  if (!load.charging && load.powerSave) return BookTranslationWait.powerSave;
  if (!load.charging && load.battery < 20) {
    return BookTranslationWait.batteryLow;
  }
  return BookTranslationWait.none;
}

/// How long to rest after a request that took [took], by heat: a cool
/// phone is busy 2/3 of the time (4/5 on a charger), a warm one 1/2, 1/3,
/// then 1/4 near the limit. A [priority] book does not rest until the
/// phone is warm (status moderate), then 2/3 and 2/5 of the time; with
/// the app open ([fullSpeed]) not at all, like the page being read.
Duration backgroundRest(Duration took, DeviceLoad load,
    {bool priority = false, bool fullSpeed = false}) {
  if (priority && fullSpeed) return Duration.zero;
  final heat = load.heat;
  final double factor;
  if (priority) {
    factor = heat < 0.8
        ? 0
        : heat < 0.9
            ? 0.5
            : 1.5;
  } else {
    factor = heat < 0.6
        ? (load.charging ? 0.25 : 0.5)
        : heat < 0.8
            ? 1.0
            : heat < 0.9
                ? 2.0
                : 3.0;
  }
  if (factor == 0) return Duration.zero;
  final rest = took * factor;
  const min = Duration(milliseconds: 300);
  const max = Duration(seconds: 30);
  return rest < min
      ? min
      : rest > max
          ? max
          : rest;
}

enum BookTranslationState { waiting, translating, done, failed }

@immutable
class BookTranslationProgress {
  final String fileName;
  final String title;
  final int done;
  final int total;
  final BookTranslationState state;

  const BookTranslationProgress({
    required this.fileName,
    required this.title,
    required this.done,
    required this.total,
    required this.state,
  });

  double get fraction => total == 0 ? 1 : done / total;
}

/// [work] on the book at [path], off the UI thread on a device (the file
/// is read there too). A browser has no isolates and no files: the book
/// comes out of what the page keeps, and the work is done in place.
/// [work] is a function of this file's own, never a closure made where
/// it is called: what goes to another isolate takes along everything
/// its scope holds.
Future<R> _withBook<R>(
    String path, FutureOr<R> Function(Uint8List bytes) work) {
  if (!kIsWeb) {
    return Isolate.run(() async => work(await File(path).readAsBytes()));
  }
  return () async {
    final bytes = await AppFiles.instance.readBytes(path);
    if (bytes == null) throw StateError('the book is not in this browser');
    return work(bytes);
  }();
}

Map<String, String> _rubyReadingsOf(Uint8List bytes) {
  final book = EpubPackage.open(bytes);
  return book == null ? <String, String>{} : epubRubyReadings(book);
}

Future<String?> _languageOf(Uint8List bytes) async {
  final book = await EpubReader.openBook(bytes);
  final languages = book.Schema?.Package?.Metadata?.Languages;
  return (languages == null || languages.isEmpty) ? null : languages.first;
}

Future<List<String?>> _paragraphTextsOf(Uint8List bytes) async {
  final paragraphs = epubReaderParagraphs(bytes);
  if (paragraphs != null && paragraphs.isNotEmpty) return paragraphs;
  final book = await EpubReader.readBook(bytes);
  final chapters = parseChapters(book);
  final flat = parseParagraphs(chapters, book.Content).flatParagraphs;
  return [
    for (final paragraph in flat)
      () {
        final element = paragraph.element;
        if (containsImage(element)) return null;
        final text = paragraphText(element);
        return shouldTranslate(text) ? text : null;
      }(),
  ];
}

/// The book's furigana readings (word → reading), empty when none can be
/// read.
Future<Map<String, String>> bookRubyReadings(String path) =>
    _withBook(path, _rubyReadingsOf).catchError((_) => <String, String>{});

/// The language the book says it is in (its `dc:language`), or null.
Future<String?> bookLanguage(String path) async {
  try {
    return await _withBook(path, _languageOf);
  } catch (_) {
    return null;
  }
}

/// The translatable text of every paragraph of an EPUB, in reading order,
/// split exactly as the book reader splits it (so both share one cache).
/// Books it cannot read fall back to the older reader's parser, whose
/// null entries need no translation (images, scene breaks).
/// The library in the order its books will be read, for the translator
/// to go through: each book being read (read last first) followed by its
/// next volume, then the books not read yet (newest added first), the
/// finished ones last.
@visibleForTesting
List<LibraryBook> readingOrder(List<LibraryBook> books) {
  final out = <String, LibraryBook>{};
  for (final b in continueReading(books)) {
    out[b.id] ??= b;
    final next = nextVolumeOf(b, books);
    if (next != null && next.status != ReadingStatus.completed) {
      out[next.id] ??= next;
    }
  }
  for (final b in books.reversed) {
    if (b.status != ReadingStatus.completed) out[b.id] ??= b;
  }
  for (final b in books.reversed) {
    out[b.id] ??= b;
  }
  return out.values.toList();
}

Future<List<String?>> epubParagraphTexts(String path) =>
    _withBook(path, _paragraphTextsOf);

/// Works through the library's EPUBs one paragraph at a time with the
/// shared engine at background priority, only when turned on, and gently:
/// - it waits while a book is open, so reading never competes with it;
/// - it rests after every request, longer as the phone warms up, and
///   waits while the phone is hot, on battery saver or low on battery;
/// - a book chosen to go first ([prioritize]) is translated before the
///   others and to the end, even with background translation off,
///   without resting until the phone is warm, and with the app open as
///   fast as the reader translates the page on screen;
/// - on Android it keeps going after the app is left, with an ongoing
///   notification and progress bar (a foreground service); elsewhere it
///   waits until the app is back.
/// Results go to the book's translation file next to the book, so it
/// picks up where it left off.
class BookTranslationService extends ChangeNotifier
    with WidgetsBindingObserver {
  BookTranslationService._();
  static final BookTranslationService instance = BookTranslationService._();

  /// How often the battery and temperature are read again.
  static const loadCheck = Duration(seconds: 10);

  final AppLogger _logger = AppLogger();
  final Map<String, BookTranslationProgress> _progress = {};
  final BackgroundTranslationNotice _notice =
      BackgroundTranslationNotice.instance;
  bool _started = false;
  bool _running = false;
  bool _foreground = true;
  bool _enabled = false;
  bool _chargingOnly = false;
  bool _rescan = false;
  bool _serviceTimedOut = false;
  String? _error;
  BookTranslationWait _wait = BookTranslationWait.none;
  DeviceLoad _load = DeviceLoad.nominal;
  DateTime? _loadAt;
  AppLocalizations? _l10n;
  DateTime _noticeAt = DateTime.fromMillisecondsSinceEpoch(0);
  int _translatedThisRun = 0;
  int _bookNumber = 0;
  int _bookCount = 0;
  String? _currentFile;

  /// Gemini translates this run: no heat or reader waits, several
  /// requests at once.
  bool _cloud = false;
  String? _priorityFile;
  String? _priorityDoneTitle;
  bool _cooling = false;

  /// The books whose marked paragraphs are being made again ([redo]),
  /// in the order asked; [_redoing] while one of them is worked on.
  final List<String> _redoFiles = [];
  final Map<String, BookTranslationProgress> _redoProgress = {};
  bool _redoing = false;

  /// What translates, in place of the engines (tests).
  @visibleForTesting
  Future<Translator?> Function()? translatorOverride;

  /// Books another service is translating now (Claude's batches): passed
  /// over here, so that no paragraph is paid for twice.
  static bool Function(String fileName) elsewhere = (_) => false;

  Map<String, BookTranslationProgress> get progress =>
      Map.unmodifiable(_progress);
  bool get enabled => _enabled;
  bool get chargingOnly => _chargingOnly;
  bool get running => _running;

  /// The book being translated first, to the end (its file name).
  String? get priorityFile => _priorityFile;

  /// The books whose marked paragraphs wait to be made again.
  List<String> get redoFiles => List.unmodifiable(_redoFiles);

  /// How far that is, by book: of the paragraphs that were marked when
  /// its turn came, how many are made again.
  Map<String, BookTranslationProgress> get redoProgress =>
      Map.unmodifiable(_redoProgress);

  /// The book being worked on now.
  String? get currentFile => _currentFile;
  String? get error => _error;

  /// Why it is waiting now ([BookTranslationWait.none] while translating).
  BookTranslationWait get wait => _wait;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    installTranslationRepair();
    onTranslationsToRedo = (file) => unawaited(redo([file]));
    WidgetsBinding.instance.addObserver(this);
    final db = MyLibraryDb.instance;
    Future<Object?> pref(String key) =>
        db.getPreference(key).catchError((_) => null);
    _enabled = await pref(autoTranslateLibraryPref) == 1;
    _chargingOnly = await pref(translateLibraryChargingOnlyPref) == 1;
    final priority = await pref(priorityTranslationBookPref);
    _priorityFile = priority is String && priority.isNotEmpty ? priority : null;
    try {
      final waiting = await pref(redoTranslationBooksPref);
      if (waiting is String && waiting.isNotEmpty) {
        for (final f in jsonDecode(waiting) as List) {
          if (!_redoFiles.contains('$f')) _redoFiles.add('$f');
        }
      }
    } catch (_) {}
    TranslationStyle.lightNovel =
        await pref(translationLightNovelStylePref) != 0;
    SharedTranslationEngine.cpuOnly =
        await pref(translationDevicePref) == 'cpu';
    final formats = await pref(TranslationPromptFormats.pref);
    TranslationPromptFormats.overrides =
        TranslationPromptFormats.decode(formats is String ? formats : null);
    _notice.onStopRequested = () {
      unawaited(cancelPriority());
      unawaited(cancelRedo());
      unawaited(setEnabled(false));
    };
    _notice.onTimedOut = () => _serviceTimedOut = true;
    SharedTranslationEngine.instance.readers.addListener(_onReaders);
    scanSoon();
    unawaited(upgradeGlossaries());
  }

  /// Sets right every glossary of the library an older app made, now
  /// rather than when each book is next opened: what that changes in its
  /// saved translations (names written anew, paragraphs marked and made
  /// again) reaches the account at the next sync. Volumes of a series go
  /// in order, the first first. How many were set right.
  @visibleForTesting
  Future<int> upgradeGlossaries() async {
    var done = 0;
    try {
      final storage =
          (await MyLibraryDb.instance.getPreference('bookStorageDirectory'))
              .toString();
      final files = await inVolumeOrder([
        for (final b in await MyLibraryDb.instance.getAll())
          if ((b.format ?? '').toLowerCase() == 'epub') b.getFileName(),
      ]);
      for (final file in files) {
        final glossary = await GlossaryService.instance.load(file);
        if (!glossary.complete ||
            glossary.version >= BookGlossary.currentVersion) {
          continue;
        }
        final path = p.join(storage, file);
        final here = await (kIsWeb
                ? AppFiles.instance.exists(path)
                : File(path).exists())
            .catchError((_) => false);
        if (!here) continue;
        // One book failing leaves the others to be set right: a throw
        // here once stopped the library at the same book every start.
        try {
          final now = await GlossaryService.instance
              .upgrade(bookFile: file, bookPath: path);
          if (now.version >= BookGlossary.currentVersion) done++;
        } catch (e, stack) {
          _logger.warning('Glossary not set right',
              tag: 'Glossary',
              error: e,
              metadata: {
                'book': file,
                'at': stack.toString().split('\n').take(4).join(' | '),
              });
        }
      }
    } catch (e) {
      _logger.warning('Glossaries not set right', tag: 'Glossary', error: e);
    }
    if (done > 0) {
      _logger.info('Library glossaries set right',
          tag: 'Glossary', metadata: {'books': done});
    }
    return done;
  }

  Future<void> setEnabled(bool on) async {
    _enabled = on;
    await MyLibraryDb.instance
        .savePreference(autoTranslateLibraryPref, on ? 1 : 0)
        .catchError((_) {});
    notifyListeners();
    if (on) {
      scanSoon();
    } else if (_priorityFile == null) {
      await _notice.hide();
    }
  }

  /// Translates [fileName] before every other book and to the end.
  Future<void> prioritize(String fileName) async {
    _priorityFile = fileName;
    _priorityDoneTitle = null;
    await MyLibraryDb.instance
        .savePreference(priorityTranslationBookPref, fileName)
        .catchError((_) {});
    notifyListeners();
    scanSoon();
  }

  /// Back to the usual order and pace.
  Future<void> cancelPriority() async {
    if (_priorityFile == null) return;
    _priorityFile = null;
    await MyLibraryDb.instance
        .savePreference(priorityTranslationBookPref, '')
        .catchError((_) {});
    notifyListeners();
    scanSoon();
  }

  bool get _active =>
      _enabled || _priorityFile != null || _redoFiles.isNotEmpty;

  Future<void> _saveRedo() => MyLibraryDb.instance
      .savePreference(redoTranslationBooksPref, jsonEncode(_redoFiles))
      .catchError((_) {});

  /// Has the paragraphs of [files] that are marked to be made again (a
  /// name was set right: `redoTranslationsWith`) translated now and to
  /// the end, before anything else and without the book being opened -
  /// those paragraphs only: what a book has not translated yet stays so.
  Future<void> redo(Iterable<String> files) async {
    var added = false;
    for (final file in files) {
      if (_redoFiles.contains(file)) continue;
      _redoFiles.add(file);
      _redoProgress.remove(file);
      added = true;
    }
    if (!added && _running) return;
    await _saveRedo();
    notifyListeners();
    scanSoon();
  }

  /// Marks every paragraph of [files] that has [source] and has them made
  /// again now ([redo]): the word was wrong in the glossary, and so is
  /// every paragraph translated with it - in one book, or in every
  /// volume of its series. How many paragraphs wait to be made again
  /// (a volume that is not on this device is passed over).
  Future<int> redoWord(
      {required Iterable<String> files, required String source}) async {
    var waiting = 0;
    final books = <String>[];
    for (final file in files) {
      try {
        await redoTranslationsWith(
            bookFile: file, bookPath: await getFilePath(file), source: source);
        final n = await translationsToRedo(file);
        if (n > 0) {
          books.add(file);
          waiting += n;
        }
      } catch (e) {
        _logger.info('Not marked to be made again',
            tag: 'BookTranslation', metadata: {'book': file, 'why': '$e'});
      }
    }
    if (books.isNotEmpty) await redo(books);
    return waiting;
  }

  /// Leaves the marked paragraphs for the reader (they are made again
  /// when they come on screen).
  Future<void> cancelRedo() async {
    if (_redoFiles.isEmpty) return;
    _redoFiles.clear();
    await _saveRedo();
    notifyListeners();
    scanSoon();
  }

  /// [fileName]'s translations were deleted: its progress goes, and the
  /// library is looked at again.
  void forgetBook(String fileName) {
    _progress.remove(fileName);
    TranslationReadiness.instance.forget(fileName);
    notifyListeners();
    scanSoon();
  }

  /// [books] in the order they will be read: how far each was read and
  /// its series, from the library's database.
  Future<List<MyBook>> _inReadingOrder(List<MyBook> books) async {
    try {
      final db = MyLibraryDb.instance;
      final series = await db.getSeriesForAll();
      final shelf = <LibraryBook>[];
      for (final b in books) {
        final r = await db.readingOf(b.getFileName());
        shelf.add(LibraryBook(
          book: b,
          status: r.completed
              ? ReadingStatus.completed
              : r.started
                  ? ReadingStatus.inProgress
                  : ReadingStatus.unread,
          fraction: r.fraction,
          readAt: r.readAt,
          series: series[b.id],
        ));
      }
      return [for (final b in readingOrder(shelf)) b.book];
    } catch (_) {
      return books;
    }
  }

  /// For tests: a book chosen to go first, and a book's progress.
  @visibleForTesting
  void debugShow({String? priorityFile, BookTranslationProgress? progress}) {
    _priorityFile = priorityFile;
    if (progress != null) _progress[progress.fileName] = progress;
    notifyListeners();
  }

  Future<void> setChargingOnly(bool on) async {
    _chargingOnly = on;
    _loadAt = null;
    await MyLibraryDb.instance
        .savePreference(translateLibraryChargingOnlyPref, on ? 1 : 0)
        .catchError((_) {});
    notifyListeners();
  }

  void _onReaders() {
    // A book was closed: the waiting loop notices within a few seconds;
    // nothing else to do here.
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final wasForeground = _foreground;
    // (A tab that lost the focus, or is behind another, still runs: a
    // page has no service to hand the work to, and none is needed.)
    _foreground = kIsWeb || state == AppLifecycleState.resumed;
    if (_foreground && !wasForeground) {
      _serviceTimedOut = false;
      scanSoon();
    }
  }

  /// Looks at the library again (after an import, a download, a model
  /// or language change) and continues with what is left.
  void scanSoon() {
    _rescan = true;
    _error = null;
    if (!_running) unawaited(_run());
  }

  bool get _stopRequested => !_active || _rescan;

  /// The book in progress is the one to finish first, or one whose
  /// paragraphs are being made again.
  bool get _urgent =>
      _currentFile != null && (_redoing || _currentFile == _priorityFile);

  /// The book to finish first, with the app open: as fast as reading.
  bool get _fullSpeed => _urgent && _foreground;

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    _translatedThisRun = 0;
    notifyListeners();
    Translator? translator;
    var finished = false;
    try {
      while (_rescan) {
        _rescan = false;
        if (!_active) break;
        // The engine may have changed (Gemini on or off, another model).
        await translator?.dispose();
        translator = null;
        final modelId = await TranslationEngines.cacheModelId();
        if (modelId == null) break;
        _cloud = await TranslationEngines.cloud();
        _l10n = await _localizations();
        final target = languageForCode(await MyLibraryDb.instance
            .getPreference(translationTargetLanguagePref)
            .catchError((_) => null) as String?);
        final first = _priorityFile;
        var books = (await MyLibraryDb.instance.getAll())
            .where((b) => (b.format ?? '').toLowerCase() == 'epub')
            .toList();
        if (first != null) {
          final chosen = [
            for (final b in books)
              if (b.getFileName() == first) b
          ];
          if (chosen.isEmpty) {
            // Deleted since: back to the usual order.
            _priorityFile = null;
            unawaited(MyLibraryDb.instance
                .savePreference(priorityTranslationBookPref, '')
                .catchError((_) {}));
          }
          books = [
            ...chosen,
            if (_enabled)
              for (final b in await _inReadingOrder(books))
                if (b.getFileName() != first) b
          ];
        } else if (!_enabled) {
          // (Only paragraphs to be made again were asked for: the
          // library is not translated on that account.)
          books = [];
        } else {
          books = await _inReadingOrder(books);
        }
        final storage =
            (await MyLibraryDb.instance.getPreference('bookStorageDirectory'))
                .toString();

        // First the paragraphs to be made again (a name was set right),
        // of each book asked for - those only.
        final all = (await MyLibraryDb.instance.getAll())
            .where((b) => (b.format ?? '').toLowerCase() == 'epub')
            .toList();
        for (final fileName in List.of(_redoFiles)) {
          if (_stopRequested) break;
          final book = [
            for (final b in all)
              if (b.getFileName() == fileName) b
          ].firstOrNull;
          final path = p.join(storage, fileName);
          var over = book == null ||
              !await (kIsWeb
                  ? AppFiles.instance.exists(path)
                  : File(path).exists());
          if (!over) {
            translator ??= await (translatorOverride?.call() ??
                TranslationEngines.forLibrary());
            if (translator == null) break;
            _redoing = true;
            _bookNumber = 1;
            _bookCount = _redoFiles.length;
            try {
              over = await _translateBook(
                translator: translator,
                path: path,
                fileName: fileName,
                title: book.title,
                modelId: modelId,
                targetLanguage: target,
                redoOnly: true,
              );
            } finally {
              _redoing = false;
            }
          }
          // (Stopped half way - the app left, a rescan - it stays asked
          // for, and goes on at the next run.)
          if (over) {
            _redoFiles.remove(fileName);
            await _saveRedo();
            notifyListeners();
          }
        }
        if (_stopRequested) {
          finished = false;
          continue;
        }

        _bookCount = books.length;
        for (var n = 0; n < books.length; n++) {
          if (_stopRequested) break;
          final book = books[n];
          _bookNumber = n + 1;
          final fileName = book.getFileName();
          if (elsewhere(fileName)) continue;
          final path = p.join(storage, fileName);
          if (!await (kIsWeb
              ? AppFiles.instance.exists(path)
              : File(path).exists())) {
            if (fileName == _priorityFile) {
              _priorityFile = null;
              await MyLibraryDb.instance
                  .savePreference(priorityTranslationBookPref, '')
                  .catchError((_) {});
              notifyListeners();
            }
            continue;
          }
          translator ??= await (translatorOverride?.call() ??
              TranslationEngines.forLibrary());
          if (translator == null) break;
          await _translateBook(
            translator: translator,
            path: path,
            fileName: fileName,
            title: book.title,
            modelId: modelId,
            targetLanguage: target,
          );
          if (fileName == _priorityFile &&
              _progress[fileName]?.state == BookTranslationState.done) {
            // Finished: the rest of the library at its usual pace.
            _priorityDoneTitle = book.title;
            _priorityFile = null;
            await MyLibraryDb.instance
                .savePreference(priorityTranslationBookPref, '')
                .catchError((_) {});
            notifyListeners();
          }
        }
        finished = _active && !_rescan;
      }
    } catch (e) {
      _error = e.toString();
      _logger.warning('Background book translation stopped',
          tag: 'BookTranslation', error: e);
    } finally {
      await translator?.dispose().catchError((_) {});
      _running = false;
      _wait = BookTranslationWait.none;
      _currentFile = null;
      final l10n = _l10n;
      final allDone = finished &&
          _error == null &&
          _progress.values.every((b) => b.state == BookTranslationState.done);
      final bookDone = _priorityDoneTitle;
      _priorityDoneTitle = null;
      await _notice.hide(
          doneTitle: allDone && _translatedThisRun > 0
              ? l10n?.translationNoticeDone
              : bookDone != null
                  ? l10n?.translationNoticeBookDone(bookDone)
                  : null,
          doneText: allDone && _translatedThisRun > 0
              ? l10n?.translationNoticeDoneCount(_progress.length)
              : null);
      notifyListeners();
    }
  }

  Future<AppLocalizations> _localizations() async {
    final saved = await MyLibraryDb.instance
        .getPreference('locale')
        .catchError((_) => null);
    var locale = saved is String && saved.isNotEmpty
        ? Locale(saved)
        : WidgetsBinding.instance.platformDispatcher.locale;
    final supported = AppLocalizations.supportedLocales
        .any((l) => l.languageCode == locale.languageCode);
    if (!supported) locale = const Locale('en');
    return lookupAppLocalizations(Locale(locale.languageCode));
  }

  Future<DeviceLoad> _deviceLoad() async {
    final at = _loadAt;
    if (at == null || DateTime.now().difference(at) > loadCheck) {
      _load = await _notice.deviceLoad();
      _loadAt = DateTime.now();
    }
    return _load;
  }

  /// Returns when a paragraph may run, false when the run should stop.
  /// While waiting, the reason is shown in settings and the notification.
  Future<bool> _waitForRoom() async {
    while (true) {
      if (_stopRequested) return false;
      final load = await _deviceLoad();
      final reason = backgroundWaitReason(
        load: load,
        reading: SharedTranslationEngine.instance.readers.value > 0,
        canRunNow: _foreground || (_notice.showing && !_serviceTimedOut),
        chargingOnly: _chargingOnly,
        priority: _urgent,
        fullSpeed: _fullSpeed,
        cooling: _cooling,
        cloud: _cloud,
      );
      _cooling = reason == BookTranslationWait.warm;
      if (reason != _wait) {
        _wait = reason;
        notifyListeners();
        await _updateNotice(force: true);
      }
      if (reason == BookTranslationWait.none) return true;
      await Future<void>.delayed(reason == BookTranslationWait.reading
          ? const Duration(seconds: 2)
          : const Duration(seconds: 5));
      if (reason != BookTranslationWait.reading) _loadAt = null;
    }
  }

  /// Why it is waiting, for the reader ([wait]), or null.
  String? waitText(AppLocalizations l10n) => switch (_wait) {
        BookTranslationWait.none => null,
        BookTranslationWait.reading => l10n.translationWaitReading,
        BookTranslationWait.appClosed => l10n.translationWaitAppClosed,
        BookTranslationWait.warm => l10n.translationWaitWarm,
        BookTranslationWait.batteryLow => l10n.translationWaitBattery,
        BookTranslationWait.powerSave => l10n.translationWaitPowerSave,
        BookTranslationWait.needsCharger => l10n.translationWaitCharger,
      };

  /// The progress notification, at most once a second unless [force].
  Future<void> _updateNotice({bool force = false}) async {
    final l10n = _l10n;
    final file = _currentFile;
    if (l10n == null || file == null || !_active) return;
    final now = DateTime.now();
    if (!force && now.difference(_noticeAt) < const Duration(seconds: 1)) {
      return;
    }
    _noticeAt = now;
    final book = _redoing ? _redoProgress[file] : _progress[file];
    if (book == null) return;
    final percent = (book.fraction * 100).floor();
    // Started from the foreground only; Android refuses it from the
    // background, and then the run waits for the app.
    if (!_notice.showing && !_foreground) return;
    await _notice.show(
      channelName: l10n.translationNoticeChannel,
      title: waitText(l10n) ??
          (_redoing
              ? l10n.redoTranslating
              : _urgent
                  ? l10n.priorityTranslating
                  : l10n.translationNoticeTitle),
      text: l10n.translationNoticeProgress(book.title, percent),
      subText: l10n.translationNoticeCount(
          book.done, book.total, _bookNumber, _bookCount),
      progress: book.done,
      max: book.total,
      stopLabel: l10n.translationNoticeStop,
    );
  }

  /// Translates what [fileName] has left - or, [redoOnly], only its
  /// paragraphs marked to be made again. True when that is over (done,
  /// or nothing could be done about it); false when it was stopped half
  /// way and is to go on later.
  Future<bool> _translateBook({
    required Translator translator,
    required String path,
    required String fileName,
    required String title,
    required String modelId,
    required TranslationLanguage targetLanguage,
    bool redoOnly = false,
  }) async {
    final cache = await TranslationEngines.openCache(
      bookFileName: fileName,
      targetLanguage: targetLanguage.code,
    );
    if (redoOnly && cache.toRedo == 0) return true;
    final List<String?> texts;
    try {
      texts = await epubParagraphTexts(path);
    } catch (e) {
      (redoOnly ? _redoProgress : _progress)[fileName] =
          BookTranslationProgress(
              fileName: fileName,
              title: title,
              done: 0,
              total: 0,
              state: BookTranslationState.failed);
      notifyListeners();
      return true;
    }
    final unique = <String>{
      for (final t in texts)
        if (t != null) t
    };
    int done() => unique.where((t) => cache.lookup(t) != null).length;

    /// Marked to be made again: kept, and not counted as translated.
    bool marked(String t) => cache.saved(t) != null && cache.lookup(t) == null;
    final toRedo = redoOnly ? unique.where(marked).length : 0;

    void report(BookTranslationState state) {
      if (redoOnly) {
        _redoProgress[fileName] = BookTranslationProgress(
          fileName: fileName,
          title: title,
          done: toRedo - unique.where(marked).length,
          total: toRedo,
          state: state,
        );
      } else {
        final counted = done();
        _progress[fileName] = BookTranslationProgress(
          fileName: fileName,
          title: title,
          done: counted,
          total: unique.length,
          state: state,
        );
        TranslationReadiness.instance.note(fileName, counted, unique.length);
      }
      notifyListeners();
    }

    if (redoOnly ? toRedo == 0 : done() == unique.length) {
      // (Marks of paragraphs this book no longer has: nothing to make.)
      if (!redoOnly) report(BookTranslationState.done);
      return true;
    }
    _currentFile = fileName;
    report(BookTranslationState.translating);
    await _updateNotice(force: true);

    final source = sourceLanguageName(await _bookLanguage(path));
    final readings = await _withBook(path, _rubyReadingsOf)
        .catchError((_) => <String, String>{});
    // The names and terms every paragraph uses alike, made once per book.
    final glossary = await GlossaryService.instance
        .ensure(
            bookFile: fileName,
            bookPath: path,
            translator: translator,
            priority: TranslationPriority.background)
        .catchError((_) => BookGlossary.empty);
    final seen = <String>{};
    bool pending(String? t) =>
        t != null &&
        !seen.contains(t) &&
        (redoOnly ? marked(t) : cache.lookup(t) == null);
    // Gemini takes several requests at once; the phone one at a time.
    final parallel = translator is CloudTranslator ? translator.concurrency : 1;
    final inFlight = <Future<void>>{};
    Object? fatal;

    /// The paragraphs Gemini held to send back together, sent and kept
    /// (each comes through the request it was translated in).
    Future<void> corrections() async {
      if (translator is CloudTranslator) {
        await translator.flushCorrections().catchError((_) {});
      }
    }

    Future<void> work(int i, List<int> batch) async {
      final text = texts[i]!;
      try {
        if (batch.length == 1 && parallel == 1) {
          final out = await translator.translate(
            text,
            targetLanguage: targetLanguage.englishName,
            sourceLanguage: source,
            context: precedingContext(i, (j) => texts[j]),
            following: i + 1 < texts.length ? texts[i + 1] : null,
          );
          if (out.isNotEmpty) {
            cache.store(text, out);
            _translatedThisRun++;
          }
        } else {
          final before = <String>[
            for (var k = i - 1; k >= 0 && k >= i - 12; k--)
              if (texts[k] != null) texts[k]!,
          ].take(parallel > 1 ? 6 : 3).toList().reversed.toList();
          await translator.translateBatch(
            [for (final k in batch) texts[k]!],
            targetLanguage: targetLanguage.englishName,
            sourceLanguage: source,
            before: before,
            beforeTranslations: [for (final t in before) cache.lookup(t)],
            readings: readings,
            glossary: glossary,
            onEach: (n, out) {
              // A paragraph set right after it was kept comes twice:
              // counted once.
              final fresh = cache.lookup(texts[batch[n]]!) == null;
              cache.store(texts[batch[n]]!, out);
              if (fresh) _translatedThisRun++;
            },
          );
        }
      } catch (e) {
        _logger.warning('Paragraph translation failed',
            tag: 'BookTranslation', error: e);
        // A model that cannot load fails every paragraph alike, and so
        // does a Gemini key that does not work.
        if (e is GeminiError ||
            (parallel == 1 && translator.deviceLabel == null)) {
          fatal ??= e;
        }
      }
      // Requests at once save on their own timer (one writer at a time).
      if (parallel == 1) await cache.flush();
      report(BookTranslationState.translating);
      await _updateNotice();
    }

    for (var i = 0; i < texts.length; i++) {
      if (fatal != null) break;
      final text = texts[i];
      if (!pending(text)) continue;
      if (!await _waitForRoom()) {
        await Future.wait(inFlight);
        await corrections();
        report(BookTranslationState.waiting);
        await cache.flush();
        return false;
      }
      // This paragraph and the next ones, as many as one request takes
      // (on the phone a line-broken paragraph goes alone).
      final alone = parallel == 1 && text!.contains('\n');
      final batch = <int>[i];
      // Paragraphs to be made again lie apart: an engine off the phone
      // takes them together all the same, as it takes the ones sent back
      // (24 to a request); the phone's keeps to ones that follow on.
      final apart = redoOnly && parallel > 1;
      final size = alone
          ? 1
          : apart
              ? translator.batchSize.clamp(1, 24)
              : translator.batchSize;
      for (var k = i + 1; k < texts.length && batch.length < size; k++) {
        final t = texts[k];
        if (t == null) continue;
        if (!pending(t)) {
          if (apart) continue;
          break;
        }
        if (parallel == 1 && t.contains('\n')) break;
        batch.add(k);
      }
      for (final k in batch) {
        seen.add(texts[k]!);
      }
      final started = DateTime.now();
      if (parallel > 1) {
        late final Future<void> request;
        request = work(i, batch).whenComplete(() => inFlight.remove(request));
        inFlight.add(request);
        if (inFlight.length >= parallel) await Future.any(inFlight);
      } else {
        await work(i, batch);
        // The time includes waiting behind the reader's requests;
        // resting in proportion to it only makes the pace gentler.
        final rest = backgroundRest(DateTime.now().difference(started), _load,
            priority: _urgent, fullSpeed: _fullSpeed);
        if (rest > Duration.zero) await Future<void>.delayed(rest);
      }
      i = batch.last;
    }
    await Future.wait(inFlight);
    if (fatal != null) {
      await cache.flush();
      throw fatal!;
    }
    await corrections();
    await cache.flush();
    if (redoOnly) {
      // What would not come stays marked, and is the reader's to make
      // when it comes on screen: this pass is over either way.
      report(BookTranslationState.done);
      return true;
    }
    report(done() == unique.length
        ? BookTranslationState.done
        : BookTranslationState.waiting);
    return true;
  }

  Future<String?> _bookLanguage(String path) async {
    try {
      return await _withBook(path, _languageOf);
    } catch (_) {
      return null;
    }
  }
}
