import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter/material.dart';
import '../theme/app_icons.dart';

import '../labels.dart';

import '../../l10n/l10n.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';

import '../data/formatters.dart';
import '../models/sport_venue_models.dart';
import '../theme/app_theme.dart';
import 'sport_surface.dart';

/// The «Место» mark: three players and a free place, the place drawn as a
/// ring with a ball's seam in it. The same drawing as the app icon (variant
/// R4, `tool/branding/glyph-r4.svg`), so the first screen continues the
/// icon that was tapped.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 72,
    this.showWordmark = false,
    this.color,
  });

  final double size;
  final bool showWordmark;

  /// The mark's colour. The accent unless the logo sits on the accent.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colors.accent;
    final mark = CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(color: ink),
    );

    if (!showWordmark) {
      return mark;
    }

    // The lockup from the brand page (11 December 2026): the mark, then the
    // word in Geologica 800 to its right. The painted mark spans 208–816 of
    // its 1024 grid, so the box is cropped to what is drawn; the word is
    // sized so that its x-height is half the mark, and the gap is one
    // «player», 0.28 of the mark.
    final drawn = size * 608 / 1024;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: drawn,
          child: OverflowBox(maxWidth: size, maxHeight: size, child: mark),
        ),
        SizedBox(width: drawn * 0.28),
        Text(
          context.l10n.appTitle,
          style: context.text.headlineMedium?.copyWith(
            color: ink,
            fontSize: drawn / 1.02,
            fontWeight: FontWeight.w800,
            height: 1,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.color});

  /// A painter sees no context, so the colour is handed to it.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on the icon's 1024 grid, where the mark spans 208–816.
    canvas.scale(size.width / 1024, size.height / 1024);
    final fill = Paint()..color = color;
    canvas.drawCircle(const Offset(350, 350), 142, fill);
    canvas.drawCircle(const Offset(674, 350), 142, fill);
    canvas.drawCircle(const Offset(350, 674), 142, fill);
    canvas.drawCircle(
      const Offset(674, 674),
      120,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 52
        ..color = color,
    );
    final seam = Path()
      ..moveTo(608, 608)
      ..quadraticBezierTo(684, 674, 608, 740)
      ..moveTo(740, 608)
      ..quadraticBezierTo(664, 674, 740, 740);
    canvas.drawPath(
      seam,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 26
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Wraps a tap that changes a choice so the hand hears it.
///
/// Selection feedback is the quietest of the three — a tick rather than a
/// knock — and it is what a picker, a chip or a stepper is meant to make.
/// Navigation is deliberately left silent: a tab that buzzes every time
/// stops meaning anything.
VoidCallback? withSelectionFeedback(VoidCallback? onTap) {
  if (onTap == null) {
    return null;
  }
  return () {
    HapticFeedback.selectionClick();
    onTap();
  };
}

/// How much weight a button carries.
enum ButtonTone {
  /// Ordinary actions: continue, join, create.
  accent,

  /// The quieter of two choices, or a way out. A flat neutral fill.
  neutral,

  /// Spends money or takes a slot. Dark, and used sparingly — if two of
  /// these sit together, neither reads as final.
  commit,

  /// Destroys something: cancels a paid booking, signs out. Red, and only
  /// ever the confirming button of a question already asked.
  danger,
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.tone = ButtonTone.accent,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final ButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final neutral = tone == ButtonTone.neutral;
    final background = !enabled
        ? context.colors.surfaceRaised
        : switch (tone) {
            ButtonTone.accent => context.colors.accent,
            ButtonTone.neutral => context.colors.surface,
            ButtonTone.commit => context.colors.commit,
            ButtonTone.danger => context.colors.danger,
          };
    final foreground = !enabled
        ? context.colors.muted
        : switch (tone) {
            ButtonTone.accent => context.colors.onAccent,
            ButtonTone.neutral => context.colors.ink,
            // The commit fill is near-black on a light page and near-white
            // on a dark one, so its label cannot follow the accent's.
            ButtonTone.commit => context.colors.onCommit,
            ButtonTone.danger => context.colors.onDanger,
          };

    return SizedBox(
      width: double.infinity,
      height: context.scaled(neutral ? 50 : 56),
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          disabledBackgroundColor: background,
          foregroundColor: foreground,
          disabledForegroundColor: foreground,
          // A white button on a white card is a paragraph. The outline is
          // what separates «Забронировать целиком» and «Отменить бронь»
          // from the cards they sit among.
          // A disabled button keeps an outline: the pale fill alone sank
          // into the page, and «Продолжить» on the sign-in screen read as
          // missing rather than waiting for a phone number.
          side: neutral && enabled
              ? BorderSide(color: context.colors.borderStrong, width: 1.5)
              : !enabled && !isLoading
              ? BorderSide(color: context.colors.faint, width: 1.5)
              : BorderSide.none,
          shape: AppTheme.pill,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: AnimatedSwitcher(
          duration: context.motion(const Duration(milliseconds: 180)),
          child: isLoading
              ? SizedBox(
                  key: ValueKey('loader'),
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    // The label's colour, not the accent's: on a neutral
                    // button both the fill and this were white, so a slow
                    // request left an empty pill.
                    color: foreground,
                  ),
                )
              : Row(
                  key: ValueKey(label),
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 19),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        // A button says what it does; truncated to
                        // "Оплатить свою часть ·…" it no longer does. The
                        // box grows with the text, so a second line fits.
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        // Bold, so the one thing to press reads before the
                        // words around it.
                        style: context.text.titleSmall?.copyWith(
                          color: foreground,
                          letterSpacing: -0.05,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// A step that is not there until the one before it has been answered.
///
/// A form that shows everything at once asks the reader to hold the whole
/// thing in their head before they have decided anything. Each block waits
/// for its turn and arrives in place rather than appearing under the thumb.
class RevealStep extends StatelessWidget {
  const RevealStep({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: context.motion(const Duration(milliseconds: 260)),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: visible
          ? TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: context.motion(const Duration(milliseconds: 240)),
              curve: Curves.easeOut,
              child: child,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 10),
                  child: child,
                ),
              ),
            )
          // Full width even when empty, so the column it sits in does not
          // change shape as steps arrive.
          : const SizedBox(width: double.infinity),
    );
  }
}

