# Campus Gym

Final project, Mobile Development. A KBTU student who trains in the campus gym
builds a workout from real exercises, logs sets and weights, and sees their
progress on each exercise week by week.

**Status: week 12 — proposal awaiting approval.** See [PROPOSAL.md](PROPOSAL.md)
and [TEAM.md](TEAM.md). Only `core/` (reused from Lab 2) exists so far.

```sh
flutter pub get
flutter run --dart-define-from-file=env/fakes.json   # no network
flutter test && flutter analyze && sh tool/check_layers.sh
```
