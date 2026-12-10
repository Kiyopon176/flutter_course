# Decisions (F14)

One line each: the decision — the rejected alternative — owner. Target 10–15
by the final release.

1. Catalogue from wger.de, not ExerciseDB on RapidAPI — ExerciseDB goes through RapidAPI and needs a key in the app. — A
2. Infinite scroll over wger's own `limit`/`offset` for F4, not search-as-you-type — wger removed `/exercise/search/`. — A
3. The category filter is wger's `?category=` query, not filtering a fetched page — the brief forbids filtering a list fetched whole. — A
4. `SetEntry` lives inside the `Workout` document on MockAPI, not as a second resource — one request per save, no orphan sets. — B
5. `core/` reused from Lab 2 (ApiClient, sealed ApiException, JsonRead, SecureStore, view widgets) instead of rewritten — allowed by the brief and already tested. — A
