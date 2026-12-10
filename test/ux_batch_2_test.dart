import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_venue_app/l10n/l10n.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/src/data/mock_data.dart';
import 'package:sport_venue_app/src/models/sport_venue_models.dart';
import 'package:sport_venue_app/src/screens/booking_screens.dart';
import 'package:sport_venue_app/src/theme/app_theme.dart';
import 'package:sport_venue_app/src/widgets/shared_widgets.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: L.localizationsDelegates,
  supportedLocales: L.supportedLocales,
  home: child,
);

BookingDraft _draft(int hour, {PaymentMode mode = PaymentMode.split}) =>
    BookingDraft(
      venue: MockData.venues.first,
      date: DateTime(2026, 10, 18),
      durationMinutes: 60,
      startHour: hour,
      players: 4,
      mode: mode,
    );

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('a short collection is said before paying, with a way out', (
    tester,
  ) async {
    phone(tester);
    // 16:41 for a 20:00 game: the shares are due at 18:00, 1 h 19 min away.
    final controller = AppController(now: DateTime(2026, 10, 18, 16, 41));
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        BookingConfirmationScreen(controller: controller, draft: _draft(20)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('short-collect')), findsOneWidget);
    expect(find.textContaining('1 ч 19 мин'), findsOneWidget);

    // Into the middle of the screen: at the bottom edge the pinned pay bar
    // lies over it.
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const ValueKey('short-collect-pay-whole'))),
      alignment: 0.3,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('short-collect-pay-whole')));
    await tester.pumpAndSettle();

    final screen = tester.widget<BookingConfirmationScreen>(
      find.byType(BookingConfirmationScreen),
    );
    expect(screen.draft.mode, PaymentMode.full);
    expect(find.byKey(const ValueKey('short-collect')), findsNothing);
  });

  testWidgets('a collection with time to spare is not warned about', (
    tester,
  ) async {
    phone(tester);
    final controller = AppController(now: DateTime(2026, 10, 18, 10));
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        BookingConfirmationScreen(controller: controller, draft: _draft(20)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('short-collect')), findsNothing);
  });

  testWidgets('the cancellation terms name the day, or say it has passed', (
    tester,
  ) async {
    phone(tester);
    final hours = MockData.venues.first.freeCancelHours ?? 24;
    final early = AppController(now: DateTime(2026, 10, 10, 12));
    addTearDown(early.dispose);
    await tester.pumpWidget(
      _app(BookingConfirmationScreen(controller: early, draft: _draft(20))),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Бесплатная отмена до '), findsOneWidget);

    final late = AppController(now: DateTime(2026, 10, 18, 16));
    addTearDown(late.dispose);
    await tester.pumpWidget(
      _app(
        BookingConfirmationScreen(
          key: const ValueKey('late'),
          controller: late,
          draft: _draft(20),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Бесплатная отмена уже недоступна'),
      findsOneWidget,
      reason: 'under $hours h before the start',
    );
  });

  testWidgets('retry shows it is working and takes one press', (tester) async {
    var calls = 0;
    final done = Completer<void>();
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: RetryNotice(
            message: 'Не удалось загрузить',
            onRetry: () {
              calls++;
              return done.future;
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Повторить'), findsNothing);
    expect(calls, 1);

    done.complete();
    await tester.pumpAndSettle();
    expect(find.text('Повторить'), findsOneWidget);
  });
}
