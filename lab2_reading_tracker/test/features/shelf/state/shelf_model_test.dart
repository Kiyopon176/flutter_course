import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/state/view_state.dart';
import 'package:reading_tracker/features/shelf/data/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/models/duplicate_entry_exception.dart';
import 'package:reading_tracker/features/shelf/models/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/state/shelf_model.dart';

void main() {
  late FakeShelfRepository repository;
  late ShelfModel model;

  setUp(() {
    repository = FakeShelfRepository(delay: Duration.zero);
    model = ShelfModel(repository);
  });

  test('loads the entries', () async {
    await model.load();
    expect(model.state, isA<ViewLoaded<List<ShelfEntry>>>());
    expect(model.count, 2);
  });

  test('NoConnection → failed state', () async {
    repository.failWith = const NoConnectionException();
    await model.load();
    expect(model.state, isA<ViewFailed<List<ShelfEntry>>>());
    expect(model.count, 0);
  });

  test('create shows the server answer (its id), not the draft', () async {
    await model.load();
    final saved = await model.save(
      ShelfEntry(
        title: 'Emma',
        author: 'Jane Austen',
        totalPages: 400,
        startedOn: DateTime(2026, 11, 25),
      ),
    );
    expect(saved.id, '3');
    expect(model.entries.last.id, '3');
  });

  test('rule: a book cannot be added twice — and no request is sent', () async {
    await model.load();
    final again = model.entries.first.copyWith(id: '');
    expect(model.save(again), throwsA(isA<DuplicateEntryException>()));
    expect(repository.createCalls, 0);
  });

  test('delete removes the entry only after the server agreed', () async {
    await model.load();
    repository.failWith = const ServerException(500);
    await expectLater(model.delete('1'), throwsA(isA<ServerException>()));
    expect(model.entries.map((e) => e.id), contains('1'));

    repository.failWith = null;
    await model.delete('1');
    expect(model.entries.map((e) => e.id), isNot(contains('1')));
  });

  test('display order is by title; the server order is not mutated', () async {
    await model.load();
    final serverOrder = model.entries.map((e) => e.title).toList();
    expect(serverOrder, ['Dune', 'Nineteen Eighty-Four']);
    await model.save(
      ShelfEntry(
        title: 'Anna Karenina',
        author: 'Leo Tolstoy',
        totalPages: 864,
        startedOn: DateTime(2026, 11, 25),
      ),
    );
    expect(model.byTitle.first.title, 'Anna Karenina');
    expect(model.entries.first.title, 'Dune'); // untouched
  });
}
