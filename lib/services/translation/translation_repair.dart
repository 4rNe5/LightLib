// Translations already made of a book, set right when its glossary is:
// the names the glossary now writes one way (준타로) are written that way
// in what was translated before (준 타로) - the same letter-for-letter
// rule new translations get ([enforceGlossary]), no model asked.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart' show ChangeNotifier;

// Project imports:
import 'package:openlib/services/files.dart' show getFilePath;
import 'package:openlib/services/heavy_work.dart';
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/storage/app_files.dart';
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/glossary_service.dart';
import 'package:openlib/services/translation/paragraph_text.dart';
import 'package:openlib/services/translation/series_glossary.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/services/translation/translation_qa.dart';

/// The set the Korean translations are kept in: by the language's code,
/// as the reader and the library open it. Its English name opened a set
/// nobody ever wrote - a name set right repaired nothing, and "every
/// paragraph with this word" marked 0.
const _korean = 'ko';

/// [translations] (by [TranslationCache.keyFor] of their source) of
/// [paragraphs], with [glossary]'s names as it writes them: only the
/// ones that change, by source text.
Map<String, String> repairedNames(List<String> paragraphs,
    String? Function(String source) translationOf, BookGlossary glossary) {
  final out = <String, String>{};
  for (final source in paragraphs.toSet()) {
    final old = translationOf(source);
    if (old == null || old.isEmpty) continue;
    final fixed = enforceGlossary(source, old, glossary);
    if (fixed != old) out[source] = fixed;
  }
  return out;
}

/// Sets right the Korean translations kept of [bookFile]; how many
/// paragraphs changed.
Future<int> repairTranslatedNames({
  required String bookFile,
  required String bookPath,
  required BookGlossary glossary,
  Directory? directory,
}) async {
  if (glossary.isEmpty) return 0;
  final bytes = await AppFiles.instance.readBytes(bookPath);
  if (bytes == null) return 0;
  final paragraphs = await runHeavy(() => epubReaderParagraphs(bytes));
  if (paragraphs == null || paragraphs.isEmpty) return 0;
  var changed = 0;
  for (final lightNovel in const [true, false]) {
    final cache = await TranslationCache.open(
      bookFileName: bookFile,
      targetLanguage: _korean,
      modelId: TranslationCache.sharedModelId(lightNovel: lightNovel),
      directory: directory,
    );
    if (cache.length == 0) continue;
    final fixed = repairedNames(paragraphs, cache.lookup, glossary);
    fixed.forEach(cache.store);
    if (fixed.isNotEmpty) await cache.flush();
    changed += fixed.length;
  }
  return changed;
}

final Map<String, Future<void>> _turns = {};

/// [work] on [bookFile]'s saved translations after what was asked of
/// them before: a repair, a rename and marks each open the set, change
/// it and write it, and two at once would write over each other.
Future<T> inTurn<T>(String bookFile, Future<T> Function() work) {
  final before = _turns[bookFile] ?? Future<void>.value();
  final done = Completer<void>();
  _turns[bookFile] = done.future;
  return before.then((_) => work()).whenComplete(() {
    done.complete();
    if (identical(_turns[bookFile], done.future)) _turns.remove(bookFile);
  });
}

/// Called with a book's file after its saved translations were marked to
/// be made again: the library's translator makes them now.
void Function(String bookFile)? onTranslationsToRedo;

/// Rings when saved translations of a book ([RedoMarks.bookFile]) were
/// marked to be made again. A reader with that book open shows them as
/// they were written, and would not show the new ones (it sends the page
/// each paragraph once): it starts over with what is on screen.
class RedoMarks extends ChangeNotifier {
  String? bookFile;

  void ring(String file) {
    bookFile = file;
    notifyListeners();
  }
}

final redoMarks = RedoMarks();

