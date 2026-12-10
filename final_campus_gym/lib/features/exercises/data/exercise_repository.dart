import '../models/exercise_category.dart';
import '../models/exercise.dart';
import '../models/exercise_page.dart';

/// The catalogue, as the rest of the app sees it. Two implementations:
/// HttpExerciseRepository (wger.de) and FakeExerciseRepository (no network).
///
/// Every method throws only ApiException.
abstract interface class ExerciseRepository {
  /// One page of exercises, optionally in one category, starting at
  /// [offset]. Paging and filtering are the server's (F4): nothing is
  /// fetched whole and filtered here. On no connection the first page
  /// comes from the cache, flagged with `savedAt`, if there is one.
  Future<ExercisePage> page({int? categoryId, int offset = 0});

  Future<Exercise> byId(int id);

  Future<List<ExerciseCategory>> categories();
}
