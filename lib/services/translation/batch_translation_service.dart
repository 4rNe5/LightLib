// Whole books translated by Claude's Message Batches (half the price,
// answered within 24 hours, most within the hour) instead of request by
// request. Books are queued together: their glossaries are made first
// (Haiku, at once), then every paragraph still untranslated goes in one
// batch, then what the checks sent back goes in another. The queue, each
// book's plan of requests and every answer are kept on the device, so a
// closed app picks up where it was and never pays for a request twice.
// What a batch could not translate stays untranslated, for the usual
// translation to finish.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:path/path.dart' as p;

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/storage/app_files.dart';
import 'package:openlib/services/sync/sync_notifier.dart';
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/book_translation_service.dart';
import 'package:openlib/services/translation/claude/claude_api.dart';
import 'package:openlib/services/translation/claude/claude_batch_client.dart';
import 'package:openlib/services/translation/claude/claude_client.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/gemini/cloud_translator.dart';
import 'package:openlib/services/translation/gemini/gemini_api.dart'
    show GeminiError, GeminiErrorKind;
import 'package:openlib/services/translation/glossary_service.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/services/translation/translation_engine.dart';
import 'package:openlib/services/translation/translation_model_store.dart'
    show translationTargetLanguagePref;
import 'package:openlib/services/translation/translation_models.dart';
import 'package:openlib/services/translation/translator.dart';

/// Where a queued book is.
enum BatchJobStage {
  /// Waiting for its turn.
  queued,

  /// Its glossary is being made.
  preparing,

  /// Its paragraphs are in a batch.
  translating,

  /// Translated (what the batch could not do is in [BatchJob.left]).
  done,

  /// Stopped by an error ([BatchJob.error]).
  failed,

  /// Taken off the queue by the reader.
  canceled;

  bool get over => this == done || this == failed || this == canceled;
}

/// A book in the batch queue.
class BatchJob {
  BatchJob({
    required this.fileName,
    required this.title,
    required this.target,
    required this.added,
    this.stage = BatchJobStage.queued,
    this.chunks = const [],
    this.done = 0,
    this.total = 0,
    this.error,
  });

  final String fileName;
  final String title;

  /// The language it is translated into (its code).
  final String target;
  final DateTime added;
  BatchJobStage stage;

  /// The paragraphs (their places in the book) each request carries,
  /// planned once: asked again after a restart, the requests are the same
  /// ones, so the answers kept are found by their ids.
  List<List<int>> chunks;

  /// Paragraphs (each text once) translated, of [total].
  int done;
  int total;
  String? error;

  int get left => total - done;
  double get fraction => total == 0 ? 0 : done / total;

  Map<String, Object?> toJson() => {
        'file': fileName,
        'title': title,
        'target': target,
        'added': added.millisecondsSinceEpoch,
        'stage': stage.name,
        'chunks': chunks,
        'done': done,
        'total': total,
        if (error != null) 'error': error,
      };

  static BatchJob? fromJson(Object? raw) {
    if (raw is! Map || raw['file'] is! String) return null;
    final chunks = raw['chunks'];
    return BatchJob(
      fileName: raw['file'] as String,
      title: '${raw['title'] ?? ''}',
      target: '${raw['target'] ?? 'ko'}',
      added: DateTime.fromMillisecondsSinceEpoch(
          raw['added'] is int ? raw['added'] as int : 0),
      stage: BatchJobStage.values
              .where((s) => s.name == raw['stage'])
              .firstOrNull ??
          BatchJobStage.queued,
      chunks: chunks is List
          ? [
              for (final c in chunks)
                if (c is List)
                  [
                    for (final i in c)
                      if (i is int) i
                  ],
            ]
          : const [],
      done: raw['done'] is int ? raw['done'] as int : 0,
      total: raw['total'] is int ? raw['total'] as int : 0,
      error: raw['error'] as String?,
    );
  }
}

