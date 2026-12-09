import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_icons.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';

import '../data/app_controller.dart';
import '../data/formatters.dart';
import '../models/sport_venue_models.dart';
import '../theme/app_theme.dart';
import '../widgets/pull_to_refresh.dart';
import '../router.dart';
import 'main_shell.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/venue_filters.dart';
import '../widgets/skeleton.dart';
import '../widgets/sport_surface.dart';

/// The home screen: a date, and everything that date holds.
///
/// It opens on a field of the app's own colour running to the top of the
/// glass, with a two-week calendar on it. The day you pick is what the rest of
/// the page answers to — the clubs row is titled with it and carries how many
/// hours each club still has free that day, and the games below it are the
/// ones being played then. The field fades into the page colour rather than
/// ending at an edge, so the loud top and the calm rest read as one screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenSearch,
    required this.onOpenGames,
    this.onDateChanged,
  });

  final AppController controller;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenGames;

  /// Told when the calendar moves, so the create sheet in the tab bar can
  /// open a game on the day the reader is looking at rather than on
  /// tomorrow, whatever they had chosen.
  final ValueChanged<DateTime>? onDateChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();

  late DateTime _date = DateUtils.dateOnly(widget.controller.now);
  String _sportId = 'all';
  String _query = '';
  VenueFilters _filters = VenueFilters.none;

  /// How many hours each club still has free on [_date], by club id. Empty
  /// until the first answer arrives, and reloaded whenever the day changes.
  /// Free hours per club on [_date], soonest first.
  Map<String, List<TimeSlot>> _freeSlots = const {};
  int _slotsToken = 0;

  /// Clubs whose free hours could not be had on [_date]. Their rows drop the
  /// placeholder, which otherwise shimmered for ever after a network error,
  /// and the list says once that the counts are missing.
  Set<String> _slotsFailed = const {};

  /// How many bookings existed last time the free hours were counted.
  ///
  /// Coming back from a booking, the hours this club has left are one fewer
  /// than the chip says. Watching the data rather than the navigation catches
  /// it wherever the booking was made — the club list, the map, the tab bar.
  int _bookingsSeen = 0;

  @override
  void initState() {
    super.initState();
    _bookingsSeen = widget.controller.bookings.length;
    widget.controller.addListener(_watchBookings);
    _loadSlots();
  }

  void _watchBookings() {
    final now = widget.controller.bookings.length;
    if (now != _bookingsSeen) {
      _bookingsSeen = now;
      _loadSlots();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_watchBookings);
    _search.dispose();
    super.dispose();
  }

  void _pickDate(DateTime date) {
    if (DateUtils.isSameDay(date, _date)) return;
    setState(() {
      _date = date;
      _freeSlots = const {};
      _slotsFailed = const {};
    });
    widget.onDateChanged?.call(date);
    _loadSlots();
  }

  /// Asks the same endpoint the booking screen asks, for the day on show.
  /// How many clubs to ask about at once.
  ///
  /// The counts used to be fetched one club after another, each awaiting the
  /// last: four clubs hid it, fifty would make every tap on the calendar a
  /// visible wait. Asking all at once would open fifty sockets instead, so
  /// they go out in batches.
  static const _slotBatch = 8;

  Future<void> _loadSlots() async {
    final token = ++_slotsToken;
    final day = _date;
    final venues = widget.controller.venues;
    final counts = <String, List<TimeSlot>>{};
    final failed = <String>{};
    if (_slotsFailed.isNotEmpty) {
      // Asking again: the rows go back to waiting, not to "no data".
      setState(() => _slotsFailed = const {});
    }
    for (var start = 0; start < venues.length; start += _slotBatch) {
      final batch = venues.skip(start).take(_slotBatch).toList();
      final answers = await Future.wait([
        for (final venue in batch) _countFree(venue, day),
      ]);
      // A newer day was asked for while this batch was in the air; its
      // answers are about yesterday's question.
      if (!mounted || token != _slotsToken) return;
      for (var i = 0; i < batch.length; i++) {
        final count = answers[i];
        if (count == null) {
          failed.add(batch[i].id);
        } else {
          counts[batch[i].id] = count;
        }
      }
    }
    if (!mounted || token != _slotsToken) return;
    setState(() {
      _freeSlots = counts;
      _slotsFailed = failed;
    });
  }

  /// One club's free hours, or null when they could not be had. Each club
  /// answers for itself, so one that fails does not take the others with it.
  Future<List<TimeSlot>?> _countFree(Venue venue, DateTime day) async {
    try {
      final slots = await widget.controller.loadSlots(
        venue: venue,
        day: day,
        durationMinutes: 60,
      );
      final now = widget.controller.now;
      return slots
          .where((slot) => slot.isAvailable && slot.startsAfter(day, now))
          .toList();
    } catch (_) {
      return null;
    }
  }

  bool _matches(String text) =>
      _query.isEmpty || text.toLowerCase().contains(_query);

  List<Venue> get _venues => widget.controller.venues
      .where(
        (venue) =>
            (_sportId == 'all' || venue.sportIds.contains(_sportId)) &&
            _filters.allows(venue) &&
            (_matches(venue.name) || _matches(venue.address)),
      )
      .toList();

  List<Game> get _games => widget.controller.games
      .where(
        (game) =>
            widget.controller.gameIsListed(game) &&
            DateUtils.isSameDay(game.date, _date) &&
            (_sportId == 'all' || game.sportId == _sportId) &&
            (_matches(game.venue.name) || _matches(game.venue.address)),
      )
      .toList();

  String _sportOf(Venue venue) {
    if (_sportId != 'all' && venue.sportIds.contains(_sportId)) {
      return _sportId;
    }
    return venue.sportIds.first;
  }

  Future<void> _openFilters() async {
    final picked = await showVenueFilters(
      context,
      current: _filters,
      venues: widget.controller.venues,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _filters = picked);
  }

  void _reset() {
    setState(() {
      _filters = VenueFilters.none;
      _sportId = 'all';
      _query = '';
      _search.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final colors = context.colors;
        final venues = _venues;
        final games = _games;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          // The field runs under the status bar in both themes, and it is
          // dark enough for light icons either way.
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: PullToRefresh(
            controller: widget.controller,
            also: _loadSlots,
            child: CustomScrollView(
              key: const ValueKey('home-screen'),
              // A short list still has to be draggable, or there is nothing
              // to pull.
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _SkyHeader(
                    controller: widget.controller,
                    date: _date,
                    onPickDate: _pickDate,
                    search: _search,
                    onQuery: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                    onOpenFilters: _openFilters,
                    filterCount: _filters.count,
                    gamesToday: games.length,
                  ),
                ),
                SliverToBoxAdapter(
                  child: SectionHeader(title: context.l10n.sportsSection),
                ),
                SliverToBoxAdapter(
                  child: _CategoryRow(
                    sports: widget.controller.sports,
                    selected: _sportId,
                    onSelect: (id) => setState(() => _sportId = id),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _MineRow(
                    controller: widget.controller,
                    onBookings: () => context.go(Routes.bookings),
                    onGames: () => context.go(Routes.myGames),
                  ),
                ),
                // The header counted the day's games and the page never
                // showed them. The first few, soonest first, and the rest
                // behind «Все».
                if (games.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SectionHeader(
                      title: context.l10n.gamesOnDate(
                        AppFormatters.dateShort(_date),
                      ),
                      action: games.length > _gamesShown
                          ? context.l10n.seeAll
                          : null,
                      onAction: widget.onOpenGames,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                        child: ColoredBox(
                          color: colors.surface,
                          child: Column(
                            children: [
                              for (final (index, game)
                                  in (games.toList()..sort(
                                        (a, b) =>
                                            a.startHour.compareTo(b.startHour),
                                      ))
                                      .take(_gamesShown)
                                      .indexed)
                                _GameRow(
                                  game: game,
                                  sport: widget.controller.sportById(
                                    game.sportId,
                                  ),
                                  divided: index > 0,
                                  onTap: () => context.go(Routes.game(game.id)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                // Said once, above everything the server should have sent:
                // the lists below are empty because nothing arrived, not
                // because there is nothing.
                if (widget.controller.loadFailed)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: RetryNotice(
                        key: const ValueKey('home-load-failed'),
                        message: context.l10n.loadFailed,
                        onRetry: () =>
                            refreshAndReport(context, widget.controller),
                      ),
                    ),
                  ),
                if (venues.isEmpty && !widget.controller.loadFailed)
                  SliverToBoxAdapter(
                    child: _NothingFound(
                      query: _query,
                      onReset: _reset,
                      noClubs: widget.controller.venues.isEmpty,
                    ),
                  )
                else if (venues.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SectionHeader(
                      title: context.l10n.freeOnDate(
                        AppFormatters.dateShort(_date),
                      ),
                    ),
                  ),
                  if (_slotsFailed.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: RetryNotice(
                          key: const ValueKey('home-free-hours-failed'),
                          message: context.l10n.freeHoursFailed,
                          onRetry: _loadSlots,
                        ),
                      ),
                    ),
                  // A list, not a carousel: three clubs read in less room
                  // than one and a half cards did, and nothing is hidden
                  // off the right edge.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                        child: ColoredBox(
                          color: colors.surface,
                          child: Column(
                            children: [
                              for (final (index, venue) in venues.indexed)
                                _VenueRow(
                                  venue: venue,
                                  sportId: _sportOf(venue),
                                  freeSlots: _freeSlots[venue.id],
                                  freeSlotsFailed: _slotsFailed.contains(
                                    venue.id,
                                  ),
                                  divided: index > 0,
                                  onTap: () => context.go(
                                    Routes.venue(venue.id, date: _date),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: SizedBox(height: context.bottomBarInset),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The field: who you are, when you are playing, and what you are looking
/// for — on the app's own colour, fading into the page rather than ending at
/// an edge.
class _SkyHeader extends StatefulWidget {
  const _SkyHeader({
    required this.controller,
    required this.date,
    required this.onPickDate,
    required this.search,
    required this.onQuery,
    required this.onOpenFilters,
    required this.filterCount,
    required this.gamesToday,
  });

  final AppController controller;
  final DateTime date;
  final ValueChanged<DateTime> onPickDate;
  final TextEditingController search;
  final ValueChanged<String> onQuery;
  final VoidCallback onOpenFilters;
  final int filterCount;
  final int gamesToday;

  @override
  State<_SkyHeader> createState() => _SkyHeaderState();
}

class _SkyHeaderState extends State<_SkyHeader> {
  static const _days = 14;
  static const _cardExtent = 70.0;

  final ScrollController _strip = ScrollController();

  @override
  void didUpdateWidget(_SkyHeader old) {
    super.didUpdateWidget(old);
    if (!DateUtils.isSameDay(old.date, widget.date)) {
      _bringIntoView();
    }
  }

  @override
  void dispose() {
    _strip.dispose();
    super.dispose();
  }

  /// Slides the chosen day towards the left edge rather than leaving it
  /// wherever the finger happened to land. Picking a day at the far right
  /// otherwise hides the week that follows it, which is the week you are
  /// about to look at.
  void _bringIntoView() {
    if (!_strip.hasClients) return;
    final start = DateUtils.dateOnly(widget.controller.now);
    final index = widget.date.difference(start).inDays;
    final target = (index - 1) * _cardExtent;
    _strip.animateTo(
      target.clamp(0, _strip.position.maxScrollExtent),
      duration: context.motion(const Duration(milliseconds: 280)),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final date = widget.date;
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final start = DateUtils.dateOnly(controller.now);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.skyTop, colors.skyLow, colors.bg],
          stops: const [0, 0.86, 1],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeaderPill(controller: controller),
                SizedBox(height: context.scaled(22, max: 1.4)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.whenToPlay,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    // The month sits at the far end, on its own: next to the
                    // title it read as one phrase, «Когда играете ноябрь».
                    const SizedBox(width: 12),
                    Text(
                      AppFormatters.monthSpan(
                        start,
                        start.add(const Duration(days: _days - 1)),
                      ),
                      maxLines: 1,
                      style: context.text.labelLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: context.scaled(98, max: 1.45),
                  child: ListView.separated(
                    controller: _strip,
                    scrollDirection: Axis.horizontal,
                    itemCount: _days,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final day = start.add(Duration(days: index));
                      return _SkyDateCard(
                        key: ValueKey(
                          'home-date-${day.toIso8601String().substring(0, 10)}',
                        ),
                        date: day,
                        selected: DateUtils.isSameDay(day, date),
                        isToday: index == 0,
                        onTap: withSelectionFeedback(
                          () => widget.onPickDate(day),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: context.scaled(14, max: 1.3)),
                Text(
                  context.l10n.gamesCount(widget.gamesToday),
                  // Left, like every other line on the screen; centred, it
                  // was the one line that did not line up with anything.
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: context.scaled(16, max: 1.3)),
                _SearchField(
                  controller: widget.search,
                  onChanged: widget.onQuery,
                  onOpenFilters: widget.onOpenFilters,
                  filterCount: widget.filterCount,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          // The pill reads as a button, so it is one: it opens the profile,
          // which is what the name and the face in it are about.
          Expanded(
            child: Semantics(
              button: true,
              label: context.l10n.profileOpen,
              child: InkWell(
                key: const ValueKey('home-profile'),
                borderRadius: BorderRadius.circular(99),
                onTap: () => MainShell.requestedTab.value = 3,
                child: Row(
                  children: [
                    Container(
                      width: context.scaled(42, max: 1.25),
                      height: context.scaled(42, max: 1.25),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.accent,
                      ),
                      child: Text(
                        controller.greetingName.characters.first.toUpperCase(),
                        style: context.text.titleMedium?.copyWith(
                          color: colors.onAccent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // The city as a plain word: with a pin beside it
                          // it read as a city picker, and there is one city.
                          Text(
                            context.l10n.city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelSmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                          Text(
                            controller.greetingName.capitalized,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: controller.unreadNotifications == 0
                ? context.l10n.notifications
                : context.l10n.notificationsUnread(
                    controller.unreadNotifications,
                  ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  color: colors.surfaceRaised,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const ValueKey('home-bell'),
                    onTap: () => context.go(Routes.notifications),
                    child: SizedBox(
                      // 44, the smallest target a thumb is promised.
                      width: context.scaled(44, max: 1.25),
                      height: context.scaled(44, max: 1.25),
                      child: Icon(AppIcons.bell, size: 20, color: colors.ink),
                    ),
                  ),
                ),
                if (controller.unreadNotifications > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: ExcludeSemantics(
                      child: Container(
                        key: const ValueKey('home-bell-badge'),
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: colors.surfaceRaised,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '${controller.unreadNotifications}',
                          style: context.text.labelSmall?.copyWith(
                            color: colors.onAccent,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One day on the field. The chosen one grows and fills, so the biggest,
/// brightest thing on the screen is the thing everything else answers to.
class _SkyDateCard extends StatelessWidget {
  const _SkyDateCard({
    super.key,
    required this.date,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: TapTarget(
        onTap: onTap,
        radius: 22,
        ringColor: Colors.white,
        child: AnimatedContainer(
          duration: context.motion(const Duration(milliseconds: 180)),
          curve: Curves.easeOut,
          // One width for every day: the chosen one used to be wider, and
          // the strip stepped.
          width: context.scaled(64, max: 1.3),
          decoration: BoxDecoration(
            // White in both themes: a dark card on the blue read as a hole.
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // «сегодня» in words instead of a dot nobody could read.
              Text(
                isToday
                    ? context.l10n.todayShort
                    : AppFormatters.weekdayShort(date),
                maxLines: 1,
                style: context.text.labelSmall?.copyWith(
                  color: selected
                      ? colors.skyTop.withValues(alpha: 0.7)
                      : Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${date.day}',
                style: context.text.titleLarge?.copyWith(
                  color: selected ? colors.skyTop : Colors.white,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Types to filter the page; the button beside it opens the map, where a
/// search has room to show where the answers are.
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onOpenFilters,
    required this.filterCount,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onOpenFilters;

  /// How many filters are on, for the dot on the button.
  final int filterCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: context.scaled(60, max: 1.4),
      padding: const EdgeInsets.fromLTRB(18, 0, 10, 0),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          Icon(AppIcons.search, size: 21, color: colors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: colors.accent,
              style: context.text.bodyMedium,
              textInputAction: TextInputAction.search,
              // Spelled out rather than collapsed: a collapsed decoration
              // still inherits the theme's focused outline, and this field
              // already has a shape of its own — the pill it sits in.
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: context.l10n.searchFieldHint,
                hintStyle: context.text.bodyMedium?.copyWith(
                  color: colors.muted,
                ),
              ),
            ),
          ),
          // A typed name is cleared in one tap, not a character at a time.
          if (controller.text.isNotEmpty)
            Semantics(
              button: true,
              label: context.l10n.clearSearch,
              child: InkWell(
                key: const ValueKey('home-search-clear'),
                onTap: () {
                  controller.clear();
                  onChanged('');
                },
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(AppIcons.x, size: 20, color: colors.muted),
                ),
              ),
            ),
          // Sliders again, now that there are filters behind them. The
          // icon meant filters and opened the map, which is the one thing
          // it could not be allowed to mean.
          Semantics(
            button: true,
            label: context.l10n.filtersOpen,
            child: Tooltip(
              message: context.l10n.filtersOpen,
              child: Material(
                color: colors.accentSoft,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('open-filters'),
                  onTap: onOpenFilters,
                  child: SizedBox(
                    width: context.scaled(44, max: 1.2),
                    height: context.scaled(44, max: 1.2),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          AppIcons.slidersHorizontal,
                          size: 19,
                          color: colors.accent,
                        ),
                        // A filter left on is a filter the reader has to be
                        // able to see from the list it is hiding things from.
                        if (filterCount > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: colors.accent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.surface,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sports, as tiles of their own surfaces. They are the filter — one
/// control, not a decorative row above a second set of chips.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.sports,
    required this.selected,
    required this.onSelect,
  });

  final List<Sport> sports;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.scaled(106, max: 1.5),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: sports.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _CategoryTile(
              label: context.l10n.allFilter,
              selected: selected == 'all',
              onTap: () => onSelect('all'),
            );
          }
          final sport = sports[index - 1];
          return _CategoryTile(
            label: sport.name.capitalized,
            sportId: sport.id,
            selected: selected == sport.id,
            onTap: () => onSelect(sport.id),
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.sportId,
  });

  final String label;
  final String? sportId;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final id = sportId;
    return Semantics(
      button: true,
      selected: selected,
      child: TapTarget(
        onTap: withSelectionFeedback(onTap),
        radius: 20,
        child: SizedBox(
          width: context.scaled(74, max: 1.35),
          child: Column(
            children: [
              // The ground fills the tile, corner to corner. Inset inside a
              // white frame it read as an icon of a pitch; at full bleed it
              // reads as the pitch.
              AnimatedContainer(
                duration: context.motion(const Duration(milliseconds: 180)),
                curve: Curves.easeOutCubic,
                width: context.scaled(72, max: 1.3),
                height: context.scaled(72, max: 1.3),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                // The ring is painted over the picture, not around it. As a
                // border it inset the picture by its width even when it was
                // transparent, and the page showed through in a thin frame
                // with corners that did not meet the tile's.
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    // The ring is the sport's own colour, so choosing hockey
                    // and choosing tennis do not look like the same act.
                    color: selected
                        ? (id == null
                              ? colors.accent
                              : AppTheme.sportGround(id).last)
                        : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                // «Все» is a filled tile like its neighbours — the app's own
                // blue with a white mark — not a white frame with a blue
                // icon in a row of pictures.
                child: id == null
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [colors.skyTop, colors.skyLow],
                          ),
                        ),
                        child: Icon(AppIcons.layoutGrid, color: Colors.white),
                      )
                    : SportSurface(sportId: id),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(
                  color: selected
                      ? (id == null
                            ? colors.accent
                            : AppTheme.sportGround(id).last)
                      : colors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MineRow extends StatelessWidget {
  const _MineRow({
    required this.controller,
    required this.onBookings,
    required this.onGames,
  });

  final AppController controller;
  final VoidCallback onBookings;
  final VoidCallback onGames;

  @override
  Widget build(BuildContext context) {
    final mine = controller.games
        .where(
          (game) => game.participants.any((player) => player.isCurrentUser),
        )
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: _MineCard(
              icon: AppIcons.calendarCheck,
              count: controller.activeBookings.length,
              label: context.l10n.myBookings,
              onTap: onBookings,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _MineCard(
              icon: AppIcons.volleyball,
              count: mine,
              label: context.l10n.myGames,
              onTap: onGames,
            ),
          ),
        ],
      ),
    );
  }
}

class _MineCard extends StatelessWidget {
  const _MineCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final int count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        // One row: the mark, the name, the count, the way in. Two rows with
        // a large grey number under the name made the card tall for one
        // digit, and a grey «0» read as switched off.
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                // Two lines under a large system font: «Мои бр…» told
                // nobody which card was which.
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: AppTheme.numeric(
                context.text.titleSmall,
              ).copyWith(color: colors.ink),
            ),
            const SizedBox(width: 2),
            Icon(AppIcons.chevronRight, size: 16, color: colors.muted),
          ],
        ),
      ),
    );
  }
}

/// How many of the day's games the home shows before «Все».
const _gamesShown = 3;

/// One game of the day, in the same row as the clubs below it: when, where,
/// and whether there is room — or whether the reader is already in.
class _GameRow extends StatelessWidget {
  const _GameRow({
    required this.game,
    required this.sport,
    required this.divided,
    required this.onTap,
  });

  final Game game;
  final Sport sport;
  final bool divided;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final state = game.readerPlays
        ? _Tag(label: l10n.youAreIn, tone: _TagTone.live)
        : game.readerRequested
        ? _Tag(label: l10n.requestWaiting)
        : game.isFull
        ? _Tag(label: l10n.gameFull)
        : _Tag(label: l10n.freePlaces(game.freePlaces), tone: _TagTone.live);
    return Semantics(
      button: true,
      child: InkWell(
        key: ValueKey('home-game-${game.id}'),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: divided
                ? Border(top: BorderSide(color: colors.border))
                : null,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: context.scaled(56, max: 1.2),
                  height: context.scaled(56, max: 1.2),
                  child: SportSurface(sportId: game.sportId),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${game.timeRange} · ${sport.name.capitalized}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      game.venue.name.capitalized,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelSmall?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        state,
                        if (game.pricePerPerson > 0)
                          _Tag(label: AppFormatters.money(game.pricePerPerson)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VenueRow extends StatelessWidget {
  const _VenueRow({
    required this.venue,
    required this.sportId,
    required this.onTap,
    required this.divided,
    this.freeSlots,
    this.freeSlotsFailed = false,
  });

  final Venue venue;
  final String sportId;
  final VoidCallback onTap;

  /// Every row but the first carries a hairline. A list held together by one
  /// surface reads denser than the same rows as separate cards.
  final bool divided;

  /// Free hours on the day the calendar is showing, or null while the answer
  /// is still on its way.
  final List<TimeSlot>? freeSlots;

  /// How many free hours a row names. The rest are counted, not listed:
  /// two times and «ещё N» fit on one line beside the price.
  static const _hoursNamed = 2;

  /// Whether the free hours could not be had, so the row stops waiting for
  /// them; the list above says so once for every row.
  final bool freeSlotsFailed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final free = freeSlots;
    // With a large system font the price column took a third of the row and
    // left the name «Футбольны…» and the free-hours tag broken over two
    // lines. Past a modest scale the price moves under the tags instead.
    final roomy = MediaQuery.textScalerOf(context).scale(10) <= 11.5;
    final price = Column(
      crossAxisAlignment: roomy
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        // The unit rides with the number. Without it «1 600 ₽»
        // reads as the price of a visit, and the search screen
        // two taps away says «1 600 ₽/час» for the same club.
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: venue.isPublic
                    ? context.l10n.freeOfCharge
                    : AppFormatters.money(venue.pricePerHour),
                // Lighter than the club's name beside it, so the two do not
                // compete for the first look.
                style: AppTheme.numeric(
                  context.text.bodyMedium,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              TextSpan(
                text: venue.isPublic ? '' : context.l10n.perHourSuffix,
                style: context.text.bodySmall?.copyWith(
                  color: colors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.end,
        ),
        if (kShowClubRatings && !venue.isPublic) ...[
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.star, size: 13, color: colors.ink),
              const SizedBox(width: 3),
              Flexible(
                // Written short, read long: a reader hears
                // "4.8 · 128 отзывов", the row shows what fits.
                child: Semantics(
                  label: venue.reviewCount == null
                      ? null
                      : context.l10n.ratingWithReviews(
                          AppFormatters.decimal(venue.rating),
                          venue.reviewCount!,
                        ),
                  child: Text(
                    venue.reviewCount == null
                        ? AppFormatters.decimal(venue.rating)
                        : '${AppFormatters.decimal(venue.rating)} · '
                              '${venue.reviewCount}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTheme.numeric(
                      context.text.labelSmall,
                    ).copyWith(color: colors.muted),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            border: divided
                ? Border(top: BorderSide(color: colors.border))
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: venueHeroTag(venue),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: context.scaled(56, max: 1.2),
                    height: context.scaled(56, max: 1.2),
                    child: SportSurface(sportId: sportId),
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      venue.name.capitalized,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      // Always the distance, because the column exists to
                      // be compared down: «8.4 км» against «29 мин пешком»
                      // is not a comparison anyone can make in their head.
                      // Walking time, where it is plausible, is a tag below.
                      venue.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelSmall?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        // What is free today comes first: it is the one fact
                        // that changes with the calendar above. Until it
                        // lands it holds its own space, so the row does not
                        // jump when it does.
                        if (venue.isPublic)
                          _Tag(label: context.l10n.publicVenueTag)
                        // The hours themselves, under «Свободно ср 9 дек»:
                        // «8 часов» said there was time without saying
                        // whether it was the evening the reader wanted.
                        else if (free != null && free.isEmpty)
                          _Tag(
                            label: context.l10n.freeHoursToday(0),
                            tone: _TagTone.live,
                          )
                        // One tag, so the row keeps one height: three
                        // separate ones wrapped onto a second line.
                        else if (free != null)
                          _Tag(
                            label: [
                              for (final slot in free.take(_hoursNamed))
                                slot.label,
                              if (free.length > _hoursNamed)
                                context.l10n.moreVenues(
                                  free.length - _hoursNamed,
                                ),
                            ].join(' · '),
                            tone: _TagTone.live,
                          )
                        else if (!freeSlotsFailed)
                          const Skeleton.line(width: 96, height: 18, radius: 6),
                        // The free hours only. A second tag wrapped under the
                        // first on most rows, so cards came out of different
                        // heights; what the club has is on its own screen.
                      ],
                    ),
                    if (!roomy) ...[const SizedBox(height: 8), price],
                  ],
                ),
              ),
              if (roomy) ...[
                const SizedBox(width: 10),
                // Capped rather than flexible: a flexible column would split
                // the row evenly with the name and clip it at the default
                // text size, which is not where the pressure is.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.scaled(98, max: 1.5),
                  ),
                  child: price,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _TagTone { plain, live }

/// What a club has, in its own word. Small, quiet, and only as many as fit —
/// except the one that answers the calendar, which is allowed to speak up.
class _Tag extends StatelessWidget {
  const _Tag({required this.label, this.tone = _TagTone.plain});

  final String label;
  final _TagTone tone;

  @override
  Widget build(BuildContext context) =>
      InfoTag(label: label, live: tone == _TagTone.live);
}

class _NothingFound extends StatelessWidget {
  const _NothingFound({
    required this.query,
    required this.onReset,
    this.noClubs = false,
  });

  /// What was typed, if anything. The message used to name a covering the
  /// reader had never filtered by — «В Москве пока нет клубов с этим
  /// покрытием» in answer to a misspelled club name.
  final String query;
  final VoidCallback onReset;

  /// No clubs at all, filter or not: the catalogue is still empty. Blaming
  /// «этот вид спорта» under «Все» and offering a reset that changes nothing
  /// is what a first reader would have seen on launch day.
  final bool noClubs;

  @override
  Widget build(BuildContext context) {
    if (noClubs) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: EmptyState(
          key: const ValueKey('home-no-clubs'),
          icon: AppIcons.mapPinOff,
          title: context.l10n.noClubsYet,
          description: context.l10n.noClubsYetHint,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: EmptyState(
        icon: AppIcons.searchX,
        title: context.l10n.nothingFound,
        description: query.isEmpty
            ? context.l10n.noVenuesForSportHint
            : context.l10n.noVenuesForQueryHint(query),
        actionLabel: context.l10n.reset,
        onAction: onReset,
      ),
    );
  }
}