/// Marks the Korean translations saved of [bookFile]'s paragraphs that
/// have [source] to be made again - all of them, or only the ones written
/// with [written] (the form the glossary had before the reader changed
/// it). A wrong name in the glossary is in every paragraph translated
/// with it: 魔女 = 푸른마녀 made 花の魔女 "꽃의 푸른마녀", and setting the
/// entry right changed nothing that was already saved. How many were
/// marked. [now]: the library's translator makes them at once
/// ([onTranslationsToRedo]); otherwise as the reader comes to them.
Future<int> redoTranslationsWith({
  required String bookFile,
  required String bookPath,
  required String source,
  String? written,
  Directory? directory,
  bool now = true,
}) async {
  if (source.isEmpty || (written != null && written.isEmpty)) return 0;
  final bytes = await AppFiles.instance.readBytes(bookPath);
  if (bytes == null) return 0;
  final paragraphs = await runHeavy(() => epubReaderParagraphs(bytes));
  if (paragraphs == null || paragraphs.isEmpty) return 0;
  final with_ = {
    for (final p in paragraphs)
      if (p.contains(source)) p,
  };
  var marked = 0;
  for (final lightNovel in const [true, false]) {
    final cache = await TranslationCache.open(
      bookFileName: bookFile,
      targetLanguage: _korean,
      modelId: TranslationCache.sharedModelId(lightNovel: lightNovel),
      directory: directory,
    );
    if (cache.length == 0) continue;
    marked += cache.redo([
      for (final p in with_)
        if (written == null || (cache.saved(p)?.contains(written) ?? false)) p,
    ]);
    await cache.flush();
  }
  if (marked > 0) {
    AppLogger().info('Translations to make again',
        tag: 'Glossary',
        metadata: {'book': bookFile, 'paragraphs': marked});
    redoMarks.ring(bookFile);
    if (now) onTranslationsToRedo?.call(bookFile);
  }
  return marked;
}

/// After a two-syllable name: the plural, 's family (네), the copula.
final _plainTail = RegExp(r'^(?:들|네|였|이었|지|와의|과의)');

/// Marks to be made again every paragraph of [bookFile] whose saved
/// Korean still has a name the way it was written before its form was set
/// right ([staleSpellings]: 아리야 where the glossary says 아랴, 신지요
/// for 신조), as a word of its own. Renaming reached only the paragraphs
/// whose Japanese has the name; one with アリサ or a pronoun kept the old
/// form. How many were marked.
Future<int> redoStaleSpellings({
  required String bookFile,
  required String bookPath,
  required BookGlossary glossary,
  Directory? directory,
}) async {
  final taken = {
    for (final e in glossary.entries) ...[
      e.target,
      e.target.replaceAll(' ', ''),
    ],
  };
  final stale = {
    for (final e in glossary.entries) ...staleSpellings(e, taken: taken),
  };
  if (stale.isEmpty) return 0;
  final words = RegExp('(?<![가-힣])(?:'
      '${stale.map(RegExp.escape).join('|')})([가-힣]*)');
  // What may follow: a particle, or after a form of three syllables and
  // more anything (아리야들의, 아리야였어, 신지요네 - no word of the
  // language starts with such a misreading); after two, a particle, the
  // plural, a family's 네 or the copula.
  bool hasStale(String text) => words.allMatches(text).any((m) {
        final rest = m.group(1)!;
        final whole = m.group(0)!;
        final form = whole.substring(0, whole.length - rest.length);
        return form.runes.length >= 3 ||
            translationParticles.contains(rest) ||
            _plainTail.hasMatch(rest);
      });
  final bytes = await AppFiles.instance.readBytes(bookPath);
  if (bytes == null) return 0;
  final paragraphs = await runHeavy(() => epubReaderParagraphs(bytes));
  if (paragraphs == null || paragraphs.isEmpty) return 0;
  var marked = 0;
  for (final lightNovel in const [true, false]) {
    final cache = await TranslationCache.open(
      bookFileName: bookFile,
      targetLanguage: _korean,
      modelId: TranslationCache.sharedModelId(lightNovel: lightNovel),
      directory: directory,
    );
    if (cache.length == 0) continue;
    marked += cache.redo([
      for (final p in paragraphs.toSet())
        if (hasStale(cache.lookup(p) ?? '')) p,
    ]);
    await cache.flush();
  }
  if (marked > 0) {
    AppLogger().info('Translations with an old spelling to make again',
        tag: 'Glossary',
        metadata: {
          'book': bookFile,
          'paragraphs': marked,
          'forms': stale.toList(),
        });
    redoMarks.ring(bookFile);
    onTranslationsToRedo?.call(bookFile);
  }
  return marked;
}

