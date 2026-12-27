// Sync with the owner's Supabase project, for the app and the web build:
// Google sign-in, when runs happen (start, coming back to the app, opening
// and leaving a book, while reading, by hand), how far a run is (in the
// settings and as a notification) and what the last one did.

// Dart imports:
import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/epub_remote_cover.dart';
import 'package:openlib/services/local_book_import.dart' show md5FromBookId;
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/sync/eink_package.dart' as eink;
import 'package:openlib/services/sync/library_sync_local.dart';
import 'package:openlib/services/sync/network_retry.dart';
import 'package:openlib/services/sync/remote_library.dart';
import 'package:openlib/services/sync/supabase_remote.dart';
import 'package:openlib/services/sync/sync_engine.dart';
import 'package:openlib/services/sync/sync_notifier.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/gemini/gemini_settings.dart';
import 'package:openlib/services/translation/glossary_service.dart';
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/services/translation/translation_readiness.dart';
import 'package:openlib/web/google_id_sign_in.dart';

/// The owner's project (the publishable key is meant for apps; the tables
/// only answer the owner - supabase/migrations/).
class SyncConfig {
  /// The project's own address.
  static const projectUrl = 'https://ggagbhdqdrmomrednwfx.supabase.co';

  /// Set when the web app is built for a site that passes the project's
  /// requests on (`--dart-define=SYNC_RELAY=/sb`, tool/cloudflare_build.sh):
  /// the path on that site. A network that does not reach the project
  /// reaches the site.
  static const relayPath = String.fromEnvironment('SYNC_RELAY');
  static bool get viaRelay => kIsWeb && relayPath.isNotEmpty;

  /// Where the project is asked: itself, or the site's relay to it.
  static String get url =>
      viaRelay ? '${Uri.base.origin}$relayPath' : projectUrl;

  /// The Worker that keeps the books' files in Cloudflare R2
  /// (cloudflare/files.js); a site built with the relay is that Worker.
  static const filesHost = String.fromEnvironment('SYNC_FILES',
      defaultValue: 'https://lightlib.4rnne5.workers.dev');

  /// Where the books' files are asked for.
  static String get filesUrl =>
      '${viaRelay ? Uri.base.origin : filesHost}/files/v1';

  /// The Google client the project's Google sign-in is set up with (the
  /// web's button asks Google for a token for it).
  static const googleWebClientId =
      '1011269619781-gdg2gqm7f4a04qgn0a6a58mke5pjtrkn.apps.googleusercontent.com';
  static const publishableKey =
      'sb_publishable_7KVy0_UhuKc4YscNOk9XuA_UvUELu2P';

  /// Where the browser returns after Google sign-in on the phone
  /// (AndroidManifest.xml).
  static const androidRedirect = 'dev.arne5.lightlib://login-callback';

  /// Where the browser returns after Google sign-in on the web: the app's
  /// own address, which on a host that serves it under a path (GitHub
  /// Pages: /LightLib/) is not the host's first page. At a host's root it
  /// is the origin as before (the project lists it that way).
  static String webRedirect(Uri page) {
    var path = page.path;
    if (!path.endsWith('/')) {
      path = path.substring(0, path.lastIndexOf('/') + 1);
    }
    return path.isEmpty || path == '/' ? page.origin : '${page.origin}$path';
  }
}

/// Preference: sync on its own (1, the default) or only by hand (0).
const syncAutoPref = 'syncAuto';

/// What a run says on screen and in its notification.
String syncProgressText(AppLocalizations l10n, SyncProgress progress) {
  final step = switch (progress.stage) {
    SyncStage.checking => l10n.syncStageChecking,
    SyncStage.uploading =>
      l10n.syncStageUploading(progress.done, progress.total),
    SyncStage.downloading =>
      l10n.syncStageDownloading(progress.done, progress.total),
    SyncStage.translations =>
      l10n.syncStageTranslations(progress.done, progress.total),
  };
  final title = progress.title;
  return title == null || title.isEmpty ? step : '$step · $title';
}

String syncSummaryText(AppLocalizations l10n, SyncReport report) => [
      if (report.changedAnything)
        l10n.syncSummary(
          report.uploaded,
          report.downloaded,
          report.positionsSent,
          report.positionsReceived,
          report.translationsSent,
          report.translationsReceived,
          report.glossariesSent,
          report.glossariesReceived,
        )
      else if (report.errors.isEmpty)
        l10n.syncUpToDate,
      // Never "up to date" over something that did not get through.
      if (report.errors.isNotEmpty) l10n.syncUnfinished(report.errors.length),
    ].join(' · ');

