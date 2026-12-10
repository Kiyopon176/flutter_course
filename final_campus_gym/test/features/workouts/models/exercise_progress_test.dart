import 'package:campus_gym/features/workouts/data/fake_workout_repository.dart';
import 'package:campus_gym/features/workouts/models/exercise_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final workouts = FakeWorkoutRepository.defaultSeed;

  test('bench press: two sessions, oldest first, best per session', () {
    final p = ExerciseProgress.of(73, workouts);
    expect(p.timesDone, 2);
    expect(p.points.map((x) => x.date.day), [1, 8]);
    expect(p.points.map((x) => x.bestWeightKg), [55, 62.5]);
    expect(p.points.first.totalReps, 16);
    expect(p.bestWeightKg, 62.5);
    expect(p.lastDone, DateTime(2026, 12, 8));
  });

  test('bodyweight only: done, but no weight record', () {
    final p = ExerciseProgress.of(194, workouts);
    expect(p.timesDone, 1);
    expect(p.bestWeightKg, isNull);
  });

  test('never done: empty, not a crash', () {
    final p = ExerciseProgress.of(999, workouts);
    expect(p.timesDone, 0);
    expect(p.bestWeightKg, isNull);
    expect(p.lastDone, isNull);
  });

  test('the server order is not mutated', () {
    final reversed = workouts.reversed.toList();
    final before = [for (final w in reversed) w.id];
    ExerciseProgress.of(73, reversed);
    expect([for (final w in reversed) w.id], before);
  });
}
