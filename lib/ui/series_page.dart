// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/library_organization.dart';
import 'package:openlib/services/translation/series_glossary.dart';
import 'package:openlib/services/translation/translation_readiness.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/adaptive.dart' show useTwoPanes;
import 'package:openlib/ui/book_navigation.dart';
import 'package:openlib/ui/components/glossary_sheet.dart';
import 'package:openlib/ui/components/library_tiles.dart';
import 'package:openlib/ui/components/motion.dart';
import 'package:openlib/ui/components/series_name_dialog.dart';

/// A series the reader made, as one thing: how far it was read and what
/// comes next, how much of it is translated, the volumes missing between
/// the ones here, its volumes in order, and what can be done to the
/// series as a whole (its glossary, a new name, undoing it).
class SeriesPage extends ConsumerStatefulWidget {
  const SeriesPage({
    super.key,
    required this.name,
    this.inPane = false,
    this.onClose,
    this.onRenamed,
    this.onOpenBook,
  });

  final String name;

  /// Shown in the pane beside the shelf (a wide screen): a close button
  /// instead of "back", and its volumes open in that pane.
  final bool inPane;

  /// The pane's close button, and what undoing the series does there.
  final VoidCallback? onClose;

  /// The series got a new name.
  final ValueChanged<String>? onRenamed;

  /// A volume tapped: shown in the pane ([inPane]), else its page.
  final ValueChanged<LibraryBook>? onOpenBook;

  static Route<void> route(String name) => MaterialPageRoute<void>(
        settings: RouteSettings(name: 'series:$name'),
        builder: (_) => SeriesPage(name: name),
      );

  @override
  ConsumerState<SeriesPage> createState() => _SeriesPageState();
}

class _SeriesPageState extends ConsumerState<SeriesPage> {
  late String _name = widget.name;

  LibrarySeries? _series(List<LibraryBook> books) {
    for (final s in librarySeries(books)) {
      if (s.name == _name) return s;
    }
    return null;
  }

