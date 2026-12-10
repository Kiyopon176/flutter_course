# TEAM

> Fill in the partner's name before the first PR. `A` = Kiyopon176,
> `B` = **<partner>**. Split chosen: **by feature** (lab text, section 4).

## Owners

Every folder under `lib/` and `test/` has one owner and one reviewer. Each of
us owns one feature end-to-end (model → repository → ChangeNotifier →
screens → tests) and one shared area.

| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/books/` + `test/features/books/` (catalogue) | A | B |
| `lib/core/api/`, `lib/core/json/` + their tests | A | B |
| `lib/features/shelf/` + `test/features/shelf/` (collection) | B | A |
| `lib/features/account/` (login, settings, photo, About) + tests | B | A |
| `lib/core/storage/` | B | A |
| `lib/core/state/`, `lib/core/widgets/`, `lib/core/app/` (shared) | A | B |
| `main.dart`, `env/`, `tool/check_layers.sh` | A | B |
| Release: signing, versions, icon / splash, GitHub Releases | B | A |
| Docs: README, CHANGELOG, `docs/` | both | the other |

## Workflow

- Branches: `feature/<name>` (e.g. `feature/shelf-form`), one feature per
  branch, short-lived.
- Every change reaches `main` through a pull request. The **other** person
  reviews; the **author** merges after approval. No direct pushes to `main`
  (branch protection on).
- At least one review comment per PR that changed something.
- Before opening a PR: `flutter analyze`, `dart format --set-exit-if-changed .`,
  `flutter test`, `sh tool/check_layers.sh` — all clean.

## Backend

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) | Open Library | `https://openlibrary.org` (`/search.json`, `/works/{id}.json`) |
| Shelf (CRUD) | MockAPI.io | `https://<project>.mockapi.io/api/v1/shelf` — set in `env/dev.json` / `env/prod.json` |
| Sign-in | dummyjson.com | `https://dummyjson.com/auth/login` (demo: `emilys` / `emilyspass`) |

MockAPI resource `shelf` schema: `workKey` string, `title` string, `author`
string, `status` string (`want` / `reading` / `finished`), `pagesRead` number,
`totalPages` number, `rating` number|null, `review` string|null, `startedOn`
string (YYYY-MM-DD), `finishedOn` string|null.

## Contributions

Paste the output on the day of the defence (neither name below 35 %):

```text
$ git shortlog -sn
```

## Decisions

1. Open Library instead of REST Countries: REST Countries v3 was shut down and
   v5 needs an API key with 1 000 requests / month. — A
2. One `ApiClient` per host; only the shelf client gets the `SecureStore`, so
   the token never goes to Open Library or dummyjson. — A
3. `timeout → NoConnectionException`, not its own class: for the user both
   mean "the network failed, retry". — A
4. Models read JSON through `JsonRead` helpers that throw
   `JsonFieldException(field)`; repositories turn it into
   `BadResponseException('resource.field: …')`. Models never import core/api. — A
5. The catalogue cache is the last good list in the documents directory with
   its `savedAt`; a corrupt cache counts as no cache. — A
6. Shelf writes are not optimistic: the list changes only after the server
   answers, and it shows the server's copy. — B
7. Delete through a popup menu + `showDialog<bool>`, not `Dismissible`: a
   failed delete must leave the row in place. — B
8. "A book cannot be added twice" lives in `ShelfModel.save` and throws before
   any request. — B
9. The photo is stored by file name, not absolute path: iOS changes the
   container path between installs. — B
10. `permission_handler` pinned to 12.x until the Flutter template's Kotlin
    DSL supports 13.x. — B
