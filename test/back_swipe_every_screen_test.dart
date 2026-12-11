import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_venue_app/l10n/l10n.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/src/router.dart';
import 'package:sport_venue_app/src/theme/app_theme.dart';

/// Every screen that opens over another one can be swiped back from the
/// left edge, whatever lies under the finger there: a picture, a row of
/// days that scrolls sideways, a list.
void main() {
  final now = DateTime(2026, 5, 24, 12);

  final screens = <String, String>{
    'game': Routes.game('game-1'),
    'venue': Routes.venue('luzhniki'),
    'book a club': Routes.book('luzhniki'),
    'booking': Routes.booking('booking-demo'),
    'booking created': Routes.created('booking-demo'),
    'pay a share': Routes.pay('booking-demo'),
    'my bookings': Routes.bookings,
    'my games': Routes.myGames,
    'history': Routes.history,
    'notifications': Routes.notifications,
    'new booking': Routes.create(),
    'new game': Routes.create(game: true),
    'my venue submissions': Routes.venueSubmissions,
  };

  // Heights to start the swipe at: high, middle and low on the screen, so
  // a sideways list or a picture under the edge is crossed somewhere.
  const heights = [140.0, 330.0, 520.0, 700.0];

  for (final entry in screens.entries) {
    for (final y in heights) {
      testWidgets('${entry.key}: a swipe from the edge at $y goes back', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final controller = AppController(now: now);
        addTearDown(controller.dispose);
        final router = GoRouter(
          initialLocation: entry.value,
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) =>
                  const Scaffold(body: Center(child: Text('home'))),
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
        final before = router.state.uri.toString();

        final gesture = await tester.startGesture(Offset(4, y));
        for (var i = 0; i < 10; i++) {
          await gesture.moveBy(const Offset(30, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await tester.pumpAndSettle();

        expect(
          router.state.uri.toString(),
          isNot(before),
          reason: 'still on ${entry.key}',
        );
      });
    }
  }

  // The swipe is not the only way back: every one of these screens has a
  // back button too, and it works.
  for (final entry in screens.entries) {
    testWidgets('${entry.key}: the back button goes back', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = AppController(now: now);
      addTearDown(controller.dispose);
      final router = GoRouter(
        initialLocation: entry.value,
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('home'))),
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
      final before = router.state.uri.toString();

      final back = find.byTooltip('Назад');
      expect(back, findsWidgets, reason: 'no back button on ${entry.key}');
      await tester.tap(back.first);
      await tester.pumpAndSettle();

      expect(
        router.state.uri.toString(),
        isNot(before),
        reason: 'the back button did nothing on ${entry.key}',
      );
    });
  }

  // Screens opened by a push rather than by an address take the same way
  // back: a player's page from a game.
  testWidgets('a player opened from a game swipes back to the game', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = AppController(now: now);
    addTearDown(controller.dispose);
    final router = GoRouter(
      initialLocation: Routes.game('game-1'),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(),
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
    final organiser = find.text('Максим Орлов');
    // The game screen's bottom bar can cover the organiser's card (a
    // request game says its terms above the button): scroll it into view
    // first, as a person would.
    await tester.ensureVisible(organiser.first);
    await tester.pumpAndSettle();
    await tester.tap(organiser.first);
    await tester.pumpAndSettle();
    final player = ModalRoute.of(tester.element(organiser.last))!;
    expect(player.isCurrent, isTrue, reason: 'the player page is open');

    final gesture = await tester.startGesture(const Offset(4, 400));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(player.isActive, isFalse, reason: 'the player page went away');
    expect(router.state.uri.toString(), Routes.game('game-1'));
  });
}
