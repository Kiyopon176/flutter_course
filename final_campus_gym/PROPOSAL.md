# PROPOSAL — Campus Gym

Pair: **A** — Kiyopon176 · **B** — `<partner>` · Status: **awaiting approval** (week 12)

## The user and the sentence

A KBTU student who trains in the campus gym **builds a workout from real
exercises, logs sets and weights, and sees their progress on each exercise
week by week.** Today they keep it in a notes app, can't find "what did I lift
last time", and don't know what an unfamiliar machine trains.

## Features (each a folder under `lib/features/`, one owner)

| Feature | What it is | Owner |
|---|---|---|
| `exercises` | the catalogue: browse by category, infinite scroll, exercise detail with muscles and equipment, offline cache | A |
| `workouts` | the collection: CRUD for workouts with their sets; progress per exercise | B |
| `account` | sign-in, onboarding, settings (dark mode, units kg/lb, default category), progress photo, About | B |

## Screens (9)

| # | Screen | Shows | States |
|---|---|---|---|
| 1 | Onboarding | 3 cards on first launch: what the app does → sign in | — |
| 2 | Login | username / password, validation, error from the server | idle · in flight · error |
| 3 | Exercises | category chips + infinite list; grid ≥ 600 px; stale banner offline | loading · error+Retry · empty · data · loading-more |
| 4 | Exercise detail | name, description, category, primary / secondary muscles, equipment, image; "Add to workout"; "times done, best weight" from my workouts | loading · error · data |
| 5 | My workouts | list by date with sets count and volume; delete asks; this-week counter badge | loading · error+Retry · empty+action · data · offline |
| 6 | Workout form | date, title, duration, note; add exercises (picker → catalogue), sets × reps × weight; PopScope | idle · saving · server error |
| 7 | Progress | for one exercise: best weight per session, personal record; two-pane ≥ 600 px | loading · empty · data |
| 8 | Settings / profile | dark mode, kg/lb, default category, progress photo (camera), sign out | — |
| 9 | About | version (N), mode, ENV, hosts, licences | — |

## Data

**Catalogue — wger.de** (public, open source, no key; checked 2026-12-10):
`GET https://wger.de/api/v2/exerciseinfo/?limit=20&offset=N&category=ID`
→ `{count, next, previous, results[]}` (982 exercises). Paging is the API's
own `limit`/`offset` (**F4**: infinite scroll), the filter is the API's own
`category` query. Categories: `GET /api/v2/exercisecategory/` (8).
Unknown id → real `404`.

`Exercise(id, name, description?, category: Category, muscles: List<Muscle>,
musclesSecondary: List<Muscle>, equipment: List<Equipment>, imageUrl?)` —
nested `Category{id,name}`, `Muscle{id,name,nameEn,isFront}`,
`Equipment{id,name}`; `name`/`description` come from the nested
`translations[]` picked by language 2 (English), falling back to the first
translation; `description` is HTML → plain text in the model (tested);
`images[]` may be empty → `imageUrl` nullable.

**Collection — MockAPI.io** resource `workouts` (CRUD, `?page=&limit=`):
`Workout(id, date, title, durationMin, note?, photo?, entries: List<SetEntry>)`
with nested `SetEntry(exerciseId, reps, weightKg?, order)` — `weightKg` is
null for bodyweight exercises.

**Join (F5):** the workout screen shows each `SetEntry` with its `Exercise`
name and muscles from the catalogue; the exercise detail and Progress screens
count sessions and the best weight for one exercise across my workouts. Both
are computed in a model (`WorkoutSummary`, `ExerciseProgress`) with tests.

**Sign-in:** `POST https://dummyjson.com/auth/login` → JWT.

## Storage and device

| What | Where | Why |
|---|---|---|
| token, account | `flutter_secure_storage` | a secret |
| dark mode, kg/lb, default category, onboarding seen, photo file name | `shared_preferences` | small, non-secret, read before `runApp` |
| last good exercise pages + `savedAt` | file in the documents directory | the catalogue offline (F9) |
| progress photo | documents directory, stored by file name | survives restarts and iOS container moves |

**Device feature:** camera — a progress photo for the profile and for a
workout (`image_picker` behind `permission_handler`, every status handled).

## Split (from TEAM.md)

- **A:** `exercises` + `core/api` + `core/json` + shared widgets + tests of
  `core/`. Demos: browse, infinite scroll, detail, offline banner.
- **B:** `workouts` + `account` + `core/storage` + release. Demos: sign-in,
  create / edit / delete a workout, progress, settings, About.

## Risks

1. **wger is slow or changes its format** (it has already removed its search
   endpoint) → the catalogue cache covers a slow day; if the shape changes,
   `FakeExerciseRepository` ships a static JSON of ~60 exercises and the
   real repository is pointed at it until we adapt `fromJson`.
2. **MockAPI free tier limits** (resource count, data size; `entries` nested
   in a workout grows) → keep `entries` inside the workout (one resource);
   if the limit bites, move to a local Mockoon with the same routes and keep
   the demo on `USE_FAKES=true`.

## Scope changes

_Agreed in writing here after week 13._
