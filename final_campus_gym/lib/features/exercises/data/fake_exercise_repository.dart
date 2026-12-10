import '../../../core/api/api_exception.dart';
import '../models/exercise_category.dart';
import '../models/equipment.dart';
import '../models/exercise.dart';
import '../models/exercise_page.dart';
import '../models/muscle.dart';
import 'exercise_repository.dart';

/// Deterministic catalogue for USE_FAKES=true and for tests: the same 24
/// exercises every run, paged like wger, and a failure on demand.
/// Cardio is deliberately empty, so the empty state can be demonstrated.
class FakeExerciseRepository implements ExerciseRepository {
  FakeExerciseRepository({
    this.delay = const Duration(milliseconds: 300),
    this.pageSize = 10,
  });

  final Duration delay;
  final int pageSize;

  /// Set to make every call throw it; set back to null to recover.
  ApiException? failWith;

  /// How many requests were made — lets tests prove "one request".
  int calls = 0;

  static const abs = ExerciseCategory(id: 10, name: 'Abs');
  static const arms = ExerciseCategory(id: 8, name: 'Arms');
  static const back = ExerciseCategory(id: 12, name: 'Back');
  static const calves = ExerciseCategory(id: 14, name: 'Calves');
  static const cardio = ExerciseCategory(id: 15, name: 'Cardio');
  static const chest = ExerciseCategory(id: 11, name: 'Chest');
  static const legs = ExerciseCategory(id: 9, name: 'Legs');
  static const shoulders = ExerciseCategory(id: 13, name: 'Shoulders');

  static const _biceps = Muscle(
    id: 1,
    name: 'Biceps brachii',
    nameEn: 'Biceps',
  );
  static const _delts = Muscle(
    id: 2,
    name: 'Anterior deltoid',
    nameEn: 'Shoulders',
  );
  static const _pecs = Muscle(id: 4, name: 'Pectoralis major', nameEn: 'Chest');
  static const _triceps = Muscle(
    id: 5,
    name: 'Triceps brachii',
    nameEn: 'Triceps',
    isFront: false,
  );
  static const _abs = Muscle(id: 6, name: 'Rectus abdominis', nameEn: 'Abs');
  static const _calves = Muscle(
    id: 7,
    name: 'Gastrocnemius',
    nameEn: 'Calves',
    isFront: false,
  );
  static const _glutes = Muscle(
    id: 8,
    name: 'Gluteus maximus',
    nameEn: 'Glutes',
    isFront: false,
  );
  static const _quads = Muscle(
    id: 10,
    name: 'Quadriceps femoris',
    nameEn: 'Quads',
  );
  static const _hams = Muscle(
    id: 11,
    name: 'Biceps femoris',
    nameEn: 'Hamstrings',
    isFront: false,
  );
  static const _lats = Muscle(
    id: 12,
    name: 'Latissimus dorsi',
    nameEn: 'Lats',
    isFront: false,
  );

  static const _barbell = Equipment(id: 1, name: 'Barbell');
  static const _dumbbell = Equipment(id: 3, name: 'Dumbbell');
  static const _bench = Equipment(id: 8, name: 'Bench');
  static const _bar = Equipment(id: 6, name: 'Pull-up bar');
  static const _cable = Equipment(id: 12, name: 'Cable machine');
  static const _none = Equipment(
    id: Equipment.bodyweightId,
    name: 'none (bodyweight exercise)',
  );

  static Exercise _e(
    int id,
    String name,
    ExerciseCategory category,
    List<Muscle> muscles,
    List<Equipment> equipment, {
    List<Muscle> secondary = const [],
  }) => Exercise(
    id: id,
    name: name,
    category: category,
    description: '$name: keep the movement slow and controlled.',
    muscles: muscles,
    musclesSecondary: secondary,
    equipment: equipment,
  );

  static final exercises = <Exercise>[
    _e(
      73,
      'Bench Press',
      chest,
      [_pecs],
      [_barbell, _bench],
      secondary: [_delts, _triceps],
    ),
    _e(194, 'Dips', chest, [_pecs, _triceps], [_none]),
    _e(386, 'Diamond push ups', chest, [_pecs, _triceps], [_none]),
    _e(97, 'Incline Dumbbell Press', chest, [_pecs], [_dumbbell, _bench]),
    _e(1185, 'Triceps Pushdown', arms, [_triceps], [_cable]),
    _e(81, 'Biceps Curls With Dumbbell', arms, [_biceps], [_dumbbell]),
    _e(91, 'Hammer Curls', arms, [_biceps], [_dumbbell]),
    _e(475, 'Skull Crusher', arms, [_triceps], [_barbell, _bench]),
    _e(105, 'Deadlift', back, [_lats, _hams], [_barbell], secondary: [_glutes]),
    _e(107, 'Pull-ups', back, [_lats], [_bar], secondary: [_biceps]),
    _e(109, 'Bent Over Rowing', back, [_lats], [_barbell]),
    _e(213, 'Lat Pulldown', back, [_lats], [_cable], secondary: [_biceps]),
    _e(111, 'Squats', legs, [_quads, _glutes], [_barbell], secondary: [_hams]),
    _e(113, 'Lunges', legs, [_quads, _glutes], [_dumbbell]),
    _e(115, 'Romanian Deadlift', legs, [_hams, _glutes], [_barbell]),
    _e(117, 'Bulgarian Split Squat', legs, [_quads], [_dumbbell, _bench]),
    _e(119, 'Calf Raises', calves, [_calves], [_none]),
    _e(121, 'Seated Calf Raise', calves, [_calves], [_dumbbell]),
    _e(
      123,
      'Overhead Press',
      shoulders,
      [_delts],
      [_barbell],
      secondary: [_triceps],
    ),
    _e(125, 'Lateral Raises', shoulders, [_delts], [_dumbbell]),
    _e(127, 'Face Pull', shoulders, [_delts], [_cable]),
    _e(91001, 'Crunches', abs, [_abs], [_none]),
    _e(91002, 'Plank', abs, [_abs], [_none]),
    _e(91003, 'Hanging Leg Raises', abs, [_abs], [_bar]),
  ];

  static const allCategories = [
    abs,
    arms,
    back,
    calves,
    cardio,
    chest,
    legs,
    shoulders,
  ];

  Future<void> _wait() async {
    calls++;
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }

  @override
  Future<ExercisePage> page({int? categoryId, int offset = 0}) async {
    await _wait();
    final matching = [
      for (final e in exercises)
        if (categoryId == null || e.category.id == categoryId) e,
    ];
    final end = (offset + pageSize).clamp(0, matching.length);
    final start = offset.clamp(0, end);
    return ExercisePage(
      items: matching.sublist(start, end),
      total: matching.length,
      nextOffset: end < matching.length ? end : null,
    );
  }

  @override
  Future<Exercise> byId(int id) async {
    await _wait();
    for (final e in exercises) {
      if (e.id == id) return e;
    }
    throw NotFoundException('exercise $id');
  }

  @override
  Future<List<ExerciseCategory>> categories() async {
    await _wait();
    return allCategories;
  }
}
