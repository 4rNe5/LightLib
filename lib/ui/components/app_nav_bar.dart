// The app's tab bar. On a phone, a floating, frosted pill at the bottom:
// the selected tab widens into a filled capsule that slides between tabs;
// its icon pops and its label slides in. On a wide screen (an unfolded
// phone, a tablet, a phone on its side), the same pill stood on end in
// the lower right corner, with the same capsule behind the selected icon. Motion follows the system's
// reduce-motion setting.

// Dart imports:
import 'dart:ui' as ui;

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const height = 64.0;

  /// The selected tab's share of the bar's width; the rest split it.
  static const _selectedShare = 0.36;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.secondary;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final slide =
        reduce ? Duration.zero : const Duration(milliseconds: 460);
    // No overshoot: everything stays inside the bar.
    const curve = Curves.easeOutCubic;
    final barColor = dark
        ? const Color(0xFF1B1B1D).withValues(alpha: 0.86)
        : Colors.white.withValues(alpha: 0.88);
    final idleColor = dark ? const Color(0xFFB9B9BE) : const Color(0xFF5E5E66);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.45 : 0.07),
              blurRadius: 18,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(height / 2),
                border: Border.all(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              padding: const EdgeInsets.all(6),
              child: LayoutBuilder(builder: (context, constraints) {
                final width = constraints.maxWidth;
                final n = items.length;
                final wide = width * _selectedShare;
                final narrow = n > 1 ? (width - wide) / (n - 1) : width;
                double left(int i) =>
                    i <= selectedIndex ? i * narrow : wide + (i - 1) * narrow;
                return Stack(
                  children: [
                    // The capsule under the selected tab.
                    _LiquidIndicator(
                      duration: slide,
                      left: left(selectedIndex),
                      width: wide,
                      child: DecoratedBox(
                        key: const ValueKey('navIndicator'),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(height / 2),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            // Deepening toward the end keeps the white
                            // label readable on a light accent.
                            colors: [
                              Color.lerp(accent, Colors.white, 0.06)!,
                              Color.lerp(accent, Colors.black, 0.18)!,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.22),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                    for (var i = 0; i < n; i++)
                      AnimatedPositioned(
                        duration: slide,
                        curve: curve,
                        left: left(i),
                        top: 0,
                        bottom: 0,
                        width: i == selectedIndex ? wide : narrow,
                        child: _NavButton(
                          key: ValueKey('navTab-$i'),
                          item: items[i],
                          selected: i == selectedIndex,
                          idleColor: idleColor,
                          reduceMotion: reduce,
                          onTap: () {
                            if (i == selectedIndex) return;
                            HapticFeedback.selectionClick();
                            onSelected(i);
                          },
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// The capsule's move: its leading edge sets off first and its trailing
/// edge follows, so it stretches toward the new tab and settles there.
/// Both edges only travel between the old and the new place, never past.
/// [vertical]: the same down a column ([left] and [width] are then the
/// top and the height).
class _LiquidIndicator extends StatefulWidget {
  const _LiquidIndicator({
    required this.left,
    required this.width,
    required this.duration,
    required this.child,
    this.vertical = false,
  });

  final double left;
  final double width;
  final Duration duration;
  final Widget child;
  final bool vertical;

  @override
  State<_LiquidIndicator> createState() => _LiquidIndicatorState();
}

class _LiquidIndicatorState extends State<_LiquidIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration, value: 1);
  late double _fromLeft = widget.left;
  late double _fromRight = widget.left + widget.width;

  static const _lead = Interval(0, 0.72, curve: Curves.easeOutCubic);
  static const _trail = Interval(0.22, 1, curve: Curves.easeInOutCubic);

  (double, double) _edges() => _edgesFor(widget);

  @override
  void didUpdateWidget(_LiquidIndicator old) {
    super.didUpdateWidget(old);
    _controller.duration = widget.duration;
    if (old.left != widget.left || old.width != widget.width) {
      // From wherever it is now, mid-move included.
      final now = _edgesFor(old);
      _fromLeft = now.$1;
      _fromRight = now.$2;
      if (widget.duration == Duration.zero) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  (double, double) _edgesFor(_LiquidIndicator target) {
    final t = _controller.value;
    final rightward = target.left >= _fromLeft;
    final l = rightward ? _trail.transform(t) : _lead.transform(t);
    final r = rightward ? _lead.transform(t) : _trail.transform(t);
    return (
      _fromLeft + (target.left - _fromLeft) * l,
      _fromRight + (target.left + target.width - _fromRight) * r,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final (l, r) = _edges();
        return widget.vertical
            ? Positioned(
                top: l, left: 0, right: 0, height: r - l, child: child!)
            : Positioned(
                left: l, top: 0, bottom: 0, width: r - l, child: child!);
      },
      child: widget.child,
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.item,
    required this.selected,
    required this.idleColor,
    required this.reduceMotion,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final Color idleColor;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fade =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 260);
    final color = selected ? Colors.white : idleColor;
    final icon = TweenAnimationBuilder<double>(
      // A new key for each selection replays the pop.
      key: ValueKey(selected),
      tween: Tween(begin: selected && !reduceMotion ? 0.0 : 1.0, end: 1.0),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(
        scale: selected ? 0.7 + 0.3 * t : 1.0,
        child: child,
      ),
      child: AnimatedSwitcher(
        duration: fade,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: Icon(
          selected ? item.selectedIcon : item.icon,
          key: ValueKey(selected),
          size: 23,
          color: color,
        ),
      ),
    );

    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              // The label of the selected tab slides in beside its icon.
              Flexible(
                child: AnimatedSize(
                  duration: fade,
                  curve: Curves.easeOutCubic,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 7),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                            duration: fade,
                            curve: Curves.easeOutCubic,
                            builder: (context, t, child) => Opacity(
                              opacity: t,
                              child: Transform.translate(
                                  offset: Offset(8 * (1 - t), 0),
                                  child: child),
                            ),
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Screens this wide (logical pixels) or wider get the rail instead of
/// the bottom bar: an unfolded phone (about 840-900), a tablet, a phone
/// on its side. A folded phone is 360-420.
const appNavRailMinWidth = 600.0;

bool useNavRail(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= appNavRailMinWidth;

/// The tabs in the lower right corner of a wide screen: the bottom bar's
/// frosted pill stood on end, down the right edge and at its foot -
/// where the right thumb rests on an unfolded phone held in two hands
/// (as the bars of a phone that folds move to its side). The selected
/// tab grows into the accent capsule with its name under the icon, and
/// the capsule slides between tabs the way it does in the bar.
class AppNavRail extends StatelessWidget {
  const AppNavRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The pill's width, and the room the rail takes beside the page.
  static const pillWidth = 64.0;
  static const _gapToPage = 6.0;
  static const _gapToEdge = 10.0;
  static const width = pillWidth + _gapToPage + _gapToEdge;

  /// A tab's height; the selected one is taller (its name shows).
  static const _tab = 54.0;
  static const _selectedTab = 76.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.secondary;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final slide = reduce ? Duration.zero : const Duration(milliseconds: 460);
    const curve = Curves.easeOutCubic;
    final barColor = dark
        ? const Color(0xFF1B1B1D).withValues(alpha: 0.86)
        : Colors.white.withValues(alpha: 0.88);
    final idleColor = dark ? const Color(0xFFB9B9BE) : const Color(0xFF5E5E66);
    final n = items.length;
    const inset = 6.0;
    // The tabs, the inset and the 1 px border on both ends.
    final height = _selectedTab + (n - 1) * _tab + inset * 2 + 2;
    double top(int i) =>
        i <= selectedIndex ? i * _tab : _selectedTab + (i - 1) * _tab;
    const radius = pillWidth / 2;

    return SafeArea(
      key: const ValueKey('navRail'),
      left: false,
      child: SizedBox(
        width: width,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(
                left: _gapToPage, right: _gapToEdge, bottom: 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.45 : 0.07),
                    blurRadius: 18,
                    offset: const Offset(-2, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    width: pillWidth,
                    height: height,
                    padding: const EdgeInsets.all(inset),
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: dark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Stack(
                      children: [
                        _LiquidIndicator(
                          vertical: true,
                          duration: slide,
                          left: top(selectedIndex),
                          width: _selectedTab,
                          child: DecoratedBox(
                            key: const ValueKey('navRailIndicator'),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(radius),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color.lerp(accent, Colors.white, 0.06)!,
                                  Color.lerp(accent, Colors.black, 0.18)!,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.22),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        for (var i = 0; i < n; i++)
                          AnimatedPositioned(
                            duration: slide,
                            curve: curve,
                            top: top(i),
                            left: 0,
                            right: 0,
                            height: i == selectedIndex ? _selectedTab : _tab,
                            child: _RailButton(
                              key: ValueKey('navRailTab-$i'),
                              item: items[i],
                              selected: i == selectedIndex,
                              idleColor: idleColor,
                              reduceMotion: reduce,
                              onTap: () {
                                if (i == selectedIndex) return;
                                HapticFeedback.selectionClick();
                                onSelected(i);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    super.key,
    required this.item,
    required this.selected,
    required this.idleColor,
    required this.reduceMotion,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final Color idleColor;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fade =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 260);
    final color = selected ? Colors.white : idleColor;
    final icon = TweenAnimationBuilder<double>(
      // A new key for each selection replays the pop.
      key: ValueKey(selected),
      tween: Tween(begin: selected && !reduceMotion ? 0.0 : 1.0, end: 1.0),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(
        scale: selected ? 0.7 + 0.3 * t : 1.0,
        child: child,
      ),
      child: AnimatedSwitcher(
        duration: fade,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: Icon(
          selected ? item.selectedIcon : item.icon,
          key: ValueKey(selected),
          size: 24,
          color: color,
        ),
      ),
    );

    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              // The selected tab's name slides in under its icon.
              AnimatedSize(
                duration: fade,
                curve: Curves.easeOutCubic,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4, left: 2, right: 2),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                          duration: fade,
                          curve: Curves.easeOutCubic,
                          builder: (context, t, child) => Opacity(
                            opacity: t,
                            child: Transform.translate(
                                offset: Offset(0, 6 * (1 - t)), child: child),
                          ),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.fade,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: (Theme.of(context).textTheme.labelMedium ??
                                    DefaultTextStyle.of(context).style)
                                .copyWith(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Whether the tab around this is the one on screen (true outside the
/// tabs). A tab kept out of sight is still in the route: what it would do
/// with "back" waits until it is shown.
class TabShown extends InheritedWidget {
  const TabShown({super.key, required this.shown, required super.child});

  final bool shown;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabShown>()?.shown ?? true;

  @override
  bool updateShouldNotify(TabShown old) => old.shown != shown;
}

/// Switches between the tabs' pages with a short fade and lift.
class AppTabSwitcher extends StatefulWidget {
  const AppTabSwitcher(
      {super.key, required this.index, required this.children});

  final int index;

  /// Every tab, in order. Each is built the first time it is shown and
  /// kept from then on: switching back finds it as it was left (its
  /// scroll, a search typed, what it had loaded).
  final List<Widget> children;

  @override
  State<AppTabSwitcher> createState() => _AppTabSwitcherState();
}

class _AppTabSwitcherState extends State<AppTabSwitcher>
    with SingleTickerProviderStateMixin {
  late final Set<int> _built = {widget.index};
  late final AnimationController _in = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260), value: 1);

  @override
  void didUpdateWidget(AppTabSwitcher old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _built.add(widget.index);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _in.value = 1;
    } else {
      _in.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _in, curve: Curves.easeOutCubic);
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          if (_built.contains(i))
            Offstage(
              key: ValueKey('tab-$i'),
              offstage: i != widget.index,
              // (A tab out of sight runs no animation, takes no focus and
              // flies no cover. The same widgets either way: a tab
              // shown again keeps its state.)
              child: TickerMode(
                enabled: i == widget.index,
                child: ExcludeFocus(
                  excluding: i != widget.index,
                  child: HeroMode(
                    enabled: i == widget.index,
                    child: TabShown(
                      shown: i == widget.index,
                      child: FadeTransition(
                      opacity: i == widget.index
                          ? curve
                          : kAlwaysCompleteAnimation,
                      child: SlideTransition(
                        position: i == widget.index
                            ? Tween(
                                    begin: const Offset(0, 0.015),
                                    end: Offset.zero)
                                .animate(curve)
                            : const AlwaysStoppedAnimation(Offset.zero),
                        child: widget.children[i],
                      ),
                    ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
