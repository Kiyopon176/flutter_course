import 'package:flutter/foundation.dart';

// The only file in lib/ that calls fromEnvironment (R41).
//
// Values are baked in at build time with --dart-define or
// --dart-define-from-file=env/<name>.json. They are `const`, so a branch on
// [Env.useFakes] is tree-shaken out of the binary that does not take it.
abstract final class Env {
  /// dev / prod / local, shown on the About screen.
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  /// Public read-only catalogue: Open Library.
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  /// Your CRUD backend for the shelf (MockAPI project host, no scheme).
  static const shelfHost = String.fromEnvironment(
    'SHELF_HOST',
    defaultValue: 'example.mockapi.io',
  );

  /// `https` (MockAPI) or `http` (local json-server, see mock_server/).
  static const shelfScheme = String.fromEnvironment(
    'SHELF_SCHEME',
    defaultValue: 'https',
  );

  /// Plain http only in a debug build: a release always talks https,
  /// whatever the env file says.
  static bool get shelfSecure => !(kDebugMode && shelfScheme == 'http');

  /// Path of the shelf resource on [shelfHost].
  static const shelfPath = String.fromEnvironment(
    'SHELF_PATH',
    defaultValue: '/api/v1/shelf',
  );

  /// Sign-in server: dummyjson.com issues a real JWT.
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// true → every repository is a Fake…; the app needs no network at all.
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
