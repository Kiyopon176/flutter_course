/// One session of one exercise: when, the heaviest set, and the reps done.
class ProgressPoint {
  const ProgressPoint({
    required this.date,
    required this.totalReps,
    this.bestWeightKg,
  });

  final DateTime date;

  /// null when every set that day was bodyweight.
  final double? bestWeightKg;
  final int totalReps;
}
