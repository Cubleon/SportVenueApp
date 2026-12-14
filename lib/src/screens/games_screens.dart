import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_icons.dart';

import '../labels.dart';

import '../../l10n/l10n.dart';

import '../data/app_controller.dart';
import '../data/formatters.dart';
import '../models/sport_venue_models.dart';
import '../theme/app_theme.dart';
import '../widgets/pull_to_refresh.dart';
import '../router.dart';
import '../widgets/booking_status_card.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/sky_header.dart';
import '../widgets/sport_surface.dart';
import 'player_screen.dart';

/// Stands in for a sport the server sent that this build does not know.
/// Its colour is the fixed brand blue rather than a themed one: it is a
/// marker on a map, and a painter draws it where no theme is in reach.
const _fallbackSport = Sport(
  id: 'unknown',
  name: 'Спорт',
  icon: '🏅',
  color: AppTheme.brandBlue,
);

Sport _sportById(List<Sport> sports, String id) {
  for (final sport in sports) {
    if (sport.id == id) {
      return sport;
    }
  }
  return _fallbackSport;
}

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  String _sportId = 'all';

  /// Everything, until the reader narrows it.
  ///
  /// This opened on «Вечер», which is a filter the reader did not set and
  /// cannot see the effect of: games in the morning simply were not there,
  /// and the screen looked like a city with nothing going on.
  String _timeFilter = 'all';

  /// The screen opens on the evening filter, so an empty list is far more
  /// often a filter than an empty city.
  bool get _filtered => _sportId != 'all' || _timeFilter != 'all';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final games = widget.controller.games
            .where(widget.controller.gameIsListed)
            .where((game) => _sportId == 'all' || game.sportId == _sportId)
            .where((game) => _timeFilter == 'all' || game.startHour >= 18)
            .toList();

        final list = PullToRefresh(
          controller: widget.controller,
          child: CustomScrollView(
            key: const ValueKey('games-screen'),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                // No date in the eyebrow. On the home the same line is a
                // working calendar; here it was decoration, and it announced
                // today over a list of games on other days.
                child: SkyHeader(
                  title: context.l10n.games,
                  subtitle: context.l10n.gamesSubtitle,
                  trailing: SkyIconButton(
                    key: const ValueKey('games-create'),
                    icon: AppIcons.plus,
                    label: context.l10n.createGame,
                    prominent: true,
                    onTap: () => context.go(Routes.create(game: true)),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _SportFilter(
                    sports: widget.controller.sports,
                    value: _sportId,
                    onChanged: (id) => setState(() => _sportId = id),
                    evening: _timeFilter == 'evening',
                    onEveningChanged: (on) =>
                        setState(() => _timeFilter = on ? 'evening' : 'all'),
                  ),
                ),
              ),
              if (games.isEmpty && widget.controller.loadFailed)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: RetryNotice(
                      key: const ValueKey('games-load-failed'),
                      message: context.l10n.loadFailed,
                      onRetry: () =>
                          refreshAndReport(context, widget.controller),
                    ),
                  ),
                )
              else if (games.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: _filtered
                        ? EmptyState(
                            key: const ValueKey('games-empty-filtered'),
                            icon: AppIcons.filterX,
                            title: context.l10n.nothingMatchesFilters,
                            description: context.l10n.nothingMatchesFiltersHint,
                            actionLabel: context.l10n.showAllGames,
                            onAction: () => setState(() {
                              _sportId = 'all';
                              _timeFilter = 'all';
                            }),
                          )
                        : EmptyState(
                            key: const ValueKey('games-empty'),
                            icon: AppIcons.volleyball,
                            title: context.l10n.noOpenGames,
                            description: context.l10n.noOpenGamesHint,
                            actionLabel: context.l10n.createGameAction,
                            onAction: () =>
                                context.go(Routes.create(game: true)),
                          ),
                  ),
                ),
              SliverList.builder(
                itemCount: games.length,
                itemBuilder: (context, index) {
                  final game = games[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: MiniGameCard(
                      controller: widget.controller,
                      game: game,
                      onTap: () => context.go(gameLocation(game)),
                    ),
                  );
                },
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: context.bottomBarInset),
              ),
            ],
          ),
        );
        return SkyWash(child: list);
      },
    );
  }
}

