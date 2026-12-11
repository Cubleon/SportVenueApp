import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../data/app_controller.dart';
import '../data/formatters.dart';
import '../models/sport_venue_models.dart';
import '../router.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/venue_submission_details.dart';

/// What a club is, before deciding to pay for an hour of it.
///
/// Tapping a club used to open the payment screen. Everything the app knew
/// about the place — what it offers, what is there, what people made of it —
/// was either on the row that had just been tapped or nowhere, and the
/// rating it printed could not be read behind. Sixteen hundred roubles is
/// not a sum to spend on two lines of text.
class VenueScreen extends StatefulWidget {
  const VenueScreen({
    super.key,
    required this.controller,
    required this.venue,
    this.date,
  });

  final AppController controller;
  final Venue venue;

  /// The day the reader was looking at, carried through to booking.
  final DateTime? date;

  @override
  State<VenueScreen> createState() => _VenueScreenState();
}

class _VenueScreenState extends State<VenueScreen> {
  /// Free hours on [_day], or null while they are being asked for.
  List<TimeSlot>? _free;
  int? get _freeHours => _free?.length;

  /// How many free hours the club's screen offers to book straight away.
  /// Two rows of the grid: enough to choose an evening from, and the full
  /// day is one tap further, in the form.
  static const _freeShown = 6;

  /// Set when the count could not be had. The row used to say «считаем…»
  /// for ever when the network dropped, which reads as an app still
  /// thinking rather than one that has given up and can be asked again.
  bool _freeHoursFailed = false;

  DateTime get _day => widget.date ?? DateUtils.dateOnly(widget.controller.now);

  @override
  void initState() {
    super.initState();
    if (!widget.venue.isPublic) _loadFreeHours();
  }

  Future<void> _loadFreeHours() async {
    if (_freeHoursFailed) {
      setState(() => _freeHoursFailed = false);
    }
    try {
      final slots = await widget.controller.loadSlots(
        venue: widget.venue,
        day: _day,
        durationMinutes: 60,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _free = slots
            .where(
              (slot) =>
                  slot.isAvailable &&
                  slot.startsAfter(_day, widget.controller.now),
            )
            .toList();
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _freeHoursFailed = true);
    }
  }