/// Marks to be made again what [bookFile] has translated with entries a
/// glossary no longer has as names ([dropped]: だって = 닷테, the names
/// check wrote 닷테 for every だって): the paragraphs with the word whose
/// translation has that form. A form of one syllable (って = 테) is part
/// of too many words to tell. How many were marked.
Future<int> redoDroppedEntries({
  required String bookFile,
  required String bookPath,
  required List<GlossaryEntry> dropped,
  Directory? directory,
}) async {
  var marked = 0;
  for (final e in dropped) {
    if (e.target.replaceAll(' ', '').runes.length < 2) continue;
    // (俺 = 나, 妹 = 여동생: the word is right wherever it stands - making
    // every paragraph with it again would buy nothing.)
    if (isOrdinaryKorean(e.target)) continue;
    marked += await redoTranslationsWith(
        bookFile: bookFile,
        bookPath: bookPath,
        source: e.source,
        written: e.target,
        directory: directory);
  }
  return marked;
}

/// Writes [renames] (a word the glossary now writes another way) into
/// what [bookFile] has translated: in each paragraph with the word, its
/// old Korean as a whole word becomes the new one, particles fitted
/// (`renameInTranslation`) - no engine asked. How many paragraphs
/// changed.
Future<int> renameTranslatedNames({
  required String bookFile,
  required String bookPath,
  required List<GlossaryRename> renames,
  Directory? directory,
}) async {
  // (Longer words first: 空隙の庭園 쿠게키노 테이엔 is renamed whole
  // before 庭園 테이엔 changes half of it.)
  final todo = [
    for (final r in renames)
      if (r.source.isNotEmpty && r.from.isNotEmpty && r.to.isNotEmpty) r,
  ]..sort((a, b) => b.from.length.compareTo(a.from.length));
  if (todo.isEmpty) return 0;
  final bytes = await AppFiles.instance.readBytes(bookPath);
  if (bytes == null) return 0;
  final paragraphs = await runHeavy(() => epubReaderParagraphs(bytes));
  if (paragraphs == null || paragraphs.isEmpty) return 0;
  var changed = 0;
  for (final lightNovel in const [true, false]) {
    final cache = await TranslationCache.open(
      bookFileName: bookFile,
      targetLanguage: _korean,
      modelId: TranslationCache.sharedModelId(lightNovel: lightNovel),
      directory: directory,
    );
    if (cache.length == 0) continue;
    final fixed = <String, String>{};
    for (final p in paragraphs.toSet()) {
      final old = cache.lookup(p);
      if (old == null || old.isEmpty) continue;
      var text = old;
      for (final r in todo) {
        if (p.contains(r.source)) {
          text = renameInTranslation(text, r.from, r.to);
        }
      }
      if (text != old) fixed[p] = text;
    }
    fixed.forEach(cache.store);
    if (fixed.isNotEmpty) await cache.flush();
    changed += fixed.length;
  }
  if (changed > 0) {
    AppLogger().info('Names written anew in translations',
        tag: 'Glossary',
        metadata: {
          'book': bookFile,
          'paragraphs': changed,
          'names': [for (final r in todo) r.source],
        });
  }
  return changed;
}

