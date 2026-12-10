# Planted crash — annotated stack trace (R38)

**How it was planted.** `FakeShelfRepository` seeds its in-memory map and
computes the next id with `int.parse(entry.id)`. A seed entry with a
non-numeric id (`'abc'`) was passed in a throw-away test.

**The trace, as printed by `flutter test`:**

```text
FormatException: Invalid radix-10 number (at character 1)
abc
^

dart:core                                                                     int.parse
package:reading_tracker/features/shelf/data/fake_shelf_repository.dart 15:21  new FakeShelfRepository
test\zz_trace_test.dart 7:5                                                   main.<fn>
```

| What | Value | Meaning |
|---|---|---|
| Message | `FormatException: Invalid radix-10 number (at character 1)` + `abc` | `int.parse` was given text that is not a number; the caret points at character 1 of the input |
| First frame | `dart:core int.parse` | SDK code — **not ours**, skip it |
| **First own frame** | `package:reading_tracker/features/shelf/data/fake_shelf_repository.dart 15:21` | line **15**, column **21**: `_nextId = int.parse(entry.id) + 1;` — column 21 is the `p` of `parse`, the call that threw |
| Path | `int.parse` ← `new FakeShelfRepository` ← test `main.<fn>` | read bottom-up: the test built the fake, the constructor parsed the id |

**Fix options.** Only the fake has numeric ids, so either validate the seed
(`int.tryParse(entry.id) ?? (throw ArgumentError.value(entry.id, 'seed id'))`)
or keep a separate counter. The real repository never parses ids: MockAPI owns
them and `ShelfEntry` keeps them as `String`.

**Release builds.** The APK is built with `--obfuscate`, so a crash from a phone
shows minified names. Symbolize with the archived symbols of *that* version:

```sh
flutter symbolize -i crash.txt -d symbols/1.0.1+2/app.android-arm64.symbols
```