/// The paragraphs [texts] still needs ([translated] tells which are
/// done), [size] at most to a request: ones that follow on go together,
/// as in the usual translation, and each text once.
@visibleForTesting
List<List<int>> planBatchChunks(
    List<String?> texts, bool Function(String text) translated,
    {int size = 80}) {
  final chunks = <List<int>>[];
  final seen = <String>{};
  List<int>? current;
  for (var i = 0; i < texts.length; i++) {
    final t = texts[i];
    if (t == null) continue;
    if (translated(t) || !seen.add(t)) {
      current = null;
      continue;
    }
    if (current == null || current.length >= size) {
      chunks.add(current = []);
    }
    current.add(i);
  }
  return chunks;
}

/// The source paragraphs before [first] a request shows for context
/// (six, as the usual translation sends with requests at once).
@visibleForTesting
List<String> batchContextBefore(List<String?> texts, int first) => <String>[
      for (var k = first - 1; k >= 0 && k >= first - 12; k--)
        if (texts[k] != null) texts[k]!,
    ].take(6).toList().reversed.toList();

class BatchTranslationService extends ChangeNotifier {
  BatchTranslationService._();
  static final BatchTranslationService instance = BatchTranslationService._();

  final AppLogger _logger = AppLogger();
  final List<BatchJob> _jobs = [];
  final Set<String> _running = {};
  Future<void>? _loading;
  ClaudeBatchClient? _client;
  DateTime _noticeAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// For tests: what sends the batches, where the queue is kept, and the
  /// books' folder.
  @visibleForTesting
  ClaudeBatchClient Function()? clientOverride;
  @visibleForTesting
  Future<String> Function()? folderOverride;
  @visibleForTesting
  Future<String> Function()? storageOverride;
  @visibleForTesting
  Future<TranslationCache> Function(String fileName, String target)?
      cacheOverride;
  @visibleForTesting
  Future<BookGlossary> Function(String fileName, String path, Translator t)?
      glossaryOverride;

  /// What runs when a round is over: the usual translation looks at
  /// the books again (only what a batch left needs it).
  @visibleForTesting
  void Function() afterRound = () => BookTranslationService.instance.scanSoon();

  /// For tests: back to an empty queue and no client.
  @visibleForTesting
  void debugReset() {
    _client?.removeListener(_onClient);
    _client = null;
    _jobs.clear();
    _running.clear();
    _loading = null;
    _started = false;
  }

  bool _started = false;
  Timer? _notifyTimer;

  /// Tells the screen at most a few times a second (a batch read back
  /// hands over thousands of paragraphs in a moment).
  void _notifySoon() {
    _notifyTimer ??= Timer(const Duration(milliseconds: 300), () {
      _notifyTimer = null;
      notifyListeners();
    });
  }

  /// For tests: the queue as given, nothing started.
  @visibleForTesting
  void debugSetJobs(List<BatchJob> jobs) {
    _jobs
      ..clear()
      ..addAll(jobs);
    _loading = Future.value();
    notifyListeners();
  }

  /// The queue, oldest first.
  List<BatchJob> get jobs => List.unmodifiable(_jobs);

  /// Books still being translated.
  List<BatchJob> get active => [
        for (final j in _jobs)
          if (!j.stage.over) j
      ];

  /// The batches sent and not yet read back.
  ClaudeBatchClient get client {
    var c = _client;
    if (c == null) {
      c = _client = clientOverride?.call() ?? ClaudeBatchClient();
      c.addListener(_onClient);
    }
    return c;
  }

  /// Requests answered and asked for in every batch still running.
  ({int finished, int total, int held}) get requests {
    var finished = 0, total = 0;
    final c = _client;
    for (final b in c?.batches ?? const <ClaudeBatch>[]) {
      finished += b.counts.finished;
      total += b.counts.total;
    }
    return (finished: finished, total: total, held: c?.held ?? 0);
  }

  /// Why the API could not be asked the last time, or null.
  Object? get lastError => _client?.lastError;

  /// [fileName] is translated here: the usual translation leaves it.
  bool holds(String fileName) =>
      _jobs.any((j) => j.fileName == fileName && !j.stage.over);