/// A tap target the keyboard can reach, and can be seen to have reached.
///
/// Seven of the app's controls were a bare [GestureDetector] — the date
/// cards, the sport tiles, the tabs, the create button, the map markers,
/// the chips, the time cells. A GestureDetector is invisible to focus
/// traversal, so none of them could be reached with a keyboard at all, and
/// nothing was drawn when focus landed anywhere else. This keeps the press
/// feedback the design already has and adds the two things it lacked:
/// a stop in the traversal order, and a ring that says so.
class TapTarget extends StatefulWidget {
  const TapTarget({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = AppTheme.radius,
    this.ringColor,
    this.ringInset = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  /// Draws the ring inside the control's box by this much, for a control
  /// whose visible shape is smaller than its tap area (a tab in the bar):
  /// the ring then hugs the shape instead of running to the bar's clipped
  /// edge.
  final EdgeInsets ringInset;

  /// Overrides the accent ring where the accent is what the control is
  /// drawn on.
  final Color? ringColor;

  @override
  State<TapTarget> createState() => _TapTargetState();
}

class _TapTargetState extends State<TapTarget> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: widget.onTap != null,
      descendantsAreFocusable: false,
      onFocusChange: (value) {
        if (value != _focused) setState(() => _focused = value);
      },
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent || widget.onTap == null) {
          return KeyEventResult.ignored;
        }
        final key = event.logicalKey;
        if (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.space ||
            key == LogicalKeyboardKey.numpadEnter) {
          widget.onTap!();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Stack(
        // Passthrough, so wrapping a control changes nothing about how it is
        // laid out: a plain Stack sizes to its child and pins it top-left,
        // which quietly un-centred every item in the tab bar.
        fit: StackFit.passthrough,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: widget.child,
          ),
          // Only for the keyboard. A finger needs no ring to know what it
          // touched, and on a phone the ring lingered on the last tab tapped.
          if (_focused &&
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional)
            Positioned(
              left: widget.ringInset.left,
              top: widget.ringInset.top,
              right: widget.ringInset.right,
              bottom: widget.ringInset.bottom,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: AppTheme.focusRing(
                    context,
                    widget.radius,
                    color: widget.ringColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A card made of separate blocks with a small gap between them: one fact
/// per block, so the name, the address and the details each read on their
/// own instead of running together on one white sheet.
class BlockCard extends StatelessWidget {
  const BlockCard({super.key, required this.blocks, this.onTap});

  final List<Widget> blocks;
  final VoidCallback? onTap;

  static const gap = 4.0;
  static const inset = 6.0;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(inset),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in blocks.indexed) ...[
          if (index > 0) const SizedBox(height: gap),
          block,
        ],
      ],
    ),
  );
}

/// One block of a [BlockCard]: a tinted panel whose corners follow the
/// card's, less the card's inset.
class InfoBlock extends StatelessWidget {
  const InfoBlock({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppTheme.radius - BlockCard.inset),
    ),
    child: Padding(
      padding: padding,
      child: _InsideBlock(child: child),
    ),
  );

  /// Whether [context] is inside a block: rows there set their labels in
  /// the accent, so the column of names reads apart from the values.
  static bool contains(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InsideBlock>() != null;
}

class _InsideBlock extends InheritedWidget {
  const _InsideBlock({required super.child});

  @override
  bool updateShouldNotify(_InsideBlock oldWidget) => false;
}

class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderColor,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  /// Overrides the white fill, for a card that summarises rather than lists.
  final Color? color;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radius);
    // The card is its own Material, clipped to its corners. Rows inside it
    // (an InkWell, a switch tile) paint their press and hover on the nearest
    // Material: with the fill on a plain box that was the page behind the
    // card, so the highlight was hidden under the card and showed only as
    // grey squares in its rounded-off corners.
    Widget card(Widget inner) => Material(
      color: widget.color ?? context.colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: widget.borderColor == null
            ? BorderSide.none
            : BorderSide(color: widget.borderColor!),
      ),
      child: inner,
    );
    final padded = Padding(padding: widget.padding, child: widget.child);

    if (widget.onTap == null) {
      return card(padded);
    }

    return Stack(
      children: [
        card(
          InkWell(
            onTap: widget.onTap,
            onFocusChange: (value) {
              if (value != _focused) setState(() => _focused = value);
            },
            child: padded,
          ),
        ),
        if (_focused)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: AppTheme.focusRing(context, AppTheme.radius),
              ),
            ),
          ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.text.titleMedium?.copyWith(letterSpacing: -0.15),
            ),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class SportBadge extends StatelessWidget {
  const SportBadge({super.key, required this.sport, this.compact = false});

  final Sport sport;
  final bool compact;

  @override
  Widget build(BuildContext context) => SportPill(
    sportId: sport.id,
    label: sport.name.capitalized,
    compact: compact,
  );
}

/// A sport as a pill: a small picture of its ground and its name, on a card
/// with a border. A coloured dot before a small word was too easy to miss.
class SportPill extends StatelessWidget {
  const SportPill({
    super.key,
    required this.sportId,
    required this.label,
    this.compact = false,
  });

  final String sportId;
  final String label;

