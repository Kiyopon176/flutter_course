import '../../../core/json/json_read.dart';

/// One set inside a workout: which exercise, how many reps, at what weight.
/// [weightKg] is null for a bodyweight set.
class SetEntry {
  const SetEntry({
    required this.exerciseId,
    required this.reps,
    required this.order,
    this.weightKg,
  });

  /// The wger exercise id: the join key into the catalogue.
  final int exerciseId;
  final int reps;
  final double? weightKg;

  /// Position in the workout, 1-based.
  final int order;

  /// reps × kg; a bodyweight set adds no volume.
  double get volumeKg => reps * (weightKg ?? 0);

  factory SetEntry.fromJson(Json json) => SetEntry(
    exerciseId: json.integer('exerciseId'),
    reps: json.integer('reps'),
    weightKg: json.decimalOrNull('weightKg'),
    order: json.integer('order'),
  );

  Json toJson() => {
    'exerciseId': exerciseId,
    'reps': reps,
    'weightKg': weightKg,
    'order': order,
  };

  SetEntry copyWith({int? reps, double? weightKg, int? order}) => SetEntry(
    exerciseId: exerciseId,
    reps: reps ?? this.reps,
    weightKg: weightKg ?? this.weightKg,
    order: order ?? this.order,
  );

  @override
  bool operator ==(Object other) =>
      other is SetEntry &&
      other.exerciseId == exerciseId &&
      other.reps == reps &&
      other.weightKg == weightKg &&
      other.order == order;

  @override
  int get hashCode => Object.hash(exerciseId, reps, weightKg, order);
}