  BatchJob? jobFor(String fileName) =>
      _jobs.where((j) => j.fileName == fileName).lastOrNull;

  /// Batches can be used (Claude chosen, with a key).
  Future<bool> available() async {
    await ClaudeSettings.instance.load();
    return ClaudeSettings.instance.active;
  }

  Future<String> _folder() async =>
      folderOverride?.call() ??
      p.join(await AppFiles.instance.supportPath(), 'claude_batch');

  Future<String> _jobsPath() async {
    final dir = await _folder();
    if (!kIsWeb) await Directory(dir).create(recursive: true);
    return p.join(dir, 'jobs.json');
  }

  Future<void> _load() => _loading ??= () async {
        try {
          final saved = await AppFiles.instance.readString(await _jobsPath());
          if (saved != null) {
            final raw = jsonDecode(saved);
            if (raw is List) {
              _jobs
                ..clear()
                ..addAll(raw.map(BatchJob.fromJson).whereType<BatchJob>());
            }
          }
        } catch (e) {
          _logger.warning('Batch queue not read',
              tag: 'BatchTranslation', error: e);
        }
      }();

  Future<void> _save() async {
    try {
      await AppFiles.instance.writeString(
          await _jobsPath(), jsonEncode([for (final j in _jobs) j.toJson()]));
    } catch (e) {
      _logger.warning('Batch queue not saved',
          tag: 'BatchTranslation', error: e);
    }
  }

