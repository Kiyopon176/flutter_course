import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/core/state/view_state.dart';
import 'package:campus_gym/features/workouts/data/fake_workout_repository.dart';
import 'package:campus_gym/features/workouts/models/workout.dart';
import 'package:campus_gym/features/workouts/state/workouts_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeWorkoutRepository repo;
  late WorkoutsModel model;

  setUp(() {
    repo = FakeWorkoutRepository(delay: Duration.zero);
    // Wednesday 9 Dec 2026: the week started on Monday 7 Dec.
    model = WorkoutsModel(repo, clock: () => DateTime(2026, 12, 9, 18));
  });

  test('load: the workouts, newest first for display', () async {
    await model.load();
    expect(model.workouts, hasLength(3));
    expect(model.newestFirst.map((w) => w.id), ['3', '2', '1']);
    expect(model.workouts.map((w) => w.id), ['1', '2', '3']); // not mutated
  });

  test('no connection → Failed with NoConnectionException', () async {
    repo.failWith = const NoConnectionException();
    await model.load();
    expect(
      model.state,
      isA<ViewFailed<List<Workout>>>().having(
        (s) => s.error,
        'error',
        isA<NoConnectionException>(),
      ),
    );
  });

  test('thisWeekCount counts from Monday', () async {
    await model.load();
    expect(model.thisWeekCount, 1); // only 8 Dec
  });

  test(
    'save a new workout: the list shows the server copy with its id',
    () async {
      await model.load();
      final saved = await model.save(
        Workout.draft(DateTime(2026, 12, 9)).copyWith(title: 'Pull day'),
      );
      expect(saved.id, '4');
      expect(model.workouts.last.title, 'Pull day');
      expect(model.thisWeekCount, 2);
    },
  );

  test('a failed delete leaves the workout in the list', () async {
    await model.load();
    repo.failWith = const ServerException(500);
    await expectLater(model.delete('1'), throwsA(isA<ServerException>()));
    expect(model.workouts.map((w) => w.id), contains('1'));

    repo.failWith = null;
    await model.delete('1');
    expect(model.workouts.map((w) => w.id), isNot(contains('1')));
  });

  test('progressOf joins one exercise across the loaded workouts', () async {
    await model.load();
    expect(model.progressOf(73).bestWeightKg, 62.5);
  });
}
