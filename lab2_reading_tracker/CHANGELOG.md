# Changelog

Each entry matches a GitHub Release with the arm64 APK attached (R4, R44).

## Unreleased

- Own adaptive launcher icon (book on indigo, themed-icon monochrome layer)
  and Android 12 splash; legacy PNG icons for Android 7.

## 1.0.1+2 — v1.0.1

- Stale banner says how old the cached list is ("saved 2 h ago").
- A book cannot be added to the shelf twice: the detail screen shows
  "On your shelf", and the model refuses before sending a request.
- Pinned `permission_handler` to 12.x so the release build compiles with
  Flutter 3.41's Gradle template.
- Version bumped in pubspec (R39).

## 1.0.0+1 — v1.0.0

- Sign in with dummyjson.com; token in secure storage; first screen chosen by
  the stored token.
- Catalogue from Open Library: search (debounced), subject chips, pull to
  refresh, list → grid at 600 px, offline cache in the documents directory.
- Book details with nested objects (links, authors, description), https: and
  mailto: links.
- Shelf on MockAPI: create / edit / delete with confirmation, form with
  validators, date pickers, dropdowns and PopScope.
- Profile: dark mode and default subject that survive a restart, profile photo
  with the camera permission flow, About screen with version, mode and env.
- `--dart-define=USE_FAKES=true` runs everything without a network.
