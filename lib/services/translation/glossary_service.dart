// Books' glossaries ([BookGlossary]): kept per book file in the app's
// support directory, made by the translation model the first time a book
// is translated, and edited by the reader.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:path/path.dart' as p;

// Project imports:
import 'package:openlib/services/heavy_work.dart';
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/storage/app_files.dart';
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/gemini/cloud_translator.dart';
import 'package:openlib/services/translation/translator.dart';

class GlossaryService extends ChangeNotifier {
  GlossaryService._();
  static final GlossaryService instance = GlossaryService._();

  /// Where glossaries are kept (replaceable in tests).
  Future<String> Function() folder =
      () async => p.join(await AppFiles.instance.supportPath(), 'glossaries');

  /// Tests: keep glossaries in [dir].
  set directory(Future<Directory> Function() dir) =>
      folder = () async => (await dir()).path;

  final Map<String, BookGlossary> _loaded = {};

  /// Called with a book's file name after its glossary is saved here
  /// (sync sends it on); not for one that came from another device.
  static void Function(String bookFile)? onSaved;
  final Map<String, Future<BookGlossary>> _making = {};
  final AppLogger _logger = AppLogger();

  /// Books whose glossary the model is making now.
  bool isMaking(String bookFile) => _making.containsKey(bookFile);

  /// The glossary in memory, if loaded.
  BookGlossary? cached(String bookFile) => _loaded[bookFile];

  Future<String> _file(String bookFile) async {
    final safe = bookFile.replaceAll(RegExp(r'[^\w.\-]'), '_');
    return p.join(await folder(), '$safe.json');
  }

  Future<BookGlossary> load(String bookFile) async {
    final known = _loaded[bookFile];
    if (known != null) return known;
    try {
      final saved = await AppFiles.instance.readString(await _file(bookFile));
      final glossary =
          saved != null ? BookGlossary.decode(saved) : BookGlossary.empty;
      return _loaded[bookFile] = glossary;
    } catch (_) {
      return BookGlossary.empty;
    }
  }

  Future<void> save(String bookFile, BookGlossary glossary) async {
    _loaded[bookFile] = glossary;
    notifyListeners();
    try {
      await AppFiles.instance
          .writeString(await _file(bookFile), glossary.encode());
      onSaved?.call(bookFile);
    } catch (e) {
      _logger.warning('Glossary not saved', tag: 'Glossary', error: e);
    }
  }

  /// [bookFile]'s glossary as saved (JSON), or null.
  Future<String?> savedText(String bookFile) async =>
      AppFiles.instance.readString(await _file(bookFile));

  /// A glossary from another device ([data] is its JSON): kept and shown,
  /// without counting as a change made here.
  Future<void> applySynced(String bookFile, String data) async {
    final glossary = BookGlossary.decode(data);
    await AppFiles.instance.writeString(await _file(bookFile), data);
    _loaded[bookFile] = glossary;
    notifyListeners();
  }

  /// [bookFile]'s glossary, made with [translator] when the book has none
  /// yet (once at a time per book). Without a model that takes free-form
  /// requests it stays as it is.
  Future<BookGlossary> ensure({
    required String bookFile,
    required String bookPath,
    required Translator translator,
    TranslationPriority priority = TranslationPriority.ahead,
  }) async {
    final current = await load(bookFile);
    if (current.complete) {
      if (current.version < BookGlossary.currentVersion) {
        return upgrade(bookFile: bookFile, bookPath: bookPath);
      }
      // Made before how the characters speak was read: read now, once.
      if (translator is CloudTranslator &&
          translator.speechTable &&
          current.speech.isEmpty &&
          _speechTried.add(bookFile)) {
        return _making[bookFile] ??=
            _addSpeech(bookFile, bookPath, translator, current)
                .whenComplete(() {
          _making.remove(bookFile);
        });
      }
      return current;
    }
    return make(
        bookFile: bookFile,
        bookPath: bookPath,
        translator: translator,
        priority: priority);
  }

  /// Makes [bookFile]'s glossary again; the reader's edits stay.
  Future<BookGlossary> make({
    required String bookFile,
    required String bookPath,
    required Translator translator,
    TranslationPriority priority = TranslationPriority.ahead,
  }) {
    final running = _making[bookFile];
    if (running != null) return running;
    final job =
        _make(bookFile, bookPath, translator, priority).whenComplete(() {
      _making.remove(bookFile);
      notifyListeners();
    });
    _making[bookFile] = job;
    notifyListeners();
    return job;
  }

