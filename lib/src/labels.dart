import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/widgets.dart';

import '../l10n/l10n.dart';
import 'data/api_client.dart';
import 'models/sport_venue_models.dart';
import 'data/app_controller.dart';

/// Values the app holds as codes, put into the reader's language.
///
/// The data layer classifies and the server labels; neither has any
/// business knowing which language it is being read in, so the sentences
/// live here, where the context does.

/// Puts whatever went wrong into words.
///
/// The classification lives in the controller, which has no business
/// knowing which language it is being read in; the sentence lives here,
/// where the context does.
String errorText(BuildContext context, Object error) =>
    errorTextFor(context.l10n, error);

/// The same words, for a caller that took its strings before awaiting and
/// no longer has a context it is allowed to touch.
String errorTextFor(L l10n, Object error) {
  return switch (AppController.kindOf(error)) {
    AppErrorKind.registrationRequired =>
      'Аккаунт не найден. Сначала зарегистрируйтесь.',
    AppErrorKind.network => l10n.errorNetwork,
    AppErrorKind.invalidResponse => l10n.errorInvalidResponse,
    AppErrorKind.sessionExpired => l10n.errorSessionExpired,
    AppErrorKind.sessionStorage => l10n.errorSessionStorage,
    AppErrorKind.slotTaken => l10n.errorSlotTaken,
    AppErrorKind.gameFull => l10n.errorGameFull,
    AppErrorKind.sharePaid => l10n.errorSharePaid,
    AppErrorKind.deadlinePassed => l10n.errorDeadlinePassed,
    AppErrorKind.cancelNotOrganizer => l10n.errorCancelNotOrganizer,
    AppErrorKind.badPhone => l10n.errorBadPhone,
    AppErrorKind.badEmail => l10n.errorBadEmail,
    AppErrorKind.invalidEmailCode => l10n.errorInvalidEmailCode,
    AppErrorKind.emailChallengeExpired => l10n.errorEmailChallengeExpired,
    AppErrorKind.emailAttemptsExceeded => l10n.errorEmailAttemptsExceeded,
    AppErrorKind.emailUnavailable => l10n.errorEmailUnavailable,
    AppErrorKind.emailTooManyRequests => l10n.errorEmailTooManyRequests,
    AppErrorKind.challengeExpired => l10n.errorChallengeExpired,
    AppErrorKind.tooManyAttempts => l10n.errorTooManyAttempts,
    AppErrorKind.timeout => l10n.errorTimeout,
    AppErrorKind.serverSaidSo when error is ApiException => error.message,
    _ => l10n.errorUnknown,
  };
}

/// A booking's state, which the server sends as a code.
///
/// While the money is being collected the state is a count, not a word:
/// "оплатили 2 из 4" answers the question the reader actually has, which
/// "сбор долей" never did.
String bookingStatusText(BuildContext context, Booking booking) {
  if (booking.isCollectingShares && booking.shares.isNotEmpty) {
    return context.l10n.bookingStatusCollectingPaid(
      booking.paidShares,
      booking.shares.length,
    );
  }
  return switch (booking.statusCode) {
    'collecting_shares' => context.l10n.bookingStatusCollecting,
    'awaiting_confirmation' => context.l10n.bookingStatusAwaiting,
    'confirmed' => context.l10n.bookingStatusConfirmed,
    'cancelled' => context.l10n.bookingStatusCancelled,
    'expired' => context.l10n.bookingStatusExpired,
    // A state this build has not heard of: better the server's own word
    // than nothing at all.
    _ => booking.statusCode,
  };
}

/// How long until a game starts, said the way a person would.
///
/// A date tells you when; "через 2 ч 40 мин" tells you whether to put your
/// boots in the bag now. Past the end of tomorrow the countdown stops being
/// useful and the caller shows the date instead, so this returns null.
String? countdownText(BuildContext context, DateTime startsAt, DateTime now) {
  final left = startsAt.difference(now);
  if (left.isNegative) {
    return context.l10n.gameRunning;
  }
  if (left.inMinutes < 60) {
    return context.l10n.startsInMinutes(left.inMinutes);
  }
  if (left.inHours < 12) {
    return context.l10n.startsInHours(left.inHours, left.inMinutes % 60);
  }
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  if (DateUtils.isSameDay(startsAt, tomorrow)) {
    return context.l10n.startsTomorrow(
      '${startsAt.hour.toString().padLeft(2, '0')}:00',
    );
  }
  return null;
}

/// A length of time, in the words a person would use for it.
///
/// Whole hours take the plural the number asks for — час, часа, часов — and
/// a half hour is written into the number itself: «1,5 часа», «2,5 часа»,
/// which in Russian always takes the same form.
String durationText(BuildContext context, int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (rest == 0) {
    return context.l10n.hoursCount(hours);
  }
  if (hours == 0) {
    return context.l10n.minutesCount(rest);
  }
  return context.l10n.hoursAndHalf(hours);
}

/// Where one share stands, in a few words beside its owner's name.
String shareStatusText(BuildContext context, ShareStatus status) {
  final l10n = context.l10n;
  return switch (status) {
    ShareStatus.open => l10n.shareStatusOpen,
    ShareStatus.unpaid => l10n.shareUnpaid,
    ShareStatus.pendingConfirmation => l10n.shareStatusPending,
    ShareStatus.paid => l10n.sharePaid,
    ShareStatus.notFound => l10n.shareStatusNotFound,
    ShareStatus.refundDue => l10n.shareStatusRefundDue,
    ShareStatus.refunded => l10n.shareStatusRefunded,
  };
}
