import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sport_venue_app/src/app.dart';
import 'package:sport_venue_app/src/data/api_client.dart';
import 'package:sport_venue_app/src/data/app_controller.dart';
import 'package:sport_venue_app/src/data/session_store.dart';

/// A store that keeps what it is given, for the length of a test.
class _MemoryStore implements SessionStore {
  ApiTokenPair? tokens;
  int writes = 0;
  int clears = 0;
  Future<void> Function()? beforeWrite;
  Future<void> Function()? beforeRead;

  @override
  Future<ApiTokenPair?> read() async {
    final saved = tokens;
    await beforeRead?.call();
    return saved;
  }

  @override
  Future<void> write(ApiTokenPair value) async {
    await beforeWrite?.call();
    tokens = value;
    writes++;
  }

  @override
  Future<void> clear() async {
    tokens = null;
    clears++;
  }
}

void main() {
  test('a stored session goes straight to the main screen', () async {
    final store = _MemoryStore()..tokens = _pair;
    final controller = _controllerWith(store, unauthorized: false);
    addTearDown(controller.dispose);

    expect(await controller.restoreSession(), isTrue);
    expect(controller.isSignedIn, isTrue);
    expect(controller.userId, 'user-1');
    expect(controller.venues.single.id, 'luzhniki');
  });

  test('a session the server no longer honours is dropped', () async {
    final store = _MemoryStore()..tokens = _pair;
    final controller = _controllerWith(store, unauthorized: true);
    addTearDown(controller.dispose);

    // Not an error to report: the reader signs in again, and the dead token
    // does not sit on the device waiting to fail the next launch too.
    expect(await controller.restoreSession(), isFalse);
    expect(controller.isSignedIn, isFalse);
    expect(store.tokens, isNull);
    expect(store.clears, greaterThan(0));
  });

  test('nothing stored means nothing to restore', () async {
    final store = _MemoryStore();
    final controller = _controllerWith(store, unauthorized: false);
    addTearDown(controller.dispose);

    expect(await controller.restoreSession(), isFalse);
    expect(controller.isSignedIn, isFalse);
  });

  test('signing in hands the tokens to the store', () async {
    final store = _MemoryStore();
    final controller = _controllerWith(store, unauthorized: false);
    addTearDown(controller.dispose);

    await controller.startPhoneVerification('+7 (900) 000-00-00');
    await controller.checkPhoneVerification();

    expect(store.tokens?.accessToken, 'access-token');
    expect(store.writes, greaterThan(0));

    await controller.logout();
    expect(store.tokens, isNull);
  });

  for (final method in ['password', 'phone', 'email', 'registration']) {
    test('$method sign-in survives a new client without credentials', () async {
      final store = _MemoryStore();
      final first = _controllerWith(store);
      addTearDown(first.dispose);

      switch (method) {
        case 'password':
          await first.loginWithPassword('misha', 'password');
        case 'phone':
          await first.startPhoneVerification('+79000000000');
          await first.checkPhoneVerification();
        case 'email':
          await first.startEmailVerification('misha@example.test');
          await first.verifyEmailCode('123456');
        case 'registration':
          await first.registerAccount(
            const ApiRegistration(
              login: 'misha',
              password: 'password',
              phone: '+79000000000',
              email: 'misha@example.test',
              firstName: 'Миша',
              lastName: 'Иванов',
              consentAccepted: true,
              termsAccepted: true,
            ),
          );
      }
      expect(store.tokens?.refreshToken, 'refresh-token');

      final requests = <http.Request>[];
      final reopened = _controllerWith(store, requests: requests);
      addTearDown(reopened.dispose);
      expect(await reopened.restoreSession(), isTrue);
      expect(reopened.userId, first.userId);
      expect(reopened.phone, '+79000000000');
      expect(requests.any((r) => r.url.path.contains('/auth/')), isFalse);
    });
  }

  testWidgets('a reopened app shows home without the sign-in form', (
    tester,
  ) async {
    final store = _MemoryStore()..tokens = _pair;
    final controller = _controllerWith(store);
    addTearDown(controller.dispose);
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(SportVenueApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-method-selector')), findsNothing);
  });

  test(
    'an expired access token is renewed and saved for the next launch',
    () async {
      final store = _MemoryStore()..tokens = _pair;
      final requests = <http.Request>[];
      final controller = _controllerWith(
        store,
        expireStoredAccess: true,
        requests: requests,
      );
      addTearDown(controller.dispose);

      expect(await controller.restoreSession(), isTrue);
      expect(store.tokens?.refreshToken, 'refresh-token');
      expect(
        requests.where((r) => r.url.path.endsWith('/auth/refresh')),
        hasLength(1),
      );

      final reopened = _controllerWith(store, expireStoredAccess: true);
      addTearDown(reopened.dispose);
      expect(await reopened.restoreSession(), isTrue);
      expect(reopened.userId, 'user-1');
    },
  );

  test('sign-in waits until the device has saved the session', () async {
    final started = Completer<void>();
    final finish = Completer<void>();
    final store = _MemoryStore()
      ..beforeWrite = () async {
        started.complete();
        await finish.future;
      };
    final controller = _controllerWith(store);
    addTearDown(controller.dispose);
    final pending = controller.loginWithPassword('misha', 'password');
    await started.future;
    expect(controller.isSignedIn, isFalse);
    expect(store.tokens, isNull);
    finish.complete();
    await pending;
    expect(controller.isSignedIn, isTrue);
    expect(store.tokens, isNotNull);
  });

  test(
    'logout clears a slow pending write instead of resurrecting it',
    () async {
      final started = Completer<void>();
      final finish = Completer<void>();
      final store = _MemoryStore()
        ..beforeWrite = () async {
          started.complete();
          await finish.future;
        };
      final controller = _controllerWith(store);
      addTearDown(controller.dispose);
      final pending = controller.loginWithPassword('misha', 'password');
      await started.future;
      controller.logout();
      finish.complete();
      await pending;
      await controller.apiClient!.tokensPersisted;
      expect(controller.isSignedIn, isFalse);
      expect(store.tokens, isNull);
      store.beforeWrite = null;
      final reopened = _controllerWith(store);
      addTearDown(reopened.dispose);
      expect(await reopened.restoreSession(), isFalse);
    },
  );

  test('logout during a slow restore cannot sign the user back in', () async {
    final started = Completer<void>();
    final finish = Completer<void>();
    final store = _MemoryStore()
      ..tokens = _pair
      ..beforeRead = () async {
        started.complete();
        await finish.future;
      };
    final controller = _controllerWith(store);
    addTearDown(controller.dispose);
    final restoring = controller.restoreSession();
    await started.future;
    controller.logout();
    finish.complete();
    expect(await restoring, isFalse);
    await controller.apiClient!.tokensPersisted;
    expect(controller.isSignedIn, isFalse);
    expect(store.tokens, isNull);
  });

  test('a storage failure is reported and the next login can retry', () async {
    final store = _MemoryStore()
      ..beforeWrite = () async {
        throw const SessionStorageException();
      };
    final controller = _controllerWith(store);
    addTearDown(controller.dispose);
    await expectLater(
      controller.loginWithPassword('misha', 'password'),
      throwsA(isA<SessionStorageException>()),
    );
    expect(controller.isSignedIn, isFalse);
    expect(store.tokens, isNull);
    store.beforeWrite = null;
    await controller.loginWithPassword('misha', 'password');
    expect(controller.isSignedIn, isTrue);
    expect(store.tokens, isNotNull);
  });

  for (final method in ['phone', 'email']) {
    test(
      '$method retries storage without reusing a confirmed challenge',
      () async {
        final store = _MemoryStore()
          ..beforeWrite = () async {
            throw const SessionStorageException();
          };
        final requests = <http.Request>[];
        final controller = _controllerWith(store, requests: requests);
        addTearDown(controller.dispose);
        if (method == 'phone') {
          await controller.startPhoneVerification('+79000000000');
        } else {
          await controller.startEmailVerification('misha@example.test');
        }
        Future<void> confirm() async {
          if (method == 'phone') {
            await controller.checkPhoneVerification();
          } else {
            await controller.verifyEmailCode('123456');
          }
        }

        await expectLater(confirm(), throwsA(isA<SessionStorageException>()));
        expect(controller.isSignedIn, isFalse);
        store.beforeWrite = null;
        await confirm();
        expect(controller.isSignedIn, isTrue);
        expect(store.tokens?.refreshToken, 'refresh-token');
        expect(
          requests.where(
            (r) => r.url.path.endsWith(
              method == 'phone' ? '/auth/call/status' : '/auth/email/verify',
            ),
          ),
          hasLength(1),
        );
      },
    );
  }

  test('concurrent refresh waits for one durable token rotation', () async {
    final started = Completer<void>();
    final finish = Completer<void>();
    final store = _MemoryStore()..tokens = _pair;
    store.beforeWrite = () async {
      if (store.writes == 1) {
        started.complete();
        await finish.future;
      }
    };
    final requests = <http.Request>[];
    final controller = _controllerWith(
      store,
      expireStoredAccess: true,
      requests: requests,
    );
    addTearDown(controller.dispose);
    final restoring = controller.restoreSession();
    await started.future;
    final alsoRefreshing = controller.apiClient!.refreshTokens();
    expect(store.tokens?.refreshToken, 'stored-refresh');
    expect(controller.isSignedIn, isFalse);
    finish.complete();
    await alsoRefreshing;
    expect(await restoring, isTrue);
    expect(store.tokens?.refreshToken, 'refresh-token');
    expect(
      requests.where((r) => r.url.path.endsWith('/auth/refresh')),
      hasLength(1),
    );
  });
}

AppController _controllerWith(
  SessionStore store, {
  bool unauthorized = false,
  bool expireStoredAccess = false,
  List<http.Request>? requests,
}) {
  final client = SportVenueApiClient(
    baseUrl: 'https://api.example.test/api/v1',
    httpClient: MockClient((request) async {
      requests?.add(request);
      final path = request.url.path;
      if (path.endsWith('/me') &&
          (unauthorized ||
              (expireStoredAccess &&
                  request.headers['authorization'] ==
                      'Bearer stored-access'))) {
        return http.Response('{"detail":"expired"}', 401, headers: _json);
      }
      if (path.endsWith('/auth/login') ||
          path.endsWith('/auth/register') ||
          path.endsWith('/auth/email/verify')) {
        return http.Response(_tokensJson, 200, headers: _json);
      }
      if (path.endsWith('/auth/email/start')) {
        return http.Response(
          jsonEncode({
            'challenge_id': 'email-1',
            'expires_at': '2030-01-01T00:00:00Z',
            'resend_available_at': '2030-01-01T00:00:00Z',
          }),
          201,
          headers: _json,
        );
      }
      if (path.endsWith('/auth/call/start')) {
        return http.Response(
          '{"challenge_id":"c1","expires_at":"2030-01-01T00:00:00Z", "call_phone":"+78005008275","call_phone_pretty":"+7 (800) 500-8275"}',
          200,
          headers: _json,
        );
      }
      if (path.endsWith('/auth/call/status')) {
        return http.Response(
          '{"status":"confirmed","tokens":$_tokensJson}',
          200,
          headers: _json,
        );
      }
      if (path.endsWith('/auth/refresh')) {
        if (expireStoredAccess) {
          expect(jsonDecode(request.body)['refresh_token'], 'stored-refresh');
          return http.Response(_tokensJson, 200, headers: _json);
        }
        return http.Response('{"detail":"expired"}', 401, headers: _json);
      }
      if (path.endsWith('/sports')) {
        return http.Response('[$_sportJson]', 200, headers: _json);
      }
      if (path.endsWith('/venues')) {
        return http.Response('[$_venueJson]', 200, headers: _json);
      }
      if (path.endsWith('/me')) {
        return http.Response(_userJson, 200, headers: _json);
      }
      if (path.endsWith('/bookings') ||
          path.endsWith('/games') ||
          path.endsWith('/notifications')) {
        return http.Response('[]', 200, headers: _json);
      }
      fail('Unexpected request: ${request.method} ${request.url}');
    }),
  );
  addTearDown(client.close);
  return AppController.connected(
    now: DateTime(2026, 8, 1),
    api: client,
    session: store,
  );
}

const _json = {'content-type': 'application/json; charset=utf-8'};

final _pair = ApiTokenPair(
  accessToken: 'stored-access',
  refreshToken: 'stored-refresh',
  tokenType: 'bearer',
  expiresAt: DateTime.utc(2030),
);

const _tokensJson =
    '{"access_token":"access-token","refresh_token":"refresh-token",'
    '"token_type":"bearer","expires_at":"2030-01-01T00:00:00Z"}';

const _sportJson =
    '{"id":"football","name":"футбол","icon":"⚽","color":"#00C853",'
    '"sort_order":10}';

const _venueJson =
    '{"id":"luzhniki","club_id":"luzhniki","club_name":"лужники",'
    '"city_id":"moscow","name":"лужники","address":"ул. Лужники, 24",'
    '"geo_lat":55.715765,"geo_lng":37.553895,"sport_ids":["football"],'
    '"capacity_min":2,"capacity_max":10,"base_price_per_hour":1600,'
    '"rating":4.8,"description":"крытые поля",'
    '"cancellation_policy":"за 24 часа"}';

const _userJson =
    '{"id":"user-1","phone":"+79000000000","name":"Миша","last_name":null,'
    '"avatar_url":null,"birth_date":null,"gender":null,"city_id":"moscow",'
    '"geo_lat":null,"geo_lng":null,"preferred_sports":[$_sportJson],'
    '"created_at":"2026-08-01T10:00:00Z"}';
