# Campus Gym

Final project, Mobile Development. A KBTU student who trains in the campus gym
builds a workout from real exercises, logs sets and weights, and sees their
progress on each exercise week by week.

**Status: week 14 — fake-first skeleton** (branch `feature/fake-first`, merged
after the proposal is approved). See [PROPOSAL.md](PROPOSAL.md),
[TEAM.md](TEAM.md) and [docs/decisions.md](docs/decisions.md).

| Week-14 checkpoint | State |
|---|---|
| every repository has a `Fake…` | `FakeExerciseRepository`, `FakeWorkoutRepository`, `FakeAuthRepository` — deterministic, `failWith` on demand |
| every ChangeNotifier has two tests | `ExercisesModel` 7, `WorkoutsModel` 6, `AuthModel` (from Lab 2) |
| the first list shows four states against the fake | Exercises: loading · error + Retry · empty (Cardio) · data, plus load-more and grid ≥ 600 px |
| tests | 80 green, offline, ~11 s |

Built so far: `exercises` (wger catalogue: models, Http + Fake + cache,
infinite scroll, category filter, list/grid), `workouts` (models, Http + Fake
CRUD, state, the F5 join `WorkoutLine` / `ExerciseProgress`, read-only list),
`account` (sign-in layer from Lab 2). Next: auth gate and login, workout form,
exercise detail, progress screen, settings, About.

```sh
flutter pub get
flutter run --dart-define-from-file=env/fakes.json   # no network
flutter test && flutter analyze && sh tool/check_layers.sh
```
