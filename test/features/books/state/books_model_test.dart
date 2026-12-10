import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/state/view_state.dart';
import 'package:reading_tracker/features/books/data/fake_book_repository.dart';
import 'package:reading_tracker/features/books/models/book_subject.dart';
import 'package:reading_tracker/features/books/models/books_page.dart';
import 'package:reading_tracker/features/books/state/books_model.dart';

void main() {
  late FakeBookRepository repository;
  late BooksModel model;

  setUp(() {
    repository = FakeBookRepository(delay: Duration.zero);
    model = BooksModel(repository);
  });

  test('starts loading, then shows the data', () async {
    expect(model.state, isA<ViewLoading<BooksPage>>());
    await model.load();
    final state = model.state;
    expect(state, isA<ViewLoaded<BooksPage>>());
    expect((state as ViewLoaded<BooksPage>).data.items, isNotEmpty);
  });

  test('NoConnection → failed state carrying that exception', () async {
    repository.failWith = const NoConnectionException();
    await model.load();
    expect(
      model.state,
      isA<ViewFailed<BooksPage>>().having(
        (s) => s.error,
        'error',
        isA<NoConnectionException>(),
      ),
    );
  });

  test('retry after a failure recovers', () async {
    repository.failWith = const ServerException(503);
    await model.load();
    repository.failWith = null;
    await model.load();
    expect(model.state, isA<ViewLoaded<BooksPage>>());
  });

  test('the subject filter goes to the repository', () async {
    await model.selectSubject(BookSubject.history);
    final page = (model.state as ViewLoaded<BooksPage>).data;
    expect(page.items.map((b) => b.title), ['Sapiens']);
  });

  test('a late answer for an older query is dropped', () async {
    final slow = FakeBookRepository(delay: const Duration(milliseconds: 50));
    final m = BooksModel(slow);
    final first = m.search('dune'); // slow, older
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final second = m.search('orwell');
    await Future.wait([first, second]);
    final titles = (m.state as ViewLoaded<BooksPage>).data.items.map(
      (b) => b.title,
    );
    expect(titles, ['Nineteen Eighty-Four']);
  });
}
