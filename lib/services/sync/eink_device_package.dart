// The e-ink reader's package (eink_package.dart) made on a phone, from
// its own library: the books' files as they are in the book folder, the
// translations saved here, the covers and places this device keeps.
// Nothing is fetched - no account, no network - and the zip is written
// to a file a book at a time, never held whole in memory.

// Dart imports:
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

// Package imports:
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/services/sync/eink_package.dart';
import 'package:openlib/services/sync/library_sync_local.dart';
import 'package:openlib/services/sync/sync_engine.dart';
import 'package:openlib/services/translation/translation_cache.dart';

/// A book of this device's library that can go to the e-ink reader.
class EinkDeviceBook {
  const EinkDeviceBook(this.book, {this.sizeBytes, required this.reading});
  final LocalBook book;
  final int? sizeBytes;
  final BookReading reading;
}

/// The EPUB books here whose file is in the book folder, with their size
/// and how far each was read: the one read last first, then those read
/// before it, then the rest by title.
Future<List<EinkDeviceBook>> einkDeviceBooks({MyLibraryDb? database}) async {
  final db = database ?? MyLibraryDb.instance;
  final local = LibrarySyncLocal(database: db);
  final storage = (await db.getPreference('bookStorageDirectory')).toString();
  final out = <EinkDeviceBook>[];
  for (final b in await local.books()) {
    if (b.format != 'epub') continue;
    final file = File(p.join(storage, b.fileName));
    final int size;
    try {
      size = await file.length();
    } catch (_) {
      continue; // Not here (only on the account), or not readable.
    }
    out.add(EinkDeviceBook(b,
        sizeBytes: size, reading: await db.readingOf(b.fileName)));
  }
  int byTitle(EinkDeviceBook a, EinkDeviceBook b) =>
      a.book.title.toLowerCase().compareTo(b.book.title.toLowerCase());
  out.sort((a, b) => switch ((a.reading.readAt, b.reading.readAt)) {
        (final x?, final y?) => y.compareTo(x),
        (_?, null) => -1,
        (null, _?) => 1,
        _ => byTitle(a, b),
      });
  return out;
}

/// The translations [fileName] would go with: of [lang], the set of the
/// style asked for ([style]) or else the other, whichever has any.
Future<Map<String, String>> einkDeviceTranslations(
    String fileName, String lang, String style) async {
  final other = style == TranslationCache.sharedModelId(lightNovel: true)
      ? TranslationCache.sharedModelId(lightNovel: false)
      : TranslationCache.sharedModelId(lightNovel: true);
  for (final s in [style, other]) {
    final entries = await TranslationCache.peek(
        bookFileName: fileName, targetLanguage: lang, modelId: s);
    if (entries.isNotEmpty) return entries;
  }
  return const {};
}

/// Paragraphs translated here into [lang], by the book's id (the set
/// [einkPackageOnDevice] would use).
Future<Map<String, int>> einkDeviceTranslatedCounts(
    List<EinkDeviceBook> books, String lang, String style) async {
  final out = <String, int>{};
  for (final b in books) {
    final n = (await einkDeviceTranslations(b.book.fileName, lang, style))
        .length;
    if (n > 0) out[b.book.id] = n;
  }
  return out;
}

/// A package made here: where it is, and what went into it.
class EinkDevicePackage {
  const EinkDevicePackage(this.file, this.report, {required this.inDownloads});
  final File file;
  final EinkPackageReport report;

  /// Saved in the phone's Download folder (else in the app's own, to be
  /// shared from there).
  final bool inDownloads;
}

/// The Download folder of the phone's storage, where the zip is easy to
/// find over USB; null where there is none.
Future<Directory?> _downloads() async {
  if (!Platform.isAndroid) return getDownloadsDirectory();
  final app = await getExternalStorageDirectory();
  if (app == null) return null;
  // <storage>/Android/data/<package>/files → <storage>/Download
  final i = app.path.indexOf('${p.separator}Android${p.separator}');
  if (i < 0) return null;
  return Directory(p.join(app.path.substring(0, i), 'Download'));
}