  /// Called with a book's file name after its glossary was set right
  /// ([upgrade]): translations already made can be set right with it.
  static void Function(String bookFile, String bookPath, BookGlossary glossary)?
      onUpgraded;

  /// Called after [upgrade] with the entries it took out as never a name
  /// (だって = 닷테): what was translated with them is made again.
  static void Function(
          String bookFile, String bookPath, List<GlossaryEntry> dropped)?
      onDropped;

  /// Called after [upgrade] with the words it writes another way now
  /// (the series' form, a reading set right): what was translated with
  /// the old form is written with the new one.
  static void Function(String bookFile, String bookPath, List<GlossaryRename>)?
      onRenamed;

  final Map<String, Future<BookGlossary>> _upgrading = {};

  /// The glossaries of the other volumes of [bookFile]'s series the
  /// library has (the app says which books those are): what they settled
  /// carries over ([inheritSeries]).
  static Future<SeriesGlossaries> Function(String bookFile)? seriesOf;

  /// Called after a book's glossary was made or set right: the other
  /// volumes of its series agree with it ([shareWithinSeries]).
  static Future<void> Function(String bookFile)? onSeriesChanged;

  void _tellSeries(String bookFile) {
    final tell = onSeriesChanged;
    if (tell == null) return;
    unawaited(tell(bookFile).catchError((Object e) {
      _logger.warning('Series not told', tag: 'Glossary', error: e);
    }));
  }

  Future<BookGlossary> _withSeries(
      String bookFile, BookGlossary glossary, String text) async {
    final others = seriesOf;
    if (others == null || text.isEmpty) return glossary;
    try {
      final series = await others(bookFile);
      return inheritSeries(glossary, series.before, text,
          later: series.after);
    } catch (e) {
      _logger.warning('Series glossaries not read', tag: 'Glossary', error: e);
      return glossary;
    }
  }

  /// The book read whole by Gemini, a part at a time: its names and
  /// special terms, with readings where the book gives none. Empty when
  /// Gemini does not answer (the candidates' way is taken then);
  /// `cutShort` when it stopped answering part of the way (the day's
  /// quota, no connection).
  Future<({List<GlossaryEntry> entries, bool cutShort})> _readWhole(
      CloudTranslator gemini, BookSurvey survey) async {
    final chunks = bookAnalysisChunks(survey.text);
    final answers = await readChunks(
        chunks,
        (chunk) => gemini.analyse(
            system: bookAnalysisInstructions,
            user: chunk,
            schema: bookAnalysisSchema),
        parallel: gemini.analysisParallel);
    return (
      entries: parseBookAnalysis(answers, survey),
      cutShort: answers.length < chunks.length,
    );
  }

  /// Books whose speech was read for this run already (found or not).
  final Set<String> _speechTried = {};

  Future<BookGlossary> _addSpeech(String bookFile, String bookPath,
      CloudTranslator engine, BookGlossary current) async {
    final survey = await _survey(bookPath);
    if (survey.text.isEmpty) return current;
    final speech = await _readSpeech(engine, survey);
    if (speech == null || speech.isEmpty) return current;
    // (The reader may have edited it meanwhile.)
    final now = await load(bookFile);
    final glossary = now.copyWith(speech: speech);
    await save(bookFile, glossary);
    _logger.info('Speech read', tag: 'Glossary',
        metadata: {'book': bookFile, 'pairs': speech.length});
    return glossary;
  }

  /// How the book's characters speak to each other, read a part at a
  /// time ([speechPairsFrom]); null when no part was answered.
  Future<List<SpeechPair>?> _readSpeech(
      CloudTranslator engine, BookSurvey survey) async {
    final answers = await readChunks(
        bookAnalysisChunks(survey.text),
        (chunk) => engine.analyse(
            system: speechPairsInstructions,
            user: chunk,
            schema: speechPairsSchema,
            maxOutputTokens: 4096),
        parallel: engine.analysisParallel);
    return answers.isEmpty ? null : speechPairsFrom(answers);
  }

  /// A glossary made by an earlier version, set right from the book's
  /// own text ([upgradeGlossary]); no model is asked.
  Future<BookGlossary> upgrade(
          {required String bookFile, required String bookPath}) =>
      _upgrading[bookFile] ??= _upgrade(bookFile, bookPath).whenComplete(() {
        // (Not `=> remove`: that returns this very future, and waiting
        // for it here would never end.)
        _upgrading.remove(bookFile);
      });

