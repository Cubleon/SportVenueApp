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
    this.preview = false,
    this.loadFreeHours,
  });

  final AppController controller;
  final Venue venue;

  /// The club's own look at its venue from the cabinet: the page as players
  /// see it, with booking switched off.
  final bool preview;

  /// Where the free hours of a day come from, when not from the public
  /// catalogue: the cabinet reads them from what the club has published.
  final Future<List<TimeSlot>> Function(DateTime day)? loadFreeHours;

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

  /// The day chosen on the club's own date strip. Until then, the day the
  /// reader came with, or today: the hours of one day only were a dead end
  /// for someone who plays on Saturday.
  DateTime? _picked;

  DateTime get _day =>
      _picked ?? widget.date ?? DateUtils.dateOnly(widget.controller.now);

  void _pickDay(DateTime day) {
    if (DateUtils.isSameDay(day, _day)) {
      return;
    }
    setState(() {
      _picked = DateUtils.dateOnly(day);
      _free = null;
      _freeHoursFailed = false;
    });
    _loadFreeHours();
  }

  @override
  void initState() {
    super.initState();
    if (!widget.venue.isPublic) _loadFreeHours();
  }

  Future<void> _loadFreeHours() async {
    if (_freeHoursFailed) {
      setState(() => _freeHoursFailed = false);
    }
    final day = _day;
    try {
      final slots = widget.loadFreeHours != null
          ? await widget.loadFreeHours!(day)
          : await widget.controller.loadSlots(
              venue: widget.venue,
              day: day,
              durationMinutes: 60,
            );
      // A later day may have been chosen while this one was on its way.
      if (!mounted || !DateUtils.isSameDay(day, _day)) {
        return;
      }
      setState(() {
        _free = slots
            .where(
              (slot) =>
                  slot.isAvailable &&
                  slot.startsAfter(day, widget.controller.now),
            )
            .toList();
      });
    } catch (_) {
      if (!mounted || !DateUtils.isSameDay(day, _day)) {
        return;
      }
      setState(() => _freeHoursFailed = true);
    }
  }

  void _previewOnly() => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.l10n.venuePreviewNoBooking)));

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
                  if (widget.preview) ...[
                    const SizedBox(height: 12),
                    AppCard(
                      key: const ValueKey('venue-preview-note'),
                      color: colors.accent.withValues(alpha: 0.08),
                      child: Text(
                        context.l10n.venuePreviewNote,
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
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
                              // Plain words: the picture of each ground is
                              // already the strip at the top of the page.
                              Text(
                                venue.sportIds
                                    .map((id) => _sportOf(id)?.name ?? id)
                                    .join(', ')
                                    .capitalized,
                                key: const ValueKey('venue-sports'),
                                style: context.text.bodyLarge,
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
                  if (!venue.isPublic) ...[
                    const SizedBox(height: 20),
                    _Label(text: context.l10n.venueBookAnHour),
                    const SizedBox(height: 10),
                    DateStrip(
                      key: const ValueKey('venue-days'),
                      now: widget.controller.now,
                      selected: _day,
                      days: 7,
                      onSelect: _pickDay,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (!venue.isPublic && _free != null && _free!.isEmpty)
                    Text(
                      context.l10n.noFreeSlots,
                      key: const ValueKey('venue-no-hours'),
                      style: context.text.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  if (!venue.isPublic && (_free?.isNotEmpty ?? false)) ...[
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
                            onTap: () => widget.preview
                                ? _previewOnly()
                                : context.go(
                                    Routes.book(
                                      venue.id,
                                      date: _day,
                                      time: slot,
                                    ),
                                  ),
                          ),
                        if (_free!.length > _freeShown)
                          _MoreHoursTile(
                            key: const ValueKey('venue-more-hours'),
                            count: _free!.length - (_freeShown - 1),
                            onTap: () => widget.preview
                                ? _previewOnly()
                                : context.go(Routes.book(venue.id, date: _day)),
                          ),
                      ],
                    ),
                  ],
                  // The cancellation term before the form, not on its last
                  // step: whether the hour can be given back is part of
                  // choosing it.
                  if (!venue.isPublic) ...[
                    const SizedBox(height: 12),
                    Row(
                      key: const ValueKey('venue-cancel-terms'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(AppIcons.history, size: 16, color: colors.muted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.l10n.venueFreeCancel(venue.freeCancelHours),
                            style: context.text.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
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
                  onPressed: widget.preview
                      ? _previewOnly
                      : () => context.go(
                          Routes.book(venue.id, date: _picked ?? widget.date),
                        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
              style: context.text.labelLarge?.copyWith(color: colors.ink),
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