  /// Smaller, for a row next to other tags.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final picture = context.scaled(compact ? 28 : 36, max: 1.3);
    return Container(
      padding: EdgeInsets.fromLTRB(4, 4, compact ? 12 : 14, 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(compact ? 12 : 14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(compact ? 8 : 10),
            child: SizedBox(
              width: picture,
              height: picture,
              child: SportSurface(sportId: sportId),
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall?.copyWith(color: colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small word on a card: what a club has, how much is free, which sport.
///
/// One look for all of them. The club screen alone had three — full-colour
/// sport chips, outlined amenity chips with a tick, pale tags — so nothing
/// said which of them mattered.
class InfoTag extends StatelessWidget {
  const InfoTag({super.key, required this.label, this.dot, this.live = false});

  final String label;

  /// A sport's colour, as a dot before the word: the colour stays the sport's
  /// mark without turning the chip into a block of paint.
  final Color? dot;

  /// The one fact on the card that answers the reader's question — free
  /// hours on the chosen day — set in the accent.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: live ? colors.accentSoft : colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(
                color: live ? colors.accent : colors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SelectableChip extends StatelessWidget {
  const SelectableChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.color,
    this.icon,
    this.action = false,
  });

  final String label;
  final bool selected;

  /// Drawn before the label.
  final IconData? icon;

  /// A chip that opens something (the filters sheet) rather than picking a
  /// value: outlined in the accent, so it is not read as one more sport in
  /// the row beside it.
  final bool action;

  /// Omit it for a chip that only reports a state and cannot be changed by
  /// tapping — a preference is not something to lose by accident.
  final VoidCallback? onTap;

  /// The fill a chosen chip takes. A sport passes its own ground here, so a
  /// row of filters is a row of sports rather than a row of the same blue.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? (color == null ? context.colors.onAccent : Colors.white)
        : action
        ? context.colors.accent
        : context.colors.ink;
    return Semantics(
      // Colour alone tells a sighted reader which chip is on; a screen
      // reader needs to be told.
      selected: selected,
      button: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: withSelectionFeedback(onTap),
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          // A chip with no handler takes no touches, so it cannot ripple or
          // look pressable.
          excludeFromSemantics: onTap == null,
          child: Container(
            height: context.scaled(44),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: selected
                  ? (color ?? context.colors.accent)
                  : context.colors.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              // A hairline, not the strong outline of a secondary button:
              // «Вечер» and «Отменить бронь» were drawn the same way, so a
              // filter could not be told from an action.
              border: selected
                  ? null
                  : action
                  ? Border.all(color: context.colors.accent, width: 1.5)
                  : Border.all(color: context.colors.border, width: 1),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    maxLines: 1,
                    style: context.text.labelLarge?.copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The venue's surface, as a picture.
///
/// Nothing is written on top of it: white text over pitch markings never
/// reads cleanly, so the name and address sit under the image in ink where
/// the card owns them.
/// Gives way under the thumb.
///
/// A ripple says a tap landed; a card that dips says the card itself is the
/// thing you are pressing. It is 2% and 90ms — enough to feel, not enough to
/// notice.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// Off for a card that does not open anything: a dip promises a
  /// destination.
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (mounted && _down != value) {
      setState(() => _down = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listener, not GestureDetector: the child already handles the tap, and
    // a second handler here would open the next screen twice. This only
    // watches the pointer to know when to dip.
    return Listener(
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: widget.enabled ? (_) => _set(false) : null,
      onPointerCancel: widget.enabled ? (_) => _set(false) : null,
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: context.motion(const Duration(milliseconds: 90)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class VenueHero extends StatelessWidget {
  const VenueHero({
    super.key,
    required this.venue,
    this.height = 116,
    this.flies = true,
    this.sportId,
  });

  final Venue venue;
  final double height;

  /// The sport to draw, when the club has several and one has been chosen.
  /// Otherwise the club's first.
  final String? sportId;

  /// Whether this one takes part in the flight between screens. Two pictures
  /// of the same club on one screen would both claim the tag and Flutter
  /// would refuse to fly either, so a list that repeats a club turns it off.
  final bool flies;

  @override
  Widget build(BuildContext context) {
    final picture = Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: SportSurface(sportId: primarySportId(venue, filterId: sportId)),
    );
    return flies ? Hero(tag: venueHeroTag(venue), child: picture) : picture;
  }
}

/// The tag a club's picture flies under. A list row and the screen it opens
/// share it, so the thumbnail grows into the header instead of the screen
/// cutting to a new one.
String venueHeroTag(Venue venue) => 'venue-picture-${venue.id}';

class BookingSummaryRows extends StatelessWidget {
  const BookingSummaryRows({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: summaryRowsDivided(context, [
        SummaryRow(
          label: context.l10n.summaryDate,
          value: AppFormatters.dateFull(draft.date),
        ),
        SummaryRow(label: context.l10n.summaryTime, value: draft.timeRange),
        SummaryRow(
          label: context.l10n.summaryVenue,
          value: draft.venue.name.capitalized,
        ),
        // What the reader is weighing here is money: four shares at 525,
        // not «Игроки 4».
        SummaryRow(
          label: draft.mode == PaymentMode.split
              ? context.l10n.summaryShares
              : context.l10n.summaryPlayers,
          value: draft.mode == PaymentMode.split
              ? context.l10n.sharesTimesPrice(
                  draft.players,
                  AppFormatters.money(draft.sharePrice),
                )
              : '${draft.players}',
        ),
        SummaryRow(
          label: context.l10n.summaryTotal,
          value: AppFormatters.money(draft.totalPrice),
          highlight: true,
        ),
        // Paying in full, the reader pays the whole total, which the row
        // above already says. A «Ваша доля» of a quarter beside a button
        // for the whole sum read as a mistake in the price.
        if (draft.mode == PaymentMode.split)
          SummaryRow(
            label: context.l10n.summaryYourShare,
            value: AppFormatters.money(draft.sharePrice),
            accent: true,
          ),
      ]),
    );
  }
}

/// Summary rows with a hairline between them. The label sits at one edge
/// and the value at the other, and without a line the eye had a long way to
/// travel across white to pair them.
List<Widget> summaryRowsDivided(BuildContext context, List<Widget> rows) => [
  for (final (i, row) in rows.indexed) ...[
    if (i > 0) Divider(height: 1, thickness: 1, color: context.colors.border),
    row,
  ],
];

class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.highlight = false,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool highlight;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The label takes the width it needs, up to a ceiling, and the
            // value takes all the rest, right-aligned, so every value stops at
            // the same edge. A fixed three-to-seven split did that too, but
            // left the label a third of the row: «Стоимость с человека» broke
            // over two lines beside a value four characters long.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.5),
              child: Text(
                label,
                style: context.text.labelMedium?.copyWith(
                  color: InfoBlock.contains(context)
                      ? context.colors.accent
                      : context.colors.muted,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: context.text.bodyMedium?.copyWith(
                  // Emphasis is weight, not colour: blue is kept for what
                  // can be tapped, and a price is not a link.
                  color: context.colors.ink,
                  fontWeight: highlight || accent
                      ? FontWeight.w700
                      : FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a snack is reporting, which decides what the hand feels.
enum SnackTone {
  /// A notice with no outcome attached: a stub, a hint, nothing happened.
  plain,

  /// Something went through — a booking paid, a game created. Worth a knock.
  done,

  /// Something would not go through. A heavier one, so a failed payment
  /// never feels the same as a success the reader half-saw.
  failed,
}

void showAppSnack(
  BuildContext context,
  String message, {
  SnackTone tone = SnackTone.plain,
}) {
  switch (tone) {
    case SnackTone.plain:
      break;
    case SnackTone.done:
      HapticFeedback.mediumImpact();
    case SnackTone.failed:
      HapticFeedback.heavyImpact();
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      // The text colour is named here on purpose: Material's own snack style
      // is written for a dark plate, so on a light one it turns invisible.
      content: Text(
        message,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onCommit,
        ),
      ),
      behavior: SnackBarBehavior.floating,
      backgroundColor: context.colors.commit,
      elevation: 0,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: const StadiumBorder(),
    ),
  );
}

/// The one header every inner screen uses: a way back on the left, a small
/// title in the middle, and room on the right for what the screen offers.
///
/// Before it there were two kinds of header (a large title on the left and
/// a small one in the middle) and five hand-made copies of the second, each
/// with its own spacing. One widget keeps them the same.
class ScreenTitleBar extends StatelessWidget {
  const ScreenTitleBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 12),
  });

  final String title;
  final String? subtitle;

  /// Shows the round back button. Every inner screen has one, on the left,
  /// where a thumb reaches it.
  final VoidCallback? onBack;

  /// After the title. For what the screen does, not for leaving it. Keep it
  /// to one round button, so the title stays centred.
  final Widget? trailing;

  /// Screens whose list already pads its children pass [EdgeInsets.zero].
  final EdgeInsetsGeometry padding;

  /// The width of a round button, kept empty on a side that has none so the
  /// title sits in the middle of the screen, not of the space left over.
  static const double _sideWidth = 48;

  @override
  Widget build(BuildContext context) {
    final back = onBack;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          SizedBox(
            width: _sideWidth,
            child: back == null ? null : BackCircleButton(onTap: back),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(width: _sideWidth, child: trailing),
        ],
      ),
    );
  }
}

/// Holds the actions pinned to the bottom of a flow.
///
/// A bar positioned over a scroll view needs a ground of its own: without
/// one the content slides up through the buttons and both become
/// unreadable. The short fade above it keeps the join from reading as a
/// hard edge.
class PinnedActionBar extends StatelessWidget {
  const PinnedActionBar({super.key, required this.child, this.onHeight});

  final Widget child;

  /// Reports the bar's laid-out height, so the scrolling content behind it
  /// can reserve exactly that much and no guessed constant has to be kept
  /// in step with the buttons — which grow with the system font.
  final ValueChanged<double>? onHeight;

  @override
  Widget build(BuildContext context) {
    // A solid ground with a hairline, not a fade: through a 28-point fade
    // the outline of the button scrolling underneath showed as a stray arc
    // above the bar, which read as a layout fault.
    final bar = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.bg,
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: child,
    );
    return onHeight == null
        ? bar
        : _MeasureHeight(onHeight: onHeight!, child: bar);
  }
}

/// Reports its child's height after every layout.
///
/// A bar that floats over a scroll view has to tell that view how much room
/// to leave, and only layout knows: the buttons inside it are sized by the
/// reader's font setting.
class _MeasureHeight extends SingleChildRenderObjectWidget {
  const _MeasureHeight({required this.onHeight, required super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _MeasureHeightBox(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _MeasureHeightBox renderObject,
  ) {
    renderObject.onHeight = onHeight;
  }
}

class _MeasureHeightBox extends RenderProxyBox {
  _MeasureHeightBox(this.onHeight);

  ValueChanged<double> onHeight;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (_reported != height) {
      _reported = height;
      // The listener rebuilds the screen, which cannot happen during layout.
      SchedulerBinding.instance.addPostFrameCallback((_) => onHeight(height));
    }
  }
}

/// One booking as a row: the date as a block, the venue, and its status.
class BookingRow extends StatelessWidget {
  const BookingRow({super.key, required this.booking, this.onTap});

  final Booking booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // A cancelled booking used to look exactly like a live one — same white
    // card, same blue date block — with the word «отменена» tucked into the
    // grey line beside the time. The row steps back instead: a quiet card,
    // a grey date block, the name in muted ink, and the status said as a
    // status rather than as an aside.
    final over = !booking.isActive;
    final collecting =
        booking.isCollectingShares &&
        booking.shares.isNotEmpty &&
        booking.paidShares < booking.shares.length;
    return AppCard(
      key: ValueKey('booking-row-${booking.id}'),
      onTap: onTap,
      color: over ? context.colors.bgAlt : null,
      child: Row(
        children: [
          Container(
            width: context.scaled(56),
            height: context.scaled(62),
            decoration: BoxDecoration(
              color: over
                  ? context.colors.surfaceRaised
                  : context.colors.accentSoft,
              borderRadius: BorderRadius.circular(AppTheme.radiusNested),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppFormatters.weekdayShort(booking.draft.date),
                  style: context.text.labelSmall?.copyWith(
                    color: over ? context.colors.muted : context.colors.accent,
                  ),
                ),
                Text(
                  '${booking.draft.date.day}',
                  style: context.text.titleLarge?.copyWith(
                    color: over ? context.colors.muted : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        booking.draft.venue.name.capitalized,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall?.copyWith(
                          color: over ? context.colors.muted : null,
                        ),
                      ),
                    ),
                    if (over) ...[
                      const SizedBox(width: 8),
                      StatusChip(label: bookingStatusText(context, booking)),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  over
                      ? booking.draft.timeRange
                      : context.l10n.bookingRowSubtitle(
                          booking.draft.timeRange,
                          bookingStatusText(context, booking),
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.muted,
                  ),
                ),
                // The one date that can undo the booking. It was said in a
                // notification and on the booking's own screen, never in
                // the list where the organiser looks first.
                if (collecting) ...[
                  const SizedBox(height: 6),
                  Row(
                    key: ValueKey('booking-row-deadline-${booking.id}'),
                    children: [
                      Icon(
                        AppIcons.clock,
                        size: 14,
                        color: context.colors.warning,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          context.l10n.collectSharesBy(
                            AppFormatters.moment(booking.deadline),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelSmall?.copyWith(
                            color: context.colors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null)
            Icon(AppIcons.chevronRight, color: context.colors.muted),
        ],
      ),
    );
  }
}

/// A state said as a state: a word on its own ground, not an aside in a
/// grey line that the eye reads as part of the time.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.error.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(color: context.colors.danger),
      ),
    );
  }
}

/// Shakes its child sideways once each time [trigger] changes.
///
/// For an answer that is missing when the reader presses on: the field
/// turning red says what is wrong, the shake says where to look, which on
/// a long form is the half that colour alone does not do. A third of a
/// second and eight points, fading out. With «уменьшение движения» only the
/// colour is left.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  /// Bump it to shake. The first value shakes nothing.
  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this);

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
      final duration = context.motion(const Duration(milliseconds: 360));
      if (duration > Duration.zero) {
        _shake
          ..duration = duration
          ..forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    child: widget.child,
    builder: (context, child) {
      final t = _shake.value;
      // Three swings, each smaller than the last; at rest, none.
      final dx = t == 0 || t == 1
          ? 0.0
          : math.sin(t * math.pi * 6) * 8 * (1 - t);
      return Transform.translate(offset: Offset(dx, 0), child: child);
    },
  );
}

/// Swells once and settles when asked, to show the eye where to land.
///
/// The form opened from a tapped hour scrolls to that hour and beats it
/// once: the hour is already picked, and this is where it went.
class PulseOnce extends StatefulWidget {
  const PulseOnce({super.key, required this.child});

  final Widget child;

  @override
  State<PulseOnce> createState() => PulseOnceState();
}

class PulseOnceState extends State<PulseOnce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    value: 1,
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.08,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.08,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 60,
    ),
  ]).animate(_beat);

  void play() {
    final duration = context.motion(const Duration(milliseconds: 420));
    if (duration > Duration.zero) {
      _beat
        ..duration = duration
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// Free hours said the same way wherever a club is listed: the first two
/// and how many more, «19:00 · 20:00 · ещё 2». With [today], led by
/// «сегодня» for a list that has no day above it.
String freeHoursLabel(
  BuildContext context,
  List<TimeSlot> free, {
  bool today = false,
}) {
  const named = 2;
  if (free.isEmpty) {
    return context.l10n.freeHoursToday(0);
  }
  final hours = [
    for (final slot in free.take(named)) slot.label,
    if (free.length > named) context.l10n.moreVenues(free.length - named),
  ].join(' · ');
  return today ? context.l10n.todayHours(hours) : hours;
}

/// An icon that changes meaning — waiting to paid, say — without a jump.
///
/// The old mark fades and blurs out while the new one fades in from a
/// little smaller and sharpens, so the eye reads one mark turning into
/// another rather than two marks blinking. When [pulse] is on and the icon
/// changes, the new one swells once and settles: a small «it went through»
/// for a change the reader did not cause on this screen. All of it is
/// skipped with «уменьшение движения».
class IconSwap extends StatefulWidget {
  const IconSwap({
    super.key,
    required this.icon,
    required this.color,
    this.size,
    this.pulse = false,
  });

  final IconData icon;
  final Color color;
  final double? size;

  /// Swell once when the icon changes to this one.
  final bool pulse;

  @override
  State<IconSwap> createState() => _IconSwapState();
}

class _IconSwapState extends State<IconSwap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    value: 1,
  );

  /// Up by a sixth and back: enough to catch the eye at 18 pt, over before
  /// the reader has moved on.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.16,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.16,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 60,
    ),
  ]).animate(_beat);

