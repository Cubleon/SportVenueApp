import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_venue_app/l10n/l10n.dart';
import 'package:sport_venue_app/src/app.dart';
import 'package:sport_venue_app/src/data/api_client.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/src/data/session_store.dart';
import 'package:sport_venue_app/src/router.dart';
import 'package:sport_venue_app/src/screens/profile_screen.dart';
import 'package:sport_venue_app/src/theme/app_theme.dart';

import 'support/profile_fixture.dart';

void main() {
  late ProfileFixture fixture;
  late AppController controller;
  setUp(() {
    fixture = ProfileFixture();
    controller = AppController(
      api: fixture.client,
      session: _SavedSession(fixture.client.tokens!),
    );
  });
  tearDown(() {
    controller.dispose();
    fixture.client.close();
  });

  testWidgets('restored account with missing names opens home directly', (
    tester,
  ) async {
    _phoneSize(tester);
    await _launch(tester, controller, 'incomplete');
    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(find.text('Давайте познакомимся'), findsNothing);
    expect(find.byKey(const ValueKey('profile-first-name')), findsNothing);
    expect(fixture.updates, isEmpty);
  });

  testWidgets(
    'registration names are reused across launches without another form',
    (tester) async {
      _phoneSize(tester);
      fixture.profile.addAll({
        'name': 'Анна',
        'last_name': 'Иванова',
        'middle_name': 'Сергеевна',
      });
      await _launch(tester, controller, 'first');
      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
      expect(controller.fullName, 'Иванова Анна Сергеевна');
      final restored = AppController(
        api: fixture.client,
        session: _SavedSession(fixture.client.tokens!),
      );
      addTearDown(restored.dispose);
      await _launch(tester, restored, 'second');
      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
      expect(restored.fullName, 'Иванова Анна Сергеевна');
      expect(find.byKey(const ValueKey('profile-first-name')), findsNothing);
      expect(fixture.updates, isEmpty);
    },
  );

  testWidgets(
    'missing names never intercept links and the retired setup URL opens home',
    (tester) async {
      _phoneSize(tester);
      await controller.restoreSession();
      final boot = AppBoot()
        ..ready = true
        ..onboarded = true;
      final router = buildRouter(
        controller: controller,
        boot: boot,
        restoring: Future.value(true),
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
      router.go(Routes.history);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, Routes.history);
      router.go(Routes.profileSetup);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, Routes.home);
      expect(find.text('Давайте познакомимся'), findsNothing);
      expect(fixture.updates, isEmpty);
    },
  );

  testWidgets('names can still be edited voluntarily from the profile', (
    tester,
  ) async {
    _phoneSize(tester);
    await controller.restoreSession();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: Scaffold(
          body: ProfileScreen(controller: controller, onLogout: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('edit-profile-name')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('save-profile-name')));
    await tester.tap(find.byKey(const ValueKey('save-profile-name')));
    await tester.pumpAndSettle();
    expect(find.text('Введите фамилию'), findsOneWidget);
    expect(find.text('Введите имя'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('profile-last-name')),
      'Иванова',
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile-first-name')),
      'Анна',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('save-profile-name')));
    await tester.tap(find.byKey(const ValueKey('save-profile-name')));
    await tester.pumpAndSettle();
    expect(controller.fullName, 'Иванова Анна');
    expect(find.byKey(const ValueKey('profile-screen')), findsOneWidget);
    expect(fixture.updates, hasLength(1));
  });
}

Future<void> _launch(
  WidgetTester tester,
  AppController controller,
  String key,
) async {
  await tester.pumpWidget(
    SportVenueApp(key: ValueKey(key), controller: controller),
  );
  await tester.pump(const Duration(milliseconds: 2700));
  await tester.pumpAndSettle();
}

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _SavedSession implements SessionStore {
  _SavedSession(this.tokens);
  final ApiTokenPair tokens;
  @override
  Future<ApiTokenPair?> read() async => tokens;
  @override
  Future<void> write(ApiTokenPair tokens) async {}
  @override
  Future<void> clear() async {}
}
