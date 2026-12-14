import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../data/app_controller.dart';
import '../data/formatters.dart';
import '../labels.dart';
import '../models/sport_venue_models.dart';
import '../router.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/booking_status_card.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/skeleton.dart';

/// Paying the reader's share of a booking.
///
/// On the pilot money moves outside the app: the reader opens their bank by
/// the SBP link (or scans the QR from another phone), pays the amount with
/// the share's code in the comment, and says so with «Я оплатил». The share
/// is paid only when the payments admin finds the transfer, and the screen
/// says which of those it is waiting for.
class SharePaymentScreen extends StatefulWidget {
  const SharePaymentScreen({
    super.key,
    required this.controller,
    required this.bookingId,
    this.justCreated = false,
    this.openLink,
  });

  final AppController controller;
  final String bookingId;

  /// The booking was made a moment ago: the screen opens by saying so, and
  /// by telling the organiser what the others still owe.
  final bool justCreated;

  /// Opens the bank. Tests pass their own; the app uses the platform's.
  final Future<bool> Function(Uri uri)? openLink;

  @override
  State<SharePaymentScreen> createState() => _SharePaymentScreenState();
}

class _SharePaymentScreenState extends State<SharePaymentScreen> {
  /// Measured, because the bar's buttons grow with the system font.
  double _barHeight = 150;

  late Future<PaymentInfo> _info = widget.controller.loadPaymentInfo();
  bool _claiming = false;