  @override
  void didUpdateWidget(IconSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && oldWidget.icon != widget.icon) {
      final duration = context.motion(const Duration(milliseconds: 320));
      if (duration > Duration.zero) {
        _beat
          ..duration = duration
          ..forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: AnimatedSwitcher(
        duration: context.motion(const Duration(milliseconds: 180)),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final t = animation.value;
            final blur = (1 - t) * 3;
            return Opacity(
              opacity: t.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 0.8 + 0.2 * t,
                child: blur < 0.01
                    ? child
                    : ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: blur,
                          sigmaY: blur,
                        ),
                        child: child,
                      ),
              ),
            );
          },
        ),
        child: Icon(
          widget.icon,
          key: ValueKey(widget.icon),
          size: widget.size,
          color: widget.color,
        ),
      ),
    );
  }
}

/// Swaps one view for another the way a new screen arrives: the new one
/// fades in rising a little, the old one fades out. For changes that are
/// not a new screen but read as one — a tab, or a link that finishes
/// loading — so they do not snap.
///
/// Give each view its own key; a child with the same key is only rebuilt,
/// not swapped.
class RiseFadeSwitcher extends StatelessWidget {
  const RiseFadeSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: context.motion(duration),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// The round back button used at the top of a pushed screen.
class BackCircleButton extends StatelessWidget {
  const BackCircleButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: context.l10n.back,
      onPressed: onTap,
      icon: const Icon(AppIcons.chevronLeft),
      style: IconButton.styleFrom(
        backgroundColor: context.colors.surface,
        foregroundColor: context.colors.ink,
      ),
    );
  }
}

