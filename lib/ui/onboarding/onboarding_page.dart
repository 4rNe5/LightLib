// The first run: what the app is, where books go, the account (the
// library and keys other devices have come with it), what translates,
// notifications and updates, the theme. Anna's Archive's key stays in
// Settings; nothing here asks for money.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/main.dart' show MainScreen;
import 'package:openlib/services/database.dart';
import 'package:openlib/services/files.dart';
import 'package:openlib/services/sync/sync_service.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/gemini/gemini_settings.dart';
import 'package:openlib/state/state.dart';
import 'package:openlib/ui/components/gemini_engine_section.dart';
import 'package:openlib/ui/components/sync_section.dart';
import 'package:openlib/ui/settings_page.dart'
    show requestStoragePermission, scanAndImportBooks;
import 'package:openlib/ui/translation_settings_page.dart';

/// The pages, in order.
enum OnboardingStep { welcome, storage, account, engine, notify, theme }

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, @visibleForTesting this.storagePath});

  /// Where books go, instead of the platform's default (tests).
  final String? storagePath;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _storagePath = '';
  bool _enableAutoUpdate = true;
  bool _enableBetaUpdates = false;
  bool _enableNotifications = false;

  static const _steps = OnboardingStep.values;

  @override
  void initState() {
    super.initState();
    _loadDefaultStorage();
    _loadBetaUpdatesPref();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadBetaUpdatesPref() async {
    try {
      final value =
          await MyLibraryDb.instance.getPreference('includePrereleaseUpdates');
      if (mounted) setState(() => _enableBetaUpdates = value == 1);
    } catch (_) {
      // default false
    }
  }

  Future<void> _loadDefaultStorage() async {
    if (widget.storagePath != null) {
      _storagePath = widget.storagePath!;
      return;
    }
    try {
      final path = await getBookStorageDefaultDirectory;
      if (mounted) setState(() => _storagePath = path);
    } catch (_) {}
  }

  OnboardingStep get _step => _steps[_currentPage];

  void _go(int page) => _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );

  Future<void> _nextPage() async {
    if (_step == OnboardingStep.storage) {
      if (_storagePath.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text(AppLocalizations.of(context).selectStorageToContinue)));
        return;
      }
      // Saved now: signing in on the next page may bring books at once,
      // and they go where this says.
      unawaited(MyLibraryDb.instance
          .savePreference('bookStorageDirectory', _storagePath));
    }
    if (_currentPage < _steps.length - 1) {
      _go(_currentPage + 1);
    } else {
      await _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final db = MyLibraryDb.instance;
    await db.savePreference('onboardingCompleted', 1);
    await db.savePreference('bookStorageDirectory', _storagePath);
    await db.savePreference('enableAutoUpdate', _enableAutoUpdate ? 1 : 0);
    await db.savePreference(
        'includePrereleaseUpdates', _enableBetaUpdates ? 1 : 0);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  Future<void> _selectStorage() async {
    final pickedDirectory = await pickBookStorageDirectory();
    if (pickedDirectory == null) return;
    if (Platform.isAndroid) {
      await requestStoragePermission();
      if (!await canWriteDirectory(pickedDirectory)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(AppLocalizations.of(context).storageNotWritable)));
        }
        return;
      }
    }
    setState(() => _storagePath = pickedDirectory);
    final db = MyLibraryDb.instance;
    await db.savePreference('bookStorageDirectory', pickedDirectory);
    if (mounted) await scanAndImportBooks(_storagePath, db, ref);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentPage == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentPage > 0) _go(_currentPage - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  children: [
                    for (final step in _steps)
                      KeyedSubtree(
                        key: ValueKey('onboarding-${step.name}'),
                        child: _page(step),
                      ),
                  ],
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _page(OnboardingStep step) => switch (step) {
        OnboardingStep.welcome => _buildWelcomePage(),
        OnboardingStep.storage => _buildStoragePage(),
        OnboardingStep.account => _buildAccountPage(),
        OnboardingStep.engine => _buildEnginePage(),
        OnboardingStep.notify => _buildNotificationPage(),
        OnboardingStep.theme => _buildThemePage(),
      };

  Widget _buildBottomBar() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final last = _currentPage == _steps.length - 1;
    final next = _step == OnboardingStep.account && !(_signedIn ?? false)
        ? l10n.onboardingSkip
        : last
            ? l10n.getStarted
            : l10n.next;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 20, 16),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: _currentPage == 0
                ? null
                : TextButton(
                    key: const ValueKey('onboardingBack'),
                    onPressed: () => _go(_currentPage - 1),
                    child: Text(l10n.onboardingBack),
                  ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _steps.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _currentPage ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: i == _currentPage
                          ? scheme.secondary
                          : scheme.secondary.withValues(alpha: 0.2),
                    ),
                  ),
              ],
            ),
          ),
          FilledButton(
            key: const ValueKey('onboardingNext'),
            onPressed: _nextPage,
            child: Text(next),
          ),
        ],
      ),
    );
  }

  /// Whether the account is signed in (null until sync can tell).
  bool? _signedIn;

  /// One page: centred, scrolls when the text is large.
  Widget _frame({
    required IconData icon,
    required String title,
    String? body,
    required List<Widget> children,
    CrossAxisAlignment align = CrossAxisAlignment.center,
  }) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: align,
                children: [
                  Center(
                    child: Icon(icon,
                        size: 56, color: theme.colorScheme.secondary),
                  ),
                  const SizedBox(height: 18),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  if (body != null) ...[
                    const SizedBox(height: 10),
                    Text(body,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                  const SizedBox(height: 24),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget feature(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: theme.colorScheme.secondary),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
            ],
          ),
        );
    return _frame(
      icon: Icons.auto_stories_rounded,
      title: l10n.welcomeTitle,
      body: l10n.welcomeSubtitle,
      align: CrossAxisAlignment.stretch,
      children: [
        feature(Icons.translate_rounded, l10n.onboardingFeatureTranslate),
        feature(Icons.sync_rounded, l10n.onboardingFeatureSync),
        feature(Icons.collections_bookmark_rounded,
            l10n.onboardingFeatureSeries),
      ],
    );
  }

  Widget _buildStoragePage() {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _frame(
      icon: Icons.folder_open_rounded,
      title: l10n.whereToStoreBooks,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
              _storagePath.isEmpty ? l10n.noPathSelected : _storagePath,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          key: const ValueKey('onboardingPickFolder'),
          onPressed: _selectStorage,
          icon: const Icon(Icons.edit_rounded),
          label: Text(l10n.selectFolder),
        ),
        const SizedBox(height: 16),
        Text(l10n.storageScanNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildAccountPage() {
    final l10n = AppLocalizations.of(context);
    return _frame(
      icon: Icons.account_circle_rounded,
      title: l10n.onboardingAccountTitle,
      body: l10n.onboardingAccountBody,
      align: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _SignedInWatch(
              onChanged: (v) {
                if (v != _signedIn && mounted) setState(() => _signedIn = v);
              },
              child: const SyncSection(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnginePage() {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _frame(
      icon: Icons.translate_rounded,
      title: l10n.onboardingEngineTitle,
      body: l10n.onboardingEngineBody,
      align: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GeminiEngineSection(onEngineChanged: () {}),
          ),
        ),
        ListenableBuilder(
          listenable: Listenable.merge(
              [GeminiSettings.instance, ClaudeSettings.instance]),
          builder: (context, _) {
            final cloud = ClaudeSettings.instance.useClaude ||
                GeminiSettings.instance.useGemini;
            if (cloud) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l10n.onboardingEngineDeviceNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    key: const ValueKey('onboardingDeviceModel'),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const TranslationSettingsPage())),
                    child: Text(l10n.onboardingEngineDeviceGet),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildNotificationPage() {
    final l10n = AppLocalizations.of(context);
    final mobile = Platform.isAndroid || Platform.isIOS;
    return _frame(
      icon: Icons.notifications_active_rounded,
      title: l10n.onboardingNotifyTitle,
      align: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (mobile) ...[
                SwitchListTile(
                  key: const ValueKey('onboardingNotifications'),
                  title: Text(l10n.enableNotifications),
                  subtitle: Text(l10n.onboardingNotifyBody),
                  value: _enableNotifications,
                  onChanged: (val) async {
                    setState(() => _enableNotifications = val);
                    if (val) await Permission.notification.request();
                  },
                ),
                const Divider(height: 1),
              ],
              SwitchListTile(
                title: Text(l10n.enableAutoUpdates),
                subtitle: Text(l10n.autoUpdatesFdroidNote),
                value: _enableAutoUpdate,
                onChanged: (val) async {
                  setState(() => _enableAutoUpdate = val);
                  if (val && Platform.isAndroid) {
                    final status =
                        await Permission.requestInstallPackages.status;
                    if (!status.isGranted) {
                      await Permission.requestInstallPackages.request();
                    }
                  }
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(l10n.enableBetaUpdatesOnboarding),
                subtitle: Text(l10n.betaUpdatesNote),
                value: _enableBetaUpdates,
                onChanged: (val) async {
                  setState(() => _enableBetaUpdates = val);
                  await MyLibraryDb.instance
                      .savePreference('includePrereleaseUpdates', val ? 1 : 0);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThemePage() {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    void set(ThemeMode m) => ref.read(themeModeProvider.notifier).setTheme(m);
    return _frame(
      icon: Icons.palette_rounded,
      title: l10n.chooseTheme,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 14,
          children: [
            _ThemeCard(
                title: l10n.onboardingThemeSystem,
                icon: Icons.brightness_auto_rounded,
                selected: mode == ThemeMode.system,
                onTap: () => set(ThemeMode.system)),
            _ThemeCard(
                title: l10n.lightThemeShort,
                icon: Icons.light_mode_rounded,
                selected: mode == ThemeMode.light,
                onTap: () => set(ThemeMode.light)),
            _ThemeCard(
                title: l10n.darkThemeShort,
                icon: Icons.dark_mode_rounded,
                selected: mode == ThemeMode.dark,
                onTap: () => set(ThemeMode.dark)),
          ],
        ),
      ],
    );
  }
}

/// Tells [onChanged] whether sync is signed in, as it changes.
class _SignedInWatch extends StatefulWidget {
  const _SignedInWatch({required this.onChanged, required this.child});

  final ValueChanged<bool> onChanged;
  final Widget child;

  @override
  State<_SignedInWatch> createState() => _SignedInWatchState();
}

class _SignedInWatchState extends State<_SignedInWatch> {
  @override
  Widget build(BuildContext context) => widget.child;

  @override
  void initState() {
    super.initState();
    _syncListen();
  }

  void _syncListen() {
    final sync = SyncService.instance;
    void tell() {
      final v = sync.signedIn;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onChanged(v);
      });
    }

    sync.addListener(tell);
    _stop = () => sync.removeListener(tell);
    tell();
  }

  VoidCallback? _stop;

  @override
  void dispose() {
    _stop?.call();
    super.dispose();
  }
}

class _ThemeCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? scheme.secondary.withValues(alpha: 0.1) : null,
          border: Border.all(
            color: selected ? scheme.secondary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: selected ? scheme.secondary : null),
            const SizedBox(height: 8),
            Text(title,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}
