# Decisions (F14)

One line each: the decision — the rejected alternative — owner. Target 10–15
by the final release.

1. Catalogue from wger.de, not ExerciseDB on RapidAPI — ExerciseDB goes through RapidAPI and needs a key in the app. — A
2. Infinite scroll over wger's own `limit`/`offset` for F4, not search-as-you-type — wger removed `/exercise/search/`. — A
3. The category filter is wger's `?category=` query, not filtering a fetched page — the brief forbids filtering a list fetched whole. — A
4. `SetEntry` lives inside the `Workout` document on MockAPI, not as a second resource — one request per save, no orphan sets. — B
5. `core/` reused from Lab 2 (ApiClient, sealed ApiException, JsonRead, SecureStore, view widgets) instead of rewritten — allowed by the brief and already tested. — A
6. `Exercise` picks the English translation and converts the HTML description to plain text in `fromJson`, not in the widget — screens never see wger's shape, and it is tested once. — A
7. Only the first page per category is cached offline, not every page — "load more" offline shows an honest error under the list instead of a half-stale list. — A
8. `loadMore` ignores calls while a page is in flight, not a debounce on the scroll — a fast fling sends exactly one request, proved by a test. — A
9. The F5 join (`WorkoutLine`, `ExerciseProgress`) is computed in models from the loaded lists, not by an extra request per exercise — no N+1 requests, and it works offline. — B
10. An exercise missing from the catalogue stays in a workout as "Exercise #id", not dropped — the server's data is never hidden. — B
