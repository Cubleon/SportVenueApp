import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/data/api_client.dart';
import 'src/licenses.dart';

void main() {
  // A store build sent out with the server's address on plain http would
  // carry sign-ins and payments in the open. iPhone refuses such an address
  // by itself; Android and the web would not, so the app refuses to start
  // instead, and the mistake shows on the first test install.
  if (kReleaseMode && !kDemoBuild) {
    final baseUrl = resolveApiBaseUrl();
    if (!isSecureApiBaseUrl(baseUrl)) {
      throw StateError(
        'API_BASE_URL must start with https:// in a release build, '
        'got "$baseUrl".',
      );
    }
  }
  // The status and navigation bars are dressed inside the app, where the
  // theme in force is known — set once here they would stay light after the
  // system switched to dark.
  WidgetsFlutterBinding.ensureInitialized();
  registerAppLicenses();
  runApp(const SportVenueApp());
}
