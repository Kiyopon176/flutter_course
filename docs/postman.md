# Postman screenshots (week 12)

Save each response as a screenshot in `docs/postman/` before any feature code.

| File | Request | Shows |
|---|---|---|
| `wger_list.png` | `GET https://wger.de/api/v2/exerciseinfo/?limit=20&offset=0` | `count`, `next`, nested `category`, `muscles`, `equipment`, `translations` |
| `wger_category.png` | `GET https://wger.de/api/v2/exerciseinfo/?limit=20&category=11` | the server-side filter |
| `wger_404.png` | `GET https://wger.de/api/v2/exerciseinfo/9999999/` | a real 404 |
| `mockapi_list.png` | `GET https://<project>.mockapi.io/api/v1/workouts` | the collection with nested `entries` |
| `mockapi_create.png` | `POST …/workouts` with a JSON body | `201 Created` |
| `mockapi_delete.png` | `DELETE …/workouts/1` | `200` |
| `dummyjson_login.png` | `POST https://dummyjson.com/auth/login` | the JWT (blur it) |