/// Something the screen could not load, said once, with a way to ask again.
///
/// Without it a failed request looked like one still in progress: a count
/// that read «считаем…» and placeholders that shimmered for ever.
class RetryNotice extends StatefulWidget {
  const RetryNotice({super.key, required this.message, required this.onRetry});

  final String message;
  final FutureOr<void> Function() onRetry;

  @override
  State<RetryNotice> createState() => _RetryNoticeState();
}

class _RetryNoticeState extends State<RetryNotice> {
  /// While the retry runs the button turns into a spinner and takes no more
  /// presses: before, nothing showed it had been pressed, so it was pressed
  /// again and again.
  bool _retrying = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await widget.onRetry();
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.message,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (_retrying)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.colors.accent,
                  semanticsLabel: context.l10n.loading,
                ),
              ),
            )
          else
            TextButton(onPressed: _retry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}

/// What a screen shows when a list comes back empty.
///
/// Always says why it is empty and, when a filter caused it, offers the way
/// out — an empty screen with no explanation and no exit leaves the reader
/// guessing whether the app is broken.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.accentSoft,
            ),
            child: Icon(icon, color: context.colors.accent, size: 26),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.text.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.muted,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            PrimaryButton(
              label: actionLabel!,
              tone: ButtonTone.neutral,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Asks before something irreversible happens, and answers true if the
/// reader said yes.
///
/// A paid booking used to disappear on a single tap of a button sitting
/// under the thumb, with nothing between the tap and the refund rules. This
/// is that missing step: it names what is about to go, and puts the way out
/// under the thumb instead.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  ButtonTone tone = ButtonTone.danger,
}) async {
  final answer = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppTheme.radiusSheet),
      ),
    ),
    // Everything inside reads [sheetContext], not the caller's. A sheet
    // outlives the tap that opened it: cancel a booking and the screen
    // underneath goes away while the sheet is still on screen, and a theme
    // looked up through a dead element takes the whole frame down with it.
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sheetContext.colors.ink.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: sheetContext.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: sheetContext.text.bodyMedium?.copyWith(
                  color: sheetContext.colors.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                key: const ValueKey('confirm-yes'),
                label: confirmLabel,
                tone: tone,
                onPressed: () => Navigator.pop(sheetContext, true),
              ),
              const SizedBox(height: 10),
              // Second, and neutral: the reader arrived here by accident far
              // more often than on purpose.
              PrimaryButton(
                key: const ValueKey('confirm-no'),
                label: cancelLabel ?? sheetContext.l10n.cancel,
                tone: ButtonTone.neutral,
                onPressed: () => Navigator.pop(sheetContext, false),
              ),
            ],
          ),
        ),
      );
    },
  );
  return answer ?? false;
}