  Future<void> _rename(LibrarySeries series, List<LibraryBook> all) async {
    final l10n = AppLocalizations.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => SeriesNameDialog(
        title: l10n.seriesRename,
        initial: series.name,
        existing: [
          for (final s in librarySeries(all))
            if (s.name != series.name) s.name,
        ],
      ),
    );
    final next = name?.trim() ?? '';
    if (next.isEmpty || next == series.name || !mounted) return;
    await dataBase.setSeries(series.volumes.map((b) => b.id), next);
    if (!mounted) return;
    setState(() => _name = next);
    widget.onRenamed?.call(next);
    ref.invalidate(libraryBooksProvider);
    unawaited(shareWithinSeries(
            [for (final b in series.volumes) b.book.getFileName()])
        .catchError((_) => 0));
  }

  Future<void> _dissolve(LibrarySeries series) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await dataBase.setSeries(series.volumes.map((b) => b.id), null);
    ref.invalidate(libraryBooksProvider);
    messenger.showSnackBar(SnackBar(
        content: Text(l10n.seriesUngrouped(series.volumes.length))));
    if (widget.inPane) {
      widget.onClose?.call();
    } else {
      navigator.maybePop();
    }
  }

  void _open(LibraryBook book) {
    if (widget.onOpenBook != null) {
      widget.onOpenBook!(book);
    } else {
      pushBookPage(Navigator.of(context), book.id);
    }
  }

  /// In the pane: a close button where a page has "back".
  Widget? get _leading => widget.inPane
      ? IconButton(
          key: const ValueKey('seriesPaneClose'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close_rounded),
          onPressed: widget.onClose,
        )
      : null;

  Future<void> _takeOut(LibraryBook book) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await dataBase.setSeries([book.id], null);
    ref.invalidate(libraryBooksProvider);
    messenger.showSnackBar(SnackBar(content: Text(l10n.seriesUngrouped(1))));
  }

  void _volumeMenu(LibraryBook book) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(book.title,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
            ListTile(
              key: const ValueKey('seriesVolumeTakeOut'),
              leading: const Icon(Icons.layers_clear_outlined),
              title: Text(l10n.seriesUngroup),
              onTap: () {
                Navigator.of(sheet).pop();
                _takeOut(book);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _glossary(LibrarySeries series) => showGlossarySheet(
        context,
        bookFile: series.volumes.first.book.getFileName(),
        series: [for (final v in series.volumes) v.book.getFileName()],
        seriesName: series.name,
      );

  bool _stepping = false;

  /// A page of its own on a screen that has room for the pane beside the
  /// shelf (a phone unfolded): the series steps into that pane, as a
  /// book's page does.
  void _stepIntoPane() {
    if (_stepping) return;
    _stepping = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _stepping = false;
      if (!mounted || !useTwoPanes(context)) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      ref.read(librarySeriesPaneProvider.notifier).state = _name;
      Navigator.of(context).removeRoute(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.inPane && useTwoPanes(context)) _stepIntoPane();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final all = ref.watch(libraryBooksProvider).valueOrNull ?? const [];
    final series = _series(all);
    if (series == null) {
      // Undone, or its last volumes taken out: nothing left to show.
      return Scaffold(
        backgroundColor: widget.inPane ? Colors.transparent : null,
        appBar: AppBar(
            leading: _leading,
            automaticallyImplyLeading: !widget.inPane,
            backgroundColor: widget.inPane ? Colors.transparent : null,
            title: Text(_name)),
        body: Center(child: Text(l10n.libraryNoMatches)),
      );
    }
    final next = series.next;
    final missing = series.missingVolumes;
    return Scaffold(
      key: ValueKey('seriesPage-${series.name}'),
      backgroundColor: widget.inPane ? Colors.transparent : null,
      appBar: AppBar(
        leading: _leading,
        automaticallyImplyLeading: !widget.inPane,
        backgroundColor: widget.inPane ? Colors.transparent : null,
        title: Text(series.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: ValueKey('seriesGlossary-${series.name}'),
            tooltip: l10n.glossaryTitle,
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => _glossary(series),
          ),
          PopupMenuButton<int>(
            key: const ValueKey('seriesMenu'),
            onSelected: (v) => v == 0 ? _rename(series, all) : _dissolve(series),
            itemBuilder: (_) => [
              PopupMenuItem(
                  key: const ValueKey('seriesRename'),
                  value: 0,
                  child: Text(l10n.seriesRename)),
              PopupMenuItem(
                  key: const ValueKey('seriesDissolve'),
                  value: 1,
                  child: Text(l10n.seriesDissolve)),
            ],
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    LibrarySeriesTile.progressLine(l10n, series),
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary),
                  ),
                  const SizedBox(height: 8),
                  ProgressBar(
                    value: series.volumes.isEmpty
                        ? 0
                        : series.finished / series.volumes.length,
                    height: 5,
                    color: scheme.primary,
                    trackColor: scheme.onSurface.withValues(alpha: 0.12),
                  ),
                  const SizedBox(height: 10),
                  ListenableBuilder(
                    listenable: TranslationReadiness.instance,
                    builder: (context, _) {
                      var done = 0, going = 0;
                      for (final v in series.volumes) {
                        final r = TranslationReadiness.instance
                            .of(v.book.getFileName());
                        if (r == null || r.done <= 0) continue;
                        r.complete ? done++ : going++;
                      }
                      return Row(
                        children: [
                          Icon(Icons.translate,
                              size: 16, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.seriesTranslationSummary(
                                  done, series.volumes.length, going),
                              key: const ValueKey('seriesTranslation'),
                              style: TextStyle(
                                  fontSize: 13,
                                  color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (missing.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.help_outline,
                            size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n.seriesMissing(missing.join(', ')),
                            key: const ValueKey('seriesMissing'),
                            style: TextStyle(
                                fontSize: 13,
                                color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (next != null) ...[
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      key: const ValueKey('seriesContinue'),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        l10n.seriesContinueWith(
                            volumeLabel(l10n, next.title,
                                    number: series.numberOf(next)) ??
                                next.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPressed: () {
                        _open(next);
                        openBookReader(context, ref, next);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverLayoutBuilder(builder: (context, constraints) {
              const spacing = 14.0;
              final width = constraints.crossAxisExtent;
              final columns =
                  width < 300 ? 2 : (width / 150).floor().clamp(3, 8);
              final tileWidth = (width - spacing * (columns - 1)) / columns;
              return SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: 18,
                  mainAxisExtent: tileWidth * 1.5 +
                      LibraryGridTile.captionHeightOf(context),
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final book = series.volumes[i];
                    return LibraryGridTile(
                      key: ValueKey('libraryBook-${book.id}'),
                      book: book,
                      volume: series.numberOf(book),
                      onTap: () => _open(book),
                      onLongPress: () => _volumeMenu(book),
                    );
                  },
                  childCount: series.volumes.length,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
