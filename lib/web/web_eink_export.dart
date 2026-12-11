// Web settings: books for the e-ink reader without a network (eink/),
// as one zip to copy over USB (lib/services/sync/eink_package.dart),
// from the account's library; a book the browser has already is read
// here, not fetched again. The choosing is EinkExportPanel, as on a phone.

// Dart imports:
import 'dart:async';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/sync/eink_package.dart';
import 'package:openlib/services/sync/remote_library.dart';
import 'package:openlib/services/sync/sync_engine.dart';
import 'package:openlib/services/sync/sync_service.dart';
import 'package:openlib/web/browser.dart';
import 'package:openlib/ui/components/eink_export_panel.dart';

typedef EinkMake = Future<Uint8List> Function(List<RemoteBook> books,
    {void Function(int done, int total)? onProgress,
    String? translateTo,
    String style});

class WebEinkExport extends StatefulWidget {
  const WebEinkExport({
    super.key,
    this.library,
    this.signedIn,
    this.make,
    this.save,
    this.now,
    this.translateTo = 'ko',
    this.lightNovel = true,
    this.counts,
  });

  /// The language the reader translates into, and its style: a book
  /// with that set on the account goes translated.
  final String translateTo;
  final bool lightNovel;

  /// Paragraphs translated, by MD5 (tests); the account's by default.
  final Future<Map<String, int>> Function(String lang, String style)? counts;

  /// Tests pass their own; the account's list (as the last sync left it) by default.
  final RemoteLibrary? library;
  final bool? signedIn;
  final EinkMake? make;
  final void Function(String name, Uint8List bytes)? save;
  final DateTime Function()? now;

  @override
  State<WebEinkExport> createState() => _WebEinkExportState();
}

class _WebEinkExportState extends State<WebEinkExport> {
  RemoteLibrary get _library =>
      widget.library ?? RemoteLibraryStore.instance.library;
  bool get _signedIn => widget.signedIn ?? SyncService.instance.signedIn;

  @override
  void initState() {
    super.initState();
    if (widget.library == null) {
      RemoteLibraryStore.instance.addListener(_changed);
      unawaited(RemoteLibraryStore.instance.load());
    }
  }

  @override
  void dispose() {
    if (widget.library == null) {
      RemoteLibraryStore.instance.removeListener(_changed);
    }
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  List<RemoteBook> get _books => [
        for (final b in _library.books)
          if (b.hasFile && !b.deleted && b.format.toLowerCase() == 'epub') b,
      ];

  EinkChoice _choice(RemoteBook b) {
    final p = _library.progress[b.md5];
    return EinkChoice(
      id: b.md5,
      title: b.title.isEmpty ? b.fileName : b.title,
      author: b.author,
      sizeBytes: b.sizeBytes,
      fraction: p?.fraction,
      reading: p != null && !p.completed && (p.fraction ?? 0) > 0,
    );
  }

  Future<EinkMade> _make(List<EinkChoice> chosen,
      {required void Function(int done, int total) onProgress,
      String? translateTo,
      required String style}) async {
    final ids = {for (final c in chosen) c.id};
    final books = [
      for (final b in _books)
        if (ids.contains(b.md5)) b,
    ];
    final make = widget.make ?? SyncService.instance.einkPackage;
    final bytes = await make(books,
        onProgress: onProgress, translateTo: translateTo, style: style);
    final name = einkPackageName((widget.now ?? DateTime.now)());
    (widget.save ?? (n, b) => Browser.save(n, b, 'application/zip'))(
        name, bytes);
    if (!mounted) return EinkMade(name);
    return EinkMade(AppLocalizations.of(context).einkUsbDone(name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final books = _books;
    return EinkExportPanel(
      title: l10n.einkUsbTitle,
      hint: l10n.einkUsbHint,
      translatedHint: l10n.einkUsbTranslatedHint,
      blocked: !_signedIn
          ? l10n.einkUsbSignIn
          : books.isEmpty
              ? l10n.einkUsbEmpty
              : null,
      books: [for (final b in books) _choice(b)],
      counts: _signedIn
          ? (lang, style) => (widget.counts ??
              SyncService.instance.translatedCounts)(lang, style)
          : null,
      translateTo: widget.translateTo,
      lightNovel: widget.lightNovel,
      make: _make,
    );
  }
}
