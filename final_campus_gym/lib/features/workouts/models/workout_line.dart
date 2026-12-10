import '../../exercises/models/exercise.dart';
import 'set_entry.dart';

/// One exercise inside a workout, with its catalogue entry when it is
/// known (F5: the catalogue item inside the collection item).
class WorkoutLine {
  const WorkoutLine({
    required this.exerciseId,
    required this.sets,
    this.exercise,
  });

  /// Groups a workout's sets by exercise, in workout order, and attaches
  /// each exercise from [catalogue] (by id). An exercise the catalogue does
  /// not have stays visible as "Exercise #id" — never dropped.
  static List<WorkoutLine> join(
    List<SetEntry> entries,
    Map<int, Exercise> catalogue,
  ) {
    final ordered = [...entries]..sort((a, b) => a.order.compareTo(b.order));
    final byId = <int, List<SetEntry>>{};
    for (final e in ordered) {
      (byId[e.exerciseId] ??= []).add(e);
    }
    return [
      for (final MapEntry(:key, :value) in byId.entries)
        WorkoutLine(exerciseId: key, sets: value, exercise: catalogue[key]),
    ];
  }

  final int exerciseId;
  final Exercise? exercise;
  final List<SetEntry> sets;

  String get name => exercise?.name ?? 'Exercise #$exerciseId';

  /// "3 × 8 @ 60 kg" when every set is the same, else "3 sets".
  String get summary {
    final first = sets.first;
    final same = sets.every(
      (s) => s.reps == first.reps && s.weightKg == first.weightKg,
    );
    if (!same) return '${sets.length} sets';
    final weight = switch (first.weightKg) {
      final double kg => ' @ ${_kg(kg)} kg',
      null => '',
    };
    return '${sets.length} × ${first.reps}$weight';
  }

  static String _kg(double kg) =>
      kg == kg.roundToDouble() ? kg.toStringAsFixed(0) : kg.toString();
}
