// The other volumes of a book's series in the library, for their
// glossaries: a name volume 2 gives a reading for is written the same in
// volume 1, and what the reader set once holds for the series. Which
// books are one series: what their titles say, and what the reader
// grouped in the library (that grouping has the last word where the two
// disagree).

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/services/files.dart' show getFilePath;
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/search_results.dart' show seriesKey, volumeOf;
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/glossary_service.dart';
import 'package:openlib/services/translation/translation_repair.dart';

/// Preference: 0 keeps every volume's glossary to itself (nothing taken
/// from the series' other volumes, nothing passed on to them). On unless
/// turned off.
const seriesGlossaryPref = 'seriesGlossaryShare';

/// Whether a series' volumes share what their glossaries settled.
Future<bool> seriesGlossaryShared() async {
  try {
    return await MyLibraryDb.instance.getPreference(seriesGlossaryPref) != 0;
  } catch (_) {
    return true;
  }
}

/// The files among [titles] (file name → title) that are other volumes
/// of the series [bookFile] belongs to: by their titles, and by the
/// series the reader put them in ([grouped]: file name → series). Two
/// books the reader put in different series are not one series, whatever
/// their titles say.
List<String> sameSeries(String bookFile, Map<String, String> titles,
    {Map<String, String> grouped = const {}}) {
  final title = titles[bookFile];
  if (title == null) return const [];
  final key = seriesKey(volumeOf(title).series);
  final mine = grouped[bookFile];
  return [
    for (final MapEntry(key: file, value: other) in titles.entries)
      if (file != bookFile)
        if (mine != null && grouped[file] == mine)
          file
        else if (key.isNotEmpty &&
            seriesKey(volumeOf(other).series) == key &&
            (mine == null || grouped[file] == null))
          file,
  ];
}

/// The other volumes of [bookFile]'s series in the library, by file
/// name.
Future<List<String>> seriesFiles(String bookFile) async {
  final books = await MyLibraryDb.instance.getAll();
  final series = await MyLibraryDb.instance
      .getSeriesForAll()
      .catchError((_) => <String, String>{});
  return sameSeries(bookFile, {
    for (final b in books) b.getFileName(): b.title
  }, grouped: {
    for (final b in books)
      if (series[b.id] != null) b.getFileName(): series[b.id]!,
  });
}

/// [files] in the order of their volumes, by the number in their titles
/// (a book without one after those with one); files the library does not
/// know keep their place at the end.
Future<List<String>> inVolumeOrder(List<String> files) async {
  final titles = <String, String>{};
  try {
    for (final b in await MyLibraryDb.instance.getAll()) {
      titles[b.getFileName()] = b.title;
    }
  } catch (_) {
    return files;
  }
  return volumeOrder(files, titles);
}

/// [files] in the order of their volumes by [titles] (file name → title).
List<String> volumeOrder(List<String> files, Map<String, String> titles) {
  double numberOf(String file) {
    final title = titles[file];
    return title == null
        ? double.infinity
        : volumeOf(title).number ?? double.maxFinite;
  }

  final order = [for (var i = 0; i < files.length; i++) i]..sort((a, b) {
      final by = numberOf(files[a]).compareTo(numberOf(files[b]));
      return by != 0 ? by : a.compareTo(b);
    });
  return [for (final i in order) files[i]];
}

/// The glossaries the library has for the other volumes of [bookFile]'s
/// series, those before it and those after (none when the reader keeps
/// each volume's to itself).
Future<SeriesGlossaries> seriesGlossaries(String bookFile) async {
  const none = (before: <BookGlossary>[], after: <BookGlossary>[]);
  if (!await seriesGlossaryShared()) return none;
  final others = await seriesFiles(bookFile);
  if (others.isEmpty) return none;
  final ordered = await inVolumeOrder([bookFile, ...others]);
  final at = ordered.indexOf(bookFile);
  final before = <BookGlossary>[], after = <BookGlossary>[];
  for (var i = 0; i < ordered.length; i++) {
    if (i == at) continue;
    final glossary = await GlossaryService.instance.load(ordered[i]);
    if (glossary.complete && !glossary.isEmpty) {
      (i < at ? before : after).add(glossary);
    }
  }
  return (before: before, after: after);
}

/// [glossary] agreeing with the other volumes of its series ([others],
/// those before it; [later], those after) on the words it has itself (no
/// name is added): one form for the series.
BookGlossary agreeWithSeries(
    BookGlossary glossary, Iterable<BookGlossary> others,
    {Iterable<BookGlossary> later = const []}) {
  final mine = {for (final e in glossary.entries) e.source};
  List<BookGlossary> only(Iterable<BookGlossary> volumes) => [
        for (final o in volumes)
          o.copyWith(entries: [
            for (final e in o.entries)
              if (mine.contains(e.source)) e,
          ]),
      ];
  return inheritSeries(glossary, only(others), mine.join('\n'),
      later: only(later));
}