/// Why a run did not end well: the connection in words, anything else as
/// it was said.
String syncFailureText(AppLocalizations l10n, SyncReport report) =>
    report.onlyNetworkFailed
        ? l10n.syncNetworkLost
        : l10n.syncFailed(report.errors.first);

/// The books a run could not open, named (the first few), or null.
String? syncUnreadableText(AppLocalizations l10n, SyncReport report) {
  final names = report.unreadable;
  if (names.isEmpty) return null;
  const shown = 3;
  final list =
      names.take(shown).join(', ') + (names.length > shown ? ', …' : '');
  return l10n.syncUnreadable(names.length, list);
}

class SyncService extends ChangeNotifier {
  SyncService._();
  static final SyncService instance = SyncService._();

  /// A service of a test's own (which overrides what it needs).
  @visibleForTesting
  SyncService.forTest();

  final AppLogger _logger = AppLogger();
  bool _ready = false;
  bool _auto = true;
  bool _keySync = true;
  bool _claudeKeySync = true;
  bool _running = false;
  bool _again = false;
  bool _againFull = false;
  DateTime? lastRun;
  SyncReport? lastReport;
  String? lastError;

  /// [lastError] is the connection's doing: another run is all it takes.
  bool lastFailedByNetwork = false;
  SyncProgress? _progress;
  Timer? _positionTimer;

  /// Runs again on its own after the connection failed one.
  Timer? _retryTimer;
  int _retries = 0;
  static const _retryAfter = [
    Duration(minutes: 1),
    Duration(minutes: 3),
    Duration(minutes: 10),
  ];
  StreamSubscription<AuthState>? _auth;
  final StreamController<SyncReport> _finished =
      StreamController<SyncReport>.broadcast();

  /// Called when a book came or went here, and after a run that changed
  /// something here (the library refreshes).
  VoidCallback? onLocalChanges;

  /// Counts runs that brought translations or glossaries (an open book
  /// shows them).
  final ValueNotifier<int> arrived = ValueNotifier(0);

  /// Notifications; tests swap it.
  @visibleForTesting
  SyncNotifier get notifier => _notifier ?? SyncNotifier.instance;
  set notifier(SyncNotifier value) => _notifier = value;
  SyncNotifier? _notifier;

  /// What [lastError] says on screen, or null.
  String? failureText(AppLocalizations l10n) => switch (lastError) {
        null => null,
        _ when lastFailedByNetwork => l10n.syncNetworkLost,
        final error => l10n.syncFailed(error),
      };

  bool get ready => _ready;
  bool get running => _running;
  bool get auto => _auto;

  /// The Gemini key is shared with the owner's other devices.
  bool get keySync => _keySync;
  bool get claudeKeySync => _claudeKeySync;

  /// Where the run under way is; null when none runs.
  SyncProgress? get progress => _running ? _progress : null;

  /// Each full run's report as it ends.
  Stream<SyncReport> get finished => _finished.stream;
  User? get user => _ready ? Supabase.instance.client.auth.currentUser : null;
  bool get signedIn => user != null;

  Future<void>? _initializing;

  /// Sets up the client and the hooks; safe to call more than once.
  Future<void> init() => _initializing ??= _init();

