import '../models/workout.dart';

/// My workouts on the CRUD backend. Two implementations:
/// HttpWorkoutRepository (MockAPI) and FakeWorkoutRepository (in memory).
///
/// Every method throws only ApiException.
abstract interface class WorkoutRepository {
  Future<List<Workout>> getAll();

  Future<Workout> getById(String id);

  /// POST; returns the server's copy with its id. Expects 201.
  Future<Workout> create(Workout workout);

  /// PUT; returns the server's copy. Expects 200.
  Future<Workout> update(Workout workout);

  /// DELETE; 200 or 204.
  Future<void> delete(String id);
}
