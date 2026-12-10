import 'progress_point.dart';
import 'workout.dart';

/// The join behind the Progress screen and the "times done, best" line on
/// the exercise detail (F5): one catalogue exercise across my workouts.
/// Computed here, in a model, never in build.
class ExerciseProgress {
  const ExerciseProgress._(this.exerciseId, this.points);

  /// Oldest first, one point per workout that contains the exercise.
  factory ExerciseProgress.of(int exerciseId, List<Workout> workouts) {
    final points = <ProgressPoint>[
      for (final w in workouts)
        if (w.entries.any((e) => e.exerciseId == exerciseId))
          _point(exerciseId, w),
    ]..sort((a, b) => a.date.compareTo(b.date));
    return ExerciseProgress._(exerciseId, List.unmodifiable(points));
  }

  final int exerciseId;
  final List<ProgressPoint> points;

  int get timesDone => points.length;

  /// The personal record; null if never done with a weight.
  double? get bestWeightKg {
    double? best;
    for (final p in points) {
      final w = p.bestWeightKg;
      if (w != null && (best == null || w > best)) best = w;
    }
    return best;
  }

  DateTime? get lastDone => points.isEmpty ? null : points.last.date;

  static ProgressPoint _point(int exerciseId, Workout w) {
    final sets = w.entries.where((e) => e.exerciseId == exerciseId);
    double? best;
    var reps = 0;
    for (final s in sets) {
      reps += s.reps;
      final kg = s.weightKg;
      if (kg != null && (best == null || kg > best)) best = kg;
    }
    return ProgressPoint(date: w.date, bestWeightKg: best, totalReps: reps);
  }
}
