// Books for the e-ink reader (eink/) when it has no network: the web
// makes one zip of the books chosen - their files, small covers, and
// where each was read last on the account - and the reader takes it
// from its storage, copied there over USB. One way only: what is read
// on the reader stays there.
//
// A book with translations on the account goes as its translated copy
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

/// The zip of [books] (EPUB only) from [remote]. [onProgress] hears each
/// book as it comes (done of total). Books already compressed are stored
/// as they are, so making it costs no more than fetching them. With
/// [translateTo] (a language code) a book with translations in it goes
/// translated ([style] preferred, see [einkTranslationsFor]).
Future<Uint8List> einkPackage(
  SyncRemote remote,
  List<RemoteBook> books, {
  void Function(int done, int total)? onProgress,
  DateTime? now,
  String? translateTo,
  String style = 'shared',
}) async {
  final at = now ?? DateTime.now();
  final epubs = [
    for (final b in books)
      if (b.format.toLowerCase() == 'epub') b,
  ];
  final progress = {
    for (final p in await remote.progress()) p.md5: p,
  };
  final index = translateTo == null
      ? const <RemoteTranslations>[]
      : await remote.translationIndex();
  final archive = Archive();
  final withCover = <String>{};
  final translated = <String, EinkTranslated>{};
  final sizes = <String, int>{};
  for (var i = 0; i < epubs.length; i++) {
    onProgress?.call(i, epubs.length);
    final b = epubs[i];
    var bytes = await remote.downloadBook(b.md5, 'epub');
    final set = translateTo == null
        ? null
        : einkTranslationsFor(index, b.md5, translateTo, style);
    if (set != null) {
      final entries =
          await remote.translationEntries(b.md5, set.lang, set.style);
      final original = bytes;
      final copy = await runHeavy(() => buildTranslatedEpub(original, entries,
          languageCode: set.lang));
      if (copy != null && copy.translated > 0) {
        bytes = copy.bytes;
        translated[b.md5] =
            EinkTranslated(set.lang, copy.translated, copy.total);
      }
    }
    sizes[b.md5] = bytes.length;
    archive.add(ArchiveFile.bytes('$einkPackageFolder/books/${b.md5}.epub', bytes)
      ..compression = CompressionType.none);
    final cover = b.hasCover ? await remote.downloadCover(b.md5) : null;
    if (cover != null && cover.isNotEmpty) {
      archive.add(
          ArchiveFile.bytes('$einkPackageFolder/covers/${b.md5}.jpg', cover)
            ..compression = CompressionType.none);
      withCover.add(b.md5);
    }
  }
  onProgress?.call(epubs.length, epubs.length);
  final json = const JsonEncoder.withIndent(' ')
      .convert(einkLibraryJson(epubs, progress, withCover, at,
          translated: translated, sizes: sizes));
  archive.add(ArchiveFile.bytes(
      '$einkPackageFolder/library.json', utf8.encode(json)));
  return ZipEncoder().encodeBytes(archive);
}
