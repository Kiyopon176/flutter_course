import 'package:campus_gym/features/exercises/data/fake_exercise_repository.dart';
import 'package:campus_gym/features/workouts/data/fake_workout_repository.dart';
import 'package:campus_gym/features/workouts/models/set_entry.dart';
import 'package:campus_gym/features/workouts/models/workout_line.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalogue = {for (final e in FakeExerciseRepository.exercises) e.id: e};

  test('joins each exercise of a workout with its catalogue entry', () {
    final push = FakeWorkoutRepository.defaultSeed.first;
    final lines = WorkoutLine.join(push.entries, catalogue);

    expect(lines.map((l) => l.name), ['Bench Press', 'Dips']);
    expect(lines.first.summary, '2 × 8 @ 55 kg');
    expect(lines.last.summary, '1 × 12'); // bodyweight: no "@"
  });

  test('an exercise missing from the catalogue stays, as "#id"', () {
    final lines = WorkoutLine.join(const [
      SetEntry(exerciseId: 4242, reps: 5, weightKg: 20, order: 1),
    ], catalogue);
    expect(lines.single.name, 'Exercise #4242');
    expect(lines.single.exercise, isNull);
  });

  test('sets are grouped in workout order, whatever the server order', () {
    final lines = WorkoutLine.join(const [
      SetEntry(exerciseId: 194, reps: 10, order: 3),
      SetEntry(exerciseId: 73, reps: 8, weightKg: 60, order: 1),
      SetEntry(exerciseId: 73, reps: 6, weightKg: 62.5, order: 2),
    ], catalogue);
    expect(lines.map((l) => l.exerciseId), [73, 194]);
    expect(lines.first.summary, '2 sets'); // different reps / weights
  });
}
