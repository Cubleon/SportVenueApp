import 'package:flutter/material.dart';
import 'package:sport_venue_app/src/theme/app_icons.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_venue_app/src/app.dart';
import 'package:sport_venue_app/src/router.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/src/data/formatters.dart';
import 'package:sport_venue_app/src/data/mock_data.dart';
import 'package:sport_venue_app/src/models/sport_venue_models.dart';
import 'package:sport_venue_app/src/screens/booking_screens.dart';
import 'package:sport_venue_app/src/screens/games_screens.dart';
import 'package:sport_venue_app/src/screens/history_screen.dart';
import 'package:sport_venue_app/src/screens/home_screen.dart';
import 'package:sport_venue_app/src/screens/profile_screen.dart';
import 'package:sport_venue_app/src/screens/main_shell.dart';
import 'package:sport_venue_app/src/screens/sport_selection_screen.dart';
import 'package:sport_venue_app/src/widgets/shared_widgets.dart';
import 'package:sport_venue_app/src/widgets/venue_filters.dart';
import 'package:sport_venue_app/l10n/l10n.dart';
import 'package:sport_venue_app/src/theme/app_theme.dart';

import 'support/call_auth_fixture.dart';

void main() {
  final fixedNow = DateTime(2026, 5, 24);

  setUpAll(() {});

  testWidgets(
    'registration, confirmed call and sport onboarding reach main screen',
    (tester) async {
      _setPhoneSize(tester);
      final auth = CallAuthFixture();
      final controller = AppController(now: fixedNow, api: auth.client);
      addTearDown(controller.dispose);
      addTearDown(auth.client.close);

      await tester.pumpWidget(SportVenueApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 2700));
      await tester.pumpAndSettle();

      expect(find.textContaining('зарегистрироваться'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('phone-field')),
        '9000000000',
      );
      await _acceptBoth(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('registration-continue')));
      await tester.pumpAndSettle();

      expect(find.text('Позвоните для входа'), findsOneWidget);
      expect(find.byKey(const ValueKey('otp-0')), findsNothing);
      expect(controller.isSignedIn, isFalse);
      auth.status = 'confirmed';
      await tester.tap(find.byKey(const ValueKey('check-call')));
      await tester.pumpAndSettle();

      expect(find.text('Давайте познакомимся'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('profile-last-name')),
        'Иванов',
      );
      await tester.enterText(
        find.byKey(const ValueKey('profile-first-name')),
        'Иван',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('save-profile-name')),
      );
      await tester.tap(find.byKey(const ValueKey('save-profile-name')));
      await tester.pumpAndSettle();
      expect(controller.fullName, 'Иванов Иван');
      expect(find.text('Какой спорт?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sports-continue')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
      expect(controller.isSignedIn, isTrue);
    },
  );

  testWidgets('pending call stays signed out without code fields', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final auth = CallAuthFixture();
    final controller = AppController(now: fixedNow, api: auth.client);
    addTearDown(controller.dispose);
    addTearDown(auth.client.close);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('phone-field')),
      '9000000000',
    );
    await _acceptBoth(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('registration-continue')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Ждём ваш звонок'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(controller.isSignedIn, isFalse);
    expect(auth.checks, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a number typed or pasted with 8 in front keeps its digits', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final auth = CallAuthFixture();
    final controller = AppController(now: fixedNow, api: auth.client);
    addTearDown(controller.dispose);
    addTearDown(auth.client.close);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    final field = find.byKey(const ValueKey('phone-field'));
    String shown() => tester.widget<TextField>(field).controller!.text;

    await tester.enterText(field, '8 916 123-45-67');
    expect(shown(), '+7 (916) 123-45-67');

    await tester.enterText(field, '+7 916 123 45 67');
    expect(shown(), '+7 (916) 123-45-67');

    // Ten digits starting with 8 are a number of their own: Saint
    // Petersburg, or a free line.
    await tester.enterText(field, '8123456789');
    expect(shown(), '+7 (812) 345-67-89');

    // Typed one digit at a time, the 8 is dropped once the eleventh arrives.
    await tester.enterText(field, '');
    for (final digit in '89161234567'.split('')) {
      await tester.enterText(field, shown() + digit);
    }
    expect(shown(), '+7 (916) 123-45-67');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tab keeps its place, and a second tap takes it to the top', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController.demo(now: fixedNow);
    addTearDown(controller.dispose);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    ScrollPosition home() => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const ValueKey('home-screen')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    await tester.drag(
      find.byKey(const ValueKey('home-screen')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    final scrolled = home().pixels;
    expect(scrolled, greaterThan(0));

    await tester.tap(find.byKey(const ValueKey('nav-Профиль')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-screen')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('nav-Главная')));
    await tester.pumpAndSettle();
    expect(home().pixels, scrolled);

    await tester.tap(find.byKey(const ValueKey('nav-Главная')));
    await tester.pumpAndSettle();
    expect(home().pixels, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a club offers its free hours, and one opens the form on it', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController.demo(now: fixedNow);
    addTearDown(controller.dispose);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    GoRouter.of(
      tester.element(find.byKey(const ValueKey('home-screen'))),
    ).go(Routes.venue(MockData.venues.first.id));
    await tester.pumpAndSettle();

    final hours = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('venue-hour-'),
    );
    // The club's facts stand in blocks now and push the hours below the
    // fold of a lazy list: scroll to them first, as a person would.
    await tester.drag(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(hours, findsWidgets);
    final first = tester.widget<TimeTile>(hours.first).label;

    await tester.ensureVisible(hours.first);
    await tester.pumpAndSettle();
    await tester.tap(hours.first);
    await tester.pumpAndSettle();

    final form = tester.widget<BookingScreen>(find.byType(BookingScreen));
    expect(form.hour, int.parse(first.split(':').first));
    expect(form.date, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a link to nowhere says so in the app\'s own words', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController.demo(now: fixedNow);
    addTearDown(controller.dispose);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    GoRouter.of(
      tester.element(find.byKey(const ValueKey('home-screen'))),
    ).go('/no-such-page');
    await tester.pumpAndSettle();

    expect(find.text('Страница не найдена'), findsOneWidget);
    expect(find.textContaining('GoException'), findsNothing);
    await tester.tap(find.text('На главную'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a booking still collecting says by when, in the list', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController.demo(now: fixedNow);
    addTearDown(controller.dispose);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    final collecting = controller.bookings.firstWhere(
      (booking) =>
          booking.isCollectingShares &&
          booking.paidShares < booking.shares.length,
    );
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('home-screen'))),
    ).go(Routes.bookings);
    await tester.pumpAndSettle();

    expect(
      find.byKey(ValueKey('booking-row-deadline-${collecting.id}')),
      findsOneWidget,
    );
    expect(
      find.textContaining(AppFormatters.moment(collecting.deadline)),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a game says how many places are left, by the button', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController.demo(now: fixedNow);
    addTearDown(controller.dispose);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    final game = controller.games.firstWhere(
      (game) => !game.readerPlays && !game.readerRequested && !game.isFull,
    );
    GoRouter.of(
      tester.element(find.byKey(const ValueKey('home-screen'))),
    ).go(Routes.game(game.id));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('detail-places-left')))
          .data,
      startsWith('Осталось ${game.freePlaces}'),
    );
    // «Организатор» once, under the name, not again as a heading above it.
    expect(find.text('Организатор'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a press with the number missing shakes the field', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final auth = CallAuthFixture();
    final controller = AppController(now: fixedNow, api: auth.client);
    addTearDown(controller.dispose);
    addTearDown(auth.client.close);
    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    double offset() => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(Shake).first,
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .getTranslation()
        .x;

    expect(offset(), 0);
    await tester.tap(find.byKey(const ValueKey('registration-continue')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(offset(), isNot(0));
    await tester.pumpAndSettle();
    expect(offset(), 0);
    expect(find.textContaining('Введите номер полностью'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the demo build opens on the app and lets anyone back in', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController.demo(now: fixedNow);
    addTearDown(controller.dispose);

    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    // Straight past the phone field: there is no call to wait for.
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);

    controller.logout();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('phone-field')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('phone-field')),
      '9000000000',
    );
    await _acceptBoth(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('registration-continue')));
    await tester.pumpAndSettle();

    expect(find.text('Позвоните для входа'), findsNothing);
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(controller.isSignedIn, isTrue);
  });

  testWidgets('sport selection lets a reader say "anything"', (tester) async {
    _setPhoneSize(tester);
    Set<String>? saved;

    await tester.pumpWidget(
      _Harness(
        child: SportSelectionScreen(
          sports: MockData.sports,
          initialSelection: const {},
          onContinue: (ids) async {
            saved = ids;
          },
        ),
      ),
    );

    // Nothing ticked: the button offers the way past rather than greying
    // out, and passing through saves no preference at all.
    expect(find.textContaining('Пропустить'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sports-continue')));
    await tester.pump();
    expect(saved, isEmpty);

    await tester.ensureVisible(find.text('Футбол'));
    await tester.tap(find.text('Футбол'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Продолжить'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sports-continue')));
    await tester.pump();
    expect(saved, {'football'});
  });

  testWidgets(
    'booking recalculates player share and creates booking on fake payment',
    (tester) async {
      _setPhoneSize(tester);
      final controller = AppController(now: fixedNow);
      final initialCount = controller.bookings.length;

      await tester.pumpWidget(
        _Harness(
          child: BookingScreen(
            controller: controller,
            venue: MockData.venues.first,
          ),
        ),
      );

      // The page opens on a club and a day and nothing else; the price and
      // the players appear once there is an hour to price.
      expect(find.byKey(const ValueKey('players-plus')), findsNothing);
      await _answerBookingSteps(tester, day: fixedNow);

      expect(find.textContaining('400\u00A0₽'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('players-plus')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('players-plus')));
      await tester.pumpAndSettle();
      expect(find.textContaining('320\u00A0₽'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('pay-share')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-payment')));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(controller.bookings.length, initialCount + 1);
    },
  );

  testWidgets('the home calendar decides which day the page is about', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    final game = controller.games.first;

    await tester.pumpWidget(
      _Harness(
        child: HomeScreen(
          controller: controller,
          onOpenSearch: () {},
          onOpenGames: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Nothing is played on the day the app opens on: no games from another
    // day, and no lone «0 игр» either. The games sit below the fold, so
    // they have to be scrolled to before they exist at all.
    expect(find.text('Свободно вс 24 мая'), findsOneWidget);
    expect(find.text('0 игр'), findsNothing);

    await tester.tap(
      find.byKey(
        ValueKey('home-date-${game.date.toIso8601String().substring(0, 10)}'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 игра'), findsOneWidget);
    // The page itself, not the date strip or the sports row inside it.
    final page = find
        .descendant(
          of: find.byKey(const ValueKey('home-screen')),
          matching: find.byType(Scrollable),
        )
        .first;
    // And the game the header counts is on the page, not only counted.
    await tester.scrollUntilVisible(
      find.byKey(ValueKey('home-game-${game.id}')),
      200,
      scrollable: page,
    );
    expect(
      find.text('Игры ${AppFormatters.dateShort(game.date)}'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Свободно ${AppFormatters.dateShort(game.date)}'),
      200,
      scrollable: page,
    );
    expect(
      find.text('Свободно ${AppFormatters.dateShort(game.date)}'),
      findsOneWidget,
    );
  });

  testWidgets('the home survives the reader doubling the text', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);

    await tester.pumpWidget(
      _Harness(
        textScale: 2,
        child: HomeScreen(
          controller: controller,
          onOpenSearch: () {},
          onOpenGames: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // An overflow paints a stripe and logs an error, which fails the test.
    // Scrolling the whole page is what exercises every box on it.
    for (var i = 0; i < 4; i++) {
      await tester.drag(
        find.byKey(const ValueKey('home-screen')),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('paying opens the booking it just created', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);
    final before = controller.bookings.length;

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: BookingConfirmationScreen(
          controller: controller,
          draft: BookingDraft(
            venue: MockData.venues.first,
            date: fixedNow.add(const Duration(days: 1)),
            durationMinutes: 60,
            startHour: 20,
            players: 4,
            mode: PaymentMode.split,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('confirm-payment')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // Not a toast over the previous screen: the money bought something, and
    // the screen that follows says what, and where it now lives.
    await tester.pumpAndSettle();
    expect(controller.bookings.length, before + 1);
    expect(find.text('Бронь создана'), findsOneWidget);
    // No money has moved yet, so the screen does not say any has; it says
    // what the others still owe and what happens if they do not pay.
    expect(find.textContaining('им осталось оплатить 3 доли'), findsOneWidget);
    expect(find.textContaining('Ваша доля оплачена'), findsNothing);

    // Said with a screen of its own: what is held until when, and the way
    // on to paying the reader's share.
    expect(find.byKey(const ValueKey('success-mark')), findsOneWidget);
    expect(find.byKey(const ValueKey('success-held')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('success-pay')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pay-code')), findsOneWidget);
    expect(find.byKey(const ValueKey('claim-paid')), findsOneWidget);
  });

  testWidgets('the keyboard can reach the tabs', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: MainShell(controller: controller, onLogout: () {}),
      ),
    );
    await tester.pumpAndSettle();

    // The tabs, the date cards and the sport tiles were GestureDetectors,
    // which no amount of tabbing can reach.
    expect(find.byType(TapTarget), findsWidgets);
    final node = tester.firstWidget<Focus>(
      find.descendant(
        of: find.byKey(const ValueKey('nav-Главная')),
        matching: find.byType(Focus),
        matchRoot: true,
      ),
    );
    expect(node.canRequestFocus, isTrue);
  });

  testWidgets('Enter on a focused target does what a tap does', (tester) async {
    _setPhoneSize(tester);
    var tapped = 0;

    await tester.pumpWidget(
      _Harness(
        child: Center(
          child: TapTarget(
            onTap: () => tapped++,
            child: const SizedBox(
              key: ValueKey('tap-probe'),
              width: 60,
              height: 60,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Focus.of(
      tester.element(find.byKey(const ValueKey('tap-probe'))),
    ).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });

  testWidgets('a game can be any length the club sells', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: BookingScreen(controller: controller, findPlayers: true),
      ),
    );
    // The length of the game is asked after the day, because it decides
    // which hours are still whole.
    await tester.pumpAndSettle();
    // A new game asks for the sport first, then the club.
    await tester.tap(find.byKey(const ValueKey('create-sport-football')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-venue-empty')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('venue-option-luzhniki')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(_dayKey(fixedNow))));
    await tester.pumpAndSettle();

    // Two hours to start with, and half an hour either way — the old three
    // chips could not say two and a half at all.
    expect(find.text('2 часа'), findsOneWidget);

    // Scrolled into the middle of the screen: the pinned «Создать игру» bar
    // floats over the foot of the list and swallows taps aimed under it.
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -260),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('duration-plus')));
    await tester.pumpAndSettle();
    expect(find.text('2,5 часа'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('duration-minus')));
      await tester.pumpAndSettle();
    }
    expect(find.text('1 час'), findsOneWidget);

    // And it stops there: an hour is the shortest a club will sell.
    final minus = tester.widget<StepperButton>(
      find.byKey(const ValueKey('duration-minus')),
    );
    expect(minus.enabled, isFalse);
  });

  testWidgets('filters narrow the club list', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);
    final dearest = controller.venues
        .map((venue) => venue.pricePerHour)
        .reduce((a, b) => a > b ? a : b);
    final priciest = controller.venues.firstWhere(
      (venue) => venue.pricePerHour == dearest,
    );
    VenueFilters? picked;

    await tester.pumpWidget(
      _Harness(
        child: Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open-filters'),
            onPressed: () async {
              picked = await showVenueFilters(
                context,
                current: VenueFilters.none,
                venues: controller.venues,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open-filters')));
    await tester.pumpAndSettle();
    expect(find.text('Фильтры'), findsOneWidget);

    // Drag the price ceiling to its floor: the dearest club drops out.
    await tester.drag(find.byType(Slider).first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filters-apply')));
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    expect(picked!.allows(priciest), isFalse);
  });

  testWidgets('a club is read before it is booked', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);
    final venue = controller.venues.first;

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: HomeScreen(
          controller: controller,
          onOpenSearch: () {},
          onOpenGames: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(venue.name.capitalized).first);
    await tester.pumpAndSettle();

    // The club, not the payment screen: what it plays, what is there, and
    // what it costs, before an hour of it is bought. The free-text
    // description is left out on purpose.
    expect(find.text(venue.amenities.first.capitalized), findsOneWidget);
    expect(find.text(venue.description.capitalized), findsNothing);
    expect(find.byKey(const ValueKey('venue-book')), findsOneWidget);
    expect(find.byKey(const ValueKey('pay-share')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('venue-book')));
    await tester.pumpAndSettle();
    // Booking asks the day and the hour before it asks for money.
    expect(find.byKey(const ValueKey('pay-share')), findsNothing);
    await _answerBookingSteps(tester, day: fixedNow);
    expect(find.byKey(const ValueKey('pay-share')), findsOneWidget);
  });

  testWidgets('a link to a game opens that game', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);
    final game = controller.games.first;

    final router = GoRouter(
      initialLocation: Routes.game(game.id),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: SizedBox()),
          routes: shellRoutes(controller),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();

    // Arriving by address rather than by tap: the game is found by its id
    // and the screen is the one a tap would have reached.
    expect(find.text(game.venue.name.capitalized), findsWidgets);
    expect(find.byKey(const ValueKey('detail-join-game')), findsOneWidget);
  });

  testWidgets('a link to a game that is gone says so', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);

    final router = GoRouter(
      initialLocation: Routes.game('no-such-game'),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: SizedBox()),
          routes: shellRoutes(controller),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Игра не найдена'), findsOneWidget);
    expect(find.text('На главную'), findsOneWidget);
  });

  testWidgets('a cancelled booking stops being counted', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);
    final booking = controller.bookings.first;

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: HistoryScreen(
          controller: controller,
          focus: HistoryFocus.bookings,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 бронь'), findsOneWidget);

    await controller.cancelBooking(booking);
    await tester.pumpAndSettle();

    // The row stays — a history keeps what happened — but the count above
    // it is of bookings that are still going to happen.
    expect(find.text('0 броней'), findsOneWidget);
    expect(find.byKey(ValueKey('booking-row-${booking.id}')), findsOneWidget);
    expect(find.byType(StatusChip), findsOneWidget);
    expect(controller.activeBookings, isEmpty);
  });

  testWidgets('a booking is cancelled from «мои брони», and asks first', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    final booking = controller.upcomingBookings.single;

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: HistoryScreen(
          controller: controller,
          focus: HistoryFocus.bookings,
        ),
      ),
    );

    await tester.tap(find.byKey(ValueKey('booking-row-${booking.id}')));
    await tester.pumpAndSettle();

    expect(find.text('Бронь'), findsOneWidget);
    expect(find.byKey(const ValueKey('confirm-payment')), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('cancel-booking')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Up from the pinned bar at the bottom, which covers the list's end.
    await tester.ensureVisible(find.byKey(const ValueKey('cancel-booking')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cancel-booking')));
    await tester.pumpAndSettle();

    // A paid booking is not thrown away on one tap: the sheet asks first,
    // and backing out of it leaves the booking alone.
    expect(find.text('Отменить бронь?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-no')));
    await tester.pumpAndSettle();
    expect(controller.upcomingBookings, isNotEmpty);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('cancel-booking')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Up from the pinned bar at the bottom, which covers the list's end.
    await tester.ensureVisible(find.byKey(const ValueKey('cancel-booking')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cancel-booking')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-yes')));
    await tester.pumpAndSettle();

    expect(controller.bookings.single.statusCode, 'cancelled');
    expect(controller.upcomingBookings, isEmpty);
    // A cancelled booking stays in the list: this screen is a history, and a
    // row that vanishes leaves a reader wondering whether it ever existed.
    expect(find.byKey(ValueKey('booking-row-${booking.id}')), findsOneWidget);
    expect(find.textContaining('отменена'), findsWidgets);
  });

  testWidgets('a game is read before it is joined', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    final game = controller.games.first;
    final before = game.participants.length;

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: GamesScreen(controller: controller),
      ),
    );

    // The card offers no shortcut: joining is only on the screen that shows
    // who is playing and what the rules are.
    expect(find.byKey(const ValueKey('join-game-1')), findsNothing);
    expect(find.text('Вступить'), findsNothing);

    await tester.tap(find.text(game.venue.name.capitalized).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-join-game')));
    await tester.pumpAndSettle();

    expect(controller.games.first.participants.length, before + 1);
  });

  testWidgets('create game happy path adds game and opens detail', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    final before = controller.games.length;

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: BookingScreen(controller: controller, findPlayers: true),
      ),
    );
    // The steps arrive one at a time, and the button with the last of them.
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('create-game-submit')), findsNothing);
    await _answerCreateSteps(tester, day: fixedNow);

    await tester.tap(find.byKey(const ValueKey('create-game-submit')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(controller.games.length, before + 1);
    // The organiser holds the booking: no «Выйти», which the server would
    // refuse. Their own share is to pay, and cancelling lives on the
    // booking's screen.
    expect(find.byKey(const ValueKey('detail-leave-game')), findsNothing);
    expect(find.byKey(const ValueKey('detail-pay-share')), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-open-booking')), findsOneWidget);
  });

  testWidgets('an account can be deleted from the profile', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    controller.isSignedIn = true;
    var loggedOut = false;

    await tester.pumpWidget(
      _Harness(
        child: ProfileScreen(
          controller: controller,
          onLogout: () => loggedOut = true,
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('delete-account')),
      200,
    );
    await _centre(tester, find.byKey(const ValueKey('delete-account')));
    await tester.tap(find.byKey(const ValueKey('delete-account')));
    await tester.pumpAndSettle();
    expect(find.text('Удалить аккаунт?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-yes')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isFalse);
    expect(loggedOut, isTrue);
  });

  testWidgets('signing out asks first, and the avatar never shows a digit', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    controller.phone = '+7 (916) 123-45-67';
    var loggedOut = false;

    await tester.pumpWidget(
      _Harness(
        child: ProfileScreen(
          controller: controller,
          onLogout: () => loggedOut = true,
        ),
      ),
    );

    // The phone number starts with a 7 for everyone, so falling back to it
    // put the same digit in every avatar.
    expect(find.text('7'), findsNothing);
    expect(find.byIcon(AppIcons.user), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('logout-button')),
      200,
    );
    await _centre(tester, find.byKey(const ValueKey('logout-button')));
    await tester.tap(find.byKey(const ValueKey('logout-button')));
    await tester.pumpAndSettle();

    expect(find.text('Выйти из аккаунта?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-no')));
    await tester.pumpAndSettle();
    expect(loggedOut, isFalse);

    await tester.tap(find.byKey(const ValueKey('logout-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-yes')));
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });

  testWidgets('a place in a game can be given back', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    // An open game: one «по одобрению» takes a request, not a place.
    final game = controller.games.firstWhere(
      (item) => item.type == GameType.open,
    );

    await tester.pumpWidget(
      _Harness(
        child: GameDetailScreen(controller: controller, game: game),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-join-game')));
    await tester.pumpAndSettle();

    final joined = controller.games.firstWhere((item) => item.id == game.id);
    expect(joined.participants.any((p) => p.isCurrentUser), isTrue);
    // The way in is replaced by the way out, not offered twice.
    expect(find.byKey(const ValueKey('detail-join-game')), findsNothing);

    // The snack floats over the pinned bar; let it go before tapping there.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('detail-leave-game')));
    await tester.pumpAndSettle();
    expect(find.text('Выйти из игры?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-no')));
    await tester.pumpAndSettle();

    expect(
      controller.games
          .firstWhere((item) => item.id == game.id)
          .participants
          .any((p) => p.isCurrentUser),
      isTrue,
    );

    await tester.tap(find.byKey(const ValueKey('detail-leave-game')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-yes')));
    await tester.pumpAndSettle();

    final left = controller.games.firstWhere((item) => item.id == game.id);
    expect(left.participants.any((p) => p.isCurrentUser), isFalse);
    expect(find.byKey(const ValueKey('detail-join-game')), findsOneWidget);
  });

  testWidgets('one screen books for friends or opens a game', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: BookingScreen(
          controller: controller,
          venue: MockData.venues.first,
        ),
      ),
    );
    await _answerBookingSteps(tester, day: fixedNow);
    expect(find.byKey(const ValueKey('pay-share')), findsOneWidget);
    expect(find.byKey(const ValueKey('create-game-submit')), findsNothing);

    // The answers so far stay: the switch only changes what is made of them.
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, 2000),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mode-game')));
    await tester.pumpAndSettle();
    expect(find.text('Новая игра'), findsOneWidget);
    expect(find.byKey(const ValueKey('pay-share')), findsNothing);
    expect(find.byKey(const ValueKey('create-game-submit')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mode-own')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pay-share')), findsOneWidget);
  });

  testWidgets('a filled-in game reads aloud and survives large text', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final semantics = tester.ensureSemantics();
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        textScale: 1.6,
        child: BookingScreen(controller: controller, findPlayers: true),
      ),
    );
    await tester.pumpAndSettle();
    // A new game asks for the sport first, then the club.
    await tester.tap(find.byKey(const ValueKey('create-sport-football')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-venue-empty')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('venue-option-luzhniki')));
    await tester.pumpAndSettle();
    // Large text pushes the days below the fold too.
    await tester.ensureVisible(find.byKey(ValueKey(_dayKey(fixedNow))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(_dayKey(fixedNow))));
    await tester.pumpAndSettle();
    // Large text pushes the hours below the fold, where they are not built.
    final freeHour = find.byWidgetPredicate(
      (widget) => widget is TimeTile && widget.available,
    );
    for (var i = 0; i < 10 && freeHour.evaluate().isEmpty; i++) {
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(freeHour.first);
    await tester.pumpAndSettle();
    await tester.tap(freeHour.first);
    await tester.pumpAndSettle();
    // The game's own steps, which only appear once the hour is picked.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('create-approve-manually')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    expect(
      tester.getSemantics(
        find.byKey(const ValueKey('create-approve-manually')),
      ),
      matchesSemantics(
        label: 'Одобрять вручную\nВы будете подтверждать каждого игрока',
        hasToggledState: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, 4000),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byKey(const ValueKey('mode-game'))),
      matchesSemantics(
        label: 'Нужны игроки\nоткрытая игра',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('a new booking with no clubs says why, not an empty list', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow)..venues = [];
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: BookingScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('create-venue-empty')), findsNothing);
    expect(find.byKey(const ValueKey('create-no-venues')), findsOneWidget);

    // The server did not answer: the step offers to ask again.
    controller.loadFailed = true;
    controller.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('create-load-failed')), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
  });

  testWidgets('booking can change club without starting over', (tester) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);

    await tester.pumpWidget(
      _Harness(
        child: BookingScreen(
          controller: controller,
          venue: MockData.venues.first,
        ),
      ),
    );
    await _answerBookingSteps(tester, day: fixedNow);
    expect(find.textContaining('400\u00A0₽'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('booking-venue-field')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('venue-picker-search')),
      'север',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('venue-option-north')));
    await tester.pumpAndSettle();

    // A different club costs differently, and the summary follows it.
    expect(find.textContaining('400\u00A0₽'), findsNothing);
    expect(find.textContaining('550\u00A0₽'), findsWidgets);
  });

  testWidgets('the club picker searches, and picking one changes the step', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final controller = AppController(now: fixedNow);

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: BookingScreen(controller: controller, findPlayers: true),
      ),
    );
    await tester.pumpAndSettle();

    // Nothing is chosen for the reader: the step asks, and the catalogue
    // lives in the sheet it opens.
    // The sport comes first; the club step opens after it.
    expect(find.byKey(const ValueKey('create-venue-empty')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('create-sport-football')));
    await tester.pumpAndSettle();
    final field = find.byKey(const ValueKey('create-venue-empty'));
    expect(field, findsOneWidget);
    expect(find.text('Арена север'), findsNothing);

    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('venue-picker-search')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('venue-picker-search')),
      'север',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('venue-option-luzhniki')), findsNothing);
    expect(find.byKey(const ValueKey('venue-option-north')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('venue-option-north')));
    await tester.pumpAndSettle();
    expect(find.text('Арена север'), findsOneWidget);
  });

  // Haptics cannot be seen, and on the web preview they do nothing at all,
  // so the only way to know they fire is to listen on the channel they
  // travel down.
  testWidgets('choosing a sport ticks', (tester) async {
    _setPhoneSize(tester);
    final felt = _recordHaptics();

    await tester.pumpWidget(
      _Harness(
        child: SportSelectionScreen(
          sports: MockData.sports,
          initialSelection: const {},
          onContinue: (_) async {},
        ),
      ),
    );
    await tester.ensureVisible(find.text('Футбол'));
    await tester.tap(find.text('Футбол'));
    await tester.pumpAndSettle();

    expect(felt, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('a booking knocks when it goes through', (tester) async {
    _setPhoneSize(tester);
    final felt = _recordHaptics();
    final controller = AppController(now: fixedNow);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _Harness(
        controller: controller,
        child: BookingConfirmationScreen(
          controller: controller,
          draft: BookingDraft(
            venue: MockData.venues.first,
            date: fixedNow.add(const Duration(days: 1)),
            durationMinutes: 60,
            startHour: 20,
            players: 4,
            mode: PaymentMode.split,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('confirm-payment')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(felt, ['HapticFeedbackType.mediumImpact']);
  });
}

/// Collects what the app asks the device to feel.
List<String> _recordHaptics() {
  final felt = <String>[];
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          felt.add(call.arguments as String);
        }
        return null;
      });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return felt;
}

String _dayKey(DateTime day) => 'day-${day.toIso8601String().substring(0, 10)}';

/// Taps the first hour the club will actually take.
///
/// Which hours are free belongs to the club and the day, so a fixed one
/// would make these tests depend on the mock calendar staying still.
Future<void> _pickFreeHour(WidgetTester tester) async {
  final tile = find
      .byWidgetPredicate((widget) => widget is TimeTile && widget.available)
      .first;
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

/// Answers the two steps the booking screen opens with — the day, then the
/// hour — which is what brings the steps below them onto the page.
Future<void> _answerBookingSteps(
  WidgetTester tester, {
  required DateTime day,
}) async {
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey(_dayKey(day))));
  await tester.pumpAndSettle();
  await _pickFreeHour(tester);
}

/// The same for creating a game, which asks for a club first.
Future<void> _answerCreateSteps(
  WidgetTester tester, {
  required DateTime day,
  String venueKey = 'venue-option-luzhniki',
}) async {
  await tester.pumpAndSettle();
  // A new game asks for the sport first, then the club.
  await tester.tap(find.byKey(const ValueKey('create-sport-football')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('create-venue-empty')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey(venueKey)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey(_dayKey(day))));
  await tester.pumpAndSettle();
  await _pickFreeHour(tester);
}

void _setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _Harness extends StatefulWidget {
  const _Harness({required this.child, this.textScale = 1, this.controller});

  final Widget child;

  /// The reader's text size. The layouts have to survive it, so a test can
  /// turn it up.
  final double textScale;

  /// Given when the screen under test navigates. The app's own route table
  /// is mounted underneath it, so a test pushes the locations the app
  /// pushes rather than a set written for the test.
  final AppController? controller;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  // Built once. A router made inside build() is a new navigator on every
  // rebuild, which pulls the ground out from under anything open.
  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(body: widget.child),
        routes: widget.controller == null
            ? const []
            : shellRoutes(widget.controller!),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      theme: AppTheme.light(),
      // The screens read their words from the same place the app does.
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: widget.textScale,
        maxScaleFactor: widget.textScale,
        child: child!,
      ),
    );
  }
}

/// Ticks both boxes at sign-in: the offer and the consent to processing are
/// separate documents. Taps the boxes: the words hold links to the
/// documents.
Future<void> _acceptBoth(WidgetTester tester) async {
  // The boxes, not the words: the document's name in the words is a link.
  for (final box in ['terms-box', 'consent-box']) {
    var finder = find.byKey(ValueKey(box));
    if (finder.evaluate().isEmpty) {
      finder = find.byKey(ValueKey('email-$box'));
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }
  for (final key in ['registration-continue', 'send-email-code']) {
    final button = find.byKey(ValueKey(key));
    if (button.evaluate().isNotEmpty) {
      await tester.ensureVisible(button);
    }
  }
}

/// Brings [finder] to the middle of its list. Stopping as soon as it peeks
/// in at an edge leaves its centre, where a tap lands, off the screen.
Future<void> _centre(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}