  Sport? _sportOf(String id) {
    for (final sport in widget.controller.sports) {
      if (sport.id == id) {
        return sport;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                children: [
                  Row(
                    children: [
                      BackCircleButton(
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      if (canShareLinks)
                        ShareLinkButton(
                          key: const ValueKey('share-venue'),
                          tooltip: context.l10n.shareVenue,
                          location: Routes.venue(venue.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  VenueHero(
                    venue: venue,
                    // A picture of the ground, the same for every club of a
                    // sport: worth a strip, not a fifth of the screen.
                    height: context.scaled(120, max: 1.2),
                  ),
                  const SizedBox(height: 18),
                  // One fact per block, as the owner asked: the name with its
                  // address, the sports, what the club has, the numbers.
                  BlockCard(
                    blocks: [
                      InfoBlock(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              venue.name.capitalized,
                              style: context.text.headlineSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              venue.address,
                              style: context.text.bodyMedium?.copyWith(
                                color: colors.accent,
                              ),
                            ),
                            if (kShowClubRatings && !venue.isPublic) ...[
                              const SizedBox(height: 10),
                              _RatingRow(venue: venue),
                            ],
                          ],
                        ),
                      ),
                      // No free-text description: the owner asked for the
                      // sports and the amenities to carry the page instead.
                      if (venue.sportIds.isNotEmpty)
                        InfoBlock(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Label(text: context.l10n.venueSports),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final id in venue.sportIds)
                                    SportPill(
                                      sportId: id,
                                      label:
                                          _sportOf(id)?.name.capitalized ?? id,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      if (venue.amenities.isNotEmpty)
                        InfoBlock(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Label(text: context.l10n.venueAmenities),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final amenity in venue.amenities)
                                    _Amenity(label: amenity.capitalized),
                                ],
                              ),
                            ],
                          ),
                        ),
                      if (venue.isPublic)
                        InfoBlock(
                          child: Column(
                            children: summaryRowsDivided(context, [
                              SummaryRow(
                                label: context.l10n.accessLabel,
                                value: context.l10n.publicAccessValue,
                              ),
                              SummaryRow(
                                label: context.l10n.surfaceLabel,
                                value: surfaceLabel(
                                  context.l10n,
                                  venue.surface,
                                ),
                              ),
                              SummaryRow(
                                label: context.l10n.lightingLabel,
                                value: venue.hasLighting == true
                                    ? context.l10n.lightingYes
                                    : context.l10n.lightingNo,
                              ),
                            ]),
                          ),
                        ),
                      if (!venue.isPublic)
                        InfoBlock(
                          child: Column(
                            children: summaryRowsDivided(context, [
                              SummaryRow(
                                label: context.l10n.price,
                                value: context.l10n.pricePerHour(
                                  AppFormatters.money(venue.pricePerHour),
                                ),
                              ),
                              // The day goes in the value, not the label: as a
                              // label it wraps to two lines against rows that are
                              // one, and the column stops looking like a column.
                              SummaryRow(
                                label: context.l10n.freeLabel,
                                value: _freeHoursFailed
                                    ? context.l10n.freeHoursUnknown
                                    : _freeHours == null
                                    ? context.l10n.loading
                                    : '${context.l10n.hoursCount(_freeHours!)} · '
                                          '${AppFormatters.dateShort(_day)}',
                                accent:
                                    !_freeHoursFailed &&
                                    _freeHours != null &&
                                    _freeHours! > 0,
                              ),
                              SummaryRow(
                                label: context.l10n.venueCapacity,
                                value: context.l10n.capacityRange(
                                  venue.capacityMin,
                                  venue.capacityMax,
                                ),
                              ),
                            ]),
                          ),
                        ),
                    ],
                  ),
                  // The hours themselves, not only how many. A tap opens
                  // the form with the hour already picked, two steps sooner
                  // than choosing the day and the hour again there.
                  if (!venue.isPublic && (_free?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 20),
                    _Label(text: context.l10n.venueBookAnHour),
                    const SizedBox(height: 10),
                    TimeGrid(
                      height: 60,
                      tiles: [
                        // When there are more hours than tiles, the last
                        // tile says how many more and opens the form with
                        // the whole day: an hour the grid had no room for
                        // must not look taken.
                        for (final slot in _free!.take(
                          _free!.length > _freeShown
                              ? _freeShown - 1
                              : _freeShown,
                        ))
                          TimeTile(
                            key: ValueKey('venue-hour-${slot.label}'),
                            label: slot.label,
                            caption: AppFormatters.money(venue.pricePerHour),
                            selected: false,
                            onTap: () => context.go(
                              Routes.book(venue.id, date: _day, time: slot),
                            ),
                          ),
                        if (_free!.length > _freeShown)
                          _MoreHoursTile(
                            key: const ValueKey('venue-more-hours'),
                            count: _free!.length - (_freeShown - 1),
                            onTap: () =>
                                context.go(Routes.book(venue.id, date: _day)),
                          ),
                      ],
                    ),
                  ],
                  if (_freeHoursFailed) ...[
                    const SizedBox(height: 12),
                    RetryNotice(
                      key: const ValueKey('venue-free-hours-failed'),
                      message: context.l10n.freeHoursFailed,
                      onRetry: _loadFreeHours,
                    ),
                  ],
                ],
              ),
            ),
            if (!venue.isPublic)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: PrimaryButton(
                  key: const ValueKey('venue-book'),
                  label: context.l10n.bookVenueAction,
                  onPressed: () =>
                      context.go(Routes.book(venue.id, date: widget.date)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.venue});

  final Venue venue;

  @override
  Widget build(BuildContext context) {
    final reviews = venue.reviewCount;
    return Semantics(
      label: reviews == null
          ? context.l10n.ratingOnly(AppFormatters.decimal(venue.rating))
          : context.l10n.ratingWithReviews(
              AppFormatters.decimal(venue.rating),
              reviews,
            ),
      child: ExcludeSemantics(
        child: Row(
          children: [
            Icon(AppIcons.star, size: 17, color: context.colors.ink),
            const SizedBox(width: 6),
            Text(
              AppFormatters.decimal(venue.rating),
              style: AppTheme.numeric(context.text.titleMedium).copyWith(),
            ),
            if (reviews != null) ...[
              const SizedBox(width: 8),
              Text(
                context.l10n.reviewsCount(reviews),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    // In the accent, as the owner asked: grey labels read as disabled.
    return Text(
      text,
      style: AppTheme.sectionLabel(
        context,
      ).copyWith(color: context.colors.accent),
    );
  }
}

/// What the club has: a tick and the word in body size on a card, so the
/// list reads as facts rather than as small grey labels.
class _Amenity extends StatelessWidget {
  const _Amenity({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusInner),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.check, size: context.scaled(16), color: colors.success),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium?.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The last tile of the hours grid when not every free hour fits in it.
class _MoreHoursTile extends StatelessWidget {
  const _MoreHoursTile({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.venueMoreHours(count);
    return TapTarget(
      onTap: onTap,
      radius: AppTheme.radiusInner,
      child: Semantics(
        button: true,
        label: label,
        child: ExcludeSemantics(
          child: Container(
            decoration: BoxDecoration(
              color: context.colors.accentSoft,
              borderRadius: BorderRadius.circular(AppTheme.radiusInner),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
