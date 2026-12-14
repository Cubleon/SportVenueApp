import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_icons.dart';

import '../../../l10n/l10n.dart';

import '../data/app_controller.dart';
import '../data/formatters.dart';
import '../theme/app_theme.dart';
import 'sport_selection_screen.dart';
import 'profile_edit_screen.dart';
import '../widgets/pull_to_refresh.dart';
import '../labels.dart';
import '../router.dart';
import '../widgets/legal_links.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/sky_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onLogout,
  });

  final AppController controller;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final initial = _profileInitial(controller);
        return SkyWash(
          child: PullToRefresh(
            controller: controller,
            child: ListView(
              key: const ValueKey('profile-screen'),
              physics: const AlwaysScrollableScrollPhysics(),
              // The header runs to both edges and under the status bar, so the
              // list carries no padding of its own; everything after it is
              // inset by hand.
              padding: EdgeInsets.only(bottom: context.bottomBarInset),
              children: [
                SkyHeader(
                  title: context.l10n.profile,
                  subtitle: controller.isConnected
                      ? context.l10n.accountSportVenue
                      : context.l10n.demoAccountSportVenue,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        child: Row(
                          children: [
                            Container(
                              width: context.scaled(62),
                              height: context.scaled(62),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.colors.accent,
                              ),
                              child: Center(
                                child: initial == null
                                    ? Icon(
                                        AppIcons.user,
                                        color: context.colors.onAccent,
                                        size: context.scaled(30),
                                      )
                                    : Text(
                                        initial,
                                        style: context.text.headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: context.colors.onAccent,
                                            ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    controller.fullName ??
                                        controller.greetingName.capitalized,
                                    key: const ValueKey('profile-full-name'),
                                    style: context.text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    controller.email.isNotEmpty
                                        ? controller.email
                                        : controller.phone.isEmpty
                                        ? context.l10n.noPhone
                                        : controller.phone,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.bodySmall?.copyWith(
                                      color: context.colors.muted,
                                    ),
                                  ),
                                  TextButton(
                                    key: const ValueKey('edit-profile-name'),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      alignment: Alignment.centerLeft,
                                    ),
                                    onPressed: () =>
                                        _editProfile(context, controller),
                                    child: Text(
                                      controller.fullName == null
                                          ? context.l10n.fillFullName
                                          : context.l10n.editFullName,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.l10n.sportPreferences,
                              style: AppTheme.sectionLabel(context),
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('edit-sports'),
                            onPressed: () => _editSports(context, controller),
                            child: Text(context.l10n.change),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // A line of words, as a settings value reads: the
                      // pills with a picture of each ground in them were
                      // the heaviest thing on the screen for a list of
                      // three names.
                      Text(
                        controller.selectedSports
                            .map((sport) => sport.name)
                            .join(', ')
                            .capitalized,
                        key: const ValueKey('profile-sports'),
                        style: context.text.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      _Stats(controller: controller),
                      const SizedBox(height: 16),
                      // One card for the rows that lead somewhere, with a
                      // hairline between them, as a settings list is drawn.
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _MenuItem(
                              icon: AppIcons.history,
                              title: context.l10n.history,
                              subtitle: context.l10n.historySummary(
                                controller.activeBookings.length,
                                _myGamesCount(controller),
                              ),
                              onTap: () => context.go(Routes.history),
                            ),
                            // Only the owner of the service checks transfers; to
                            // everyone else the row would lead to a locked door.
                            if (controller.isPaymentAdmin) ...[
                              Divider(
                                height: 1,
                                thickness: 1,
                                indent: 16,
                                color: context.colors.border,
                              ),
                              _MenuItem(
                                key: const ValueKey('profile-admin-payments'),
                                icon: AppIcons.checkCircle,
                                title: context.l10n.adminPaymentsTitle,
                                subtitle: context.l10n.adminPaymentsMenu,
                                onTap: () => context.go(Routes.adminPayments),
                              ),
                            ],
                            // In the same group as the rows beside it: on its
                            // own under the card it read as left behind.
                            Divider(
                              height: 1,
                              thickness: 1,
                              indent: 16,
                              color: context.colors.border,
                            ),
                            _MenuItem(
                              key: const ValueKey('profile-public-venues'),
                              icon: AppIcons.plus,
                              title: context.l10n.publicVenues,
                              subtitle: context.l10n.publicVenuesHint,
                              onTap: () => context.go(Routes.venueSubmissions),
                            ),
                          ],
                        ),
                      ),
                      // Платежи, Уведомления and Поддержка stood here looking
                      // exactly like История — same card, same chevron promising a
                      // screen — and answered with "позже". A row that cannot be
                      // followed is worse than no row: it spends a tap and teaches
                      // the reader to distrust the next chevron. They come back
                      // when there is something behind them.
                      // The consent to distribution: off until the person turns it
                      // on (152-ФЗ, ст. 10.1, ч. 8 — silence is not consent).
                      const SizedBox(height: 16),
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // A ListTile paints on the nearest Material; the card's
                            // own fill would hide its ink, and Flutter says so.
                            Material(
                              type: MaterialType.transparency,
                              child: SwitchListTile.adaptive(
                                key: const ValueKey('show-my-name'),
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  context.l10n.showMyName,
                                  style: context.text.titleSmall,
                                ),
                                subtitle: Text(
                                  context.l10n.showMyNameHint,
                                  style: context.text.bodySmall?.copyWith(
                                    color: context.colors.muted,
                                  ),
                                ),
                                value: controller.showMyName,
                                onChanged: (value) async {
                                  final failed = context.l10n.errorUnknown;
                                  try {
                                    await controller.setShowMyName(value);
                                  } catch (_) {
                                    if (context.mounted) {
                                      showAppSnack(
                                        context,
                                        failed,
                                        tone: SnackTone.failed,
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                            if (LegalLinks.consentPublicUrl.isNotEmpty)
                              TextButton(
                                key: const ValueKey('consent-public-link'),
                                onPressed: () => openExternalLink(
                                  context,
                                  LegalLinks.consentPublicUrl,
                                ),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  foregroundColor: context.colors.accent,
                                ),
                                child: Text(context.l10n.consentPublicDocument),
                              ),
                          ],
                        ),
                      ),
                      // Support and the privacy policy are back now that there
                      // is somewhere for them to lead: each shows only once its
                      // address is set at build time (see LegalLinks).
                      if (LegalLinks.supportUrl.isNotEmpty ||
                          LegalLinks.privacyUrl.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              if (LegalLinks.supportUrl.isNotEmpty)
                                _MenuItem(
                                  key: const ValueKey('profile-support'),
                                  icon: AppIcons.bell,
                                  title: context.l10n.supportTitle,
                                  subtitle: context.l10n.supportHint,
                                  onTap: () => openExternalLink(
                                    context,
                                    LegalLinks.supportUrl,
                                  ),
                                ),
                              if (LegalLinks.supportUrl.isNotEmpty &&
                                  LegalLinks.privacyUrl.isNotEmpty)
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  indent: 16,
                                  color: context.colors.border,
                                ),
                              if (LegalLinks.privacyUrl.isNotEmpty)
                                _MenuItem(
                                  key: const ValueKey('profile-privacy'),
                                  icon: AppIcons.checkCircle,
                                  title: context.l10n.privacyPolicy,
                                  subtitle: context.l10n.privacyPolicyHint,
                                  onTap: () => openExternalLink(
                                    context,
                                    LegalLinks.privacyUrl,
                                  ),
                                ),
                              if (LegalLinks.termsUrl.isNotEmpty) ...[
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  indent: 16,
                                  color: context.colors.border,
                                ),
                                _MenuItem(
                                  key: const ValueKey('profile-terms'),
                                  icon: AppIcons.calendarCheck,
                                  title: context.l10n.termsDocumentTitle,
                                  subtitle: context.l10n.termsHint,
                                  onTap: () => openExternalLink(
                                    context,
                                    LegalLinks.termsUrl,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      PrimaryButton(
                        key: const ValueKey('logout-button'),
                        label: context.l10n.logout,
                        tone: ButtonTone.neutral,
                        onPressed: () => _confirmLogout(context, onLogout),
                      ),
                      const SizedBox(height: 8),
                      // The stores ask for it, and a person is owed it: leaving
                      // for good is possible from inside the app.
                      TextButton(
                        key: const ValueKey('delete-account'),
                        onPressed: () =>
                            _confirmDelete(context, controller, onLogout),
                        style: TextButton.styleFrom(
                          foregroundColor: context.colors.danger,
                        ),
                        child: Text(context.l10n.deleteAccount),
                      ),
                      // The font, the icons and the map ask to be credited;
                      // the system licence page lists them with the packages.
                      TextButton(
                        key: const ValueKey('licenses'),
                        onPressed: () => showLicensePage(
                          context: context,
                          applicationName: context.l10n.appTitle,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: context.colors.muted,
                        ),
                        child: Text(context.l10n.licensesLink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Future<void> _editProfile(
  BuildContext context,
  AppController controller,
) async {
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => ProfileEditScreen(controller: controller),
    ),
  );
  if (saved == true && context.mounted) {
    showAppSnack(context, context.l10n.profileNameSaved, tone: SnackTone.done);
  }
}

Future<void> _confirmLogout(BuildContext context, VoidCallback onLogout) async {
  final confirmed = await confirmAction(
    context,
    title: context.l10n.logoutQuestion,
    message: context.l10n.logoutMessage,
    confirmLabel: context.l10n.logoutConfirm,
    cancelLabel: context.l10n.logoutCancel,
  );
  if (confirmed) {
    onLogout();
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  AppController controller,
  VoidCallback onLogout,
) async {
  final confirmed = await confirmAction(
    context,
    title: context.l10n.deleteAccountQuestion,
    message: context.l10n.deleteAccountMessage,
    confirmLabel: context.l10n.deleteAccountConfirm,
  );
  if (!confirmed || !context.mounted) {
    return;
  }
  try {
    await controller.deleteAccount();
    onLogout();
  } catch (error) {
    if (context.mounted) {
      showAppSnack(context, errorText(context, error), tone: SnackTone.failed);
    }
  }
}

/// Games this reader is actually in.
///
/// The line under «История» used to count every game in the city, so the
/// profile promised three and the history screen below it had none.
int _myGamesCount(AppController controller) => controller.games
    .where((game) => game.participants.any((p) => p.isCurrentUser))
    .length;

class _Stats extends StatelessWidget {
  const _Stats({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final games = _myGamesCount(controller);

    // On the page, not in a card of its own: five white cards of one weight
    // in a row left the eye nothing to hold on to.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              value: '${controller.activeBookings.length}',
              // Agreed with the number above it: «1 Броней» read as written
              // by a machine.
              label: context.l10n.statBookings(
                controller.activeBookings.length,
              ),
            ),
          ),
          Expanded(
            child: _Stat(
              value: '$games',
              label: context.l10n.statMyGames(games),
            ),
          ),
          Expanded(
            child: _Stat(
              value: '${controller.selectedSports.length}',
              label: context.l10n.statSports(controller.selectedSports.length),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _editSports(BuildContext context, AppController controller) async {
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SportSelectionScreen(
        sports: controller.sports,
        initialSelection: controller.selectedSportIds,
        onContinue: (ids) async {
          await controller.completeSports(ids);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    ),
  );
}

/// The letter in the avatar, or null when there is no name to take one
/// from.
///
/// It used to fall back to the phone number, which put a digit in the
/// circle — a 7, because every number here starts with one. A digit is not
/// an initial, and it read as a bug.
String? _profileInitial(AppController controller) {
  final name = controller.userName?.trim() ?? '';
  if (name.isEmpty) {
    return null;
  }
  final letter = name.characters.first.toUpperCase();
  return RegExp(r'\p{L}', unicode: true).hasMatch(letter) ? letter : null;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.headlineSmall?.copyWith(letterSpacing: -0.4),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: context.scaled(44),
              height: context.scaled(44),
              decoration: BoxDecoration(
                color: context.colors.accentSoft,
                borderRadius: BorderRadius.circular(AppTheme.radiusInner),
              ),
              child: Icon(icon, color: context.colors.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(AppIcons.chevronRight, color: context.colors.muted),
          ],
        ),
      ),
    );
  }
}
