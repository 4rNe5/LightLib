// Work the reader started and waits for, as one ongoing notification
// each that Android 16 shows as a Live Update (the lock screen, a chip
// in the status bar, Samsung's Now Bar): the books downloading ("3/7 ·
// 45%"), and the books Claude translates in batches. The notification is
// drawn natively (android/.../LiveUpdates.kt): the plugin the app uses
// for its other notifications cannot ask for promotion.
//
// Not for work the app does on its own (the library's background
// translation, sync): Android keeps Live Updates for what the reader
// is following.

// Dart imports:
import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/download_manager.dart';
import 'package:openlib/services/platform_utils.dart';
import 'package:openlib/services/search_results.dart' show volumeOf;
import 'package:openlib/services/translation/batch_translation_service.dart';

/// What one Live Update says.
@immutable
class LiveUpdateContent {
  const LiveUpdateContent({
    required this.title,
    required this.text,
    required this.progress,
    required this.max,
    this.shortText,
  });

  final String title;
  final String text;
  final String? shortText;
  final int progress;
  final int max;
}

/// The downloads in one line: [done] of the books asked for since the
/// first of them started, how far the ones under way are.
@visibleForTesting
LiveUpdateContent? downloadsContent(
    AppLocalizations l10n, Iterable<DownloadTask> running, int done) {
  final going = running.toList();
  if (going.isEmpty) return null;
  final total = done + going.length;
  final percent =
      (((done + going.fold<double>(0, (s, t) => s + t.progress)) / total) *
              100)
          .floor()
          .clamp(0, 99);
  // One series (the titles say): its name, else the book or a count.
  final names = {for (final t in going) volumeOf(t.title).series.trim()};
  final String title;
  if (going.length == 1) {
    title = going.single.title;
  } else if (names.length == 1 && names.single.isNotEmpty) {
    title = names.single;
  } else {
    title = l10n.liveDownloadsTitle;
  }
  return LiveUpdateContent(
    title: title,
    text: l10n.liveDownloadsText(done, total, percent),
    shortText: '$percent%',
    progress: percent,
    max: 100,
  );
}

/// Claude's batches: books done of those queued, paragraphs translated.
@visibleForTesting
LiveUpdateContent? batchContent(
    AppLocalizations l10n, List<BatchJob> jobs) {
  final active = [
    for (final j in jobs)
      if (!j.stage.over) j
  ];
  if (active.isEmpty) return null;
  final over = jobs.where((j) => j.stage.over).length;
  final books = over + active.length;
  final total = jobs.fold<int>(0, (s, j) => s + j.total);
  final done = jobs.fold<int>(0, (s, j) => s + j.done);
  final percent = total == 0 ? 0 : (done * 100 ~/ total).clamp(0, 99);
  return LiveUpdateContent(
    title: active.length == 1 ? active.single.title : l10n.liveBatchTitle,
    text: l10n.liveBatchText(over, books, percent),
    shortText: total == 0 ? null : '$percent%',
    progress: done,
    max: total,
  );
}

class LiveUpdates {
  LiveUpdates._();

  static final LiveUpdates instance = LiveUpdates._();

  static const _channel = MethodChannel('lightlib/live_updates');
  static const _downloadsId = 0x4c4c01;
  static const _batchId = 0x4c4c02;

  bool get supported => !kIsWeb && PlatformUtils.isAndroid;

  /// Android 16 lets this app's notifications be Live Updates now: the
  /// downloads' own progress notifications step aside for this one.
  bool promoting = false;

  bool _started = false;
  AppLocalizations? _l10n;
  StreamSubscription<Map<String, DownloadTask>>? _downloads;

  /// Books finished since the downloads last went quiet.
  final Set<String> _doneIds = {};
  final Set<String> _seen = {};

  Future<void> start() async {
    if (!supported || _started) return;
    _started = true;
    try {
      promoting = await _channel.invokeMethod<bool>('canPromote') ?? false;
    } catch (_) {
      promoting = false;
    }
    _l10n = await _localizations();
    _downloads = DownloadManager().downloadsStream.listen(_onDownloads);
    BatchTranslationService.instance.addListener(_onBatches);
    _onBatches();
  }

  void dispose() {
    _downloads?.cancel();
    BatchTranslationService.instance.removeListener(_onBatches);
    _started = false;
  }

  DateTime _lastDownloadPost = DateTime.fromMillisecondsSinceEpoch(0);

  void _onDownloads(Map<String, DownloadTask> all) {
    final l10n = _l10n;
    if (l10n == null) return;
    final running = [
      for (final t in all.values)
        if (t.status != DownloadStatus.completed &&
            t.status != DownloadStatus.failed &&
            t.status != DownloadStatus.cancelled &&
            t.status != DownloadStatus.paused)
          t,
    ];
    for (final t in all.values) {
      if (t.status == DownloadStatus.completed && _seen.contains(t.id)) {
        _doneIds.add(t.id);
      }
    }
    _seen.addAll(running.map((t) => t.id));
    final content = downloadsContent(l10n, running, _doneIds.length);
    if (content == null) {
      _doneIds.clear();
      _seen.clear();
      unawaited(_cancel(_downloadsId));
      return;
    }
    // (Progress comes per network chunk: a post a second is plenty.)
    final now = DateTime.now();
    if (now.difference(_lastDownloadPost) < const Duration(seconds: 1)) {
      return;
    }
    _lastDownloadPost = now;
    unawaited(_show(_downloadsId, content, l10n.liveDownloadsChannel,
        'ic_stat_download'));
  }

  void _onBatches() {
    final l10n = _l10n;
    if (l10n == null) return;
    final content = batchContent(l10n, BatchTranslationService.instance.jobs);
    if (content == null) {
      unawaited(_cancel(_batchId));
      return;
    }
    unawaited(
        _show(_batchId, content, l10n.liveBatchChannel, 'ic_stat_translate'));
  }

  Future<void> _show(int id, LiveUpdateContent c, String channelName,
      String icon) async {
    try {
      await _channel.invokeMethod('show', {
        'id': id,
        'channelName': channelName,
        'title': c.title,
        'text': c.text,
        'shortText': c.shortText,
        'progress': c.progress,
        'max': c.max,
        'icon': icon,
      });
    } catch (_) {
      // No notification: the work goes on all the same.
    }
  }

  Future<void> _cancel(int id) async {
    try {
      await _channel.invokeMethod('cancel', {'id': id});
    } catch (_) {}
  }

  Future<AppLocalizations> _localizations() async {
    final saved = await MyLibraryDb.instance
        .getPreference('locale')
        .catchError((_) => null);
    final code = saved is String && saved.isNotEmpty
        ? saved
        : PlatformDispatcher.instance.locale.languageCode;
    final locale = AppLocalizations.supportedLocales.firstWhere(
        (l) => l.languageCode == code,
        orElse: () => const Locale('en'));
    return lookupAppLocalizations(locale);
  }
}
