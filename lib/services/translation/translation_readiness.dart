// How much of each library book is translated, for the shelf to show
// before a book is opened ("72%", "translated"): counted once from the
// book and its saved translations, then kept up to date by whoever
// translates (the library's translator, the reader as it closes, sync).

// Dart imports:
import 'dart:async';
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/services/translation/translation_engine.dart';
import 'package:openlib/services/translation/translation_model_store.dart'
    show translationTargetLanguagePref;
import 'package:openlib/services/translation/translation_models.dart';

/// Preference: `{file: [done, total]}` as JSON.
const translationReadinessPref = 'translationReadiness';

/// A book's paragraphs translated, of those it has to translate.
@immutable
class Readiness {
  const Readiness(this.done, this.total);

  final int done;
  final int total;

  double get fraction => total <= 0 ? 0 : (done / total).clamp(0.0, 1.0);

  /// Every paragraph has its translation (a few left over count as done:
  /// what an engine would not translate stays as written).
  bool get complete => total > 0 && done >= total * 0.995;

  /// Shown on the shelf as a whole percent, never 100 before it is.
  int get percent => complete ? 100 : (fraction * 100).floor().clamp(0, 99);
}

class TranslationReadiness extends ChangeNotifier {
  TranslationReadiness._();

  static final TranslationReadiness instance = TranslationReadiness._();

  final Map<String, Readiness> _books = {};
  bool _loaded = false;
  Future<void>? _loading;
  Timer? _saveTimer;
  bool _debug = false;

  /// For tests: what it starts from, and nothing read or written.
  @visibleForTesting
  void debugSet(Map<String, Readiness> books) {
    _books
      ..clear()
      ..addAll(books);
    _loaded = true;
    _loading = Future.value();
    _debug = true;
    notifyListeners();
  }

  /// What is known of [fileName]; null when it was never counted.
  Readiness? of(String fileName) => _books[fileName];

  Future<void> load() => _loading ??= () async {
        try {
          final raw = await MyLibraryDb.instance
              .getPreference(translationReadinessPref);
          if (raw is String && raw.isNotEmpty) {
            final map = jsonDecode(raw);
            if (map is Map) {
              for (final MapEntry(:key, :value) in map.entries) {
                if (value is List && value.length == 2) {
                  _books['$key'] = Readiness(
                      (value[0] as num).toInt(), (value[1] as num).toInt());
                }
              }
            }
          }
        } catch (_) {
          // Not saved yet, or unreadable: counted again.
        }
        _loaded = true;
        notifyListeners();
      }();

  /// The translator counted [fileName]: [done] of [total].
  void note(String fileName, int done, int total) {
    if (total <= 0) return;
    final next = Readiness(done.clamp(0, total), total);
    final was = _books[fileName];
    if (was != null && was.done == next.done && was.total == next.total) {
      return;
    }
    _books[fileName] = next;
    notifyListeners();
    _saveSoon();
  }

  /// [fileName] left the library, or its translations were deleted.
  void forget(String fileName) {
    if (_books.remove(fileName) == null) return;
    notifyListeners();
    _saveSoon();
  }

  /// [fileName]'s saved translations changed outside the library's
  /// translator (the reader closed it, sync brought some): counted again
  /// from what is saved, against the total known for it.
  Future<void> recount(String fileName) async {
    await load();
    final known = _books[fileName];
    if (known == null) return;
    try {
      final cache = await TranslationEngines.openCache(
          bookFileName: fileName, targetLanguage: await _target());
      note(fileName, cache.length - cache.toRedo, known.total);
    } catch (_) {
      // Unreadable: it keeps what it showed.
    }
  }

  bool _recounting = false;

  /// Every book counted before, counted again from what is saved (sync
  /// brought translations made elsewhere).
  Future<void> recountAll() async {
    if (_recounting) return;
    _recounting = true;
    try {
      await load();
      for (final file in List.of(_books.keys)) {
        await recount(file);
      }
    } finally {
      _recounting = false;
    }
  }

  /// Books in [paths] (file name → path) never counted: their paragraphs
  /// read once, one book at a time, off the UI thread.
  Future<void> countMissing(Map<String, String> paths,
      Future<List<String?>> Function(String path) paragraphsOf) async {
    if (_debug) return;
    await load();
    final target = await _target();
    for (final MapEntry(key: file, value: path) in paths.entries) {
      if (_books.containsKey(file)) continue;
      try {
        final texts = await paragraphsOf(path);
        final unique = <String>{
          for (final t in texts)
            if (t != null) t
        };
        if (unique.isEmpty) continue;
        final cache = await TranslationEngines.openCache(
            bookFileName: file, targetLanguage: target);
        var done = 0;
        for (final t in unique) {
          if (cache.lookup(t) != null) done++;
        }
        note(file, done, unique.length);
      } catch (_) {
        // A book that cannot be read shows nothing.
      }
    }
  }

  bool get loaded => _loaded;

  Future<String> _target() async {
    final code = await MyLibraryDb.instance
        .getPreference(translationTargetLanguagePref)
        .catchError((_) => null);
    return languageForCode(code is String ? code : null).code;
  }

  void _saveSoon() {
    if (_debug) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () {
      final json = jsonEncode({
        for (final MapEntry(:key, :value) in _books.entries)
          key: [value.done, value.total]
      });
      unawaited(MyLibraryDb.instance
          .savePreference(translationReadinessPref, json)
          .catchError((_) {}));
    });
  }
}
