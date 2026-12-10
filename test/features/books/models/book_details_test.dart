import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/json/json_field_exception.dart';
import 'package:reading_tracker/features/books/models/book_details.dart';

/// Shape of https://openlibrary.org/works/OL893414W.json (trimmed).
final Map<String, Object?> workJson = {
  'key': '/works/OL893414W',
  'title': 'Dune',
  'description': {'type': '/type/text', 'value': 'Set on Arrakis.'},
  'subjects': ['Fiction', 'award:hugo_award=1966', 'Science fiction'],
  'covers': [11481354, 12375564],
  'links': [
    {
      'title': 'NYT review',
      'url': 'http://www.nytimes.com/1999/11/28/books/science-fiction.html',
      'type': {'key': '/type/link'},
    },
  ],
  'authors': [
    {
      'author': {'key': '/authors/OL79034A'},
      'type': {'key': '/type/author_role'},
    },
  ],
};

void main() {
  test('parses the nested objects with their own fromJson', () {
    final work = BookDetails.fromJson(workJson);
    expect(work.description, 'Set on Arrakis.');
    expect(work.links.single.title, 'NYT review');
    expect(work.links.single.uri?.scheme, 'https'); // upgraded from http
    expect(work.authors.single.authorKey, 'OL79034A');
    expect(work.topSubjects, ['Fiction', 'Science fiction']);
  });

  test('description may also be a plain string', () {
    final work = BookDetails.fromJson({...workJson, 'description': 'Plain.'});
    expect(work.description, 'Plain.');
  });

  test('a wrong type deep inside names the full path', () {
    final broken = {
      ...workJson,
      'authors': [
        {
          'author': {'key': 7},
        },
      ],
    };
    expect(
      () => BookDetails.fromJson(broken),
      throwsA(
        isA<JsonFieldException>().having(
          (e) => e.field,
          'field',
          'authors[0].author.key',
        ),
      ),
    );
  });

  test('toJson → fromJson round-trips', () {
    final work = BookDetails.fromJson(workJson);
    expect(BookDetails.fromJson(work.toJson()).toJson(), work.toJson());
  });
}
