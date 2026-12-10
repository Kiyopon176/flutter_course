import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/json/json_field_exception.dart';
import 'package:reading_tracker/features/books/models/book.dart';

/// A real Open Library search doc (trimmed).
final Map<String, Object?> duneJson = {
  'key': '/works/OL893414W',
  'title': 'Dune',
  'author_name': ['Frank Herbert'],
  'first_publish_year': 1965,
  'cover_i': 11481354,
  'number_of_pages_median': 604,
  'ratings_average': 4.3096776,
  'edition_count': 155,
};

void main() {
  test('fromJson reads a valid search doc', () {
    final book = Book.fromJson(duneJson);
    expect(book.workKey, 'OL893414W');
    expect(book.authors, ['Frank Herbert']);
    expect(book.pages, 604);
    expect(book.rating, closeTo(4.31, 0.01));
    expect(
      book.coverUrl().toString(),
      'https://covers.openlibrary.org/b/id/11481354-M.jpg',
    );
  });

  test('missing optional fields are null, not a crash', () {
    final book = Book.fromJson({'key': '/works/OL1W', 'title': 'Bare'});
    expect(book.authors, isEmpty);
    expect(book.coverUrl(), isNull);
    expect(book.authorLine, 'Unknown author');
  });

  test('a wrong type throws JsonFieldException naming the field', () {
    expect(
      () => Book.fromJson({...duneJson, 'number_of_pages_median': '604'}),
      throwsA(
        isA<JsonFieldException>().having(
          (e) => e.field,
          'field',
          'number_of_pages_median',
        ),
      ),
    );
  });

  test('toJson → fromJson round-trips', () {
    final book = Book.fromJson(duneJson);
    expect(Book.fromJson(book.toJson()).toJson(), book.toJson());
  });

  test('webUrl is built from the id', () {
    expect(
      Book.fromJson(duneJson).webUrl.toString(),
      'https://openlibrary.org/works/OL893414W',
    );
  });
}
