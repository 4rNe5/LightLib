// Choosing books for the e-ink reader's package (eink_package.dart) and
// making it: the same on the web (from the account, web_eink_export.dart)
// and on a phone (from its own library, eink_export_page.dart). Where
// the books come from and where the zip goes is the caller's.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/translation/translation_cache.dart';

/// A book that can go into the package.
class EinkChoice {
  const EinkChoice({
    required this.id,
    required this.title,
    this.author,
    this.sizeBytes,
    this.fraction,
    this.reading = false,
  });

  /// The caller's own key for it (an MD5 on the web, a book id here).
  final String id;
  final String title;
  final String? author;
  final int? sizeBytes;

  /// How far it was read (0..1), when known.
  final double? fraction;

  /// Started and not finished.
  final bool reading;
}

/// What became of a package that was made.
class EinkMade {
  const EinkMade(this.message, {this.missing = const [], this.share});

  /// Where it went, in words.
  final String message;

  /// Titles left out (their file could not be read).
  final List<String> missing;

  /// Sends it on (the share sheet), where the caller offers that.
  final Future<void> Function()? share;
}

typedef EinkPanelMake = Future<EinkMade> Function(
  List<EinkChoice> books, {
  required void Function(int done, int total) onProgress,
  String? translateTo,
  required String style,
});

class EinkExportPanel extends StatefulWidget {
  const EinkExportPanel({
    super.key,
    required this.books,
    required this.make,
    required this.hint,
    required this.translatedHint,
    this.blocked,
    this.counts,
    this.translateTo = 'ko',
    this.lightNovel = true,
    this.title,
    this.listHeight = 360,
  });

  /// The books to choose from; null while they are read.
  final List<EinkChoice>? books;

  /// Said instead of the list when there is nothing to choose (not signed
  /// in, no books).
  final String? blocked;

  final EinkPanelMake make;

  /// Paragraphs translated, by [EinkChoice.id].
  final Future<Map<String, int>> Function(String lang, String style)? counts;

  /// The language the reader translates into, and its style: a book with
  /// that set goes translated.
  final String translateTo;
  final bool lightNovel;

  final String? title;
  final String hint;
  final String translatedHint;

  /// The list's height at most (it scrolls within).
  final double listHeight;

  @override
  State<EinkExportPanel> createState() => _EinkExportPanelState();
}

class _EinkExportPanelState extends State<EinkExportPanel> {
  final Set<String> _chosen = {};
  final _filter = TextEditingController();
  (int, int)? _progress;
  EinkMade? _done;
  String? _error;
  bool _translated = true;
  bool _sharing = false;
  Map<String, int> _counts = const {};
  bool _countsAsked = false;

  String get _style =>
      TranslationCache.sharedModelId(lightNovel: widget.lightNovel);

  @override
  void initState() {
    super.initState();
    _filter.addListener(() => setState(() {}));
    _loadCounts();
  }

