# Shelf Life — a reading tracker

Lab 2 "A Production-Ready REST API Client". Search books in **Open Library**
(public, read-only), keep your own **shelf** on a CRUD backend (MockAPI):
status, pages read, rating, review, dates. Survives a restart, the metro, a
500 and a user who says No to the camera.

| Catalogue | Shelf |
|---|---|
| ![catalogue](docs/screenshots/catalogue.png) | ![shelf](docs/screenshots/shelf.png) |

> Screenshots: take them from the phone and save them as
> `docs/screenshots/catalogue.png` and `docs/screenshots/shelf.png`.

## Run

```sh
flutter pub get

# No network at all (defence machine): fake repositories everywhere
flutter run --dart-define=USE_FAKES=true
# or the same through the env file
flutter run --dart-define-from-file=env/fakes.json

# Real APIs (put your MockAPI host into env/dev.json first)
flutter run --dart-define-from-file=env/dev.json

# Tests, lints, layers
flutter test
flutter analyze
dart format --set-exit-if-changed .
sh tool/check_layers.sh            # prints nothing when clean

# Release (R43): signed, split per ABI, obfuscated, symbols archived per version
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=symbols/1.0.1+2 --dart-define-from-file=env/prod.json
```

Demo sign-in (dummyjson and the fake): **emilys / emilyspass**.

## Architecture in five lines

1. `lib/core/api/ApiClient` is the only code that knows HTTP: `Uri.https`, a 10 s timeout, status → sealed `ApiException`, JSON decode, Bearer header from `SecureStore`, debug-only logs.
2. Each resource has an `abstract interface class …Repository` with an `Http…` and a `Fake…` implementation; models parse JSON through typed helpers, and repositories turn field errors into `BadResponseException`.
3. One `ChangeNotifier` per feature (`BooksModel`, `ShelfModel`, `AuthModel`, `SettingsModel`) holds a sealed `ViewState` (loading / failed / loaded) and receives its repository through the constructor.
4. Screens `switch` over that state into shared views (`LoadingView`, `ErrorView` + Retry, `EmptyView`, data), `watch` in build, `read` in callbacks, `select` for the badge.
5. `main.dart` is the composition root: it reads prefs, the documents directory and the token before `runApp`, and picks `Http…` or `Fake…` from `Env.useFakes`.

```text
lib/
  core/      api/ json/ state/ storage/ widgets/ app/  env.dart
  features/  books/ (catalogue)  shelf/ (collection)  account/ (login, profile, about)
             each: models/ data/ state/ ui/
test/        mirrors lib/
```

## Quality

- **Tests: 85, all green, offline** (`flutter test`: `00:08 +85: All tests passed!` — 8 s by the test
  runner's clock on this laptop, under the 10 s of R35).
- `flutter analyze` → `No issues found!`
- `dart format --set-exit-if-changed .` → `Formatted 91 files (0 changed)`

## Team

| Area | Owner | Reviewer |
|---|---|---|
| Catalogue (`features/books`), `core/api`, `core/json` | A — Kiyopon176 | B |
| Shelf (`features/shelf`), account, `core/storage` | B — <partner> | A |
| Shared widgets / app shell / main | A | B |
| Release | B | A |

Full contract: [TEAM.md](TEAM.md).

## Decisions

1. We use Open Library for the catalogue because REST Countries v3 is shut down and v5 needs a key with 1 000 requests a month. — A
2. Every host gets its own `ApiClient`, and only the shelf client is given the `SecureStore`, so the token is never sent to a third party. — A
3. A timeout is reported as `NoConnectionException`, because for the user "no answer" and "no network" need the same Retry. — A
4. Models never import `core/api`: they throw `JsonFieldException` with the field path, and the repository converts it into `BadResponseException('books[0].title: …')`. — A
5. Searching is done by the server (`q`, `subject`, `fields`, `limit=30`) and typing is debounced by 500 ms; a late answer for an older query is dropped by a generation counter. — A
6. The offline cache is the last good list with its `savedAt`, stored in the documents directory, and a corrupt cache is treated as no cache. — A
7. The shelf never guesses: create, update and delete change the list only after the server answers, and show the server's copy. — B
8. Delete goes through a popup menu and `showDialog<bool>` instead of `Dismissible`, so a failed delete leaves the row in place. — B
9. "A book cannot be added twice" is enforced in `ShelfModel.save` before any request, and the detail screen shows "On your shelf". — B
10. The profile photo is copied out of the picker's cache into the documents directory and stored by file name, so it survives restarts and iOS container moves. — B
11. `permission_handler` is pinned to 12.x because 13.x needs a newer Gradle Kotlin DSL than Flutter 3.41 generates. — B

## Pre-release checklist (14 boxes)

Tick each box only with its proof next to it.

- [x] 1. `flutter analyze` — 0 issues (output above)
- [x] 2. `dart format` — no diff (output above)
- [x] 3. `flutter test` — 85 green, offline
- [x] 4. `sh tool/check_layers.sh` prints nothing
- [x] 5. `applicationId com.kiyopon.shelflife`; versionCode / versionName from `flutter.*` (`android/app/build.gradle.kts`)
- [x] 6. `version: 1.0.1+2` in pubspec (bumped from 1.0.0+1)
- [x] 7. Own keystore generated (`CN=Shelf Life`, RSA 2048, outside the repo); `key.properties` + `*.jks` gitignored; `keytool -printcert` and `apksigner verify --print-certs` output in [docs/signing.txt](docs/signing.txt)
- [x] 8. `env/prod.json` exists; `lib/core/env.dart` is the only file with `fromEnvironment`
- [ ] 9. About screen on the phone shows `1.0.1 (2)`, `release`, `prod` and the hosts (screenshot)
- [x] 10. INTERNET in the main manifest; only CAMERA added; `NSCameraUsageDescription` in Info.plist
- [x] 11. Own adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml`, vector book on indigo, monochrome for themed icons) + Android 12 splash (`values-v31/styles.xml`, `windowSplashScreen*`), legacy PNGs for Android 7, app name "Shelf Life" — preview `docs/icon_512.png`
- [x] 12. Release built with `--split-per-abi --obfuscate --split-debug-info=symbols/1.0.1+2`
- [ ] 13. arm64 APK installed from the file on a real phone over mobile data; sign in, search, add, edit, delete work
- [ ] 14. GitHub Releases v1.0.0 and v1.0.1 with the arm64 APK, matching CHANGELOG.md
