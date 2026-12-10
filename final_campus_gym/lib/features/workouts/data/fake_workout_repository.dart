import '../../../core/api/api_exception.dart';
import '../models/set_entry.dart';
import '../models/workout.dart';
import 'workout_repository.dart';

/// In-memory workouts for USE_FAKES=true and tests: three seeded sessions
/// that reference exercises of FakeExerciseRepository, ids assigned like
/// MockAPI ("1", "2", …), and a failure on demand.
class FakeWorkoutRepository implements WorkoutRepository {
  FakeWorkoutRepository({
    List<Workout>? seed,
    this.delay = const Duration(milliseconds: 300),
  }) {
    for (final w in seed ?? defaultSeed) {
      _items[w.id] = w;
    }
    _nextId = _items.length + 1;
  }

  final Duration delay;
  final _items = <String, Workout>{};
  late int _nextId;

  /// Set to make every call throw it; set back to null to recover.
  ApiException? failWith;

  /// How many requests were made — lets tests prove "one request".
  int calls = 0;

  static final defaultSeed = [
    Workout(
      id: '1',
      date: DateTime(2026, 12, 1),
      title: 'Push day',
      durationMin: 55,
      entries: const [
        SetEntry(exerciseId: 73, reps: 8, weightKg: 55, order: 1),
        SetEntry(exerciseId: 73, reps: 8, weightKg: 55, order: 2),
        SetEntry(exerciseId: 194, reps: 12, order: 3),
      ],
    ),
    Workout(
      id: '2',
      date: DateTime(2026, 12, 4),
      title: 'Legs',
      durationMin: 60,
      note: 'Knees felt fine.',
      entries: const [
        SetEntry(exerciseId: 111, reps: 5, weightKg: 80, order: 1),
        SetEntry(exerciseId: 111, reps: 5, weightKg: 80, order: 2),
        SetEntry(exerciseId: 119, reps: 20, order: 3),
      ],
    ),
    Workout(
      id: '3',
      date: DateTime(2026, 12, 8),
      title: 'Push day',
      durationMin: 50,
      entries: const [
        SetEntry(exerciseId: 73, reps: 8, weightKg: 60, order: 1),
        SetEntry(exerciseId: 73, reps: 6, weightKg: 62.5, order: 2),
        SetEntry(exerciseId: 123, reps: 8, weightKg: 35, order: 3),
      ],
    ),
  ];

  Future<void> _wait() async {
    calls++;
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }

  @override
  Future<List<Workout>> getAll() async {
    await _wait();
    return List.unmodifiable(_items.values);
  }

  @override
  Future<Workout> getById(String id) async {
    await _wait();
    return _items[id] ?? (throw NotFoundException('workouts/$id'));
  }

  @override
  Future<Workout> create(Workout workout) async {
    await _wait();
    final saved = workout.copyWith(id: '${_nextId++}');
    _items[saved.id] = saved;
    return saved;
  }

  @override
  Future<Workout> update(Workout workout) async {
    await _wait();
    if (!_items.containsKey(workout.id)) {
      throw NotFoundException('workouts/${workout.id}');
    }
    _items[workout.id] = workout;
    return workout;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    if (_items.remove(id) == null) throw NotFoundException('workouts/$id');
  }
}
