import '../../../core/json/json_read.dart';

/// One search hit from Open Library's `/search.json` (a "work").
///
/// Immutable, with fromJson / toJson in the API's own shape, so the offline
/// cache writes exactly what the server sent and reads it back the same way.
class Book {
  const Book({
    required this.workKey,
    required this.title,
    this.authors = const [],
    this.firstPublishYear,
    this.coverId,
    this.pages,
    this.rating,
    this.editionCount,
  });

  /// `OL893414W` — the part of `/works/OL893414W` that identifies the work.
  final String workKey;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? pages;

  /// Average reader rating 0..5, absent for most books.
  final double? rating;
  final int? editionCount;

  static const fields =
      'key,title,author_name,first_publish_year,cover_i,'
      'number_of_pages_median,ratings_average,edition_count';

  factory Book.fromJson(Json json) => Book(
    workKey: json.string('key').replaceFirst('/works/', ''),
    title: json.string('title'),
    authors: json.strings('author_name'),
    firstPublishYear: json.integerOrNull('first_publish_year'),
    coverId: json.integerOrNull('cover_i'),
    pages: json.integerOrNull('number_of_pages_median'),
    rating: json.decimalOrNull('ratings_average'),
    editionCount: json.integerOrNull('edition_count'),
  );

  Json toJson() => {
    'key': '/works/$workKey',
    'title': title,
    'author_name': authors,
    'first_publish_year': firstPublishYear,
    'cover_i': coverId,
    'number_of_pages_median': pages,
    'ratings_average': rating,
    'edition_count': editionCount,
  };

  Book copyWith({String? title, List<String>? authors, int? pages}) => Book(
    workKey: workKey,
    title: title ?? this.title,
    authors: authors ?? this.authors,
    firstPublishYear: firstPublishYear,
    coverId: coverId,
    pages: pages ?? this.pages,
    rating: rating,
    editionCount: editionCount,
  );

  // Derived values live here, not in build() (R16).

  /// "Frank Herbert, Brian Herbert" or "Unknown author".
  String get authorLine =>
      authors.isEmpty ? 'Unknown author' : authors.take(2).join(', ');

  /// Cover image; `null` when Open Library has none. Size: S, M or L.
  Uri? coverUrl([String size = 'M']) => coverId == null
      ? null
      : Uri.https('covers.openlibrary.org', '/b/id/$coverId-$size.jpg');

  /// The work's page on the website, built from its id (task 11).
  Uri get webUrl =>
      Uri(scheme: 'https', host: 'openlibrary.org', path: '/works/$workKey');
}
