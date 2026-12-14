// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/main.dart' show MainScreen;
import 'package:openlib/services/app_release.dart';
import 'package:openlib/services/instance_manager.dart';
import 'package:openlib/services/search_manager.dart';
import 'package:openlib/services/update_checker.dart';

/// Shown once after an app upgrade (not on first install): what's
/// new, plus a tab that offers re-syncing the stored mirror list
/// with the shipped defaults and re-enabling all search providers.
///
/// The features tab prefers the GitHub release description of the
/// running version (rendered as markdown, matching what the release
/// page shows) and falls back to short built-in notes offline.
class WhatsNewPage extends ConsumerStatefulWidget {
  const WhatsNewPage({super.key, required this.fromVersion, required this.toVersion});

  /// Version the user upgraded from ('' when unknown).
  final String fromVersion;

  /// Version now running.
  final String toVersion;

  @override
  ConsumerState<WhatsNewPage> createState() => _WhatsNewPageState();
}

class _WhatsNewPageState extends ConsumerState<WhatsNewPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);

  bool _instancesUpdated = false;
  List<String> _changes = const [];
  bool _updating = false;

  /// GitHub release description of the running version; null until
  /// fetched, '' when unavailable (offline, rate-limited) - the UI
  /// then shows the built-in notes instead.
  String? _releaseNotes;

  @override
  void initState() {
    super.initState();
    _loadReleaseNotes();
  }

  /// Everything released since the build the user had (from the app's
  /// GitHub releases), else the running release's description.
  Future<void> _loadReleaseNotes() async {
    final checker = UpdateCheckerService();
    final to = AppBuild.tryParse(widget.toVersion);
    var notes = await checker.fetchChangeLog(
        after: AppBuild.tryParse(widget.fromVersion), upTo: to, limit: 12);
    if (notes.isEmpty) notes = await checker.fetchReleaseNotes() ?? '';
    if (mounted) {
      setState(() => _releaseNotes = notes);
    }
  }

  Future<void> _updateInstances() async {
    setState(() => _updating = true);
    try {
      final result = await InstanceManager().refresh();
      // Upgraders get every search provider back on: a stale saved
      // toggle list must not silently hide a new release's sources.
      await SearchManager().enableAllProviders();
      if (mounted) {
        setState(() {
          _instancesUpdated = true;
          _changes = result.changes;
        });
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  void _continue() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.upgrade_rounded,
                          size: 34, color: theme.colorScheme.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.whatsNewTitle(
                              AppBuild.tryParse(widget.toVersion)?.label ??
                                  widget.toVersion),
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.whatsNewIntro,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              labelColor: theme.colorScheme.secondary,
              indicatorColor: theme.colorScheme.secondary,
              tabs: [
                Tab(text: l10n.whatsNewTabFeatures),
                Tab(text: l10n.whatsNewTabSources),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _FeaturesTab(
                    releaseNotes: _releaseNotes ?? '',
                    highlights: showsMajorHighlights(
                        widget.fromVersion, widget.toVersion),
                  ),
                  _SourcesTab(
                    updated: _instancesUpdated,
                    updating: _updating,
                    changes: _changes,
                    onUpdate: _updateInstances,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                onPressed: _continue,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(l10n.whatsNewContinue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether the 3.0 highlights lead the notes: an upgrade from before 3.
@visibleForTesting
bool showsMajorHighlights(String fromVersion, String toVersion) {
  final to = AppBuild.tryParse(toVersion);
  final from = AppBuild.tryParse(fromVersion);
  return to != null && to.major >= 3 && (from == null || from.major < 3);
}

class _FeaturesTab extends ConsumerWidget {
  const _FeaturesTab({required this.releaseNotes, required this.highlights});

  /// What was released since the build the reader had, '' when it could
  /// not be fetched (offline, rate-limited).
  final String releaseNotes;

  /// The 3.0 highlights go first (an upgrade from before 3, or no notes
  /// to show).
  final bool highlights;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final heading =
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold);
    final showHighlights = highlights || releaseNotes.isEmpty;

    final notes = [
      (Icons.collections_bookmark_rounded, l10n.whatsNew3Library),
      (Icons.translate_rounded, l10n.whatsNew3Readiness),
      (Icons.auto_fix_high_rounded, l10n.whatsNew3Engines),
      (Icons.menu_book_rounded, l10n.whatsNew3Reader),
      (Icons.widgets_rounded, l10n.whatsNew3Widgets),
      (Icons.notifications_active_rounded, l10n.whatsNew3Live),
      (Icons.devices_fold_rounded, l10n.whatsNew3Layout),
    ];

    return ListView(
      key: const ValueKey('whatsNewFeatures'),
      padding: const EdgeInsets.all(20),
      children: [
        if (showHighlights) ...[
          Text(l10n.whatsNewHighlights, style: heading),
          const SizedBox(height: 12),
          for (final (icon, text) in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 22, color: theme.colorScheme.secondary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text, style: muted)),
                ],
              ),
            ),
        ],
        if (releaseNotes.isNotEmpty) ...[
          if (showHighlights) ...[
            const SizedBox(height: 8),
            Text(l10n.whatsNewReleaseNotes, style: heading),
            const SizedBox(height: 8),
          ],
          // The release descriptions, as the release page shows them.
          MarkdownBody(
            data: releaseNotes,
            styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
              h2: heading,
              h3: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
              p: muted,
              listBullet: muted,
              a: TextStyle(color: theme.colorScheme.secondary),
            ),
          ),
        ],
      ],
    );
  }
}

class _SourcesTab extends ConsumerWidget {
  const _SourcesTab({
    required this.updated,
    required this.updating,
    required this.changes,
    required this.onUpdate,
  });

  final bool updated;
  final bool updating;
  final List<String> changes;
  final Future<void> Function() onUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(l10n.whatsNewProvidersHint,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        if (updated) ...[
          Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: Colors.green.shade600, size: 20),
              const SizedBox(width: 8),
              Text(l10n.whatsNewInstancesUpdated,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          if (changes.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final change in changes)
              Padding(
                padding: const EdgeInsets.only(left: 28, bottom: 4),
                child: Text(change,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ),
          ],
        ] else
          FilledButton.tonalIcon(
            onPressed: updating ? null : () => onUpdate(),
            icon: updating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
            label: Text(l10n.whatsNewUpdateInstances),
          ),
      ],
    );
  }
}
