import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

import '../data/app_controller.dart';
import '../models/sport_venue_models.dart';
import '../labels.dart';
import '../theme/app_theme.dart';
import 'skeleton.dart';
import 'shared_widgets.dart';

/// The hours a particular club has free on a particular day, and the one
/// that has been picked.
///
/// Availability belongs to the club, not to the clock: two venues on the
/// same evening have different free hours, and offering a fixed range of
/// them invites a game nobody can actually hold. So the picker asks the
/// club, shows what came back, strikes through what is taken, and moves the
/// selection off an hour that has stopped being available.
class VenueSlotPicker extends StatefulWidget {
  const VenueSlotPicker({
    super.key,
    required this.controller,
    required this.venue,
    required this.date,
    required this.durationMinutes,
    required this.selectedHour,
    required this.onHourChanged,
    required this.onReadyChanged,
    this.selectedMinute = 0,
    this.onSlotChanged,
    this.reveal = false,
  });

  /// Scroll the picked hour into view once it has loaded, and beat it once.
  /// For a form opened with the hour already chosen elsewhere: the hour is
  /// in the grid, often below the fold, and the reader should see it.
  final bool reveal;

  final AppController controller;
  final Venue venue;
  final DateTime date;
  final int durationMinutes;
  final int selectedMinute;

  /// The hour the reader picked, or null while they have not.
  final int? selectedHour;

  /// Fires on a tap, and with null when a reload finds the picked hour has
  /// been taken.
  final ValueChanged<int?> onHourChanged;

  /// Includes the minute and exact API instant for published half-hour starts.
  final ValueChanged<TimeSlot>? onSlotChanged;

  /// Whether the picked hour is one the club will actually take. The screen
  /// gates its own button on this rather than guessing.
  final ValueChanged<bool> onReadyChanged;

  @override
  State<VenueSlotPicker> createState() => _VenueSlotPickerState();
}

class _VenueSlotPickerState extends State<VenueSlotPicker> {
  List<TimeSlot> _slots = const [];
  bool _loading = true;
  Object? _error;
  int _loadGeneration = 0;

  /// The picked tile, to scroll to and to beat.
  final _picked = GlobalKey<PulseOnceState>();
  bool _revealed = false;

  void _revealPicked() {
    if (_revealed || !widget.reveal) return;
    _revealed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // The step around the hours grows to fit them first; until it has,
      // the list is too short to scroll the hour into view.
      await Future<void>.delayed(
        context.motion(const Duration(milliseconds: 300)),
      );
      final target = _picked.currentContext;
      if (!mounted || target == null) return;
      final duration = context.motion(const Duration(milliseconds: 420));
      // A third of the way down, clear of the pay bar at the foot.
      await Scrollable.ensureVisible(
        target,
        alignment: 0.35,
        duration: duration,
        curve: Curves.easeOutCubic,
      );
      _picked.currentState?.play();
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(VenueSlotPicker old) {
    super.didUpdateWidget(old);
    if (old.venue.id != widget.venue.id ||
        !DateUtils.isSameDay(old.date, widget.date) ||
        old.durationMinutes != widget.durationMinutes) {
      _load();
    }
  }

  /// Tells the screen whether the hour on screen is takeable.
  ///
  /// Deferred by a frame on purpose: a reload starts from [initState] and
  /// [didUpdateWidget], where the screen above is already building and
  /// cannot be marked dirty again.
  void _reportReady(bool ready) {
    final generation = _loadGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && generation == _loadGeneration) {
        widget.onReadyChanged(ready);
      }
    });
  }

  Future<void> _load() async {
    final generation = ++_loadGeneration;
    setState(() {
      _loading = true;
      _error = null;
    });
    _reportReady(false);
    try {
      final slots = await widget.controller.loadSlots(
        venue: widget.venue,
        day: widget.date,
        durationMinutes: widget.durationMinutes,
      );
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _slots = slots;
        _loading = false;
      });
      final picked = widget.selectedHour;
      final stillFree =
          picked != null &&
          slots.any((slot) => _isSelected(slot) && _isOpen(slot));
      // An hour that has gone is cleared, not quietly swapped for another
      // one: the reader came back to a different booking than they left.
      if (picked != null && !stillFree) {
        widget.onHourChanged(null);
      } else if (stillFree) {
        // A new duration can change the price of the same published start.
        widget.onSlotChanged?.call(slots.firstWhere(_isSelected));
      }
      _reportReady(stillFree);
      if (stillFree) _revealPicked();
    } catch (error) {
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _slots = const [];
        _loading = false;
        _error = error;
      });
      _reportReady(false);
    }
  }

  /// The picked tile carries the key to be found and beaten by; the
  /// others are left as they are.
  Widget _maybePulse(TimeSlot slot, Widget tile) =>
      widget.reveal && _isSelected(slot)
      ? PulseOnce(key: _picked, child: tile)
      : tile;

  /// Free and still ahead. The server marks an hour free whatever the time
  /// of day, so on today's grid 08:00 stayed tappable at five in the
  /// evening; the club page already hid such hours.
  bool _isOpen(TimeSlot slot) =>
      slot.isAvailable && slot.startsAfter(widget.date, widget.controller.now);

  bool _isSelected(TimeSlot slot) =>
      slot.hour == widget.selectedHour && slot.minute == widget.selectedMinute;

  void _select(TimeSlot slot) {
    widget.onHourChanged(slot.hour);
    widget.onSlotChanged?.call(slot);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      // The shape of the answer, not a spinner: the grid that is coming,
      // in the size it will be, so nothing jumps when it lands.
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < 8; i++)
            Skeleton(
              width: context.scaled(84, max: 1.3),
              height: context.scaled(48, max: 1.3),
              radius: AppTheme.radiusInner,
            ),
        ],
      );
    }
    if (_error != null) {
      return AppCard(
        child: Row(
          children: [
            Expanded(
              child: Text(
                errorText(context, _error!),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ),
            TextButton(onPressed: _load, child: Text(context.l10n.retry)),
          ],
        ),
      );
    }
    if (_slots.isEmpty) {
      return Text(
        context.l10n.noFreeSlots,
        style: context.text.bodySmall?.copyWith(color: context.colors.muted),
      );
    }
    return TimeGrid(
      tiles: [
        for (final slot in _slots)
          _maybePulse(
            slot,
            TimeTile(
              key: ValueKey(
                slot.minute == 0
                    ? 'slot-${slot.hour}'
                    : 'slot-${slot.hour}-${slot.minute}',
              ),
              label: slot.label,
              selected: _isSelected(slot),
              available: _isOpen(slot),
              onTap: () {
                _select(slot);
                _reportReady(true);
              },
            ),
          ),
      ],
    );
  }
}