/// Books just put in one series ([files]): each one's glossary takes what
/// the others' settled about the names it has, and its saved
/// translations follow. How many glossaries changed.
Future<int> shareWithinSeries(List<String> files,
    {Future<String> Function(String file)? pathOf}) async {
  if (!await seriesGlossaryShared()) return 0;
  final ordered = await inVolumeOrder(files);
  final glossaries = <String, BookGlossary>{};
  for (final file in ordered) {
    final g = await GlossaryService.instance.load(file);
    if (g.complete && !g.isEmpty) glossaries[file] = g;
  }
  final order = glossaries.keys.toList();
  var changed = 0;
  for (var i = 0; i < order.length; i++) {
    final file = order[i];
    final was = glossaries[file]!;
    final next = agreeWithSeries(
        was, [for (final f in order.take(i)) glossaries[f]!],
        later: [for (final f in order.skip(i + 1)) glossaries[f]!]);
    if (identical(next, was)) continue;
    glossaries[file] = next;
    changed++;
    await GlossaryService.instance.save(file, next);
    final now = {for (final e in next.entries) e.source: e.target};
    final renames = [
      for (final e in was.entries)
        if (e.target.isNotEmpty &&
            (now[e.source] ?? '').isNotEmpty &&
            now[e.source] != e.target)
          (source: e.source, from: e.target, to: now[e.source]!),
    ];
    try {
      final path = await (pathOf ?? getFilePath)(file);
      await inTurn(file, () async {
        await renameTranslatedNames(
            bookFile: file, bookPath: path, renames: renames);
        await repairTranslatedNames(
            bookFile: file, bookPath: path, glossary: next);
        await redoStaleSpellings(
            bookFile: file, bookPath: path, glossary: next);
      });
    } catch (e) {
      AppLogger()
          .warning('Translations not set right', tag: 'Glossary', error: e);
    }
  }
  if (changed > 0) {
    AppLogger().info('Series glossaries made one',
        tag: 'Glossary', metadata: {'volumes': changed});
  }
  return changed;
}

/// [glossary] with what the reader just set in another volume of its
/// series ([entry]): the same word is written the same way. Null when
/// nothing changes - the glossary does not have the word (a volume that
/// has no such name is not given one), or has it so already.
BookGlossary? withSeriesEdit(BookGlossary glossary, GlossaryEntry entry,
    {String? text}) {
  final mine =
      glossary.entries.where((e) => e.source == entry.source).firstOrNull;
  if (mine == null) {
    // A volume with the word and no entry for it takes the reader's
    // (コスプレ喫茶 set right in one volume, and the next had it as the
    // engine pleased).
    if (text == null || !text.contains(entry.source)) return null;
    return glossary.copyWith(
        entries: [...glossary.entries, entry.copyWith(edited: true)]);
  }
  if (mine.target == entry.target &&
      mine.gender == entry.gender &&
      mine.edited) {
    return null;
  }
  return glossary.copyWith(entries: [
    for (final e in glossary.entries)
      if (e.source == entry.source)
        e.copyWith(target: entry.target, gender: entry.gender, edited: true)
      else
        e,
  ]);
}

/// What the reader set in [bookFile] ([entry]), written in the series'
/// other volumes: their glossaries, then the names in what was already
/// translated of them. The files whose glossaries changed.
Future<List<String>> passOnToSeries(String bookFile, GlossaryEntry entry,
    {Future<String> Function(String file)? pathOf}) async {
  if (!await seriesGlossaryShared()) return const [];
  final changed = <String>[];
  for (final file in await seriesFiles(bookFile)) {
    final glossary = await GlossaryService.instance.load(file);
    final has = glossary.entries.any((e) => e.source == entry.source);
    final text = has || !glossary.complete
        ? null
        : await GlossaryService.instance
            .bookText(await (pathOf ?? getFilePath)(file));
    final next = withSeriesEdit(glossary, entry, text: text);
    if (next == null) continue;
    await GlossaryService.instance.save(file, next);
    changed.add(file);
    try {
      final path = await (pathOf ?? getFilePath)(file);
      // What that volume has translated with its old form is made again.
      final was = glossary.entries
          .where((e) => e.source == entry.source)
          .firstOrNull
          ?.target;
      if (was != null && was.isNotEmpty && was != entry.target) {
        // (Written the new way first; what that cannot reach is made
        // again.)
        await renameEdited(file, entry, was, pathOf: (_) async => path);
        await redoTranslationsWith(
            bookFile: file,
            bookPath: path,
            source: entry.source,
            written: was,
            now: false);
      }
      await repairTranslatedNames(
          bookFile: file, bookPath: path, glossary: next);
    } catch (e) {
      AppLogger()
          .warning('Translations not set right', tag: 'Glossary', error: e);
    }
  }
  if (changed.isNotEmpty) {
    AppLogger().info('Glossary edit passed on to the series',
        tag: 'Glossary',
        metadata: {'book': bookFile, 'volumes': changed.length});
  }
  return changed;
}