  /// At the app's start: the queue as it was left, its batches asked
  /// about again.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    BookTranslationService.elsewhere = holds;
    await _load();
    if (active.isEmpty) return;
    if (!await available()) return;
    unawaited(client.load());
    _run();
  }

  void _onClient() {
    notifyListeners();
    unawaited(_notice());
  }

  /// Puts [books] in the queue (a book already there is left as it is)
  /// and starts them; the number added.
  Future<int> enqueue(Iterable<({String fileName, String title})> books) async {
    await _load();
    final target =
        '${await MyLibraryDb.instance.getPreference(translationTargetLanguagePref).catchError((_) => null) ?? 'ko'}';
    var added = 0;
    for (final b in books) {
      if (holds(b.fileName)) continue;
      _jobs.removeWhere((j) => j.fileName == b.fileName);
      _jobs.add(BatchJob(
          fileName: b.fileName,
          title: b.title,
          target: target,
          added: DateTime.now()));
      added++;
    }
    await _save();
    notifyListeners();
    if (added > 0) _run();
    return added;
  }

  /// Takes [fileName] off the queue. A request already in a batch is
  /// still answered (and paid for): its answer is kept, and used if the
  /// book is queued again.
  Future<void> cancel(String fileName) async {
    await _load();
    for (final j in _jobs) {
      if (j.fileName == fileName && !j.stage.over) {
        j.stage = BatchJobStage.canceled;
      }
    }
    await _save();
    notifyListeners();
  }

  /// Stops every batch still running (what they answered by then is
  /// kept) and every book in the queue.
  Future<void> cancelAll() async {
    await _load();
    for (final j in _jobs) {
      if (!j.stage.over) j.stage = BatchJobStage.canceled;
    }
    await _save();
    notifyListeners();
    await client.cancelAll();
  }

  /// Forgets the books that are over.
  Future<void> clearFinished() async {
    await _load();
    _jobs.removeWhere((j) => j.stage.over);
    await _save();
    notifyListeners();
    if (_jobs.isEmpty) await client.forgetAnswers();
  }

  /// Starts the books queued and not started yet, together: their
  /// requests go in the same batches.
  void _run() {
    final round = [
      for (final j in _jobs)
        if (!j.stage.over && !_running.contains(j.fileName)) j
    ];
    if (round.isEmpty) return;
    _running.addAll(round.map((j) => j.fileName));
    unawaited(_round(round).whenComplete(() {
      _running.removeAll(round.map((j) => j.fileName));
      notifyListeners();
      unawaited(_notice(force: true));
    }));
  }

  Future<void> _round(List<BatchJob> round) async {
    final translator = CloudTranslator(
      client: client,
      settings: ClaudeSettings.instance,
      format: CloudAnswerFormat.lines,
      analysisClient: ClaudeClient.shared
          .withModel(claudeGlossaryModel, thinking: claudeGlossaryThinking),
      speechTable: true,
      // What the checks send back waits for every book's first answers,
      // and goes in one batch of its own.
      gatherCorrections: true,
      holdCorrections: true,
      // No phone model: what a batch cannot do is left for the usual
      // translation.
      device: null,
    );
    final open = <BatchJob, _Book>{};
    try {
      // First every book's glossary (at once, not in a batch: the
      // requests need it).
      for (final job in round) {
        if (job.stage.over) continue;
        try {
          final book = await _prepare(job, translator);
          if (book != null) open[job] = book;
        } catch (e) {
          _fail(job, e);
        }
      }
      await _save();
      // Then every paragraph of every book: they come within the moment
      // the client waits, and go in one batch.
      await Future.wait([
        for (final MapEntry(key: job, value: book) in open.entries)
          _translate(job, book, translator).catchError((Object e) {
            _fail(job, e);
          }),
      ]);
      await translator.flushCorrections().catchError((_) {});
      for (final MapEntry(key: job, value: book) in open.entries) {
        await book.cache.flush().catchError((_) {});
        if (job.stage == BatchJobStage.translating) {
          job.done = book.done();
          job.stage = BatchJobStage.done;
          _logger.info('Batch translation of a book over',
              tag: 'BatchTranslation',
              metadata: {'done': job.done, 'total': job.total});
        }
      }
    } finally {
      await translator.dispose().catchError((_) {});
      await _save();
      notifyListeners();
      afterRound();
    }
  }

  void _fail(BatchJob job, Object e) {
    if (job.stage == BatchJobStage.canceled) return;
    job.stage = BatchJobStage.failed;
    job.error = e is GeminiError ? e.kind.name : '$e';
    _logger.warning('Batch translation of a book failed',
        tag: 'BatchTranslation', error: e);
    notifyListeners();
  }

  Future<_Book?> _prepare(BatchJob job, CloudTranslator translator) async {
    job.stage = BatchJobStage.preparing;
    notifyListeners();
    _logger.info('Batch translation of a book: glossary',
        tag: 'BatchTranslation', metadata: {'book': job.fileName});
    final storage = await (storageOverride?.call() ??
        MyLibraryDb.instance
            .getPreference('bookStorageDirectory')
            .then((v) => '$v'));
    final path = p.join(storage, job.fileName);
    if (!await (kIsWeb
        ? AppFiles.instance.exists(path)
        : File(path).exists())) {
      throw StateError('book file missing');
    }
    final cache = await (cacheOverride?.call(job.fileName, job.target) ??
        TranslationEngines.openCache(
            bookFileName: job.fileName, targetLanguage: job.target));
    final texts = await epubParagraphTexts(path);
    final unique = <String>{
      for (final t in texts)
        if (t != null) t
    };
    // The paragraphs still to come, counted down as they come: counting
    // them over (a hash of every paragraph) for each one that came was
    // 12 million hashes a book, on the thread the screen is drawn on -
    // six books read back at once froze the app (2.0.5 build 86).
    final pending = {
      for (final t in unique)
        if (cache.lookup(t) == null) t
    };
    int done() => unique.length - pending.length;
    job.total = unique.length;
    job.done = done();
    if (job.chunks.isEmpty) {
      job.chunks = planBatchChunks(texts, (t) => cache.lookup(t) != null);
    }
    if (job.done == job.total) {
      job.stage = BatchJobStage.done;
      notifyListeners();
      return null;
    }
    final glossary =
        await (glossaryOverride?.call(job.fileName, path, translator) ??
                GlossaryService.instance.ensure(
                    bookFile: job.fileName,
                    bookPath: path,
                    translator: translator,
                    priority: TranslationPriority.background))
            .catchError((_) => BookGlossary.empty);
    if (job.stage == BatchJobStage.canceled) return null;
    return _Book(
      texts: texts,
      cache: cache,
      pending: pending,
      done: done,
      glossary: glossary,
      readings: await bookRubyReadings(path),
      source: sourceLanguageName(await bookLanguage(path)),
    );
  }

  Future<void> _translate(
      BatchJob job, _Book book, CloudTranslator translator) async {
    job.stage = BatchJobStage.translating;
    notifyListeners();
    final target = languageForCode(job.target);
    final texts = book.texts;
    Object? fatal;
    // (Each stage in the log: a book that seems slow shows where it is.)
    _logger.info('Batch translation of a book: requests going',
        tag: 'BatchTranslation',
        metadata: {
          'book': job.fileName,
          'requests': job.chunks
              .where((c) => c.any((i) => book.cache.lookup(texts[i]!) == null))
              .length,
          'paragraphs': job.total - job.done,
        });
    await Future.wait([
      for (final chunk in job.chunks)
        // A request whose paragraphs are all translated is not asked
        // again (one partly translated is: the same request, answered
        // from what was kept).
        if (chunk.any((i) => book.cache.lookup(texts[i]!) == null))
          translator.translateBatch(
            [for (final i in chunk) texts[i]!],
            targetLanguage: target.englishName,
            sourceLanguage: book.source,
            before: batchContextBefore(texts, chunk.first),
            // (None: the request has to be the same whatever was
            // translated before it.)
            beforeTranslations: const [],
            readings: book.readings,
            glossary: book.glossary,
            onEach: (n, out) {
              if (job.stage == BatchJobStage.canceled) return;
              final text = texts[chunk[n]]!;
              book.cache.store(text, out);
              book.pending.remove(text);
              job.done = book.done();
              _notifySoon();
            },
          ).catchError((Object e) {
            // A key that does not work fails every request alike.
            if (e is GeminiError &&
                (e.kind == GeminiErrorKind.badKey ||
                    e.kind == GeminiErrorKind.badRequest)) {
              fatal ??= e;
            }
            return const <String>[];
          }),
    ]);
    if (fatal != null) throw fatal!;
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

  /// The notification: how far the batches are while books are in them,
  /// then which books are done.
  Future<void> _notice({bool force = false}) async {
    final now = DateTime.now();
    if (!force && now.difference(_noticeAt) < const Duration(seconds: 5)) {
      return;
    }
    _noticeAt = now;
    try {
      final l10n = await _localizations();
      final notifier = SyncNotifier.batchTranslation;
      final busy = active;
      if (busy.isNotEmpty) {
        final r = requests;
        await notifier.progress(
          title: l10n.batchTranslationNoticeTitle(busy.length),
          text: r.total > 0
              ? l10n.batchTranslationRequests(r.finished, r.total)
              : l10n.batchTranslationPreparing,
          done: r.finished,
          total: r.total,
        );
        return;
      }
      if (!force) return;
      final over = [
        for (final j in _jobs)
          if (j.stage == BatchJobStage.done) j
      ];
      if (over.isEmpty) {
        await notifier.clear();
        return;
      }
      final left = over.fold<int>(0, (n, j) => n + j.left);
      await notifier.finished(
        title: l10n.batchTranslationNoticeDone(over.length),
        text: [
          over.map((j) => j.title).join(', '),
          if (left > 0) l10n.batchTranslationLeft(left),
        ].join('\n'),
      );
    } catch (_) {}
  }
}

class _Book {
  _Book({
    required this.texts,
    required this.cache,
    required this.pending,
    required this.done,
    required this.glossary,
    required this.readings,
    required this.source,
  });

  final List<String?> texts;
  final TranslationCache cache;
  final Set<String> pending;
  final int Function() done;
  final BookGlossary glossary;
  final Map<String, String> readings;
  final String? source;
}
