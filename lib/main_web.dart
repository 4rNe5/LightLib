// The web build's entry point (flutter build web -t lib/main_web.dart):
// the library (this browser's books and the account's), the reader,
// translation by Gemini or Claude and sync. The phone app's other parts (search and
// downloads, the model on the device, widgets, updates) are not part of
// it.
//
// The first frame does not wait for anything: the library's frame shows
// while the database opens and the account answers (web/index.html shows
// the app's name until that frame).

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/database.dart';
import 'package:openlib/services/sync/sync_service.dart';
import 'package:openlib/services/translation/batch_translation_service.dart';
import 'package:openlib/services/translation/book_translation_service.dart';
import 'package:openlib/services/translation/translation_models.dart';
import 'package:openlib/ui/themes.dart';
import 'package:openlib/web/web_database.dart';
import 'package:openlib/web/web_library_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The settings and library database: sqlite (WebAssembly) in IndexedDB,
  // tried once before the app's calls go to it (web_database.dart).
  MyLibraryDb.ready = prepareWebDatabase();
  // Right-click belongs to the library's own menus.
  unawaited(BrowserContextMenu.disableContextMenu());
  runApp(const ProviderScope(child: LightLibWebApp()));
  unawaited(_afterFirstFrame());
}

Future<void> _afterFirstFrame() async {
  // Also finishes a Google sign-in this page was sent back from.
  unawaited(SyncService.instance.init());
  TranslationStyle.lightNovel = await MyLibraryDb.instance
          .getPreference(translationLightNovelStylePref)
          .catchError((_) => null) !=
      0;
  // "Translate this book to the end", while the tab is open (a book
  // chosen before the page was closed goes on).
  unawaited(BookTranslationService.instance.start());
  unawaited(BatchTranslationService.instance.start());
}

class LightLibWebApp extends StatefulWidget {
  const LightLibWebApp({super.key});

  @override
  State<LightLibWebApp> createState() => _LightLibWebAppState();
}

class _LightLibWebAppState extends State<LightLibWebApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    webDatabaseProblem.addListener(_showProblem);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showProblem());
  }

  @override
  void dispose() {
    webDatabaseProblem.removeListener(_showProblem);
    super.dispose();
  }

  /// What became of this browser's database, at the top until dismissed.
  void _showProblem() {
    final m = _messenger.currentState;
    final text = webDatabaseProblem.value;
    if (m == null) return;
    m.clearMaterialBanners();
    if (text == null) return;
    m.showMaterialBanner(MaterialBanner(
      key: const ValueKey('webDatabaseProblem'),
      content: SelectableText(text),
      leading: const Icon(Icons.storage_outlined),
      actions: [
        TextButton(
          onPressed: () => m.hideCurrentMaterialBanner(),
          child: Text(MaterialLocalizations.of(m.context).closeButtonLabel),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        scaffoldMessengerKey: _messenger,
        title: 'LightLib',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const WebLibraryPage(),
      );
}
