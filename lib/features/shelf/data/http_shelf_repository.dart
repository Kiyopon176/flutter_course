import '../../../core/api/api_client.dart';
import '../../../core/json/json_body.dart';
import '../models/shelf_entry.dart';
import 'shelf_repository.dart';

/// The shelf on MockAPI (or any REST mock with the same routes):
///
///   GET    /shelf        → 200 [entry]
///   GET    /shelf/:id    → 200 entry
///   POST   /shelf        → 201 entry      (body without id)
///   PUT    /shelf/:id    → 200 entry
///   DELETE /shelf/:id    → 200 or 204
///
/// The expected statuses are checked by ApiClient; anything else is an
/// ApiException (R8).
class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api, {required this.path});

  final ApiClient _api;

  /// e.g. `/api/v1/shelf` — from Env, never hard-coded.
  final String path;

  static const _resource = 'shelf';

  @override
  Future<List<ShelfEntry>> getAll() async =>
      parseList(await _api.get(path), _resource, ShelfEntry.fromJson);

  @override
  Future<ShelfEntry> getById(String id) async => parseObject(
    await _api.get('$path/$id'),
    '$_resource/$id',
    ShelfEntry.fromJson,
  );

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async => parseObject(
    await _api.post(path, entry.toJson()),
    _resource,
    ShelfEntry.fromJson,
  );

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async => parseObject(
    await _api.put('$path/${entry.id}', entry.toJson()),
    '$_resource/${entry.id}',
    ShelfEntry.fromJson,
  );

  @override
  Future<void> delete(String id) => _api.delete('$path/$id');
}