/// A game in a list: what it is, when, where, how much, and how many places
/// are left. It does not offer to join — joining is a decision you take after
/// reading who is playing and what the rules are, so the card opens the game
/// and the screen behind it carries the button.
/// A game in a list: what it is, when, where, how much, and how many places
/// are left. It does not offer to join — joining is a decision you take after
/// reading who is playing and what the rules are, so the card opens the game
/// and the screen behind it carries the button.
///
/// The band across the top is the sport's own ground rather than the brand's
/// blue: a pitch is green and ice is blue, so a list of games is told apart
/// at a glance instead of by reading every line.
/// The tag a game's picture flies under, from its card to its screen.
String gameHeroTag(Game game) => 'game-picture-${game.id}';

/// A game's ground: the sport's colours with its markings over them. The
/// same picture on the card and on the game's screen, so the card opens
/// into the screen rather than being replaced by it.
class GamePicture extends StatelessWidget {
  const GamePicture({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) => Hero(
    tag: gameHeroTag(game),
    child: Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppTheme.sportGradient(game.sportId),
          ),
        ),
        Opacity(opacity: 0.55, child: SportSurface(sportId: game.sportId)),
      ],
    ),
  );
}

class MiniGameCard extends StatelessWidget {
  const MiniGameCard({
    super.key,
    required this.controller,
    required this.game,
    required this.onTap,
  });

  final AppController controller;
  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sport = _sportById(controller.sports, game.sportId);
    final countdown = countdownText(context, game.startsAt, controller.now);
    final details = [game.timeRange, ?game.level, ?game.format].join(' · ');

