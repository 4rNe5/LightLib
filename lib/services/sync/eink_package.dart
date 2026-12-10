// Books for the e-ink reader (eink/) when it has no network: one zip of
// the books chosen - their files, small covers, and where each was read
// last - which the reader takes from its storage, copied there over
// USB. One way only: what is read on the reader stays there. The web
// makes it from the account (a book the browser has is not fetched
// again: [AccountEinkSource]); a phone from its own library, with no
// network at all (eink_device_package.dart).
//
// A book with translations goes as its translated copy
// (translated_epub_build.dart: each paragraph replaced where there is a
// translation, the original where there is none) under the same name, so
// the reader keeps it as the same book; a later package brings the copy
// with more translated.
//
//   lightlib-eink-YYYYMMDD.zip
//     LightLib/library.json        what is in it (see [einkLibraryJson])
//     LightLib/books/<md5>.epub
//     LightLib/covers/<md5>.jpg    when the account has a cover

// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:archive/archive.dart';

// Project imports:
import 'package:openlib/services/heavy_work.dart';
import 'package:openlib/services/sync/sync_engine.dart';
import 'package:openlib/services/translation/translated_epub_build.dart';

/// The translations a book would go with: of language [lang], the set of
/// the style asked for ([style], `shared` or `shared+plain`) or else the
/// other, whichever has any; null for none.
RemoteTranslations? einkTranslationsFor(
    List<RemoteTranslations> index, String md5, String lang, String style) {
  RemoteTranslations? best;
  for (final t in index) {
    if (t.md5 != md5 || t.lang != lang || t.count == 0) continue;
    if (best == null ||
        (t.style == style && best.style != style) ||
        (t.style == best.style && t.count > best.count)) {
      best = t;
    }
  }
  return best;
}

/// What became of a book's translations in the package.
class EinkTranslated {
  const EinkTranslated(this.lang, this.translated, this.total);
  final String lang;

  /// Paragraphs replaced, of those with text.
  final int translated;
  final int total;

  Map<String, Object?> toJson() =>
      {'lang': lang, 'paragraphs': translated, 'of': total};
}

/// The version of library.json; the reader refuses a newer one.
const einkPackageVersion = 1;

/// The folder the package unpacks to, and the reader looks for.
const einkPackageFolder = 'LightLib';

/// What the zip is called when saved: the reader finds it by this start.
String einkPackageName(DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  final d = now.toLocal();
  return 'lightlib-eink-${d.year}${two(d.month)}${two(d.day)}'
      '-${two(d.hour)}${two(d.minute)}.zip';
}

/// library.json: each book with its place on the account, as the phone
/// keeps it ("foliate:" and a CFI), and when it was read there.
Map<String, Object?> einkLibraryJson(
  List<RemoteBook> books,
  Map<String, RemoteProgress> progress,
  Set<String> withCover,
  DateTime now, {
  Map<String, EinkTranslated> translated = const {},
  Map<String, int> sizes = const {},
}) =>
    {
      'format': 'lightlib-eink',
      'version': einkPackageVersion,
      'exported_at': now.toUtc().toIso8601String(),
      'books': [
        for (final b in books)
          {
            'md5': b.md5,
            'title': b.title,
            'author': b.author,
            'file': 'books/${b.md5}.epub',
            'cover': withCover.contains(b.md5) ? 'covers/${b.md5}.jpg' : null,
            'size': sizes[b.md5] ?? b.sizeBytes,
            if (translated[b.md5] case final t?) 'translated': t.toJson(),
            'added_at': b.addedAt?.toUtc().toIso8601String(),
            if (progress[b.md5] case final p?) ...{
              'position': p.position,
              'fraction': p.fraction,
              'completed': p.completed,
              'read_at': p.updatedAt.toUtc().toIso8601String(),
            },
          },
      ],
    };

/// Where a package's books come from: the account (the web, by default)
/// or this device's library ([einkPackageOnDevice] in
/// eink_device_package.dart). Null from [file] leaves the book out.
abstract class EinkSource {
  /// The book's file, as it is.
  Future<Uint8List?> file(RemoteBook book);

  /// The translations it would go with, or null for the original.
  Future<EinkTranslationSet?> translations(RemoteBook book);

  /// A small JPEG of its cover, or null.
  Future<Uint8List?> cover(RemoteBook book);
}

/// A book's translations into [lang], by [TranslationCache.keyFor] of the
/// source text.
class EinkTranslationSet {
  const EinkTranslationSet(this.lang, this.entries);
  final String lang;
  final Map<String, String> entries;
}

/// What went into a package.
class EinkPackageReport {
  const EinkPackageReport(this.books, this.translated, this.missing);

  /// Books in it.
  final int books;

  /// Of those, the ones that went translated.
  final Map<String, EinkTranslated> translated;

  /// Titles of the books left out: their file could not be read.
  final List<String> missing;
}

