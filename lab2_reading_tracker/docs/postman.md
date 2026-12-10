# Postman evidence — Shelf Life

Both APIs are documented before any Dart is written (brief, section 1).

## How to make the screenshots (5 minutes)

1. Postman → **Import** → [postman/collection.postman_collection.json](postman/collection.postman_collection.json).
2. Collection → **Variables** → set `mockapiHost` to the MockAPI project host
   (no `https://`), the same one as in `env/dev.json`.
3. Send each request in order and save a screenshot of the response as
   `docs/postman/<request name>.png`: openlibrary_search, openlibrary_work, openlibrary_404, mockapi_list / create / get / update / delete / 404, dummyjson_login, dummyjson_login_400.
4. Blur the `accessToken` / `refreshToken` in the login screenshot.

## Already captured without Postman

[postman/responses/](postman/responses/) holds the live responses of the
public catalogue (method, URL and HTTP status on the first lines), fetched on
2026-12-10. MockAPI and the login are not there: the first needs the project
host, the second would put a token in git.