/// Two weeks of days as a scrolling strip, one of them chosen.
class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.now,
    required this.selected,
    required this.onSelect,
    this.days = 14,
  });

  final DateTime now;

  /// The chosen day, or null while the reader has not chosen one. Nothing is
  /// highlighted then, so the strip asks a question instead of answering it.
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;
  final int days;

  @override
  Widget build(BuildContext context) {
    final start = DateTime(now.year, now.month, now.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Two weeks can cross a month, and a bare "1" after a "31" is a
        // riddle. The month of the day you are on answers it.
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            AppFormatters.monthSpan(
              DateTime(now.year, now.month, now.day),
              DateTime(now.year, now.month, now.day + days - 1),
            ),
            style: context.text.labelSmall?.copyWith(
              color: context.colors.muted,
            ),
          ),
        ),
        SizedBox(
          height: context.scaled(88, max: 1.45),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final date = start.add(Duration(days: index));
              return _DayCard(
                key: ValueKey('day-${date.toIso8601String().substring(0, 10)}'),
                date: date,
                isSelected:
                    selected != null && DateUtils.isSameDay(date, selected),
                isToday: index == 0,
                onTap: withSelectionFeedback(() => onSelect(date)),
              );
            },
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemCount: days,
          ),
        ),
      ],
    );
  }
}

