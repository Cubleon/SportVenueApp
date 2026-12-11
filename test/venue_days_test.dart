import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sport_venue_app/l10n/l10n.dart';
import 'package:sport_venue_app/src/data/api_client.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/src/data/mock_data.dart';
import 'package:sport_venue_app/src/screens/venue_screen.dart';
import 'package:sport_venue_app/src/theme/app_theme.dart';

Widget _app(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: L.localizationsDelegates,
    supportedLocales: L.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  final fixedNow = DateTime(2026, 5, 24);

  testWidgets('the club page asks for the hours of the day chosen on it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final asked = <String>[];
    final client = SportVenueApiClient(
      baseUrl: 'https://api.example.test/api/v1',
      httpClient: MockClient((request) async {
        asked.add(request.url.query);
        return http.Response(
          '[]',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(client.close);
    final controller = AppController(now: fixedNow, api: client)
      ..venues = List.of(MockData.venues);
    addTearDown(controller.dispose);
    final venue = MockData.venues.firstWhere((venue) => !venue.isPublic);

    await tester.pumpWidget(
      _app(VenueScreen(controller: controller, venue: venue)),
    );
    await tester.pumpAndSettle();
    expect(asked.single, contains('2026-05-24'));

    final terms = find.byKey(const ValueKey('venue-cancel-terms'));
    await tester.scrollUntilVisible(
      terms,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Бесплатная отмена не позднее чем за'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('venue-no-hours')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('day-2026-05-26')));
    await tester.pumpAndSettle();
    expect(asked.last, contains('2026-05-26'));
    expect(asked, hasLength(2));
  });
}
