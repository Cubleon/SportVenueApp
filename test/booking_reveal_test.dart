import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_venue_app/l10n/l10n.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/src/router.dart';
import 'package:sport_venue_app/src/theme/app_theme.dart';

/// A free hour tapped on the club's screen opens the form with that hour
/// picked, and the form scrolls it into view rather than leaving it below
/// the pay bar.
void main() {
  testWidgets('an hour from a link is scrolled into view', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = AppController(now: DateTime(2026, 5, 24, 12));
    addTearDown(app.dispose);
    final router = GoRouter(
      initialLocation: Routes.book(
        'luzhniki',
        date: DateTime(2026, 5, 24),
      ).replaceFirst('?', '?time=21:00&'),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(),
          routes: shellRoutes(app),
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

    final hour = tester.getRect(find.text('21:00'));
    expect(hour.top, greaterThan(0));
    expect(hour.bottom, lessThan(844 * 0.7));
  });
}
