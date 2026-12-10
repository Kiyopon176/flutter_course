# Packages — one verdict each (R33)

Checked on pub.dev on 2026-11-25. Versions are the ones in `pubspec.lock`
(committed). Points are pub points out of 160.

| Package | Version (released) | Publisher | Platforms | Points | Direct dependencies | Verdict |
|---|---|---|---|---|---|---|
| `http` | 1.6.0 (2025-11-10) | dart.dev | all 6 | 160 | async, http_parser, meta, web | The Dart team's client; `MockClient` from `package:http/testing.dart` is why ApiClient is testable offline. |
| `provider` | 6.1.5+1 (2025-08-19) | dash-overflow.net | all 6 | 150 | nested | The course's state tool: `watch` / `read` / `select` over plain ChangeNotifiers, no code generation. |
| `shared_preferences` | 2.5.6 (2026-10-05) | flutter.dev | all 6 | 160 | federated platform plugins | First-party key/value store for non-secret settings (dark mode, default subject, photo file name). |
| `flutter_secure_storage` | 11.2.0 (2026-09-16) | steenbakker.dev | all 6 | 160 | meta, federated platform plugins | Keychain/Keystore for the token. Verified publisher, the de-facto standard, and has `setMockInitialValues` for tests. |
| `path_provider` | 2.1.6 (2026-06-15) | flutter.dev | 5 (no web) | 160 | federated platform plugins | First-party; gives the documents directory where the cache and the photo survive a restart. |
| `path` | 1.9.1 (2024-10-17) | dart.dev | all 6 | 160 | — | Already a transitive dependency; `p.join` instead of string concatenation of paths. |
| `url_launcher` | 6.3.3 (2026-10-02) | flutter.dev | all 6 | 160 | federated platform plugins | First-party; `launchUrl` returns a bool that we check for https: and mailto:. |
| `image_picker` | 1.2.4 (2026-10-06) | flutter.dev | all 6 | 160 | federated platform plugins | First-party camera access; returns `null` on Cancel, which we handle. |
| `permission_handler` | 12.0.3 (2026-06-01) | baseflow.com | android, ios, windows, web | 160 | meta, federated platform plugins | Verified publisher, the standard for runtime permissions incl. `permanentlyDenied` and `openAppSettings()`. **Pinned to 12.x**: 13.x pulls `permission_handler_android` 14, whose Gradle script needs a newer Kotlin DSL than Flutter 3.41's template. |
| `package_info_plus` | 10.2.2 (2026-10-01) | fluttercommunity.dev | all 6 | 150 | ffi, http, meta, path, clock, web | Flutter Community Plus; version and build number for the About screen. |
| `cupertino_icons` | 1.0.9 (2026-03-25) | flutter.dev | all 6 | 160 | — | Template default; tiny, kept for iOS-style icons. |
| `flutter_lints` (dev) | 6.0.0 (2025-05-27) | flutter.dev | all 6 | 160 | lints | Official lint set; extended in `analysis_options.yaml` with `unawaited_futures` and `avoid_print`. |

Not added on purpose: `dio` (http + our ApiClient covers it), `go_router`
(seven screens fit named routes), `freezed` / `json_serializable` (the lab asks
for hand-written fromJson we can explain), `cached_network_image` (covers are
optional decoration).
