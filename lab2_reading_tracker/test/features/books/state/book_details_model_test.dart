import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/state/view_state.dart';
import 'package:reading_tracker/features/books/data/fake_book_repository.dart';
import 'package:reading_tracker/features/books/models/book_details.dart';
import 'package:reading_tracker/features/books/state/book_details_model.dart';

void main() {
  test('loads the details', () async {
    final model = BookDetailsModel(
      FakeBookRepository(delay: Duration.zero),
      'OL893414W',
    );
    await model.load();
    expect(model.state, isA<ViewLoaded<BookDetails>>());
  });

  test('NoConnection → failed', () async {
    final repo = FakeBookRepository(delay: Duration.zero)
      ..failWith = const NoConnectionException();
    final model = BookDetailsModel(repo, 'OL893414W');
    await model.load();
    expect(model.state, isA<ViewFailed<BookDetails>>());
  });

  test(
    'R12: disposing mid-flight does not notify a disposed notifier',
    () async {
      final model = BookDetailsModel(
        FakeBookRepository(delay: const Duration(milliseconds: 20)),
        'OL893414W',
      );
      final pending = model.load();
      model.dispose(); // the user popped the screen
      await expectLater(pending, completes); // and nothing throws
    },
  );
}
