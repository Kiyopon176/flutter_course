import '../../../core/json/json_field_exception.dart';
import '../../../core/json/json_read.dart';
import 'author_ref.dart';
import 'book_link.dart';

/// Everything about one work, from `/works/{key}.json`.
///
/// Nested objects (R13): [links] and [authors] are parsed by their own
/// fromJson; `description` arrives either as a String or as
/// `{"type": "/type/text", "value": "..."}`.
class BookDetails {
  const BookDetails({
    required this.workKey,
    required this.title,
    this.description,
    this.subjects = const [],
    this.covers = const [],
    this.links = const [],
    this.authors = const [],
    this.firstPublishDate,
  });

  final String workKey;
  final String title;
  final String? description;
  final List<String> subjects;
  final List<int> covers;
  final List<BookLink> links;
  final List<AuthorRef> authors;

  /// Free text on Open Library ("1965", "August 1965"), so not a DateTime.
  final String? firstPublishDate;

  factory BookDetails.fromJson(Json json) => BookDetails(
    workKey: json.string('key').replaceFirst('/works/', ''),
    title: json.string('title'),
    description: _text(json, 'description'),
    subjects: json.strings('subjects'),
    covers: json.integers('covers'),
    links: json.objects('links', BookLink.fromJson),
    authors: json.objects('authors', AuthorRef.fromJson),
    firstPublishDate: json.stringOrNull('first_publish_date'),
  );

  Json toJson() => {
    'key': '/works/$workKey',
    'title': title,
    'description': description,
    'subjects': subjects,
    'covers': covers,
    'links': [for (final link in links) link.toJson()],
    'authors': [for (final author in authors) author.toJson()],
    'first_publish_date': firstPublishDate,
  };

  BookDetails copyWith({String? description, List<String>? subjects}) =>
      BookDetails(
        workKey: workKey,
        title: title,
        description: description ?? this.description,
        subjects: subjects ?? this.subjects,
        covers: covers,
        links: links,
        authors: authors,
        firstPublishDate: firstPublishDate,
      );

  /// The first dozen subjects, without Open Library's machine tags
  /// (`nyt:...`, `award:...`).
  List<String> get topSubjects =>
      subjects.where((s) => !s.contains(':')).take(12).toList();

  static String? _text(Json json, String key) => switch (json[key]) {
    null => null,
    final String text => text,
    {'value': final String text} => text,
    final other => throw JsonFieldException(key, 'String or {value}', other),
  };
}
