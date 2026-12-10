import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/app/gym_app.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/account/data/auth_repository.dart';
import 'features/account/data/fake_auth_repository.dart';
import 'features/account/data/http_auth_repository.dart';
import 'features/account/state/auth_model.dart';
import 'features/exercises/data/exercise_repository.dart';
import 'features/exercises/data/exercises_cache.dart';
import 'features/exercises/data/fake_exercise_repository.dart';
import 'features/exercises/data/http_exercise_repository.dart';
import 'features/exercises/state/exercises_model.dart';
import 'features/workouts/data/fake_workout_repository.dart';
import 'features/workouts/data/http_workout_repository.dart';
import 'features/workouts/data/workout_repository.dart';
import 'features/workouts/state/workouts_model.dart';

/// The composition root: the only file that names an Http… or a Fake…
/// class. Everything else receives interfaces through providers.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final documents = await getApplicationDocumentsDirectory();
  final store = SecureStore();
  final repos = Env.useFakes ? _fakes(store) : _http(store, documents);
  final account = await repos.auth.restore();

  runApp(
    MultiProvider(
      providers: [
        Provider<ExerciseRepository>.value(value: repos.exercises),
        Provider<WorkoutRepository>.value(value: repos.workouts),
        ChangeNotifierProvider(
          create: (_) => AuthModel(repos.auth, account: account),
        ),
        ChangeNotifierProvider(
          create: (_) => ExercisesModel(repos.exercises)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutsModel(repos.workouts)..load(),
        ),
      ],
      child: const GymApp(),
    ),
  );
}

typedef _Repositories = ({
  AuthRepository auth,
  ExerciseRepository exercises,
  WorkoutRepository workouts,
});

_Repositories _http(SecureStore store, Directory documents) {
  final client = createHttpClient();
  return (
    // Sign-in host: no store, the token does not exist yet.
    auth: HttpAuthRepository(ApiClient(client, host: Env.authHost), store),
    // Public catalogue: no store, the token never goes to a third party.
    exercises: HttpExerciseRepository(
      ApiClient(client, host: Env.catalogueHost),
      ExercisesCache(documents),
    ),
    // Our own backend: the only client that sends Authorization: Bearer.
    workouts: HttpWorkoutRepository(
      ApiClient(
        client,
        host: Env.workoutsHost,
        store: store,
        secure: Env.workoutsSecure,
      ),
      path: Env.workoutsPath,
    ),
  );
}

_Repositories _fakes(SecureStore store) => (
  auth: FakeAuthRepository(store),
  exercises: FakeExerciseRepository(),
  workouts: FakeWorkoutRepository(),
);
