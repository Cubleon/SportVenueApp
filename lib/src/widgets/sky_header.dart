import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The top of a tab: the screen's name as a large title on the page, a line
/// under it, and the screen's own buttons at the trailing end.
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
                                  context.colors.muted,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            // A large title, as on iOS: the one word the
                            // screen is about, in ink on the page.
                            Text(title, style: context.text.headlineMedium),
                            if (subtitle != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                subtitle!,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.muted,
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

/// What sits behind a tab's top.
///
/// It used to be a blue wash that faded into the page under the title.
/// Since 14 December 2026 the tabs open on the page itself, as iOS apps do:
/// the brand blue is kept for what can be pressed and what is chosen, and a
/// large title in ink says where you are. The widget stays so the screens
/// keep one place to change if the top ever needs a ground again.
class SkyWash extends StatelessWidget {
  const SkyWash({super.key, required this.child, this.followsScroll = true});

  final Widget child;

  /// Kept for the callers; nothing moves with the scroll any more.
  final bool followsScroll;

  @override
  Widget build(BuildContext context) => child;
}

/// A round button at the top of a tab, beside the large title: a card-white
/// circle with an ink icon, like the bar buttons of an iOS navigation bar.
class SkyIconButton extends StatelessWidget {
  const SkyIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.prominent = false,
  });

  final IconData icon;

  /// Filled with the accent: the one action the screen is for, such as
  /// creating a game. At most one of these per screen.
  final bool prominent;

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
          color: prominent ? context.colors.accent : context.colors.surface,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: context.scaled(44, max: 1.25),
              height: context.scaled(44, max: 1.25),
              child: Icon(
                icon,
                color: prominent ? context.colors.onAccent : context.colors.ink,
                size: prominent ? 22 : 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
