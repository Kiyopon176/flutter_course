# TEAM — Campus Gym

`A` = Kiyopon176 · `B` = **`<partner>`** · Split: **by feature**.

## Owners

Every folder under `lib/` and `test/` has one owner and one reviewer. Each of
us owns at least one feature end-to-end (model → repository →
ChangeNotifier → screens → tests) and one shared area.

| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/exercises/` + `test/features/exercises/` (catalogue) | A | B |
| `lib/features/workouts/` + `test/features/workouts/` (collection, progress) | B | A |
| `lib/features/account/` + tests (login, onboarding, settings, photo, About) | B | A |
| `lib/core/api/`, `lib/core/json/` + tests | A | B |
| `lib/core/storage/` + tests | B | A |
| `lib/core/state/`, `lib/core/widgets/`, `lib/core/app/` | A | B |
| `main.dart`, `env/`, `tool/check_layers.sh` | A | B |
| Release: signing, versions, icon / splash, GitHub Releases, CHANGELOG | B | A |
| Docs: README, `docs/decisions.md`, PROPOSAL | both | the other |

## Workflow

- Branches `feature/<name>` (e.g. `feature/exercise-list`), short-lived.
- Every change reaches `main` through a pull request reviewed by the **other**
  person; the author merges after approval. No direct pushes (branch
  protection on).
- At least one review comment per PR that changed something. Read the
  partner's PRs properly: the defence asks each of us one question about the
  other's area.
- Before a PR: `flutter analyze`, `dart format --set-exit-if-changed .`,
  `flutter test`, `sh tool/check_layers.sh` — all clean.
- Commits under your own name and e-mail; messages name the change
  (`add infinite scroll to exercises`), never `fix` / `wip` / `final`.

## Backend

| Resource | Service | Base URL |
|---|---|---|
| Catalogue (read-only) | wger.de | `https://wger.de/api/v2` (`/exerciseinfo/`, `/exercisecategory/`) |
| Workouts (CRUD) | MockAPI.io | `https://<project>.mockapi.io/api/v1/workouts` — in `env/dev.json` / `env/prod.json` |
| Sign-in | dummyjson.com | `https://dummyjson.com/auth/login` (demo `emilys` / `emilyspass`) |

MockAPI resource `workouts`: `date` string (YYYY-MM-DD), `title` string,
`durationMin` number, `note` string|null, `photo` string|null, `entries`
array of `{exerciseId: number, reps: number, weightKg: number|null,
order: number}`.

## Contributions

Paste on the day of the defence (neither name below 35 %):

```text
$ git shortlog -sn
```

## Decisions

One line each, with owner and rejected alternative: [docs/decisions.md](docs/decisions.md).
