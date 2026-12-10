# Local mock server

json-server with the two CRUD resources of the course: `shelf` (Lab 2) and
`workouts` (final project). String ids, `201` on create, `200` on update and
delete, real `404`s — the same contract as MockAPI.

```sh
npm install
npm start          # http://0.0.0.0:3000/shelf, /workouts
npm run reset      # back to db.seed.json
```

Run an app against it (debug only, from the project folder):

```sh
flutter run --dart-define-from-file=env/local.json
```

`env/local.json` points at `10.0.2.2:3000` — the laptop as the Android
emulator sees it. On a real phone on the same Wi-Fi use the laptop's address
instead, and make sure it is listed in
`android/app/src/debug/res/xml/network_security_config.xml`.
Release builds ignore `*_SCHEME=http` and always use https.
