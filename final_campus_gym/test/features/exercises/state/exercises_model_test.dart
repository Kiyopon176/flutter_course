import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/core/state/view_state.dart';
import 'package:campus_gym/features/exercises/data/fake_exercise_repository.dart';
import 'package:campus_gym/features/exercises/models/exercise_page.dart';
import 'package:campus_gym/features/exercises/state/exercises_model.dart';
import 'package:flutter_test/flutter_test.dart';

ExercisePage loaded(ExercisesModel m) => switch (m.state) {
  ViewLoaded(:final data) => data,
  final other => throw StateError('expected loaded, got $other'),
};

void main() {
  late FakeExerciseRepository repo;
  late ExercisesModel model;

  setUp(() {
    repo = FakeExerciseRepository(delay: Duration.zero, pageSize: 10);
    model = ExercisesModel(repo);
  });

  test('load: first page and the category chips', () async {
    await model.load();
    expect(loaded(model).items, hasLength(10));
    expect(loaded(model).hasMore, isTrue);
    expect(model.categories, hasLength(8));
  });

  test('no connection → Failed with NoConnectionException', () async {
    repo.failWith = const NoConnectionException();
    await model.load();
    expect(
      model.state,
      isA<ViewFailed<ExercisePage>>().having(
        (s) => s.error,
        'error',
        isA<NoConnectionException>(),
      ),
    );
  });

  test('loadMore appends the next page until there is no more', () async {
    await model.load();
    await model.loadMore();
    await model.loadMore();
    expect(loaded(model).items, hasLength(24));
    expect(loaded(model).hasMore, isFalse);

    final calls = repo.calls;
    await model.loadMore(); // nothing left: no request
    expect(repo.calls, calls);
  });

  test('a fast scroll sends one request, not two', () async {
    await model.load();
    final calls = repo.calls;
    await Future.wait([model.loadMore(), model.loadMore()]);
    expect(repo.calls, calls + 1);
  });

  test('a failed loadMore keeps the list and remembers the error', () async {
    await model.load();
    repo.failWith = const ServerException(503);
    await model.loadMore();
    expect(loaded(model).items, hasLength(10));
    expect(model.moreError, isA<ServerException>());
    expect(model.loadingMore, isFalse);
  });

  test('selectCategory asks the server for that category only', () async {
    await model.selectCategory(FakeExerciseRepository.chest.id);
    expect(loaded(model).items.map((e) => e.category.name).toSet(), {'Chest'});
  });

  test('an empty category is Loaded with no items (the empty state)', () async {
    await model.selectCategory(FakeExerciseRepository.cardio.id);
    expect(loaded(model).items, isEmpty);
  });
}