    return Pressable(
      child: AppCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppTheme.radius - 1),
              ),
              child: SizedBox(
                height: context.scaled(92, max: 1.2),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GamePicture(game: game),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: _Marker(
                              text:
                                  countdown ??
                                  AppFormatters.dateShort(game.date),
                              // One stamp style on the picture: a blue one
                              // beside two black ones read as three kinds of
                              // thing.
                              background: Colors.black.withValues(alpha: 0.5),
                              foreground: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: _Marker(
                              // Being in a game changes what the card is
                              // for: the list used to look identical whether
                              // the reader had joined or not, so checking
                              // meant opening every one of them.
                              text: game.readerPlays
                                  ? context.l10n.youAreIn
                                  : game.readerRequested
                                  ? context.l10n.requestWaiting
                                  : game.isFull
                                  ? context.l10n.gameFull
                                  : context.l10n.freePlaces(game.freePlaces),
                              background: game.readerPlays
                                  ? context.colors.success
                                  : Colors.black.withValues(alpha: 0.5),
                              // White on the dark theme's light green was
                              // 2.1:1; onAccent is white in the light theme
                              // and near-black in the dark one.
                              foreground: game.readerPlays
                                  ? context.colors.onAccent
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: _Marker(
                        text: sport.name.capitalized,
                        background: Colors.black.withValues(alpha: 0.5),
                        foreground: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.venue.name.capitalized,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  // When it is, in ink: the time is what a player decides on,
                  // and it sat in small grey under the club's name.
                  Text(
                    details,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      // The avatars get all the room the price leaves. The
                      // price used to sit in an Expanded that claimed half
                      // the row, and six places' avatars were shrunk to
                      // about 20 px to fit the other half.
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _AvatarStack(
                            participants: game.players,
                            capacity: game.capacity,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Said under the price whom it is for: a bare «600 ₽»
                      // could be the whole pitch.
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            AppFormatters.money(game.pricePerPerson),
                            maxLines: 1,
                            textAlign: TextAlign.end,
                            // 20, not 24: at the larger size the price was
                            // the first thing the eye landed on, before the
                            // time.
                            style: AppTheme.numeric(
                              context.text.titleLarge,
                            ).copyWith(color: colors.ink),
                          ),
                          Text(
                            context.l10n.perPersonShort,
                            maxLines: 1,
                            style: context.text.labelSmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A word stamped on the picture: when it starts, how many places are left.
class _Marker extends StatelessWidget {
  const _Marker({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class GameDetailScreen extends StatefulWidget {
  const GameDetailScreen({
    super.key,
    required this.controller,
    required this.game,
  });

  final AppController controller;
  final Game game;

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  /// Measured, because the bar's button grows with the system font.
  double _barHeight = 128;

  void _onBarHeight(double height) {
    if (mounted && height != _barHeight) {
      setState(() => _barHeight = height);
    }
  }

  bool _joining = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final current = widget.controller.games.firstWhere(
          (item) => item.id == widget.game.id,
          orElse: () => widget.game,
        );
        final sport = _sportById(widget.controller.sports, current.sportId);
        // The game stands on a booking, and the booking is what can fall
        // through. Shown when the reader has it; a friend who came by a
        // link gets it once bookings open by link.
        final booking = switch (current.bookingId) {
          final String id => widget.controller.bookingById(id),
          null => null,
        };
        final actions = _actions(context, current);
        return Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: ScreenTitleBar(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                        title: context.l10n.game,
                        onBack: () => Navigator.of(context).pop(),
                        // Getting people into a pickup game means sending
                        // them to it.
                        trailing: canShareLinks
                            ? ShareLinkButton(
                                key: const ValueKey('share-game'),
                                tooltip: context.l10n.shareGame,
                                location: gameLocation(current),
                              )
                            : null,
                      ),
                    ),
                    // The card's picture, grown: tapping a game in the
                    // list opens it out into this, so the eye stays on the
                    // same thing.
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radius),
                          child: SizedBox(
                            height: context.scaled(104, max: 1.2),
                            child: GamePicture(game: current),
                          ),
                        ),
                      ),
                    ),
                    if (booking != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                          child: BookingStatusCard(booking: booking),
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: BlockCard(
                          blocks: [
                            InfoBlock(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SportBadge(sport: sport, compact: true),
                                      if (current.type != GameType.open) ...[
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: InfoTag(
                                            label: _gameTypeTitle(
                                              context,
                                              current.type,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    current.venue.name.capitalized,
                                    style: context.text.titleLarge?.copyWith(
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    current.venue.address,
                                    style: context.text.bodyMedium?.copyWith(
                                      color: context.colors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InfoBlock(
                              child: Column(
                                children: summaryRowsDivided(context, [
                                  SummaryRow(
                                    label: context.l10n.summaryDate,
                                    value: AppFormatters.dateFull(current.date),
                                  ),
                                  SummaryRow(
                                    label: context.l10n.summaryTime,
                                    value: current.timeRange,
                                  ),
                                  SummaryRow(
                                    label: context.l10n.playersStep,
                                    value: context.l10n.playersOfCapacity(
                                      current.players.length,
                                      current.capacity,
                                    ),
                                  ),
                                  if (current.level case final String level)
                                    SummaryRow(
                                      label: context.l10n.gameLevel,
                                      value: level,
                                    ),
                                  if (current.format case final String format)
                                    SummaryRow(
                                      label: context.l10n.gameFormat,
                                      value: format,
                                    ),
                                  // Shown to everyone: the game is open to look
                                  // at, and the reader should know before asking
                                  // to join that the answer may be no.
                                  if (current.genderFilter != GenderFilter.any)
                                    SummaryRow(
                                      label: context.l10n.participantFilter,
                                      value:
                                          current.genderFilter ==
                                              GenderFilter.men
                                          ? context.l10n.genderOnlyMen
                                          : context.l10n.genderOnlyWomen,
                                    ),
                                  SummaryRow(
                                    label: context.l10n.pricePerPerson,
                                    value: AppFormatters.money(
                                      current.pricePerPerson,
                                    ),
                                    accent: true,
                                  ),
                                ]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Only for those who are going: someone looking the game
                    // over has nothing yet to put in a calendar.
                    if ((current.readerPlays ||
                            current.organizer.isCurrentUser) &&
                        !widget.controller.gameIsOff(current))
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          child: PlanActions(
                            title: context.l10n.calendarGameTitle(
                              sport.name.capitalized,
                              current.venue.name.capitalized,
                            ),
                            start: current.startsAt,
                            durationMinutes: current.durationMinutes,
                            venue: current.venue,
                          ),
                        ),
                      ),
                    // No «Организатор» heading over it: the card says so
                    // under the name, and saying it twice was all it did.
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: _ParticipantTile(
                          participant: current.organizer,
                          onTap: () => _openPlayer(
                            context,
                            widget.controller,
                            current.organizer,
                            isOrganizer: true,
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _SectionLabel(text: context.l10n.players),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < current.capacity; i++)
                                _PlayerSlot(
                                  participant: i < current.players.length
                                      ? current.players[i]
                                      : null,
                                  isLast: i == current.capacity - 1,
                                  onTap: i < current.players.length
                                      ? () => _openPlayer(
                                          context,
                                          widget.controller,
                                          current.players[i],
                                        )
                                      : null,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Requests to a game «по одобрению» wait here for the
                    // organiser. They used to arrive as players, with a seat
                    // and nobody having said yes.
                    if (current.organizer.isCurrentUser &&
                        current.requests.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: _SectionLabel(text: context.l10n.gameRequests),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        sliver: SliverList.separated(
                          itemCount: current.requests.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final player = current.requests[index];
                            return _RequestCard(
                              player: player,
                              busy: _answering?.sameAs(player) ?? false,
                              onApprove: () => _answer(current, player, true),
                              onReject: () => _answer(current, player, false),
                            );
                          },
                        ),
                      ),
                    ],
                    // The same price was printed twice on one screen, seven
                    // hundred pixels apart. The card above says it; this
                    // leaves only the room the pinned bar needs.
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: actions == null ? 24 : _barHeight,
                      ),
                    ),
                  ],
                ),
                if (actions != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    // The buttons used to float with nothing under them, so
                    // the cards slid through them on the way past.
                    child: PinnedActionBar(
                      onHeight: _onBarHeight,
                      child: actions,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// What the reader can do here, which depends on who they are in the
  /// game and where their share stands. Null when there is nothing to do.
  ///
  /// A paid place is a share of the booking: joining takes one and goes on
  /// to paying for it, and a place already paid for is not given back with
  /// a button (the server refuses that; the organiser cancels the booking).
  Widget? _actions(BuildContext context, Game game) {
    final l10n = context.l10n;
    // A game whose booking is off has nothing left to do here: the status
    // card above says what happened and what happens to the money.
    if (widget.controller.gameIsOff(game)) {
      return null;
    }
    final inGame = game.readerPlays;
    if (game.readerRequested) {
      // Waiting for the organiser: nothing to pay yet, only a way to take
      // the request back, and above it what happens now: the request is
      // with the organiser, and nothing is owed until it is accepted.
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              l10n.requestPendingHint,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
          ),
          PrimaryButton(
            key: const ValueKey('detail-withdraw-request'),
            label: l10n.withdrawRequest,
            tone: ButtonTone.neutral,
            isLoading: _joining,
            onPressed: _joining ? null : () => _leave(game),
          ),
        ],
      );
    }
    final bookingId = game.bookingId;
    final share = game.myShare;
    final paidGame = game.payment == GamePayment.shares && bookingId != null;

    if (!inGame) {
      final join = PrimaryButton(
        key: const ValueKey('detail-join-game'),
        label: game.type == GameType.approval
            ? l10n.sendRequest
            : paidGame
            ? l10n.joinGamePaid(AppFormatters.money(game.pricePerPerson))
            : l10n.joinGame,
        tone: paidGame && game.type != GameType.approval
            ? ButtonTone.commit
            : ButtonTone.accent,
        isLoading: _joining,
        onPressed: game.isFull || _joining ? null : () => _join(game),
      );
      // The one number the decision turns on, beside the button that acts
      // on it, rather than as a row in the table above.
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              game.isFull
                  ? l10n.gameFull.capitalized
                  : l10n.placesLeft(game.freePlaces),
              key: const ValueKey('detail-places-left'),
              textAlign: TextAlign.center,
              style: context.text.labelLarge?.copyWith(
                color: game.freePlaces <= 1 && !game.isFull
                    ? context.colors.ink
                    : context.colors.muted,
              ),
            ),
          ),
          // What a request costs, said before it is sent: it used to appear
          // only once the button had been pressed.
          if (game.type == GameType.approval && !game.isFull)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                paidGame
                    ? l10n.requestBeforePaid(
                        AppFormatters.money(game.pricePerPerson),
                      )
                    : l10n.requestBeforeFree,
                key: const ValueKey('detail-request-terms'),
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ),
          join,
        ],
      );
    }

    final owes =
        paidGame &&
        share != null &&
        (share.status == ShareStatus.unpaid ||
            share.status == ShareStatus.notFound ||
            share.status == ShareStatus.pendingConfirmation);
    final pay = owes
        ? PrimaryButton(
            key: const ValueKey('detail-pay-share'),
            label: share.status == ShareStatus.pendingConfirmation
                ? l10n.payPendingTitle
                : l10n.payMyShare(
                    AppFormatters.money(share.amount ?? game.pricePerPerson),
                  ),
            tone: ButtonTone.commit,
            onPressed: () => context.go(Routes.pay(bookingId)),
          )
        : null;

    // The organiser holds the booking: leaving would leave it without an
    // owner, so the way out is cancelling it, on the booking's screen.
    if (game.organizer.isCurrentUser) {
      final open = bookingId == null
          ? null
          : PrimaryButton(
              key: const ValueKey('detail-open-booking'),
              label: l10n.openBooking,
              tone: ButtonTone.neutral,
              onPressed: () => context.go(Routes.booking(bookingId)),
            );
      // Cancelling the game is cancelling the booking it stands on; the
      // server refunds everyone who paid.
      final booking = bookingId == null
          ? null
          : widget.controller.bookingById(bookingId);
      final cancel = booking == null
          ? null
          : PrimaryButton(
              key: const ValueKey('detail-cancel-game'),
              label: l10n.cancelGame,
              tone: ButtonTone.neutral,
              isLoading: _joining,
              onPressed: _joining ? null : () => _cancelGame(game, booking),
            );
      return _stack([?pay, ?open, ?cancel]);
    }

    // Money that has gone, or may have, keeps the place: no leave button.
    final canLeave =
        !paidGame ||
        share == null ||
        share.status == ShareStatus.unpaid ||
        share.status == ShareStatus.notFound;
    final leave = canLeave
        ? PrimaryButton(
            key: const ValueKey('detail-leave-game'),
            label: l10n.leaveGame,
            tone: ButtonTone.neutral,
            isLoading: _joining,
            onPressed: _joining ? null : () => _leave(game),
          )
        : null;
    return _stack([?pay, ?leave]);
  }

  Widget? _stack(List<Widget> buttons) {
    if (buttons.isEmpty) {
      return null;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          buttons[i],
        ],
      ],
    );
  }

  /// The request being answered, so only its card waits.
  Participant? _answering;

  Future<void> _answer(Game game, Participant player, bool approve) async {
    setState(() => _answering = player);
    try {
      if (approve) {
        await widget.controller.approveParticipant(game, player);
      } else {
        await widget.controller.rejectParticipant(game, player);
      }
      if (!mounted) {
        return;
      }
      showAppSnack(
        context,
        approve ? context.l10n.requestApproved : context.l10n.requestRejected,
        tone: SnackTone.done,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      showAppSnack(context, errorText(context, error), tone: SnackTone.failed);
    } finally {
      if (mounted) {
        setState(() => _answering = null);
      }
    }
  }

  /// The question is open: a second tap must not open a second dialog.
  bool _askingCancel = false;

  Future<void> _cancelGame(Game game, Booking booking) async {
    if (_askingCancel) return;
    _askingCancel = true;
    final bool confirmed;
    try {
      confirmed = await _askCancelGame(game);
    } finally {
      _askingCancel = false;
    }
    if (!confirmed || !mounted) {
      return;
    }
    await _doCancelGame(game, booking);
  }

  Future<bool> _askCancelGame(Game game) {
    return confirmAction(
      context,
      title: context.l10n.cancelGameQuestion,
      message: context.l10n.cancelGameMessage(
        game.venue.name.capitalized,
        AppFormatters.dateShort(game.date),
        game.timeRange,
      ),
      confirmLabel: context.l10n.cancelGame,
      cancelLabel: context.l10n.keepGame,
    );
  }

  Future<void> _doCancelGame(Game game, Booking booking) async {
    setState(() => _joining = true);
    try {
      await widget.controller.cancelBooking(booking);
      if (!mounted) {
        return;
      }
      showAppSnack(context, context.l10n.gameCancelled, tone: SnackTone.done);
    } catch (error) {
      if (!mounted) {
        return;
      }
      showAppSnack(context, errorText(context, error), tone: SnackTone.failed);
    } finally {
      if (mounted) {
        setState(() => _joining = false);
      }
    }
  }

  Future<void> _leave(Game game) async {
    // A request holds no place, so taking it back is not leaving the game:
    // «Место вернётся в игру» promised a seat the reader never had.
    final request = game.readerRequested;
    final confirmed = await confirmAction(
      context,
      title: request
          ? context.l10n.withdrawRequestQuestion
          : context.l10n.leaveGameQuestion,
      message: request
          ? context.l10n.withdrawRequestMessage
          : context.l10n.leaveGameMessage(
              game.venue.name.capitalized,
              AppFormatters.dateShort(game.date),
              game.timeRange,
            ),
      confirmLabel: request
          ? context.l10n.withdrawConfirm
          : context.l10n.leaveConfirm,
      cancelLabel: request ? context.l10n.keepRequest : context.l10n.stay,
    );
    if (!confirmed || !mounted) {
      return;
    }

    setState(() => _joining = true);
    try {
      final left = await widget.controller.leaveGame(game);
      if (!mounted) {
        return;
      }
      showAppSnack(
        context,
        !left
            ? context.l10n.wasNotInGame
            : request
            ? context.l10n.requestWithdrawn
            : context.l10n.leftGame,
        tone: left ? SnackTone.done : SnackTone.plain,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      showAppSnack(context, errorText(context, error), tone: SnackTone.failed);
    } finally {
      if (mounted) {
        setState(() => _joining = false);
      }
    }
  }

  Future<void> _join(Game game) async {
    setState(() => _joining = true);
    try {
      final joined = await widget.controller.joinGame(game);
      if (!mounted) {
        return;
      }
      // A game «по одобрению» used to promise a request and then put the
      // reader straight into the roster. Rather than trusting either story,
      // this reads the game back: in the list of players means joined, and
      // anything else means the request is with the organiser.
      final after = widget.controller.games.firstWhere(
        (item) => item.id == game.id,
        orElse: () => game,
      );
      final inside = after.readerPlays;
      final bookingId = after.bookingId;
      if (joined &&
          inside &&
          bookingId != null &&
          after.myShare != null &&
          widget.controller.bookingById(bookingId) != null) {
        // The place is held, not paid: paying is the rest of joining.
        context.go(Routes.pay(bookingId));
        return;
      }
      showAppSnack(
        context,
        !joined
            ? context.l10n.alreadyJoined
            : inside
            ? context.l10n.joined
            : context.l10n.requestSent,
        // Only a join that took anything is worth a knock.
        tone: joined ? SnackTone.done : SnackTone.plain,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      showAppSnack(context, errorText(context, error), tone: SnackTone.failed);
    } finally {
      if (mounted) {
        setState(() => _joining = false);
      }
    }
  }
}

class _SportFilter extends StatelessWidget {
  const _SportFilter({
    required this.sports,
    required this.value,
    required this.onChanged,
    required this.evening,
    required this.onEveningChanged,
  });

  final List<Sport> sports;
  final String value;
  final ValueChanged<String> onChanged;

  /// «Вечер» rides at the start of the same row. It had a row of its own
  /// with «В любое время» beside it: two wide pills for one on/off choice,
  /// taking room from the list.
  final bool evening;
  final ValueChanged<bool> onEveningChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.scaled(46),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        children: [
          SelectableChip(
            key: const ValueKey('games-evening'),
            label: context.l10n.evening,
            selected: evening,
            onTap: () => onEveningChanged(!evening),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: VerticalDivider(
              width: 1,
              thickness: 1,
              color: context.colors.faint,
            ),
          ),
          SelectableChip(
            label: context.l10n.allFilter,
            selected: value == 'all',
            onTap: () => onChanged('all'),
          ),
          const SizedBox(width: 8),
          ...sports.map(
            (sport) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SelectableChip(
                label: sport.name.capitalized,
                selected: value == sport.id,
                color: AppTheme.sportGround(sport.id).last,
                onTap: () => onChanged(sport.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The bottom line of a game card: who is in, how many places are left, and
/// the button to take one. Side by side normally; at a large system font the
/// three of them cannot share a line without breaking words mid-syllable, so
/// the button drops underneath and spans the card.
/// Who is in, and how many places are still open — a filled circle for each
/// player, a hollow one for each place nobody has taken.
///
/// Laid out in a row with air between the circles rather than overlapped like
/// a stack of faces: the point here is counting, and three filled beside
/// three hollow only counts at a glance if the circles are separate.
class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.participants, required this.capacity});

  final List<Participant> participants;
  final int capacity;

  /// Past this many, circles stop being countable and become a texture, so
  /// the remainder is written as a number instead.
  static const _maxCircles = 8;

  @override
  Widget build(BuildContext context) {
    final taken = participants.length;
    final circles = capacity.clamp(taken, _maxCircles);
    final hidden = capacity - circles;
    final size = context.scaled(32, max: 1.2);

    // Eight seats and a price do not always fit a narrow card, and a row that
    // overflows is worse than one drawn a little smaller.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < circles; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            i < taken
                ? _Avatar(participant: participants[i], size: size)
                : _EmptySeat(size: size),
          ],
          if (hidden > 0) ...[
            const SizedBox(width: 6),
            Text(
              '+$hidden',
              style: AppTheme.numeric(
                context.text.labelSmall,
              ).copyWith(color: context.colors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// A place nobody has taken: the same circle, drawn as an outline.
class _EmptySeat extends StatelessWidget {
  const _EmptySeat({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    // A plus in a ring: a place waiting for someone. A bare grey circle
    // looked like a picture that had not loaded.
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.surface,
        border: Border.all(color: context.colors.borderStrong, width: 1.5),
      ),
      child: Icon(
        AppIcons.plus,
        size: size * 0.45,
        color: context.colors.muted,
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.participant, this.size = 42});

  final Participant participant;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Taken seats are tinted and their initials carry the accent: grey on
        // a grey disc was there, but only just, and a seat is meant to be
        // countable across the room.
        color: participant.isCurrentUser
            ? context.colors.accent
            : context.colors.accentSoft,
      ),
      child: Center(
        child: Text(
          participant.initial,
          style: context.text.labelLarge?.copyWith(
            color: participant.isCurrentUser
                ? context.colors.onAccent
                : context.colors.accent,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.42,
          ),
        ),
      ),
    );
  }
}

/// One request to join, with the organiser's two answers.
class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.player,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final Participant player;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: ValueKey('request-${player.id ?? player.name}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(participant: player, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  key: const ValueKey('request-approve'),
                  label: context.l10n.requestApprove,
                  isLoading: busy,
                  onPressed: busy ? null : onApprove,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  key: const ValueKey('request-reject'),
                  label: context.l10n.requestReject,
                  tone: ButtonTone.neutral,
                  onPressed: busy ? null : onReject,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Text(text, style: AppTheme.sectionLabel(context)),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({required this.participant, this.onTap});

  final Participant participant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          _Avatar(participant: participant, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(participant.name, style: context.text.titleSmall),
                const SizedBox(height: 4),
                // No rating: nothing yet says how one is earned, and an
                // unexplained number beside a person's name reads as a grade.
                Text(
                  context.l10n.playerOrganizer,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ],
            ),
          ),
          // A card that opens someone's profile says so, now that the
          // button which used to sit here has gone.
          if (onTap != null)
            Icon(AppIcons.chevronRight, size: 18, color: context.colors.muted),
        ],
      ),
    );
  }
}

class _PlayerSlot extends StatelessWidget {
  const _PlayerSlot({
    required this.participant,
    required this.isLast,
    this.onTap,
  });

  final Participant? participant;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final empty = participant == null;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusInner),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                if (empty)
                  const _EmptySeat(size: 40)
                else
                  _Avatar(participant: participant!, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    empty ? context.l10n.freeSlot : participant!.name,
                    style: empty
                        ? context.text.bodyMedium?.copyWith(
                            color: context.colors.muted,
                          )
                        : context.text.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!isLast) Divider(height: 1, color: context.colors.border),
      ],
    );
  }
}

/// Opens a player, so a roster reads as people rather than as a list of
/// names that does nothing when tapped.
void _openPlayer(
  BuildContext context,
  AppController controller,
  Participant player, {
  bool isOrganizer = false,
}) {
  if (player.hidden && !player.isCurrentUser) {
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PlayerScreen(
        controller: controller,
        player: player,
        isOrganizer: isOrganizer,
      ),
    ),
  );
}

String _gameTypeTitle(BuildContext context, GameType type) {
  return switch (type) {
    GameType.open => context.l10n.openGame,
    GameType.approval => context.l10n.approvalGame,
    GameType.closed => context.l10n.closedGame,
  };
}
