import '../../../core/api/api_client.dart';
import '../../../core/json/json_body.dart';
import '../models/workout.dart';
import 'workout_repository.dart';

/// MockAPI over [ApiClient]: `GET/POST {path}`, `GET/PUT/DELETE {path}/{id}`.
/// The Bearer header is added by the client, never here.
class HttpWorkoutRepository implements WorkoutRepository {
  HttpWorkoutRepository(this._api, {required this.path});

  final ApiClient _api;

  /// e.g. `/api/v1/workouts`, from Env.
  final String path;

  static const _resource = 'workouts';

  @override
  Future<List<Workout>> getAll() async =>
      parseList(await _api.get(path), _resource, Workout.fromJson);

  @override
  Future<Workout> getById(String id) async => parseObject(
    await _api.get('$path/$id'),
    '$_resource/$id',
    Workout.fromJson,
  );

  @override
  Future<Workout> create(Workout workout) async => parseObject(
    await _api.post(path, workout.toJson()),
    _resource,
    Workout.fromJson,
  );

  @override
  Future<Workout> update(Workout workout) async => parseObject(
    await _api.put('$path/${workout.id}', workout.toJson()),
    '$_resource/${workout.id}',
    Workout.fromJson,
  );

  @override
  Future<void> delete(String id) => _api.delete('$path/$id');
}