/// [entry], just set by the reader (it was [was]), written into what
/// [bookFile] has translated with the old form: no engine asked.
/// Nothing where the entry was taken out. How many paragraphs changed.
Future<int> renameEdited(String bookFile, GlossaryEntry entry, String was,
    {Future<String> Function(String file)? pathOf, Directory? directory}) async {
  // (A form of one syllable is part of too many words to tell.)
  if (entry.target.trim().isEmpty ||
      was.replaceAll(' ', '').runes.length < 2) {
    return 0;
  }
  final path = await (pathOf ?? getFilePath)(bookFile);
  return inTurn(
      bookFile,
      () => renameTranslatedNames(
          bookFile: bookFile,
          bookPath: path,
          directory: directory,
          renames: [(source: entry.source, from: was, to: entry.target)]));
}

/// How many of [bookFile]'s saved translations wait to be made again.
Future<int> translationsToRedo(String bookFile, {Directory? directory}) async {
  var waiting = 0;
  for (final lightNovel in const [true, false]) {
    final cache = await TranslationCache.open(
      bookFileName: bookFile,
      targetLanguage: _korean,
      modelId: TranslationCache.sharedModelId(lightNovel: lightNovel),
      directory: directory,
    );
    waiting += cache.toRedo;
  }
  return waiting;
}

/// Has a glossary that was set right set the book's translations right
/// too, a book's glossary take what its series' other volumes settled,
/// and what the reader sets in one volume go to the others. Safe to call
/// more than once.
void installTranslationRepair() {
  GlossaryService.seriesOf = seriesGlossaries;
  GlossaryService.onEdited = (bookFile, entry, before) async {
    // What was translated with the form the entry had: written the new
    // way at once (an edit only marked them, and the old form stayed in
    // every paragraph not read again - 우사잇키 in 63), and what that
    // cannot reach made again.
    final was = before?.target ?? '';
    if (was.isNotEmpty && was != entry.target) {
      try {
        await renameEdited(bookFile, entry, was);
        await redoTranslationsWith(
            bookFile: bookFile,
            bookPath: await getFilePath(bookFile),
            source: entry.source,
            written: was,
            // (The reader chose in the edit whether to have them made
            // now: `redoWord`.)
            now: false);
      } catch (e) {
        AppLogger().warning('Translations not marked to be made again',
            tag: 'Glossary', error: e);
      }
    }
    await passOnToSeries(bookFile, entry);
  };
  GlossaryService.onDropped = (bookFile, bookPath, dropped) {
    inTurn(
            bookFile,
            () => redoDroppedEntries(
                bookFile: bookFile, bookPath: bookPath, dropped: dropped))
        .catchError((Object error) {
      AppLogger().warning('Translations not marked to be made again',
          tag: 'Glossary', error: error);
      return 0;
    });
  };
  GlossaryService.onRenamed = (bookFile, bookPath, renames) {
    inTurn(
            bookFile,
            () => renameTranslatedNames(
                bookFile: bookFile, bookPath: bookPath, renames: renames))
        .catchError((Object error) {
      AppLogger().warning('Translations not set right',
          tag: 'Glossary', error: error);
      return 0;
    });
  };
  GlossaryService.onSeriesChanged = (bookFile) async {
    final others = await seriesFiles(bookFile);
    if (others.isEmpty) return;
    await shareWithinSeries(await inVolumeOrder([bookFile, ...others]));
  };
  GlossaryService.onUpgraded = (bookFile, bookPath, glossary) {
    inTurn(
            bookFile,
            () => repairTranslatedNames(
                bookFile: bookFile, bookPath: bookPath, glossary: glossary))
        .then((changed) {
      if (changed > 0) {
        AppLogger().info('Names set right in translations',
            tag: 'Glossary',
            metadata: {'book': bookFile, 'paragraphs': changed});
      }
    }).catchError((Object e) {
      AppLogger().warning('Translations not set right',
          tag: 'Glossary', error: e);
    });
    // After the renames the same upgrade asks for (queued once it has
    // asked): what they could not reach.
    Future(() => inTurn(
            bookFile,
            () => redoStaleSpellings(
                bookFile: bookFile, bookPath: bookPath, glossary: glossary))
        .catchError((Object e) {
      AppLogger().warning('Translations not marked to be made again',
          tag: 'Glossary', error: e);
      return 0;
    }));
  };
}
