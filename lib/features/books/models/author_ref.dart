import '../../../core/json/json_read.dart';

/// `{"author": {"key": "/authors/OL79034A"}, "type": {...}}` — two levels of
/// nesting in a work's `authors` list.
class AuthorRef {
  const AuthorRef(this.authorKey);

  /// `OL79034A`
  final String authorKey;

  factory AuthorRef.fromJson(Json json) => AuthorRef(
    json
        .object('author', (author) => author.string('key'))
        .replaceFirst('/authors/', ''),
  );

  Json toJson() => {
    'author': {'key': '/authors/$authorKey'},
    'type': {'key': '/type/author_role'},
  };
}
