import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_venue_app/src/data/api_client.dart';
import 'package:sport_venue_app/src/data/session_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final values = <String, String>{};
  final calls = <MethodCall>[];
  String? failingMethod;

  setUp(() {
    values.clear();
    calls.clear();
    failingMethod = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == failingMethod) {
            throw PlatformException(code: 'storage_unavailable');
          }
          final args = call.arguments as Map;
          final key = args['key'] as String;
          switch (call.method) {
            case 'read':
              return values[key];
            case 'write':
              values[key] = args['value'] as String;
              return null;
            case 'delete':
              values.remove(key);
              return null;
          }
          throw StateError('Unexpected storage operation: ${call.method}');
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('new store instances restore tokens and logout removes them', () async {
    await const SecureSessionStore().write(_tokens);
    final restored = await const SecureSessionStore().read();
    expect(restored?.toJson(), _tokens.toJson());
    expect(jsonDecode(values.values.single), _tokens.toJson());
    await const SecureSessionStore().clear();
    expect(await const SecureSessionStore().read(), isNull);
  });

  test(
    'local macOS builds use Keychain without shared-group provisioning',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await const SecureSessionStore().write(_tokens);
      final options = (calls.single.arguments as Map)['options'] as Map;
      expect(options['usesDataProtectionKeychain'], 'false');
    },
  );

  test(
    'corrupt sessions are removed without deleting other stored data',
    () async {
      for (final corrupt in ['{', '[]', '{"access_token":"incomplete"}']) {
        values['sportvenue.session'] = corrupt;
        values['another.setting'] = 'preserve';
        expect(await const SecureSessionStore().read(), isNull);
        expect(values, {'another.setting': 'preserve'});
      }
    },
  );

  test('a temporary read failure preserves the saved session', () async {
    await const SecureSessionStore().write(_tokens);
    failingMethod = 'read';
    await expectLater(
      const SecureSessionStore().read(),
      throwsA(isA<SessionStorageException>()),
    );
    expect(calls.where((call) => call.method == 'delete'), isEmpty);
    failingMethod = null;
    expect(
      (await const SecureSessionStore().read())?.toJson(),
      _tokens.toJson(),
    );
  });

  for (final method in ['write', 'delete']) {
    test(
      '$method failures are reported instead of silently succeeding',
      () async {
        failingMethod = method;
        await expectLater(
          method == 'write'
              ? const SecureSessionStore().write(_tokens)
              : const SecureSessionStore().clear(),
          throwsA(isA<SessionStorageException>()),
        );
      },
    );
  }
}

final _tokens = ApiTokenPair(
  accessToken: 'test-access',
  refreshToken: 'test-refresh',
  tokenType: 'bearer',
  expiresAt: DateTime.utc(2030),
);