/// One day in [DateStrip]. The chosen one grows and fills: on a screen where
/// every later step depends on the date, the date should be the thing your eye
/// lands on first.
class _DayCard extends StatelessWidget {
  const _DayCard({
    super.key,
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: isSelected,
      button: true,
      child: TapTarget(
        onTap: onTap,
        radius: 20,
        child: AnimatedContainer(
          duration: context.motion(const Duration(milliseconds: 180)),
          curve: Curves.easeOut,
          width: context.scaled(isSelected ? 74 : 60, max: 1.3),
          decoration: BoxDecoration(
            color: isSelected ? colors.accent : colors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radius),
            border: Border.all(
              color: isSelected ? colors.accent : colors.border,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppFormatters.weekdayShort(date),
                style: context.text.labelSmall?.copyWith(
                  color: isSelected
                      ? colors.onAccent.withValues(alpha: 0.85)
                      : colors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${date.day}',
                style:
                    (isSelected
                            ? context.text.headlineSmall
                            : context.text.titleLarge)
                        ?.copyWith(
                          color: isSelected ? colors.onAccent : colors.ink,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          height: 1.1,
                        ),
              ),
              if (isToday) ...[
                const SizedBox(height: 4),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? colors.onAccent : colors.accent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// How long the court is wanted for, in half-hour steps.
///
/// It used to be three chips — an hour, an hour and a half, two hours — and
/// anyone wanting two and a half could not say so. Clubs sell in half-hour
/// blocks, so that is the step; the range runs to four hours, which is
/// longer than anything gets played.
class DurationPicker extends StatelessWidget {
  const DurationPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  static const _step = 30;
  static const _min = 60;
  static const _max = 240;

  @override
  Widget build(BuildContext context) {
    // The same shape as «сколько игроков» below it: the value on the left,
    // the pair of buttons together on the right, within a thumb of each other.
    return Row(
      children: [
        Expanded(
          child: Text(
            durationText(context, value),
            style: context.text.titleLarge,
          ),
        ),
        StepperButton(
          key: const ValueKey('duration-minus'),
          icon: AppIcons.minus,
          label: context.l10n.durationShorter,
          enabled: value > _min,
          onTap: withSelectionFeedback(() => onChanged(value - _step))!,
        ),
        const SizedBox(width: 10),
        StepperButton(
          key: const ValueKey('duration-plus'),
          icon: AppIcons.plus,
          label: context.l10n.durationLonger,
          enabled: value < _max,
          onTap: withSelectionFeedback(() => onChanged(value + _step))!,
        ),
      ],
    );
  }
}

/// The round − and + of a stepper. Three screens drew their own; this is
/// the one they share.
class StepperButton extends StatelessWidget {
  const StepperButton({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;

  /// An icon on its own says nothing out loud.
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: label,
      onPressed: enabled ? onTap : null,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: enabled
            ? context.colors.accent
            : context.colors.surfaceRaised,
        disabledBackgroundColor: context.colors.surfaceRaised,
        foregroundColor: context.colors.onAccent,
        disabledForegroundColor: context.colors.muted,
      ),
    );
  }
}

/// One time in a [TimeGrid].
class TimeTile extends StatelessWidget {
  const TimeTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.available = true,
    this.caption,
  });

  final String label;
  final bool selected;
  final bool available;
  final VoidCallback? onTap;

  /// A second, smaller line under the time, such as the price of the hour.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return TapTarget(
      onTap: available ? withSelectionFeedback(onTap) : null,
      radius: AppTheme.radiusNested,
      child: Semantics(
        selected: selected,
        button: available,
        enabled: available,
        child: AnimatedContainer(
          duration: context.motion(const Duration(milliseconds: 150)),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            // A free hour is a card on the page, like everything else that
            // can be tapped: the fill marks it, so the line round it can be
            // thin and stop competing with the time.
            color: selected
                ? context.colors.accent
                : available
                ? context.colors.surface
                : context.colors.ink.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(AppTheme.radiusInner),
            border: Border.all(
              // Nothing but this line says where a free hour is: at 12% of
              // the ink it sat near 1.3:1 on the page, and a boundary that
              // identifies a control owes 3:1.
              color: selected
                  ? context.colors.accent
                  : available
                  ? context.colors.borderStrong
                  : context.colors.faint,
              width: 1,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.text.titleSmall?.copyWith(
                    color: selected
                        ? context.colors.onAccent
                        : available
                        ? context.colors.ink
                        : context.colors.muted,
                    decoration: available ? null : TextDecoration.lineThrough,
                  ),
                ),
                if (caption != null)
                  Text(
                    caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelSmall?.copyWith(
                      color: selected
                          ? context.colors.onAccent
                          : context.colors.muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Times, three to a row, every one of them visible.
class TimeGrid extends StatelessWidget {
  const TimeGrid({super.key, required this.tiles, this.height = 52});

  final List<Widget> tiles;

  /// Height of a tile before the system text size is applied; taller when
  /// the tiles carry a second line.
  final double height;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      // A fixed aspect ratio would keep the tile the same height however
      // large the time inside it is set to print.
      mainAxisExtent: context.scaled(height),
      children: tiles,
    );
  }
}

/// One club as a row: the pitch it offers, where it is, what it costs.
///
/// The same row wherever a club has to be chosen from several, because
/// choosing between them means comparing them, and two different layouts
/// for the same comparison make it harder than it is.
class VenueRow extends StatelessWidget {
  const VenueRow({
    super.key,
    required this.venue,
    required this.sport,
    required this.selected,
    required this.onTap,
    this.color,
    this.bordered = true,
    this.trailing,
    this.freeHours,
  });

  final Venue venue;

  /// Today's free hours, where the list knows them. The same tag the home
  /// shows, so a club reads the same on the map's list as on the home.
  final List<TimeSlot>? freeHours;

  /// Which of the club's sports to draw. Under a filter it is the filtered
  /// one — a club listed under hockey drawing a football pitch reads as the
  /// wrong club.
  final Sport? sport;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  /// Off where the rows already sit on a card of their own, such as the
  /// search sheet: there a frame round each row was a frame inside a frame,
  /// and a line between rows is enough.
  final bool bordered;

  /// Defaults to a chevron, for a row that opens something. A picker passes
  /// its own mark instead.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        color: color,
        borderColor: selected
            ? context.colors.accent
            : bordered
            ? context.colors.border
            : Colors.transparent,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusInner),
              child: SizedBox(
                width: context.scaled(56),
                height: context.scaled(56),
                child: SportSurface(sportId: sport?.id ?? 'football'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    venue.name.capitalized,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    venue.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (kShowClubRatings && !venue.isPublic) ...[
                        Icon(
                          AppIcons.star,
                          size: 15,
                          color: context.colors.ink,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppFormatters.decimal(venue.rating),
                          style: context.text.labelSmall,
                        ),
                        const SizedBox(width: 10),
                      ],
                      // Flexible: on a 320 pt screen with a large system
                      // font «1 600 ₽/час» ran past the edge of the row.
                      Flexible(
                        child: Text(
                          venue.isPublic
                              ? context.l10n.freeOfCharge
                              : context.l10n.pricePerHour(
                                  AppFormatters.money(venue.pricePerHour),
                                ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelSmall?.copyWith(
                            color: context.colors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (freeHours case final free? when !venue.isPublic) ...[
                    const SizedBox(height: 6),
                    InfoTag(
                      label: freeHoursLabel(context, free, today: true),
                      live: true,
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                Icon(AppIcons.chevronRight, color: context.colors.muted),
          ],
        ),
      ),
    );
  }
}

/// «В календарь» and «Маршрут» side by side, under a booking or a game.
///
/// Booking services put both right after the booking is made: a game in the
/// calendar is not forgotten, and the way to the club is one tap.
class PlanActions extends StatelessWidget {
  const PlanActions({
    super.key,
    required this.title,
    required this.start,
    required this.durationMinutes,
    required this.venue,
  });

  final String title;
  final DateTime start;
  final int durationMinutes;
  final Venue venue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            key: const ValueKey('add-to-calendar'),
            label: context.l10n.addToCalendar,
            icon: AppIcons.calendarDays,
            tone: ButtonTone.neutral,
            onPressed: () => _addToCalendar(context),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: PrimaryButton(
            key: const ValueKey('open-route'),
            label: context.l10n.openRoute,
            icon: AppIcons.mapPin,
            tone: ButtonTone.neutral,
            onPressed: () => _openRoute(context),
          ),
        ),
      ],
    );
  }

  DateTime get _end => start.add(Duration(minutes: durationMinutes));

  Future<void> _addToCalendar(BuildContext context) async {
    final failed = context.l10n.linkOpenFailed;
    final location = '${venue.name.capitalized}, ${venue.address}';
    try {
      if (kIsWeb) {
        // No system calendar to hand an event to in a browser: Google
        // Calendar's new-event page, filled in, is the nearest thing.
        await launchUrl(
          googleCalendarLink(title, start, _end, location),
          mode: LaunchMode.externalApplication,
        );
        return;
      }
      final added = await Add2Calendar.addEvent2Cal(
        Event(
          title: title,
          location: location,
          startDate: start,
          endDate: _end,
        ),
      );
      if (!added && context.mounted) {
        showAppSnack(context, failed, tone: SnackTone.failed);
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnack(context, failed, tone: SnackTone.failed);
      }
    }
  }

  Future<void> _openRoute(BuildContext context) async {
    final failed = context.l10n.linkOpenFailed;
    final opened = await launchUrl(
      routeLink(venue),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!opened && context.mounted) {
      showAppSnack(context, failed, tone: SnackTone.failed);
    }
  }
}

/// A route to the club in Yandex Maps: the app if it is installed, the site
/// if not.
Uri routeLink(Venue venue) => Uri.https('yandex.ru', '/maps/', {
  'rtext': '~${venue.latitude},${venue.longitude}',
  'rtt': 'auto',
});

/// Google Calendar's new-event page with the event filled in. Times are
/// Moscow wall-clock, the way the app keeps them.
Uri googleCalendarLink(
  String title,
  DateTime start,
  DateTime end,
  String location,
) {
  String stamp(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}'
      '${t.month.toString().padLeft(2, '0')}'
      '${t.day.toString().padLeft(2, '0')}T'
      '${t.hour.toString().padLeft(2, '0')}'
      '${t.minute.toString().padLeft(2, '0')}00';
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': title,
    'dates': '${stamp(start)}/${stamp(end)}',
    'ctz': 'Europe/Moscow',
    'location': location,
  });
}

/// Two answers to one question, side by side, the chosen one filled: «Для
/// своих / Нужны игроки» on a booking, «Я игрок / Я клуб» at sign-in. One
/// drawing for both, so the app asks a two-way question one way.
class TwoWaySwitch extends StatelessWidget {
  const TwoWaySwitch({
    super.key,
    required this.second,
    required this.onChanged,
    required this.firstTitle,
    required this.secondTitle,
    this.firstHint,
    this.secondHint,
    this.firstKey,
    this.secondKey,
  });

  /// Whether the second answer is the chosen one.
  final bool second;

  /// Null while the choice cannot be changed.
  final ValueChanged<bool>? onChanged;
  final String firstTitle;
  final String secondTitle;
  final String? firstHint;
  final String? secondHint;
  final Key? firstKey;
  final Key? secondKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget option({
      required Key? key,
      required bool value,
      required String title,
      required String? hint,
    }) {
      final selected = second == value;
      final change = onChanged;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: TapTarget(
            key: key,
            radius: AppTheme.radiusInner,
            onTap: change == null
                ? null
                : withSelectionFeedback(() => change(value)),
            child: AnimatedContainer(
              duration: context.motion(const Duration(milliseconds: 160)),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                color: selected ? colors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusInner),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.text.titleSmall?.copyWith(
                      color: selected ? colors.onAccent : colors.ink,
                    ),
                  ),
                  if (hint != null)
                    Text(
                      hint,
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall?.copyWith(
                        color: selected
                            ? colors.onAccent.withValues(alpha: 0.85)
                            : colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusNested),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          option(
            key: firstKey,
            value: false,
            title: firstTitle,
            hint: firstHint,
          ),
          option(
            key: secondKey,
            value: true,
            title: secondTitle,
            hint: secondHint,
          ),
        ],
      ),
    );
  }
}
