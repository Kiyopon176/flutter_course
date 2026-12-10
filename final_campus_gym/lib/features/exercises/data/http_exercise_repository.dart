import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json/json_body.dart';
import '../../../core/json/json_read.dart';
import '../models/exercise_category.dart';
import '../models/exercise.dart';
import '../models/exercise_page.dart';
import 'exercise_repository.dart';
import 'exercises_cache.dart';

/// wger.de over [ApiClient]: `/api/v2/exerciseinfo/?limit=&offset=&category=`
/// → `{count, next, results[]}`.
class HttpExerciseRepository implements ExerciseRepository {
  HttpExerciseRepository(this._api, this._cache);

  final ApiClient _api;
  final ExercisesCache _cache;

  static const pageSize = 20;
  static const _base = '/api/v2';

  @override
  Future<ExercisePage> page({int? categoryId, int offset = 0}) async {
    final Object? body;
    try {
      body = await _api.get(
        '$_base/exerciseinfo/',
        query: {
          'limit': '$pageSize',
          'offset': '$offset',
          if (categoryId != null) 'category': '$categoryId',
        },
      );
    } on NoConnectionException {
      // Only the first page has an offline copy; "load more" offline is an
      // honest error under the list.
      if (offset != 0) rethrow;
      final cached = await _cache.read(categoryId);
      if (cached == null) rethrow;
      return cached;
    }
    final page = parseObject(body, 'exercises', (json) {
      final items = json.objects('results', Exercise.fromJson);
      return ExercisePage(
        items: items,
        total: json.integer('count'),
        nextOffset: json.stringOrNull('next') == null
            ? null
            : offset + items.length,
      );
    });
    if (offset == 0) await _cache.write(categoryId, page);
    return page;
  }

  @override
  Future<Exercise> byId(int id) async {
    final body = await _api.get('$_base/exerciseinfo/$id/');
    return parseObject(body, 'exercise $id', Exercise.fromJson);
  }

  @override
  Future<List<ExerciseCategory>> categories() async {
    final body = await _api.get('$_base/exercisecategory/');
    return parseObject(
      body,
      'categories',
      (json) => json.objects('results', ExerciseCategory.fromJson),
    );
  }
}