  void _onBarHeight(double height) {
    if (mounted && height != _barHeight) {
      setState(() => _barHeight = height);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final booking = widget.controller.bookingById(widget.bookingId);
        final share = booking?.myShare;
        // Only while the booking is still collecting: after the deadline an
        // unpaid share is not a debt but a booking that did not happen, and
        // a «pay» button there would take money for nothing.
        final needsPayment =
            share != null &&
            booking != null &&
            booking.isCollectingShares &&
            (share.status == ShareStatus.unpaid ||
                share.status == ShareStatus.notFound);
        return Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    needsPayment ? _barHeight : 24,
                  ),
                  children: [
                    ScreenTitleBar(
                      padding: EdgeInsets.zero,
                      title: context.l10n.paymentScreenTitle,
                      onBack: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(height: 12),
                    if (booking == null || share == null)
                      _Notice(icon: AppIcons.x, title: context.l10n.payNothing)
                    else
                      ..._body(context, booking, share, needsPayment),
                  ],
                ),
                if (needsPayment)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: PinnedActionBar(
                      onHeight: _onBarHeight,
                      child: Column(
                        children: [
                          // Waits for the payment details visibly, and takes
                          // one press at a time: a second tap opened the
                          // bank twice.
                          FutureBuilder<PaymentInfo>(
                            future: _info,
                            builder: (context, snapshot) {
                              final waiting =
                                  snapshot.connectionState !=
                                  ConnectionState.done;
                              return PrimaryButton(
                                key: const ValueKey('pay-via-bank'),
                                label: context.l10n.payViaBank,
                                tone: ButtonTone.commit,
                                isLoading: waiting || _openingBank,
                                onPressed: waiting || _openingBank
                                    ? null
                                    : _openBank,
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          PrimaryButton(
                            key: const ValueKey('claim-paid'),
                            label: context.l10n.payIPaid,
                            tone: ButtonTone.neutral,
                            isLoading: _claiming,
                            onPressed: _claiming
                                ? null
                                : () => _claim(booking, share),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _body(
    BuildContext context,
    Booking booking,
    BookingShare share,
    bool needsPayment,
  ) {
    final amount = share.amount ?? booking.draft.sharePrice;
    final draft = booking.draft;
    // Once the reader has paid (or said so), what they came back for is
    // whether it went through: the status leads, and the sum steps down
    // from a headline to a detail.
    final statusFirst = booking.isActive && !needsPayment;
    return [
      if (widget.justCreated) ...[
        Text(context.l10n.bookingCreated, style: context.text.headlineSmall),
        if (booking.othersUnpaid > 0) ...[
          const SizedBox(height: 6),
          Text(
            context.l10n.bookingCreatedShares(booking.othersUnpaid),
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.muted,
              height: 1.4,
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
      if (statusFirst) ..._status(context, share),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.payYourShare,
              style: AppTheme.sectionLabel(context),
            ),
            const SizedBox(height: 6),
            Text(
              AppFormatters.money(amount),
              key: const ValueKey('pay-amount'),
              style: AppTheme.numeric(
                statusFirst
                    ? context.text.titleLarge
                    : context.text.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${draft.venue.name.capitalized} · '
              '${AppFormatters.dateShort(draft.date)} · ${draft.timeRange}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
            if (booking.isActive &&
                (needsPayment ||
                    share.status == ShareStatus.pendingConfirmation))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  context.l10n.payDeadline(
                    AppFormatters.moment(booking.deadline),
                  ),
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ),
            // What happens if the others do not pay, said before the money
            // goes: captains used to explain it in the chat, each in their
            // own words.
            if (booking.isActive && needsPayment)
              Padding(
                key: const ValueKey('pay-if-not-collected'),
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  context.l10n.payIfNotCollected,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ),
            FutureBuilder<PaymentInfo>(
              future: _info,
              builder: (context, snapshot) {
                final info = snapshot.data;
                if (info == null) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.payRecipient(
                        info.recipientName,
                        info.bankName,
                      ),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                    if (info.isTest) ...[
                      const SizedBox(height: 12),
                      _TestBanner(text: context.l10n.payTestBanner),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      // A booking that is off says so, with what happens to the money,
      // in place of the share's own state.
      if (!booking.isActive) ...[
        BookingStatusCard(booking: booking),
        const SizedBox(height: 12),
        PrimaryButton(
          key: const ValueKey('book-again'),
          label: context.l10n.bookAgain,
          onPressed: () => context.go(Routes.venue(draft.venue.id)),
        ),
      ] else if (!statusFirst)
        ..._status(context, share),
      if (booking.isActive &&
          (needsPayment ||
              share.status == ShareStatus.pendingConfirmation)) ...[
        _CodeCard(code: share.code),
        const SizedBox(height: 12),
      ],
      if (needsPayment)
        FutureBuilder<PaymentInfo>(
          future: _info,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return RetryNotice(
                key: const ValueKey('payment-info-failed'),
                message: errorText(context, snapshot.error!),
                onRetry: () => setState(() {
                  _info = widget.controller.loadPaymentInfo();
                }),
              );
            }
            final info = snapshot.data;
            // A placeholder the size of the QR toggle while the details
            // arrive: an empty gap looked like nothing was coming.
            if (info == null) {
              return const Skeleton.line(
                key: ValueKey('payment-info-loading'),
                width: double.infinity,
                height: 48,
                radius: AppTheme.radiusInner,
              );
            }
            return _QrCard(payload: info.qrPayload);
          },
        ),
      if (widget.justCreated) ...[
        const SizedBox(height: 12),
        PrimaryButton(
          key: const ValueKey('open-created-booking'),
          label: context.l10n.payToBooking,
          tone: ButtonTone.neutral,
          onPressed: () => context.go(Routes.booking(booking.id)),
        ),
      ],
    ];
  }

  /// What the share is waiting for, said once above the details.
  List<Widget> _status(BuildContext context, BookingShare share) {
    final l10n = context.l10n;
    final notice = switch (share.status) {
      ShareStatus.pendingConfirmation => _Notice(
        key: const ValueKey('pay-pending'),
        icon: AppIcons.clock,
        title: l10n.payPendingTitle,
        body: l10n.payPendingBody,
      ),
      ShareStatus.paid => _Notice(
        key: const ValueKey('pay-paid'),
        icon: AppIcons.checkCircle,
        tone: context.colors.success,
        title: l10n.payPaidTitle,
        body: l10n.payPaidBody,
      ),
      ShareStatus.notFound => _Notice(
        key: const ValueKey('pay-not-found'),
        icon: AppIcons.x,
        tone: context.colors.warning,
        title: l10n.payNotFoundTitle,
        body: [
          l10n.payNotFoundBody,
          if (share.note case final String note) l10n.payAdminNote(note),
        ].join('\n'),
      ),
      ShareStatus.refundDue => _Notice(
        icon: AppIcons.clock,
        title: l10n.payRefundDue,
      ),
      ShareStatus.refunded => _Notice(
        icon: AppIcons.checkCircle,
        title: l10n.payRefunded,
      ),
      ShareStatus.unpaid || ShareStatus.open => null,
    };
    return notice == null ? const [] : [notice, const SizedBox(height: 12)];
  }

  bool _openingBank = false;

  Future<void> _openBank() async {
    if (_openingBank) return;
    setState(() => _openingBank = true);
    try {
      await _openBankOnce();
    } finally {
      if (mounted) setState(() => _openingBank = false);
    }
  }

  Future<void> _openBankOnce() async {
    final l10n = context.l10n;
    PaymentInfo info;
    try {
      info = await _info;
    } catch (error) {
      if (mounted) {
        showAppSnack(
          context,
          errorText(context, error),
          tone: SnackTone.failed,
        );
      }
      return;
    }
    final uri = Uri.tryParse(info.sbpLink);
    var opened = false;
    if (uri != null && isSbpPaymentLink(uri)) {
      try {
        opened =
            await (widget.openLink?.call(uri) ??
                launchUrl(uri, mode: LaunchMode.externalApplication));
      } catch (_) {
        opened = false;
      }
    }
    if (!opened && mounted) {
      showAppSnack(context, l10n.payBankFailed, tone: SnackTone.failed);
    }
  }

  Future<void> _claim(Booking booking, BookingShare share) async {
    setState(() => _claiming = true);
    try {
      await widget.controller.claimSharePaid(booking, share);
      // Not awaited: a platform that never answers must not hold the
      // screen on a claim that has already gone through.
      unawaited(HapticFeedback.mediumImpact());
    } catch (error) {
      if (mounted) {
        showAppSnack(
          context,
          errorText(context, error),
          tone: SnackTone.failed,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _claiming = false);
      }
    }
  }
}

/// The share's code, set large enough to copy by eye, with a button that
/// copies it for the reader: it goes into the transfer's comment, and a
/// transfer without it is a transfer the admin cannot match.
///
/// The copy is confirmed on the button itself: a check and «Скопировано»
/// for a moment, where the thumb already is, rather than a toast over the
/// pay buttons.
class _CodeCard extends StatefulWidget {
  const _CodeCard({required this.code});

  final String? code;

  @override
  State<_CodeCard> createState() => _CodeCardState();
}

class _CodeCardState extends State<_CodeCard> {
  static const _copiedFor = Duration(milliseconds: 1600);

  Timer? _reset;
  bool _copied = false;

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    unawaited(HapticFeedback.selectionClick());
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(_copiedFor, () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.code;
    final colors = context.colors;
    final tint = _copied ? colors.success : colors.accent;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.payCodeLabel,
            style: AppTheme.sectionLabel(context),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  value ?? context.l10n.emptyValue,
                  key: const ValueKey('pay-code'),
                  style: AppTheme.numeric(
                    context.text.headlineSmall,
                  ).copyWith(letterSpacing: 1.2),
                ),
              ),
              if (value != null)
                TextButton(
                  key: const ValueKey('copy-code'),
                  onPressed: () => _copy(value),
                  style: TextButton.styleFrom(foregroundColor: tint),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // The check grows in beside the word, and the word
                      // itself says what happened.
                      AnimatedSize(
                        duration: context.motion(
                          const Duration(milliseconds: 180),
                        ),
                        curve: Curves.easeOutCubic,
                        child: _copied
                            ? Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Icon(
                                  AppIcons.check,
                                  color: tint,
                                  size: 18,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _copied
                              ? context.l10n.copied
                              : context.l10n.payCopyCode,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.payCodeHint,
            style: context.text.bodySmall?.copyWith(
              color: colors.muted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// The QR, folded away under one quiet line.
///
/// On the phone that holds the app the bank button is the way to pay, and
/// the code it encodes is the same link. The QR is for the other cases: the
/// app open in a browser on a computer, or someone paying from another
/// phone. Drawn dark on white in both themes, since bank scanners read
/// that and not every one of them reads a light code on a dark page.
class _QrCard extends StatefulWidget {
  const _QrCard({required this.payload});

  final String payload;

  @override
  State<_QrCard> createState() => _QrCardState();
}

class _QrCardState extends State<_QrCard> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: [
          TextButton.icon(
            key: const ValueKey('toggle-qr'),
            onPressed: () => setState(() => _shown = !_shown),
            icon: Icon(_shown ? AppIcons.chevronDown : AppIcons.chevronRight),
            label: Text(
              _shown ? context.l10n.payQrHide : context.l10n.payQrShow,
            ),
          ),
          if (_shown) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusInner),
              ),
              child: QrImageView(
                key: const ValueKey('pay-qr'),
                data: widget.payload,
                size: 188,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Colors.black,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Colors.black,
                ),
                semanticsLabel: context.l10n.payQrHint,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.payQrHint,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.muted,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// Says plainly that this payment is not real, in the colour the app keeps
/// for things to watch.
class _TestBanner extends StatelessWidget {
  const _TestBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tone = context.colors.warning;
    return Container(
      key: const ValueKey('pay-test-banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppTheme.radiusInner),
        border: Border.all(color: tone.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: context.text.labelMedium?.copyWith(
          color: context.colors.ink,
          height: 1.35,
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.tone,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final color = tone ?? context.colors.accent;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                if (body != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    body!,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether [uri] is a payment link of the Faster Payments System (СБП), the
/// only kind «Оплатить через банк» opens.
///
/// The link comes from the server. Were the server or the way to it ever
/// broken into, any other address handed over here would open in the bank's
/// place, a lookalike page asking for a card or another app's link: so only
/// https on the system's own host gets through.
bool isSbpPaymentLink(Uri? uri) =>
    uri != null &&
    uri.scheme == 'https' &&
    uri.host == 'qr.nspk.ru' &&
    uri.userInfo.isEmpty &&
    (!uri.hasPort || uri.port == 443);
