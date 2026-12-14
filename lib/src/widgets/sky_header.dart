import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The top of a tab: the app's colour running under the status bar, with
/// the screen's name at display size on it.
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

    // The blue is the header's own, with a straight edge where the page
    // starts. It used to be a wash that ran on past the header and melted
    // into the page, the most generated-looking thing in the app.
    return Container(
      width: double.infinity,
      color: context.colors.skyTop,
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

/// What used to lie behind a tab's top: a blue wash fading into the page.
/// The header now paints its own solid blue and ends at a straight edge, so
/// this only passes its child through; it stays so the screens keep one
/// place to change if the top ever needs a ground again.
class SkyWash extends StatelessWidget {
  const SkyWash({super.key, required this.child, this.followsScroll = true});

  final Widget child;

  /// Kept for the callers; nothing moves with the scroll any more.
  final bool followsScroll;

  @override
  Widget build(BuildContext context) => child;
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
