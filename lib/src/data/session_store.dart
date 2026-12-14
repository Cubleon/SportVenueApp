import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_client.dart';

/// Where the signed-in session lives between launches.
abstract class SessionStore {
  Future<ApiTokenPair?> read();

  Future<void> write(ApiTokenPair tokens);

  Future<void> clear();
}

/// A storage failure without credentials or platform error details.
class SessionStorageException implements Exception {
  const SessionStorageException();
}

/// Keychain on Apple devices, encrypted storage backed by Android KeyStore,
/// and WebCrypto-backed storage on HTTPS/localhost in the browser.
class SecureSessionStore implements SessionStore {
  const SecureSessionStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // This app does not share credentials with other apps. The login
            // keychain also works in local macOS builds without provisioning.
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          );

  static const _key = 'sportvenue.session';

  final FlutterSecureStorage _storage;

  @override
  Future<ApiTokenPair?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) {
        throw const FormatException('Invalid saved session');
      }
      return ApiTokenPair.fromJson(json);
    } on FormatException {
      // Remove corrupt data, but preserve a session if Keychain is merely
      // temporarily unavailable (for example while the device is locked).
      await clear();
      return null;
    } catch (_) {
      throw const SessionStorageException();
    }
  }

  @override
  Future<void> write(ApiTokenPair tokens) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(tokens.toJson()));
    } catch (_) {
      throw const SessionStorageException();
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {
      throw const SessionStorageException();
    }
  }
}

/// Keeps nothing for fixtures and the demo build.
class NoSessionStore implements SessionStore {
  const NoSessionStore();

  @override
  Future<ApiTokenPair?> read() async => null;

  @override
  Future<void> write(ApiTokenPair tokens) async {}

  @override
  Future<void> clear() async {}
}
