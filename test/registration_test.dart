import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sport_venue_app/src/app.dart';
import 'package:sport_venue_app/src/data/api_client.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/l10n/l10n.dart';
import 'package:sport_venue_app/src/screens/profile_screen.dart';
import 'package:sport_venue_app/src/theme/app_theme.dart';

void main() {
  late _Fixture fixture;
  late AppController controller;
  setUp(() {
    fixture = _Fixture();
    controller = AppController(api: fixture.api);
  });
  tearDown(() {
    controller.dispose();
    fixture.api.close();
  });

  testWidgets(
    'registration collects identity and all three methods open one account',
    (tester) async {
      await _launch(tester, controller);
      await _tap(tester, 'open-registration');
      await _fill(tester);
      await _tap(tester, 'register-consent');
      await _tap(tester, 'register-terms');
      await _tap(tester, 'register-submit');
      final registration = fixture.requests.singleWhere(
        (r) => r.url.path.endsWith('/auth/register'),
      );
      expect(jsonDecode(registration.body), {
        'login': 'anna',
        'password': 'my-password',
        'phone': '+79991234567',
        'email': 'anna@example.test',
        'name': 'Анна',
        'last_name': 'Иванова',
        'middle_name': 'Сергеевна',
        'consent_accepted': true,
        'terms_accepted': true,
      });
      expect(controller.fullName, 'Иванова Анна Сергеевна');
      expect(controller.login, 'anna');

      expect(find.text('Какой спорт?'), findsOneWidget);
      await _tap(tester, 'sports-continue');
      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);

      controller.logout();
      await tester.pumpAndSettle();
      await tester.tap(find.text('По логину'));
      await tester.pumpAndSettle();
      await _enter(tester, 'login-field', 'anna');
      await _enter(tester, 'password-field', 'my-password');
      await _tap(tester, 'login-submit');
      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
      expect(controller.userId, 'registered-player');
      expect(find.text('Какой спорт?'), findsNothing);

      controller.logout();
      await tester.pumpAndSettle();
      await _enter(tester, 'phone-field', '9991234567');
      await _tap(tester, 'consent-toggle');
      await _tap(tester, 'registration-continue');
      await _tap(tester, 'check-call');
      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
      expect(controller.userId, 'registered-player');

      controller.logout();
      await tester.pumpAndSettle();
      await _tap(tester, 'email-sign-in');
      await _enter(tester, 'email-field', 'anna@example.test');
      await _tap(tester, 'email-consent-toggle');
      await _tap(tester, 'send-email-code');
      await _enter(tester, 'email-code-field', '012345');
      await _tap(tester, 'verify-email-code');
      expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
      expect(controller.userId, 'registered-player');
      expect(controller.phone, '+79991234567');
      expect(controller.email, 'anna@example.test');
    },
  );

  testWidgets(
    'unknown phone and email explain registration and offer the form',
    (tester) async {
      await _launch(tester, controller);
      await _enter(tester, 'phone-field', '9991234567');
      await _tap(tester, 'consent-toggle');
      await _tap(tester, 'registration-continue');
      expect(
        find.text('Аккаунт не найден. Сначала зарегистрируйтесь.'),
        findsOneWidget,
      );
      expect(controller.isSignedIn, isFalse);
      await _tap(tester, 'email-sign-in');
      await _enter(tester, 'email-field', 'anna@example.test');
      await _tap(tester, 'email-consent-toggle');
      await _tap(tester, 'send-email-code');
      expect(
        find.text('Аккаунт не найден. Сначала зарегистрируйтесь.'),
        findsOneWidget,
      );
      await _tap(tester, 'email-open-registration');
      expect(
        find.byKey(const ValueKey('account-registration-screen')),
        findsOneWidget,
      );
      expect(fixture.registered, isFalse);
    },
  );

  testWidgets(
    'registration validates required identity, matching password and consent',
    (tester) async {
      await _launch(tester, controller);
      await _tap(tester, 'open-registration');
      await _tap(tester, 'register-submit');
      expect(
        fixture.requests.where((r) => r.url.path.endsWith('/auth/register')),
        isEmpty,
      );
      await _fill(tester);
      await _enter(tester, 'register-confirmation', 'different-password');
      await _tap(tester, 'register-consent');
      await _tap(tester, 'register-terms');
      await _tap(tester, 'register-submit');
      expect(find.text('Пароли не совпадают'), findsOneWidget);
      expect(fixture.registered, isFalse);
      await _enter(tester, 'register-confirmation', 'my-password');
      fixture.registrationError = 'phone already registered';
      await _tap(tester, 'register-submit');
      expect(
        find.text('Этот телефон уже зарегистрирован. Войдите в свой аккаунт.'),
        findsOneWidget,
      );
      expect(controller.isSignedIn, isFalse);
      expect(fixture.api.tokens, isNull);
    },
  );

  testWidgets(
    'profile logout preserves the account and permits signing in again',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await controller.registerAccount(
        const ApiRegistration(
          login: 'anna',
          password: 'my-password',
          phone: '+79991234567',
          email: 'anna@example.test',
          firstName: 'Анна',
          lastName: 'Иванова',
          consentAccepted: true,
          termsAccepted: true,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: Scaffold(
            body: ProfileScreen(
              controller: controller,
              onLogout: controller.logout,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('logout-button')),
        200,
      );
      await _tap(tester, 'logout-button');
      expect(find.text('Выйти из аккаунта?'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('action-confirmation-field')),
        findsNothing,
      );
      await _tap(tester, 'confirm-yes');
      expect(controller.isSignedIn, isFalse);
      expect(
        fixture.requests.where((request) => request.method == 'DELETE'),
        isEmpty,
      );
      await controller.loginWithPassword('anna', 'my-password');
      expect(controller.isSignedIn, isTrue);
      expect(controller.userId, 'registered-player');
      expect(controller.login, 'anna');
    },
  );

  test(
    'logout discards late registration response and does not restore tokens',
    () async {
      final started = Completer<void>();
      final gate = Completer<void>();
      fixture.beforeRegister = () async {
        started.complete();
        await gate.future;
      };
      final registering = controller.registerAccount(
        const ApiRegistration(
          login: 'anna',
          password: 'my-password',
          phone: '+79991234567',
          email: 'anna@example.test',
          firstName: 'Анна',
          lastName: 'Иванова',
          consentAccepted: true,
          termsAccepted: true,
        ),
      );
      await started.future;
      controller.logout();
      gate.complete();
      await registering;
      expect(controller.isSignedIn, isFalse);
      expect(fixture.api.tokens, isNull);
    },
  );
}

