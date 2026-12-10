import '../../../core/api/api_exception.dart';
import '../models/reading_status.dart';
import '../models/shelf_entry.dart';
import 'shelf_repository.dart';

/// The shelf in memory: deterministic ids ("1", "2", …), the same two seed
/// entries on every start, and a failure on demand through [failWith].
class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({
    this.delay = const Duration(milliseconds: 300),
    List<ShelfEntry>? seed,
  }) {
    for (final entry in seed ?? seedEntries) {
      _entries[entry.id] = entry;
      _nextId = int.parse(entry.id) + 1;
    }
  }

  final Duration delay;
  final Map<String, ShelfEntry> _entries = {};
  int _nextId = 1;

  /// Set to make every call throw it; set back to null to recover.
  ApiException? failWith;

  /// Counts calls, so a test can prove a double tap sent one request.
  int createCalls = 0;

  Future<void> _wire() async {
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    await _wire();
    return _entries.values.toList();
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    await _wire();
    return _entries[id] ?? (throw NotFoundException('/shelf/$id'));
  }

  @override
  Future<ShelfEntry> create(ShelfEntry entry) async {
    createCalls++;
    await _wire();
    final saved = entry.copyWith(id: '${_nextId++}');
    _entries[saved.id] = saved;
    return saved;
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    await _wire();
    if (!_entries.containsKey(entry.id)) {
      throw NotFoundException('/shelf/${entry.id}');
    }
    return _entries[entry.id] = entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wire();
    if (_entries.remove(id) == null) throw NotFoundException('/shelf/$id');
  }

  static final seedEntries = [
    ShelfEntry(
      id: '1',
      workKey: 'OL893414W',
      title: 'Dune',
      author: 'Frank Herbert',
      status: ReadingStatus.reading,
      pagesRead: 212,
      totalPages: 604,
      startedOn: DateTime(2026, 11, 1),
    ),
    ShelfEntry(
      id: '2',
      workKey: 'OL1168083W',
      title: 'Nineteen Eighty-Four',
      author: 'George Orwell',
      status: ReadingStatus.finished,
      pagesRead: 328,
      totalPages: 328,
      rating: 5,
      review: 'Still too relevant.',
      startedOn: DateTime(2026, 9, 3),
      finishedOn: DateTime(2026, 9, 20),
    ),
  ];
}