  @override
  void didUpdateWidget(EinkExportPanel old) {
    super.didUpdateWidget(old);
    if (old.translateTo != widget.translateTo ||
        old.lightNovel != widget.lightNovel ||
        (!_countsAsked && widget.books != null)) {
      _loadCounts();
    }
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  Future<void> _loadCounts() async {
    final counts = widget.counts;
    if (counts == null || widget.books == null) return;
    _countsAsked = true;
    try {
      final got = await counts(widget.translateTo, _style);
      if (mounted) setState(() => _counts = got);
    } catch (_) {
      // Without the counts the books still go, translated where they can.
    }
  }

  List<EinkChoice> get _books => widget.books ?? const [];

  /// The books the filter lets through.
  List<EinkChoice> get _shown {
    final q = _filter.text.trim().toLowerCase();
    if (q.isEmpty) return _books;
    return [
      for (final b in _books)
        if (b.title.toLowerCase().contains(q) ||
            (b.author?.toLowerCase().contains(q) ?? false))
          b,
    ];
  }

  Future<void> _make() async {
    final books = [
      for (final b in _books)
        if (_chosen.contains(b.id)) b,
    ];
    setState(() {
      _progress = (0, books.length);
      _done = null;
      _error = null;
    });
    try {
      final made = await widget.make(books,
          onProgress: (done, total) {
            if (mounted) setState(() => _progress = (done, total));
          },
          translateTo: _translated ? widget.translateTo : null,
          style: _style);
      if (mounted) setState(() => _done = made);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  Future<void> _share(Future<void> Function() share) async {
    setState(() => _sharing = true);
    try {
      await share();
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _choose(Iterable<EinkChoice> books) => setState(() => _chosen
    ..clear()
    ..addAll(books.map((b) => b.id)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final small =
        TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant);
    final books = _books;
    final shown = _shown;
    final busy = _progress != null;
    final chosen = books.where((b) => _chosen.contains(b.id));
    final size = chosen.fold<int>(0, (a, b) => a + (b.sizeBytes ?? 0));
    final count = chosen.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null) ...[
          Text(widget.title!, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
        ],
        Text(widget.hint, style: small),
        const SizedBox(height: 12),
        if (widget.blocked != null)
          Text(widget.blocked!)
        else if (widget.books == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
                child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2))),
          )
        else ...[
          if (books.length > 8) ...[
            TextField(
              key: const ValueKey('einkUsbFilter'),
              controller: _filter,
              enabled: !busy,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search, size: 20),
                hintText: l10n.einkUsbFilter,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const ValueKey('einkUsbReading'),
                onPressed: busy
                    ? null
                    : () => _choose(books.where((b) => b.reading)),
                child: Text(l10n.einkUsbReading),
              ),
              OutlinedButton(
                key: const ValueKey('einkUsbAll'),
                onPressed: busy ? null : () => _choose(shown),
                child: Text(l10n.einkUsbAll),
              ),
              TextButton(
                key: const ValueKey('einkUsbNone'),
                onPressed: busy ? null : () => setState(_chosen.clear),
                child: Text(l10n.einkUsbNone),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: widget.listHeight),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final b = shown[i];
                return CheckboxListTile(
                  key: ValueKey('einkUsbBook:${b.id}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _chosen.contains(b.id),
                  onChanged: busy
                      ? null
                      : (on) => setState(() => on == true
                          ? _chosen.add(b.id)
                          : _chosen.remove(b.id)),
                  title: Text(b.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [
                      if (b.author?.isNotEmpty ?? false) b.author!,
                      if (b.sizeBytes != null) formatEinkBytes(b.sizeBytes!),
                      if (b.fraction case final f? when f > 0)
                        '${(f * 100).round()}%',
                      if (_translated && (_counts[b.id] ?? 0) > 0)
                        l10n.einkUsbParagraphs(_counts[b.id]!),
                    ].join(' · '),
                    style: small,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          SwitchListTile(
            key: const ValueKey('einkUsbTranslated'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _translated,
            onChanged: busy ? null : (on) => setState(() => _translated = on),
            title: Text(l10n.einkUsbTranslated),
            subtitle: Text(widget.translatedHint, style: small),
          ),
          const SizedBox(height: 4),
          Text(l10n.einkUsbSelected(count, formatEinkBytes(size)),
              key: const ValueKey('einkUsbSelected')),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('einkUsbMake'),
            onPressed: busy || count == 0 ? null : _make,
            icon: const Icon(Icons.usb, size: 18),
            label: Text(l10n.einkUsbMake),
          ),
          if (_progress case (final done, final total)?) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(value: total == 0 ? null : done / total),
            const SizedBox(height: 4),
            Text(l10n.einkUsbMaking(done, total), style: small),
          ],
          if (_done case final done?) ...[
            const SizedBox(height: 10),
            Text(done.message, key: const ValueKey('einkUsbDone')),
            if (done.missing.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(l10n.einkUsbMissing(done.missing.join(', ')),
                  key: const ValueKey('einkUsbMissing'),
                  style: TextStyle(color: theme.colorScheme.error)),
            ],
            if (done.share case final share?) ...[
              const SizedBox(height: 6),
              OutlinedButton.icon(
                key: const ValueKey('einkUsbShare'),
                onPressed: _sharing ? null : () => _share(share),
                icon: const Icon(Icons.ios_share, size: 18),
                label: Text(l10n.einkUsbShare),
              ),
            ],
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(l10n.einkUsbFailed(_error!),
                style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ],
    );
  }
}

/// A size as people read it: KB under a megabyte, MB with one decimal
/// under 100, GB from 1,000 MB.
String formatEinkBytes(int bytes) {
  if (bytes <= 0) return '0 KB';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).clamp(1, 1023).round()} KB';
  }
  final mb = bytes / (1024 * 1024);
  if (mb >= 1000) return '${(mb / 1024).toStringAsFixed(1)} GB';
  return mb >= 100 || mb == mb.roundToDouble()
      ? '${mb.round()} MB'
      : '${mb.toStringAsFixed(1)} MB';
}
