import '../models/shelf_entry.dart';

/// The user's shelf on a CRUD backend. Two implementations:
/// HttpShelfRepository (MockAPI) and FakeShelfRepository (in memory).
///
/// Every method throws only ApiException. create / update return what the
/// server answered — the app shows that, not what it sent (R23).
abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();

  Future<ShelfEntry> getById(String id);

  /// [entry] has no id; the returned one has the server's id.
  Future<ShelfEntry> create(ShelfEntry entry);

  Future<ShelfEntry> update(ShelfEntry entry);

  Future<void> delete(String id);
}