/// Writes the package of [books] (EPUB only) from [source] into [out],
/// one book at a time: a book's file is held only while it is written.
/// [onProgress] hears each book as it comes (done of total). Files are
/// stored as they are (an EPUB is a zip already), so making it costs no
/// more than reading them.
Future<EinkPackageReport> writeEinkPackage(
  OutputStream out,
  List<RemoteBook> books,
  Map<String, RemoteProgress> progress,
  EinkSource source, {
  void Function(int done, int total)? onProgress,
  DateTime? now,
}) async {
  final at = now ?? DateTime.now();
  final epubs = [
    for (final b in books)
      if (b.format.toLowerCase() == 'epub') b,
  ];
  final zip = ZipEncoder()..startEncode(out);
  void add(String name, List<int> bytes) =>
      zip.add(ArchiveFile.bytes('$einkPackageFolder/$name', bytes)
        ..compression = CompressionType.none);
  final withCover = <String>{};
  final translated = <String, EinkTranslated>{};
  final sizes = <String, int>{};
  final included = <RemoteBook>[];
  final missing = <String>[];
  for (var i = 0; i < epubs.length; i++) {
    onProgress?.call(i, epubs.length);
    final b = epubs[i];
    var bytes = await source.file(b);
    if (bytes == null) {
      missing.add(b.title.isEmpty ? b.fileName : b.title);
      continue;
    }
    final set = await source.translations(b);
    if (set != null && set.entries.isNotEmpty) {
      final copy = await _translatedCopy(bytes, set.entries, set.lang);
      if (copy != null && copy.translated > 0) {
        bytes = copy.bytes;
        translated[b.md5] =
            EinkTranslated(set.lang, copy.translated, copy.total);
      }
    }
    sizes[b.md5] = bytes.length;
    add('books/${b.md5}.epub', bytes);
    final cover = await source.cover(b);
    if (cover != null && cover.isNotEmpty) {
      add('covers/${b.md5}.jpg', cover);
      withCover.add(b.md5);
    }
    included.add(b);
  }
  onProgress?.call(epubs.length, epubs.length);
  final json = const JsonEncoder.withIndent(' ').convert(einkLibraryJson(
      included, progress, withCover, at,
      translated: translated, sizes: sizes));
  zip.add(ArchiveFile.bytes('$einkPackageFolder/library.json', utf8.encode(json)));
  zip.endEncode();
  return EinkPackageReport(included.length, translated, missing);
}

/// [bytes] translated, off the thread frames are drawn on (a function of
/// its own: what goes to the isolate is these three, not the zip's sink).
Future<TranslatedEpub?> _translatedCopy(
        Uint8List bytes, Map<String, String> entries, String lang) =>
    runHeavy(() => buildTranslatedEpub(bytes, entries, languageCode: lang));

/// The package from the account, as the web makes it: a book's file from
/// [localFile] when the browser has it (no need to fetch it again), else
/// fetched; translations from the account, with what [localTranslations]
/// has here besides.
class AccountEinkSource implements EinkSource {
  AccountEinkSource(this.remote, this.index,
      {this.translateTo,
      this.style = 'shared',
      this.localFile,
      this.localTranslations});

  final SyncRemote remote;
  final List<RemoteTranslations> index;
  final String? translateTo;
  final String style;
  final Future<Uint8List?> Function(RemoteBook book)? localFile;
  final Future<Map<String, String>?> Function(
      RemoteBook book, String lang, String style)? localTranslations;

  /// Books read from here, not fetched (tests).
  final fromHere = <String>[];

  @override
  Future<Uint8List?> file(RemoteBook book) async {
    final here = await localFile?.call(book).catchError((_) => null);
    if (here != null && here.isNotEmpty) {
      fromHere.add(book.md5);
      return here;
    }
    return remote.downloadBook(book.md5, 'epub');
  }

  @override
  Future<EinkTranslationSet?> translations(RemoteBook book) async {
    final lang = translateTo;
    if (lang == null) return null;
    final set = einkTranslationsFor(index, book.md5, lang, style);
    final entries = <String, String>{
      if (set != null)
        ...await remote.translationEntries(book.md5, set.lang, set.style),
    };
    final here = await localTranslations
        ?.call(book, lang, set?.style ?? style)
        .catchError((_) => null);
    // What was translated here and not sent yet; where both have a
    // paragraph, this side's stands, as sync has it.
    if (here != null) entries.addAll(here);
    return entries.isEmpty ? null : EinkTranslationSet(lang, entries);
  }

  @override
  Future<Uint8List?> cover(RemoteBook book) async =>
      book.hasCover ? remote.downloadCover(book.md5) : null;
}

/// The zip of [books] (EPUB only) from [remote], in memory (the web saves
/// it as a download). With [translateTo] (a language code) a book with
/// translations goes translated ([style] preferred, see
/// [einkTranslationsFor]). [localFile] / [localTranslations]: what the
/// browser has already (see [AccountEinkSource]).
Future<Uint8List> einkPackage(
  SyncRemote remote,
  List<RemoteBook> books, {
  void Function(int done, int total)? onProgress,
  DateTime? now,
  String? translateTo,
  String style = 'shared',
  Future<Uint8List?> Function(RemoteBook book)? localFile,
  Future<Map<String, String>?> Function(
          RemoteBook book, String lang, String style)?
      localTranslations,
}) async {
  final progress = {
    for (final p in await remote.progress()) p.md5: p,
  };
  final index = translateTo == null
      ? const <RemoteTranslations>[]
      : await remote.translationIndex();
  final out = OutputMemoryStream();
  await writeEinkPackage(
      out,
      books,
      progress,
      AccountEinkSource(remote, index,
          translateTo: translateTo,
          style: style,
          localFile: localFile,
          localTranslations: localTranslations),
      onProgress: onProgress,
      now: now);
  return out.getBytes();
}
