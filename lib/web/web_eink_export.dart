// Web settings: books for the e-ink reader without a network (eink/),
// as one zip to copy over USB (lib/services/sync/eink_package.dart).
// The books are chosen here; those being read are one tap away.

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
import 'package:openlib/services/translation/translation_cache.dart';
import 'package:openlib/web/browser.dart';
import 'package:openlib/web/web_library.dart' show formatBytes;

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
  final Set<String> _chosen = {};
  (int, int)? _progress;
  String? _done;
  String? _error;
  bool _translated = true;
  Map<String, int> _counts = const {};

  String get _style =>
      TranslationCache.sharedModelId(lightNovel: widget.lightNovel);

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
    _loadCounts();
  }

  @override
  void didUpdateWidget(WebEinkExport old) {
    super.didUpdateWidget(old);
    if (old.translateTo != widget.translateTo ||
        old.lightNovel != widget.lightNovel) {
      _loadCounts();
    }
  }

  Future<void> _loadCounts() async {
    if (!_signedIn) return;
    try {
      final counts = await (widget.counts ??
          SyncService.instance.translatedCounts)(widget.translateTo, _style);
      if (mounted) setState(() => _counts = counts);
    } catch (_) {
      // Without the counts the books still go, translated where they can.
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

  bool _reading(RemoteBook b) {
    final p = _library.progress[b.md5];
    return p != null && !p.completed && (p.fraction ?? 0) > 0;
  }

  Future<void> _make() async {
    final books = [
      for (final b in _books)
        if (_chosen.contains(b.md5)) b,
    ];
    setState(() {
      _progress = (0, books.length);
      _done = null;
      _error = null;
    });
    try {
      final make = widget.make ?? SyncService.instance.einkPackage;
      final bytes = await make(books,
          onProgress: (done, total) {
            if (mounted) setState(() => _progress = (done, total));
          },
          translateTo: _translated ? widget.translateTo : null,
          style: _style);
      final name = einkPackageName((widget.now ?? DateTime.now)());
      (widget.save ?? (n, b) => Browser.save(n, b, 'application/zip'))(
          name, bytes);
      if (mounted) setState(() => _done = name);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final small =
        TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant);
    final books = _books;
    final busy = _progress != null;
    final size = books
        .where((b) => _chosen.contains(b.md5))
        .fold<int>(0, (a, b) => a + (b.sizeBytes ?? 0));
    final count = books.where((b) => _chosen.contains(b.md5)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.webEinkTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(l10n.webEinkHint, style: small),
        const SizedBox(height: 12),
        if (!_signedIn)
          Text(l10n.webEinkSignIn)
        else if (books.isEmpty)
          Text(l10n.webEinkEmpty)
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const ValueKey('webEinkReading'),
                onPressed: busy
                    ? null
                    : () => setState(() {
                          _chosen
                            ..clear()
                            ..addAll([
                              for (final b in books)
                                if (_reading(b)) b.md5,
                            ]);
                        }),
                child: Text(l10n.webEinkReading),
              ),
              OutlinedButton(
                key: const ValueKey('webEinkAll'),
                onPressed: busy
                    ? null
                    : () => setState(() => _chosen
                      ..clear()
                      ..addAll(books.map((b) => b.md5))),
                child: Text(l10n.webEinkAll),
              ),
              TextButton(
                key: const ValueKey('webEinkNone'),
                onPressed: busy ? null : () => setState(_chosen.clear),
                child: Text(l10n.webEinkNone),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final b in books)
                  CheckboxListTile(
                    key: ValueKey('webEinkBook:${b.md5}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _chosen.contains(b.md5),
                    onChanged: busy
                        ? null
                        : (on) => setState(() => on == true
                            ? _chosen.add(b.md5)
                            : _chosen.remove(b.md5)),
                    title: Text(b.title.isEmpty ? b.fileName : b.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      [
                        if (b.author?.isNotEmpty ?? false) b.author!,
                        if (b.sizeBytes != null) formatBytes(b.sizeBytes!),
                        if (_library.progress[b.md5]?.fraction
                            case final f?)
                          '${(f * 100).round()}%',
                        if (_translated && (_counts[b.md5] ?? 0) > 0)
                          l10n.webEinkParagraphs(_counts[b.md5]!),
                      ].join(' · '),
                      style: small,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            key: const ValueKey('webEinkTranslated'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _translated,
            onChanged: busy ? null : (on) => setState(() => _translated = on),
            title: Text(l10n.webEinkTranslated),
            subtitle: Text(l10n.webEinkTranslatedHint, style: small),
          ),
          const SizedBox(height: 4),
          Text(l10n.webEinkSelected(count, formatBytes(size)),
              key: const ValueKey('webEinkSelected')),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('webEinkMake'),
            onPressed: busy || count == 0 ? null : _make,
            icon: const Icon(Icons.usb, size: 18),
            label: Text(l10n.webEinkMake),
          ),
          if (_progress case (final done, final total)?) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
                value: total == 0 ? null : done / total),
            const SizedBox(height: 4),
            Text(l10n.webEinkMaking(done, total), style: small),
          ],
          if (_done != null) ...[
            const SizedBox(height: 10),
            Text(l10n.webEinkDone(_done!), key: const ValueKey('webEinkDone')),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(l10n.webEinkFailed(_error!),
                style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ],
    );
  }
}