Future<void> _launch(WidgetTester tester, AppController controller) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(SportVenueApp(controller: controller));
  await tester.pump(const Duration(milliseconds: 2700));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String value) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester) async {
  for (final field in {
    'login': 'anna',
    'password': 'my-password',
    'confirmation': 'my-password',
    'last-name': 'Иванова',
    'first-name': 'Анна',
    'middle-name': 'Сергеевна',
    'phone': '+79991234567',
    'email': 'anna@example.test',
  }.entries) {
    await _enter(tester, 'register-${field.key}', field.value);
  }
}

class _Fixture {
  bool registered = false;
  String? registrationError;
  Future<void> Function()? beforeRegister;
  final requests = <http.Request>[];
  final profile = <String, dynamic>{
    'id': 'registered-player',
    'login': 'anna',
    'account_type': 'player',
    'phone': '+79991234567',
    'email': 'anna@example.test',
    'name': 'Анна',
    'last_name': 'Иванова',
    'middle_name': 'Сергеевна',
    'preferred_sports': [],
  };
  final tokens = {
    'access_token': 'player-access',
    'refresh_token': 'player-refresh',
    'token_type': 'bearer',
    'expires_at': '2030-01-01T00:00:00Z',
  };
  late final api = SportVenueApiClient(
    baseUrl: 'https://api.example.test/api/v1',
    httpClient: MockClient((request) async {
      requests.add(request);
      final path = request.url.path;
      if (path.endsWith('/auth/register')) {
        await beforeRegister?.call();
        if (registrationError != null) {
          return _json({'detail': registrationError}, 409);
        }
        registered = true;
        return _json(tokens, 201);
      }
      if (path.endsWith('/auth/login')) return _json(tokens);
      if (path.endsWith('/call/start') || path.endsWith('/email/start')) {
        if (!registered) return _json({'detail': 'registration required'}, 404);
        return _json({
          'challenge_id': 'registered-challenge',
          'expires_at': DateTime.now()
              .add(const Duration(minutes: 5))
              .toIso8601String(),
          'resend_available_at': DateTime.now()
              .add(const Duration(seconds: 60))
              .toIso8601String(),
          'call_phone': '+78005008275',
          'call_phone_pretty': '+7 (800) 500-82-75',
        }, 201);
      }
      if (path.endsWith('/call/status')) {
        return _json({'status': 'confirmed', 'tokens': tokens});
      }
      if (path.endsWith('/email/verify')) return _json(tokens);
      if (path.endsWith('/me')) return _json(profile);
      if (path.endsWith('/sports')) {
        return _json([
          {'id': 'football', 'name': 'Футбол', 'icon': '⚽', 'color': '#00C853'},
        ]);
      }
      return _json([]);
    }),
  );

  http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
}
