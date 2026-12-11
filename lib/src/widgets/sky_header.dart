import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The top of a tab: the app's colour running under the status bar, the
/// screen's name at display size on it, and an object breaking out of it.
///
/// It draws no colour itself: the screen puts it on a [SkyWash].
class SkyHeader extends StatelessWidget {
  const SkyHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.trailing,
    this.child,
  });

  final String title;
  final String? subtitle;

  /// The small line above the title that says what kind of thing follows —
  /// the date over a list of games, for instance.
  final String? eyebrow;

  /// What the screen does, not how to leave it.
  final Widget? trailing;

  /// Anything that belongs on the colour rather than on the page — a search
  /// field, a row of pills.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;

    // No colour of its own: it sits on a [SkyWash], which runs the blue on
    // past the header and fades it into the page.
    return SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // A short header would compress the wash into a bar with a visible
          // end. The floor gives the fade room to be a fade.
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: topInset + context.scaled(118, max: 1.3),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, topInset + 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (eyebrow != null) ...[
                              Text(
                                eyebrow!,
                                style: AppTheme.eyebrow(
                                  context,
                                  context.colors.onSky.withValues(alpha: 0.75),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            // Upper case: this is the one word the screen is
                            // about, and it should read as a poster rather
                            // than as a row of navigation.
                            Text(
                              title,
                              style: context.text.headlineMedium?.copyWith(
                                color: context.colors.onSky,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                subtitle!,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.onSky.withValues(
                                    alpha: 0.88,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 12),
                        trailing!,
                      ],
                    ],
                  ),
                  if (child != null) ...[
                    SizedBox(height: context.scaled(18, max: 1.3)),
                    child!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The blue behind a tab's top. Solid under the title, then lighter and
/// lighter down to a little under half the screen, where it is the page.
///
/// It lies behind the whole screen rather than inside the header, so cards
/// and the map below are drawn over the fade, and it moves up with the list.
class SkyWash extends StatefulWidget {
  const SkyWash({super.key, required this.child, this.followsScroll = true});

  final Widget child;

  /// False where the screen under the header does not scroll as one, such
  /// as a map with a sheet over it.
  final bool followsScroll;

  @override
  State<SkyWash> createState() => _SkyWashState();
}

class _SkyWashState extends State<SkyWash> {
  double _offset = 0;

  bool _onScroll(ScrollNotification notification) {
    if (!widget.followsScroll ||
        notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    // Pulling down to refresh keeps the top filled.
    final offset = math.max(0.0, notification.metrics.pixels);
    if (offset != _offset) setState(() => _offset = offset);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final height = math.max(
      MediaQuery.sizeOf(context).height * 0.45,
      topInset + 260,
    );
    // Solid for the first third, then many stops along an ease-out curve,
    // so the fade has no visible band.
    const fadeFrom = 0.32;
    const steps = 10;
    final washColors = <Color>[colors.skyTop, colors.skyTop];
    final stops = <double>[0, fadeFrom];
    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      final eased = 1 - (1 - t) * (1 - t);
      final blue = Color.lerp(
        colors.skyTop,
        colors.skyLow,
        math.min(t * 2, 1),
      )!;
      washColors.add(Color.lerp(blue, colors.bg, eased)!);
      stops.add(fadeFrom + (1 - fadeFrom) * t);
    }
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Stack(
        children: [
          Positioned(
            top: -_offset,
            left: 0,
            right: 0,
            height: height,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: washColors,
                    stops: stops,
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

/// A round button for the colour: the theme's icon buttons are drawn for a
/// pale page and disappear on it.
class SkyIconButton extends StatelessWidget {
  const SkyIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;

  /// Spoken by a screen reader, which has no icon to look at.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: context.colors.onSky.withValues(alpha: 0.18),
          shape: CircleBorder(
            side: BorderSide(
              color: context.colors.onSky.withValues(alpha: 0.4),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: context.scaled(44, max: 1.25),
              height: context.scaled(44, max: 1.25),
              child: Icon(icon, color: context.colors.onSky, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}