  Future<BookGlossary> _upgrade(String bookFile, String bookPath) async {
    final old = await load(bookFile);
    if (old.version >= BookGlossary.currentVersion) return old;
    final survey = await _survey(bookPath);
    // The book could not be read now: tried again next time.
    if (survey.candidates.isEmpty && survey.places.isEmpty) return old;
    final glossary = await _withSeries(
        bookFile, upgradeGlossary(old, survey), survey.text);
    _logger.info('Glossary set right', tag: 'Glossary', metadata: {
      'book': bookFile,
      'entries': glossary.entries.length,
      'changed': [
        for (final e in glossary.entries)
          if (!old.entries.any((o) =>
              o.source == e.source && o.target == e.target))
            e.source,
      ].length,
    });
    await save(bookFile, glossary);
    onUpgraded?.call(bookFile, bookPath, glossary);
    final kept = {for (final e in glossary.entries) e.source};
    final now = {for (final e in glossary.entries) e.source: e.target};
    // A word in brackets made one with the word (〈庭園〉 into 庭園): its
    // paragraphs have the word, and are written as it is now.
    final merged = [
      for (final e in old.entries)
        if (e.target.isNotEmpty &&
            !kept.contains(e.source) &&
            (now[glossarySource(e.source)] ?? '').isNotEmpty)
          e,
    ];
    final dropped = [
      for (final e in old.entries)
        if (!e.edited &&
            e.target.isNotEmpty &&
            !kept.contains(e.source) &&
            !merged.contains(e))
          e,
    ];
    if (dropped.isNotEmpty) {
      _logger.info('Glossary entries taken out', tag: 'Glossary', metadata: {
        'book': bookFile,
        'entries': [for (final e in dropped) e.source],
      });
      onDropped?.call(bookFile, bookPath, dropped);
    }
    final renamed = [
      for (final e in old.entries)
        if (e.target.isNotEmpty &&
            (now[e.source] ?? '').isNotEmpty &&
            now[e.source] != e.target)
          (source: e.source, from: e.target, to: now[e.source]!),
      for (final e in merged)
        if (now[glossarySource(e.source)] != e.target)
          (
            source: glossarySource(e.source),
            from: e.target,
            to: now[glossarySource(e.source)]!,
          ),
    ];
    if (renamed.isNotEmpty) onRenamed?.call(bookFile, bookPath, renamed);
    _tellSeries(bookFile);
    return glossary;
  }

  /// The text of the book at [bookPath] ('' when it cannot be read).
  Future<String> bookText(String bookPath) async =>
      (await _survey(bookPath)).text;

  Future<BookSurvey> _survey(String bookPath) => AppFiles.instance
      .readBytes(bookPath)
      .then((bytes) => runHeavy(() => epubSurvey(bytes!)))
      .catchError((_) => emptySurvey);

  Future<BookGlossary> _make(String bookFile, String bookPath,
      Translator translator, TranslationPriority priority) async {
    final old = await load(bookFile);
    final watch = Stopwatch()..start();
    final survey = await _survey(bookPath);
    final entries = <GlossaryEntry>[];
    var answered = false;
    // Gemini reads the book itself: names no furigana or honorific points
    // to (a place, an item, a spell), and how they are read.
    var whole = 0;
    var cutShort = false;
    List<SpeechPair>? speech;
    if (translator is CloudTranslator && survey.text.isNotEmpty) {
      // The speech table is read alongside the names (kept only if the
      // names were read whole).
      final speechRead = translator.speechTable
          ? _readSpeech(translator, survey)
              .then<List<SpeechPair>?>((s) => s, onError: (_) => null)
          : null;
      final read = await _readWhole(translator, survey);
      whole = read.entries.length;
      cutShort = read.cutShort;
      entries.addAll(read.entries);
      answered = read.entries.isNotEmpty;
      final readSpeech = await speechRead;
      if (answered && !cutShort) speech = readSpeech;
    }
    final candidates = unnamedCandidates(survey, entries);
    if (survey.candidates.isEmpty && entries.isEmpty) return old;
    var asked = false;
    for (var i = 0; i < candidates.length; i += glossaryRequestSize) {
      final chunk = candidates.sublist(
          i, (i + glossaryRequestSize).clamp(0, candidates.length));
      final prompt = glossaryPrompt(chunk);
      final maxTokens = 36 * chunk.length + 48;
      // Not with the instructions as a system message: measured, the
      // model then names and sorts the entries worse.
      final answer = translator is CloudTranslator
          ? await translator.completeForGlossary(prompt,
              maxTokens: maxTokens, priority: priority)
          : await translator.complete(prompt,
              maxTokens: maxTokens, priority: priority);
      if (answer == null) break;
      answered = true;
      asked = true;
      entries.addAll(parseGlossaryAnswer(answer, chunk));
    }
    if (!answered) return old;
    // The places the book names and the names it writes in hiragana come
    // first: the model's entry for the same word, if it made one, is the
    // one kept.
    // Part of the book read and nobody to ask about the rest (the day's
    // quota ran out, no model on the phone): what was read is used, and
    // the glossary is made again when the book is next translated.
    final unfinished = cutShort && candidates.isNotEmpty && !asked;
    final glossary = await _withSeries(
        bookFile,
        mergeGlossary(
                old, [...survey.places, ...hiraganaNames(survey), ...entries])
            .copyWith(
                narration: survey.narration,
                hero: survey.hero,
                complete: !unfinished,
                speech: speech),
        survey.text);
    _logger.info('Glossary made', tag: 'Glossary', metadata: {
      'book': bookFile,
      'readWhole': whole,
      if (cutShort) 'readCutShort': true,
      if (unfinished) 'unfinished': true,
      'candidates': candidates.length,
      'entries': glossary.entries.length,
      'names': glossary.entries.where((e) => e.isName).length,
      'narration': glossary.narration.name,
      'hero': glossary.hero,
      'speechPairs': glossary.speech.length,
      'ms': watch.elapsedMilliseconds,
    });
    await save(bookFile, glossary);
    _tellSeries(bookFile);
    return glossary;
  }

