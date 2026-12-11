import 'package:flutter/material.dart';
import '../theme/app_icons.dart';

import '../../../l10n/l10n.dart';

import '../data/formatters.dart';
import '../models/sport_venue_models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/sport_surface.dart';

class SportSelectionScreen extends StatefulWidget {
  const SportSelectionScreen({
    super.key,
    required this.sports,
    required this.initialSelection,
    required this.onContinue,
    this.errorMessage,
  });

  final List<Sport> sports;
  final Set<String> initialSelection;
  final Future<void> Function(Set<String>) onContinue;
  final String Function(Object error)? errorMessage;

  @override
  State<SportSelectionScreen> createState() => _SportSelectionScreenState();
}

class _SportSelectionScreenState extends State<SportSelectionScreen> {
  late final Set<String> _selected = Set<String>.from(widget.initialSelection);
  bool _saving = false;

  /// Nothing selected is a legitimate answer — it means "show me
  /// everything" — so the button changes its word rather than greying out.
  /// A disabled primary answers "may I continue" and never "why not".
  bool get _canContinue =>
      widget.sports.isNotEmpty && _selected.length <= 6 && !_saving;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Opened from the profile to change the sports, the screen
            // has somewhere to go back to: say so with a button, not only
            // with the swipe. On first launch there is nothing behind it.
            if (Navigator.of(context).canPop())
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BackCircleButton(
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    context.l10n.sportQuestion,
                    style: context.text.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.sportHint,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: widget.sports.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          context.l10n.sportsUnavailable,
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.muted,
                          ),
                        ),
                      ),
                    )
                  : GridView.builder(
                      key: const ValueKey('sports-grid'),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.78,
                          ),
                      itemCount: widget.sports.length,
                      itemBuilder: (context, index) {
                        final sport = widget.sports[index];
                        return _SportCard(
                          sport: sport,
                          selected: _selected.contains(sport.id),
                          onTap: _saving ? () {} : () => _toggle(sport.id),
                        );
                      },
                    ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.colors.bg.withValues(alpha: 0),
                    context.colors.bg,
                    context.colors.bg,
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: PrimaryButton(
                  key: const ValueKey('sports-continue'),
                  label: _selected.isEmpty
                      ? context.l10n.skipSports
                      : context.l10n.continueWithSports(_selected.length),
                  tone: _selected.isEmpty
                      ? ButtonTone.neutral
                      : ButtonTone.accent,
                  isLoading: _saving,
                  onPressed: _canContinue ? _save : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else if (_selected.length < 6) {
        _selected.add(id);
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.onContinue(Set<String>.from(_selected));
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      showAppSnack(
        context,
        widget.errorMessage?.call(error) ?? context.l10n.sportsSaveFailed,
        tone: SnackTone.failed,
      );
      return;
    }

    if (mounted) {
      setState(() => _saving = false);
    }
  }
}

class _SportCard extends StatelessWidget {
  const _SportCard({
    required this.sport,
    required this.selected,
    required this.onTap,
  });

  final Sport sport;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedScale(
        duration: context.motion(const Duration(milliseconds: 160)),
        curve: Curves.easeOutCubic,
        scale: selected ? 0.985 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: withSelectionFeedback(onTap),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: AnimatedContainer(
              duration: context.motion(const Duration(milliseconds: 180)),
              curve: Curves.easeOutCubic,
              // The outline is drawn over the picture, so the picture runs
              // to the tile's rounded edge with no gap behind the line.
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                border: Border.all(
                  color: selected
                      ? context.colors.accent
                      : context.colors.border,
                  width: selected ? 2.5 : 1.5,
                ),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: context.colors.accent.withValues(alpha: 0.22),
                          blurRadius: 18,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SportSurface(sportId: sport.id),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.45, 1],
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.62),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Text(
                      sport.name.capitalized,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // Sits on the pitch drawing, not on the page.
                      style: context.text.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: ExcludeSemantics(
                      child: SportGlyph(sport: sport, size: 34),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: context.colors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          AppIcons.check,
                          color: context.colors.ink,
                          size: 18,
                        ),
                      ),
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
