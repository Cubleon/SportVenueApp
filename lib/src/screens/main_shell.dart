import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_icons.dart';

import '../../../l10n/l10n.dart';

import '../data/app_controller.dart';
import '../theme/app_theme.dart';
import '../router.dart';
import '../widgets/shared_widgets.dart';
import 'games_screens.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
    required this.onLogout,
  });

  /// A tab asked for from outside the shell.
  ///
  /// Screens pushed over the shell — «Мои игры» and its «Найти игру» — sit
  /// above it in the navigator rather than inside it, so they cannot reach
  /// its state to change tabs. They leave the request here and go home.
  static final ValueNotifier<int> requestedTab = ValueNotifier<int>(0);

  final AppController controller;
  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _tab = 0;

  /// Tabs opened so far. A tab is built the first time it is shown and then
  /// kept: coming back finds the list where it was left and the map already
  /// drawn, the way tabs behave in every other app on the phone. Tabs never
  /// opened are not built, so the map does not load behind the home.
  final Set<int> _opened = {0};

  /// Fades the tab just opened in. One controller for the shell rather than
  /// one per tab: a tab offstage has its tickers stopped, so a fade of its
  /// own would never run.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  );
  late final Animation<double> _fadeIn = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeOut,
  );

  /// One scroll controller per tab, handed down as the primary one, so a
  /// second tap on the open tab can take its list back to the top.
  final List<ScrollController> _scrolls = List.generate(
    4,
    (_) => ScrollController(),
  );

  /// The day the home's calendar is showing, so «Создать игру» from the tab
  /// bar opens on it.
  DateTime? _homeDate;

  @override
  void initState() {
    super.initState();
    MainShell.requestedTab.addListener(_takeRequestedTab);
  }

  @override
  void dispose() {
    MainShell.requestedTab.removeListener(_takeRequestedTab);
    for (final scroll in _scrolls) {
      scroll.dispose();
    }
    _fade.dispose();
    super.dispose();
  }

  void _takeRequestedTab() {
    final wanted = MainShell.requestedTab.value;
    if (mounted && wanted != _tab) {
      _show(wanted);
    }
  }

  void _show(int index) {
    setState(() {
      _tab = index;
      _opened.add(index);
    });
    _fade
      ..duration = context.motion(const Duration(milliseconds: 120))
      ..forward(from: 0);
  }

  /// A tap on the tab already open goes back to the top of it, as on iOS
  /// and Android. A tab whose screen has no one list to scroll does nothing.
  void _toTop(int index) {
    final scroll = _scrolls[index];
    if (!scroll.hasClients) {
      return;
    }
    final duration = context.motion(const Duration(milliseconds: 300));
    if (duration == Duration.zero) {
      scroll.jumpTo(0);
    } else {
      scroll.animateTo(0, duration: duration, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Every tab opens on a field of colour that runs under the status bar,
    // so each screen takes the inset itself and the shell adds none.
    final screens = [
      HomeScreen(
        controller: widget.controller,
        onOpenSearch: () => _show(1),
        onOpenGames: () => _show(2),
        onDateChanged: (date) => _homeDate = date,
      ),
      SearchScreen(controller: widget.controller),
      GamesScreen(controller: widget.controller),
      ProfileScreen(controller: widget.controller, onLogout: widget.onLogout),
    ];

    return Scaffold(
      // Tabs are the most used control in the app, so they move the least:
      // the new tab fades in over 120 ms with no rise, and the ones behind
      // it are kept offstage rather than rebuilt.
      body: Stack(
        fit: StackFit.expand,
        children: [
          for (final (index, screen) in screens.indexed)
            Offstage(
              offstage: index != _tab,
              // A club's picture can sit on two tabs at once; only the
              // open tab's may fly to the club's screen.
              child: HeroMode(
                enabled: index == _tab,
                child: TickerMode(
                  enabled: index == _tab,
                  child: _opened.contains(index)
                      ? PrimaryScrollController(
                          controller: _scrolls[index],
                          child: FadeTransition(
                            opacity: index == _tab
                                ? _fadeIn
                                : kAlwaysCompleteAnimation,
                            child: screen,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: _BottomNav(
        selectedIndex: _tab,
        onTab: (index) {
          if (index == _tab) {
            _toTop(index);
            return;
          }
          MainShell.requestedTab.value = index;
          _show(index);
        },
        // One screen for a booking and a game; it asks which at the top.
        onCreate: () => context.go(Routes.create(date: _homeDate)),
      ),
    );
  }
}

/// The tab bar: a capsule floating over the page, frosted so the content
/// shows through it, with the selection sliding between slots.
///
/// It sits on `extendBody`, so the page scrolls underneath — which is the
/// whole point of the blur, and why each tab screen keeps a tail of empty
/// space at the bottom.
class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.selectedIndex,
    required this.onTab,
    required this.onCreate,
  });

  final int selectedIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onCreate;

  /// Slot 2 holds the create button, so the four tabs live either side of it.
  static const _slotOfTab = [0, 1, 3, 4];
  static const _slots = 5;

  @override
  Widget build(BuildContext context) {
    // The bar has to be given a height, and the labels inside it grow with
    // the system font. Capped lower than elsewhere: it is pinned over the
    // content, so every pixel it takes is a pixel of the screen it covers.
    final height = context.scaled(AppTheme.tabBarHeight, max: 1.3);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: context.colors.ink.withValues(alpha: 0.12),
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                // Translucent, so the blur has something to do.
                color: context.colors.surface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(height / 2),
                border: Border.all(
                  // The rim that makes the capsule read as glass. White at
                  // this strength is a highlight on a light page and a glare
                  // on a dark one, so the dark theme takes a faint one.
                  color: context.colors.isDark
                      ? context.colors.ink.withValues(alpha: 0.10)
                      : Colors.white.withValues(alpha: 0.55),
                  width: 1,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final slot = constraints.maxWidth / _slots;
                  return Stack(
                    children: [
                      // The selection flies across rather than blinking from
                      // one tab to the next.
                      AnimatedPositioned(
                        duration: context.motion(
                          const Duration(milliseconds: 200),
                        ),
                        curve: Curves.easeOutCubic,
                        // Nearly the whole slot wide: at 12 short of it the
                        // pill came out narrower than «Профиль» and the word
                        // spilled over its ends.
                        left: slot * _slotOfTab[selectedIndex] + 3,
                        top: 6,
                        width: slot - 6,
                        height: height - 14,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.accentSoft,
                            borderRadius: BorderRadius.circular(
                              (height - 14) / 2,
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          _NavItem(
                            index: 0,
                            selectedIndex: selectedIndex,
                            label: context.l10n.navHome,
                            icon: AppIcons.home,
                            onTab: onTab,
                            pillRadius: (height - 14) / 2,
                          ),
                          _NavItem(
                            index: 1,
                            selectedIndex: selectedIndex,
                            label: context.l10n.navSearch,
                            icon: AppIcons.search,
                            onTab: onTab,
                            pillRadius: (height - 14) / 2,
                          ),
                          Expanded(
                            child: Center(
                              child: Semantics(
                                button: true,
                                label: context.l10n.navCreate,
                                child: TapTarget(
                                  key: const ValueKey('create-fab'),
                                  radius: 24,
                                  ringColor: context.colors.onAccent,
                                  onTap: onCreate,
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: context.colors.accent,
                                    ),
                                    child: Icon(
                                      AppIcons.plus,
                                      color: context.colors.onAccent,
                                      size: 26,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _NavItem(
                            index: 2,
                            selectedIndex: selectedIndex,
                            label: context.l10n.navGames,
                            icon: AppIcons.volleyball,
                            onTab: onTab,
                            pillRadius: (height - 14) / 2,
                          ),
                          _NavItem(
                            index: 3,
                            selectedIndex: selectedIndex,
                            label: context.l10n.navProfile,
                            icon: AppIcons.user,
                            onTab: onTab,
                            pillRadius: (height - 14) / 2,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.selectedIndex,
    required this.label,
    required this.icon,
    required this.onTab,
    required this.pillRadius,
  });

  /// The selection pill's corner, so the focus ring is the same capsule.
  final double pillRadius;

  final int index;
  final int selectedIndex;
  final String label;
  final IconData icon;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final selected = index == selectedIndex;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: TapTarget(
          key: ValueKey('nav-$label'),
          // The ring traces the selection pill: inset as the pill is, and
          // round at the ends, inside the bar rather than cut by its edge.
          radius: pillRadius,
          ringInset: const EdgeInsets.fromLTRB(4, 6, 4, 8),
          onTap: () => onTab(index),
          child: TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: selected ? 1 : 0),
            duration: context.motion(const Duration(milliseconds: 200)),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) {
              final color = Color.lerp(
                context.colors.muted,
                context.colors.accent,
                t,
              )!;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 22, color: color),
                  const SizedBox(height: 2),
                  // Five slots share the bar's width, so a label has about
                  // 80 logical pixels. Past a modest enlargement it would
                  // come out as "Глав…" — less use than the smaller word,
                  // and the icon above it carries the meaning anyway. A
                  // screen reader is given the label in full regardless.
                  // Kept inside the pill: a word wider than it shrinks to
                  // fit rather than running past the pill's rounded ends.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.3,
                        child: Text(
                          label,
                          maxLines: 1,
                          // 11, under the 12 of every other label: the tab bar
                          // is a fixed strip, and at 12 «Профиль» lost its end
                          // under a large system font. Apple sets these at 10.
                          style: context.text.labelSmall?.copyWith(
                            color: color,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