  Future<void> _init() async {
    try {
      await Supabase.initialize(
        url: SyncConfig.url,
        publishableKey: SyncConfig.publishableKey,
      );
      _ready = true;
    } catch (e) {
      lastError = '$e';
      _initializing = null;
      _logger.warning('Sync not available', tag: 'Sync', error: e);
      notifyListeners();
      return;
    }
    _auto = await MyLibraryDb.instance
            .getPreference(syncAutoPref)
            .catchError((_) => null) !=
        0;
    _keySync = await MyLibraryDb.instance
            .getPreference(syncGeminiKeyPref)
            .catchError((_) => null) !=
        0;
    MyLibraryDb.onPositionSaved = _onPositionSaved;
    TranslationCache.onChanged = _onTranslationsSaved;
    GlossaryService.onSaved = _onGlossarySaved;
    GeminiSettings.onKeyChanged = _onKeyChanged;
    _claudeKeySync = await MyLibraryDb.instance
            .getPreference(syncClaudeKeyPref)
            .catchError((_) => null) !=
        0;
    ClaudeSettings.onKeyChanged = _onClaudeKeyChanged;
    MyLibraryDb.onSeriesChanged = _onSeriesChanged;
    _auth = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      notifyListeners();
      if (state.event == AuthChangeEvent.signedIn) {
        // Just signed in: the first run, told about like one by hand.
        unawaited(syncNow(manual: true));
      }
    });
    notifyListeners();
    if (signedIn && _auto) unawaited(syncNow());
  }

  Future<void> signIn() async {
    notifier.askPermission();
    if (!_ready) await init();
    if (!_ready) return;
    if (SyncConfig.viaRelay) {
      // The usual way sends the browser to the project's address and
      // back; through a relay Google's token is taken on this page.
      try {
        final token = await GoogleIdSignIn.ask(SyncConfig.googleWebClientId);
        if (token == null) return;
        await Supabase.instance.client.auth.signInWithIdToken(
            provider: OAuthProvider.google,
            idToken: token.idToken,
            nonce: token.nonce);
        lastError = null;
      } catch (e) {
        lastError = '$e';
        lastFailedByNetwork = false;
        _logger.warning('Not signed in', tag: 'Sync', error: e);
      }
      notifyListeners();
      return;
    }
    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb
          ? SyncConfig.webRedirect(Uri.base)
          : SyncConfig.androidRedirect,
      authScreenLaunchMode:
          kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
    );
  }

  /// A one-time code that links the e-ink reader (eink/) to this account
  /// for ten minutes: the project's device-link function makes it for the
  /// account signed in here, owners only, and gives that device a session
  /// of its own when it is entered there.
  Future<({String code, DateTime expires})> deviceLinkCode() async {
    if (!signedIn) throw StateError('Not signed in');
    final answer = await Supabase.instance.client.functions
        .invoke('device-link', body: const {'action': 'issue'});
    final data = answer.data;
    if (data is! Map || data['code'] is! String) {
      throw StateError('No code (${answer.status})');
    }
    return (
      code: data['code'] as String,
      expires: DateTime.parse(data['expires_at'] as String).toLocal(),
    );
  }

  Future<void> signOut() async {
    if (!_ready) return;
    await Supabase.instance.client.auth.signOut();
    await RemoteLibraryStore.instance.clear();
    notifyListeners();
  }

  /// Shares the Gemini key with the owner's other devices, or keeps it
  /// here: turned off, the copy the project holds is removed.
  Future<void> setKeySync(bool on) async {
    _keySync = on;
    notifyListeners();
    final db = MyLibraryDb.instance;
    await db.savePreference(syncGeminiKeyPref, on ? 1 : 0).catchError((_) {});
    if (!signedIn) return;
    try {
      if (on) {
        await syncSettings();
      } else {
        await _remote().removeSetting(geminiKeySetting);
        await db.setSyncState('set:$geminiKeySetting', null);
        await db.setSyncState('setSent:$geminiKeySetting', null);
      }
    } catch (e) {
      _logger.warning('Key sharing not changed', tag: 'Sync', error: e);
    }
  }

  /// The same for the Claude key (and the workspace it is used in).
  Future<void> setClaudeKeySync(bool on) async {
    _claudeKeySync = on;
    notifyListeners();
    final db = MyLibraryDb.instance;
    await db.savePreference(syncClaudeKeyPref, on ? 1 : 0).catchError((_) {});
    if (!signedIn) return;
    try {
      if (on) {
        await syncSettings();
      } else {
        await _remote().removeSetting(claudeKeySetting);
        await db.setSyncState('set:$claudeKeySetting', null);
        await db.setSyncState('setSent:$claudeKeySetting', null);
      }
    } catch (e) {
      _logger.warning('Key sharing not changed', tag: 'Sync', error: e);
    }
  }

  SupabaseRemote _remote() => SupabaseRemote(Supabase.instance.client,
      apiKey: SyncConfig.publishableKey, filesUrl: SyncConfig.filesUrl);

  bool _moving = false;

  /// The books' files the project's own storage still holds, moved to R2
  /// one by one (the servers copy them; nothing passes through here).
  /// After each full run that went well: none are left once every device
  /// has the app that puts files in R2.
  Future<void> _moveFilesToR2() async {
    if (_moving || !signedIn) return;
    _moving = true;
    var moved = 0;
    final failed = <String>[];
    try {
      final remote = _remote();
      final names = await remote.filesLeftInProject();
      for (final name in names) {
        if (!signedIn) break;
        try {
          await remote.moveFile(name);
          moved++;
        } catch (e) {
          failed.add(name);
          _logger.warning('File not moved to R2',
              tag: 'Sync', metadata: {'file': name}, error: e);
        }
      }
      if (names.isNotEmpty) {
        _logger.info('Files moved to R2', tag: 'Sync', metadata: {
          'moved': moved,
          'failed': failed.length,
          'left': names.length - moved,
        });
      }
    } catch (e) {
      _logger.warning('Files not moved to R2', tag: 'Sync', error: e);
    } finally {
      _moving = false;
    }
  }

  SyncEngine _engine({void Function(SyncProgress progress)? onProgress}) =>
      SyncEngine(
        local: LibrarySyncLocal(),
        remote: _remote(),
        // The web keeps only the books opened there.
        onDemand: kIsWeb,
        onRemote: kIsWeb ? RemoteLibraryStore.instance.update : null,
        onProgress: onProgress,
        onLocalChange: () => onLocalChanges?.call(),
      );

  /// Only the shared settings (the engines' keys, the series), both ways.
  Future<void> syncSettings() async {
    if (!signedIn) return;
    try {
      final report = await _engine().runSettings();
      // (A series made on another device shows in the library.)
      if (report.settingsReceived > 0) onLocalChanges?.call();
      if (report.errors.isNotEmpty) {
        _logger.warning('Settings not synced',
            tag: 'Sync', metadata: {'error': report.errors.first});
      }
    } catch (e) {
      _logger.warning('Settings not synced', tag: 'Sync', error: e);
    }
  }

  /// Brings one book of the account's library here (the web, when it is
  /// opened), with what was read and translated; [onProgress] hears the
  /// file arrive. Throws when it cannot be fetched.
  Future<LocalBook?> fetchBook(RemoteBook book,
          {void Function(int received, int? total)? onProgress}) =>
      _engine().fetchBook(book, onProgress: onProgress);

  /// A zip of [books] for the e-ink reader without a network
  /// ([einkPackage]): their files - translated into [translateTo] where
  /// the account has translations - covers and places on the account. A
  /// book this side has already is read here, not fetched again, and its
  /// translations made here go too.
  Future<Uint8List> einkPackage(List<RemoteBook> books,
      {void Function(int done, int total)? onProgress,
      String? translateTo,
      String style = 'shared'}) async {
    if (!signedIn) throw StateError('Not signed in');
    final here = await _booksHereByMd5();
    final local = LibrarySyncLocal();
    return eink.einkPackage(_remote(), books,
        onProgress: onProgress,
        translateTo: translateTo,
        style: style,
        localFile: (b) async =>
            here[b.md5] == null ? null : local.readBook(here[b.md5]!),
        localTranslations: (b, lang, style) async => here[b.md5] == null
            ? null
            : TranslationCache.peek(
                bookFileName: here[b.md5]!.fileName,
                targetLanguage: lang,
                modelId: style));
  }

  /// This side's books by the MD5 already known of them (none is read to
  /// learn it).
  Future<Map<String, LocalBook>> _booksHereByMd5() async {
    final local = LibrarySyncLocal();
    try {
      final known = await local.state('md5:');
      return {
        for (final b in await local.books())
          if (md5FromBookId(b.id) ?? known['md5:${b.fileName}']
              case final md5?)
            md5: b,
      };
    } catch (_) {
      return const {};
    }
  }

  /// How many paragraphs the account has translated into [lang], by
  /// book's MD5 (the set [einkPackage] would use).
  Future<Map<String, int>> translatedCounts(String lang, String style) async {
    if (!signedIn) return const {};
    final index = await _remote().translationIndex();
    final out = <String, int>{};
    for (final t in index) {
      final set = eink.einkTranslationsFor(index, t.md5, lang, style);
      if (set != null) out[t.md5] = set.count;
    }
    return out;
  }

  /// The small cover the account keeps of the book [md5], or null.
  Future<Uint8List?> cover(String md5) async {
    if (!signedIn) return null;
    try {
      return await _remote().downloadCover(md5);
    } catch (_) {
      return null;
    }
  }

  /// A book's cover and details read out of its file on the account -
  /// only the parts of the file that hold them - for a library that has
  /// neither the file nor a small cover of it yet. Null when it cannot
  /// be read that way.
  Future<RemoteEpubCard?> cardFromFile(RemoteBook book) async {
    final size = book.sizeBytes;
    if (!signedIn || size == null || size <= 0) return null;
    try {
      final remote = _remote();
      return await readRemoteEpubCard(
          size,
          (start, end) =>
              remote.readBookRange(book.md5, book.format, start, end));
    } catch (e) {
      _logger.warning('Cover not read from the file',
          tag: 'Sync', metadata: {'book': book.fileName}, error: e);
      return null;
    }
  }

  /// Keeps what [cardFromFile] found for the owner's other devices: the
  /// small cover, and the details where the row had none.
  Future<void> putCard(RemoteBook book, Uint8List? jpeg,
      {String? publisher, String? description}) async {
    if (!signedIn) return;
    try {
      final remote = _remote();
      if (jpeg != null) await remote.uploadCover(book.md5, jpeg);
      if (book.description == null) {
        await remote.putDetails(book.md5,
            publisher: publisher, description: description ?? '');
      }
    } catch (e) {
      _logger.warning('Cover not kept', tag: 'Sync', error: e);
    }
  }

  /// Deletes a book from the library, on every device.
  Future<void> deleteBook(String md5) async {
    await _engine().deleteBook(md5);
    if (_auto) unawaited(syncNow());
  }

  /// Removes this browser's copy of a book the account keeps. False when
  /// it is not safely there yet.
  Future<bool> dropLocalCopy(String md5) => _engine().dropLocalCopy(md5);

  Future<void> setAuto(bool on) async {
    _auto = on;
    notifyListeners();
    await MyLibraryDb.instance
        .savePreference(syncAutoPref, on ? 1 : 0)
        .catchError((_) {});
  }

  /// The button: runs now, with a notification of how it ended.
  Future<SyncReport?> syncByHand() {
    notifier.askPermission();
    return syncNow(manual: true);
  }

  /// The reader's answer about the books a run held back: deleted on the
  /// account too, or fetched back here. Null while another run is under
  /// way (nothing was answered: ask again).
  Future<SyncReport?> answerHeld(HeldDeletes held) {
    if (_running) return Future.value();
    return syncNow(manual: true, held: held);
  }

  /// Runs now (or right after the run under way). [quick] leaves book
  /// files alone (the run while reading). A full run that moves books or
  /// translations shows its progress as a notification and says how it
  /// ended; [manual] says so even when nothing moved.
  Future<SyncReport?> syncNow(
      {bool quick = false,
      bool manual = false,
      HeldDeletes held = HeldDeletes.hold}) async {
    if (!signedIn) return null;
    if (_running) {
      _again = true;
      _againFull |= !quick;
      return null;
    }
    _running = true;
    _retryTimer?.cancel();
    _progress = const SyncProgress(SyncStage.checking);
    notifyListeners();
    final l10n = await _l10n();
    final title = l10n.syncNotifyTitle;
    var notified = false;
    SyncReport? report;
    try {
      report = await _engine(
        onProgress: (progress) {
          _progress = progress;
          notifyListeners();
          if (!quick && (progress.transfers || notified)) {
            notified = true;
            unawaited(notifier.progress(
              title: title,
              text: syncProgressText(l10n, progress),
              done: progress.done,
              total: progress.total,
            ));
          }
        },
      ).run(quick: quick, held: held);
      lastReport = report;
      lastRun = DateTime.now();
      lastError = report.errors.isEmpty ? null : report.errors.first;
      lastFailedByNetwork = report.onlyNetworkFailed;
      _logger.info('Synced', tag: 'Sync', metadata: {
        'report': '$report',
        'quick': quick,
        if (report.errors.isNotEmpty) 'errors': report.errors.take(5).toList(),
      });
      tryAgainLater(report.networkErrors > 0, quick: quick);
      if (report.changedHere || report.settingsReceived > 0) {
        onLocalChanges?.call();
      }
      if (report.translationsReceived > 0 || report.glossariesReceived > 0) {
        arrived.value++;
      }
      // The shelf's "how much is translated" counts what came too.
      if (report.translationsReceived > 0) {
        unawaited(TranslationReadiness.instance
            .recountAll()
            .catchError((Object _) {}));
      }
      if (!quick && report.errors.isEmpty) unawaited(_moveFilesToR2());
      if (!quick) {
        if (notified || manual || report.errors.isNotEmpty) {
          await notifier.finished(
            title: report.errors.isEmpty
                ? l10n.syncDoneTitle
                : syncFailureText(l10n, report),
            text: syncSummaryText(l10n, report),
          );
        }
        _finished.add(report);
      }
    } catch (e) {
      lastError = '$e';
      lastFailedByNetwork = isNetworkFailure(e);
      _logger.warning('Sync failed', tag: 'Sync', error: e);
      tryAgainLater(lastFailedByNetwork, quick: quick);
      if (!quick && (notified || manual)) {
        await notifier.finished(
            title: l10n.syncNotifyTitle, text: failureText(l10n)!);
      }
    } finally {
      _running = false;
      _progress = null;
      notifyListeners();
    }
    if (_again) {
      final full = _againFull;
      _again = false;
      _againFull = false;
      unawaited(syncNow(quick: !full));
    }
    return report;
  }

  /// After a run the connection failed: once more in a minute, then
  /// later, then left to the next start, return or tap.
  @visibleForTesting
  void tryAgainLater(bool failed, {required bool quick}) {
    if (!failed) {
      _retries = 0;
      return;
    }
    if (!_auto || _retries >= _retryAfter.length) return;
    _retryTimer?.cancel();
    _retryTimer = Timer(
        _retryAfter[_retries++], () => unawaited(syncNow(quick: quick)));
  }

  /// A book being opened: its position, translations and glossary from
  /// the other devices first (and this device's changes out). Runs next
  /// to a full run if one is under way.
  Future<void> syncBook(String fileName) async {
    if (!signedIn) return;
    try {
      final report = await _engine().runBook(fileName);
      if (report == null) return;
      _logger.info('Synced the book',
          tag: 'Sync', metadata: {'book': fileName, 'report': '$report'});
      if (report.translationsReceived > 0 || report.glossariesReceived > 0) {
        arrived.value++;
      }
    } catch (e) {
      _logger.warning('Book not synced', tag: 'Sync', error: e);
    }
  }

  /// The reader closed: send what was read and translated.
  void readerClosed() {
    if (_auto) unawaited(syncNow(quick: true));
  }

  /// Back in the app.
  void resumed() {
    _retries = 0;
    if (_auto) unawaited(syncNow());
  }

  Future<AppLocalizations> _l10n() async {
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

  /// While reading: positions, translations and glossaries go out 20 s
  /// after the last page turn.
  void _onPositionSaved(String fileName) {
    if (!_auto || !signedIn) return;
    _positionTimer?.cancel();
    _positionTimer = Timer(
        const Duration(seconds: 20), () => unawaited(syncNow(quick: true)));
  }

  void _onTranslationsSaved(String path) {
    unawaited(MyLibraryDb.instance
        .setSyncState('trdirty:${p.normalize(path)}',
            '${DateTime.now().microsecondsSinceEpoch}')
        .catchError((_) {}));
  }

  /// The key was typed or removed here: stamped, and sent on.
  void _onKeyChanged() {
    unawaited(() async {
      await MyLibraryDb.instance
          .setSyncState('set:$geminiKeySetting',
              '${DateTime.now().millisecondsSinceEpoch}')
          .catchError((_) {});
      if (_keySync) await syncSettings();
    }());
  }

  /// The Claude key was typed or removed here: stamped, and sent on.
  void _onClaudeKeyChanged() {
    unawaited(() async {
      await MyLibraryDb.instance
          .setSyncState('set:$claudeKeySetting',
              '${DateTime.now().millisecondsSinceEpoch}')
          .catchError((_) {});
      if (_claudeKeySync) await syncSettings();
    }());
  }

  /// The reader made or changed a series here (the books are marked in
  /// the database): the other devices are told.
  void _onSeriesChanged() {
    if (!_auto || !signedIn) return;
    unawaited(syncSettings().catchError((_) {}));
  }

  void _onGlossarySaved(String bookFile) {
    unawaited(MyLibraryDb.instance
        .setSyncState(
            'gls:$bookFile', '${DateTime.now().millisecondsSinceEpoch}')
        .catchError((_) {}));
  }

  @override
  void dispose() {
    _auth?.cancel();
    _positionTimer?.cancel();
    _retryTimer?.cancel();
    _finished.close();
    arrived.dispose();
    super.dispose();
  }
}
