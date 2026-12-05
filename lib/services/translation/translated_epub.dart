// A translated copy of an EPUB: each paragraph the translation cache has
// replaced by its translation (the original where there is none), the
// book marked as the target language and set in horizontal writing, so
// any reading app shows the translation.

// Dart imports:
import 'dart:io';
import 'dart:isolate';

// Package imports:
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/services/translation/translated_epub_build.dart';
import 'package:openlib/services/translation/translation_engine.dart';
import 'package:openlib/services/translation/translation_model_store.dart'
    show translationTargetLanguagePref;
import 'package:openlib/services/translation/translation_models.dart';

export 'package:openlib/services/translation/translated_epub_build.dart';

/// A saved translated copy of a library book.
class ExportedEpub {
  const ExportedEpub(this.file, this.translated, this.total);
  final File? file;
  final int translated;
  final int total;
}

/// Writes the translated copy of the library book [fileName] (titled
/// [title]) into the app's temporary folder, named after the book and the
/// language; [ExportedEpub.file] is null when nothing is translated yet or
/// the book cannot be read.
Future<ExportedEpub> exportTranslatedEpub(
    {required String fileName, required String title}) async {
  final db = MyLibraryDb.instance;
  final storage = (await db.getPreference('bookStorageDirectory')).toString();
  final language = languageForCode(await db
      .getPreference(translationTargetLanguagePref)
      .catchError((_) => null) as String?);
  final cache = await TranslationEngines.openCache(
      bookFileName: fileName, targetLanguage: language.code);
  final translations = cache.entries;
  final path = p.join(storage, fileName);
  final suffix = ' (${language.nativeName})';
  final result = await Isolate.run(() async => buildTranslatedEpub(
      await File(path).readAsBytes(), translations,
      languageCode: language.code, titleSuffix: suffix));
  if (result == null || result.translated == 0) {
    return ExportedEpub(null, result?.translated ?? 0, result?.total ?? 0);
  }
  final safe =
      '$title$suffix'.replaceAll(RegExp(r'[\\/:*?"<>|\n\r\t]'), '_').trim();
  final dir = Directory(
      p.join((await getTemporaryDirectory()).path, 'translated_books'));
  await dir.create(recursive: true);
  final file = File(p.join(dir.path, '${safe.isEmpty ? 'book' : safe}.epub'));
  await file.writeAsBytes(result.bytes, flush: true);
  return ExportedEpub(file, result.translated, result.total);
}