  /// Forgets [bookFile]'s glossary (the book was removed).
  Future<void> remove(String bookFile) async {
    _loaded.remove(bookFile);
    try {
      await AppFiles.instance.delete(await _file(bookFile));
    } catch (_) {}
  }

  /// Called after the reader changed [entry] of [bookFile] (it was
  /// [before]): what was translated with the old form is made again
  /// (`redoTranslationsWith`), and the series' other volumes are told
  /// (`passOnToSeries`).
  static Future<void> Function(
      String bookFile, GlossaryEntry entry, GlossaryEntry? before)? onEdited;

  /// [entry] changed by the reader (replacing the one with its source).
  Future<void> updateEntry(String bookFile, GlossaryEntry entry) async {
    final glossary = await load(bookFile);
    final edited = entry.copyWith(edited: true);
    // A full name set right sets its parts right too (樋端温海 made
    // 히바타 하루미 left 温海 = 아츠미, and 24 paragraphs with it).
    final parts = [
      ...partsOfEdited(glossary.entries, edited),
      ...wholesOfEdited(glossary.entries, edited),
    ];
    final changed = {edited.source, for (final e in parts) e.source};
    final entries = [
      for (final e in glossary.entries)
        if (!changed.contains(e.source)) e,
      edited,
      ...parts,
    ];
    await save(bookFile, glossary.copyWith(entries: entries));
    // (Not waited for: the other volumes' translations are gone through
    // too, and the reader's edit is done.)
    final passOn = onEdited;
    if (passOn != null) {
      final was = {for (final e in glossary.entries) e.source: e};
      unawaited(() async {
        for (final e in [edited, ...parts]) {
          await passOn(bookFile, e, was[e.source]);
        }
      }()
          .catchError((Object e) {
        _logger.warning('Glossary edit not passed on',
            tag: 'Glossary', error: e);
      }));
    }
  }

  /// Removes [source]: kept as an empty, edited entry so making the
  /// glossary again does not bring it back.
  Future<void> removeEntry(String bookFile, String source) async {
    final glossary = await load(bookFile);
    final removed = glossary.entries.where((e) => e.source == source).toList();
    if (removed.isEmpty) return;
    await updateEntry(bookFile, removed.first.copyWith(target: ''));
  }
}

/// [ask] for every one of [chunks], [parallel] at a time: the answers in
/// order, up to the first part that got none (the rest is not asked).
Future<List<String>> readChunks(
    List<String> chunks, Future<String?> Function(String chunk) ask,
    {int parallel = 1}) async {
  final answers = List<String?>.filled(chunks.length, null);
  var next = 0;
  var stopped = false;
  Future<void> reader() async {
    while (!stopped && next < chunks.length) {
      final i = next++;
      final answer = await ask(chunks[i]);
      if (answer == null) {
        stopped = true;
        return;
      }
      answers[i] = answer;
    }
  }

  final readers = parallel.clamp(1, chunks.isEmpty ? 1 : chunks.length);
  await Future.wait([for (var w = 0; w < readers; w++) reader()]);
  final out = <String>[];
  for (final a in answers) {
    if (a == null) break;
    out.add(a);
  }
  return out;
}
