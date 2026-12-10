// The only file in lib/ that calls fromEnvironment (R41).
//
// Values are baked in at build time with --dart-define or
// --dart-define-from-file=env/<name>.json. They are `const`, so a branch on
// [Env.useFakes] is tree-shaken out of the binary that does not take it.
abstract final class Env {
  /// fakes / dev / prod / local, shown on the About screen.
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  /// Public read-only catalogue of exercises: wger.de (REST, no key).
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'wger.de',
  );

  /// Our CRUD backend for workouts (MockAPI project host, no scheme).
  static const workoutsHost = String.fromEnvironment(
    'WORKOUTS_HOST',
    defaultValue: 'example.mockapi.io',
  );

  /// Path of the workouts resource on [workoutsHost].
  static const workoutsPath = String.fromEnvironment(
    'WORKOUTS_PATH',
    defaultValue: '/api/v1/workouts',
  );

  /// Sign-in server: dummyjson.com issues a real JWT.
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// true → every repository is a Fake…; the app needs no network at all.
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