/// Makes the package of [books] from this device: translated into
/// [translateTo] where translations are saved here ([style] preferred),
/// with each book's cover and place. Written to the phone's Download
/// folder, or the app's own when that cannot be written ([into] for
/// tests). [onProgress] hears each book (done of total).
Future<EinkDevicePackage> einkPackageOnDevice(
  List<LocalBook> books, {
  String? translateTo,
  String style = 'shared',
  void Function(int done, int total)? onProgress,
  DateTime? now,
  Directory? into,
  MyLibraryDb? database,
}) async {
  final db = database ?? MyLibraryDb.instance;
  final local = LibrarySyncLocal(database: db);
  final at = now ?? DateTime.now();
  final storage = (await db.getPreference('bookStorageDirectory')).toString();

  // Each book as the package names it: by the MD5 of its file (the
  // account's name for it too, so the reader keeps one book either way).
  final chosen = <RemoteBook>[];
  final byMd5 = <String, LocalBook>{};
  final progress = <String, RemoteProgress>{};
  for (final b in books) {
    if (b.format != 'epub') continue;
    final md5 = await local.md5Of(b);
    if (md5 == null || byMd5.containsKey(md5)) continue;
    byMd5[md5] = b;
    int? size;
    try {
      size = await File(p.join(storage, b.fileName)).length();
    } catch (_) {}
    chosen.add(RemoteBook(
      md5: md5,
      bookId: b.id,
      fileName: b.fileName,
      title: b.title,
      author: b.author,
      sizeBytes: size,
      hasFile: true,
    ));
    final row = await db.getBookRow(b.fileName);
    if (row != null && (row.position.isNotEmpty || row.completed)) {
      final reading = await db.readingOf(b.fileName);
      progress[md5] = RemoteProgress(
        md5: md5,
        position: row.position,
        completed: row.completed,
        // A place saved before the app kept when: the reader takes it only
        // for a book it has no place in.
        updatedAt: reading.readAt ??
            DateTime.fromMillisecondsSinceEpoch(1, isUtc: true),
        fraction: reading.fraction,
      );
    }
  }

  final name = einkPackageName(at);
  final targets = [
    if (into != null) into else ...[
      await _downloads(),
      await getExternalStorageDirectory().catchError((_) => null),
      await getTemporaryDirectory(),
    ],
  ].whereType<Directory>();
  Object? failed;
  for (final dir in targets) {
    final part = File(p.join(dir.path, '$name.part'));
    try {
      await dir.create(recursive: true);
      // Whether this folder takes a new file, before any book is read.
      await (await part.open(mode: FileMode.write)).close();
      final sink = part.openWrite();
      final out = _SinkOutput(sink);
      final EinkPackageReport report;
      try {
        report = await writeEinkPackage(
            out, chosen, progress, _DeviceSource(local, byMd5, translateTo, style),
            onProgress: onProgress, now: at);
        out.push();
        await sink.flush();
      } finally {
        await sink.close();
      }
      final file = await part.rename(p.join(dir.path, name));
      return EinkDevicePackage(file, report,
          inDownloads: into == null && p.basename(dir.path) == 'Download');
    } on FileSystemException catch (e) {
      // This folder cannot be written (an older Android's Download):
      // the next one.
      failed = e;
      await part.delete().catchError((_) => part);
    }
  }
  throw failed ?? StateError('no folder to write to');
}

class _DeviceSource implements EinkSource {
  _DeviceSource(this.local, this.byMd5, this.translateTo, this.style);
  final LibrarySyncLocal local;
  final Map<String, LocalBook> byMd5;
  final String? translateTo;
  final String style;

  @override
  Future<Uint8List?> file(RemoteBook book) async =>
      local.readBook(byMd5[book.md5]!).catchError((_) => null);

  @override
  Future<EinkTranslationSet?> translations(RemoteBook book) async {
    final lang = translateTo;
    if (lang == null) return null;
    final entries =
        await einkDeviceTranslations(byMd5[book.md5]!.fileName, lang, style);
    return entries.isEmpty ? null : EinkTranslationSet(lang, entries);
  }

  @override
  Future<Uint8List?> cover(RemoteBook book) async =>
      local.coverThumbnail(byMd5[book.md5]!).catchError((_) => null);
}

/// The zip written to a file as it is made: each part handed to the
/// sink, which writes it while the next book is read (no write holds
/// the thread frames are drawn on).
class _SinkOutput extends OutputStream {
  _SinkOutput(this._sink) : super(byteOrder: ByteOrder.littleEndian);

  final IOSink _sink;
  final _small = BytesBuilder();
  int _length = 0;

  @override
  int get length => _length;

  /// What the small writes gathered, to the sink.
  void push() {
    if (_small.isNotEmpty) _sink.add(_small.takeBytes());
  }

  @override
  void clear() => throw UnsupportedError('a file written as it goes');

  @override
  void flush() {}

  @override
  Uint8List subset(int start, [int? end]) =>
      throw UnsupportedError('a file written as it goes');

  @override
  void writeByte(int value) {
    _small.addByte(value & 0xff);
    _length++;
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    final n = length ?? bytes.length;
    if (n < 4096) {
      _small.add(n == bytes.length ? bytes : bytes.sublist(0, n));
    } else {
      push();
      // A copy: the encoder may use its buffer again.
      _sink.add(Uint8List.fromList(
          n == bytes.length ? bytes : bytes.sublist(0, n)));
    }
    _length += n;
  }

  @override
  void writeStream(InputStream stream) => writeBytes(stream.toUint8List());
}
