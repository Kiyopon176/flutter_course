import '../../../core/json/json_read.dart';

/// One entry of a work's `links`: `{"title": ..., "url": ..., "type": {...}}`.
/// Parsed by its own fromJson as a nested object of [BookDetails].
class BookLink {
  const BookLink({required this.title, required this.url});

  final String title;
  final String url;

  factory BookLink.fromJson(Json json) =>
      BookLink(title: json.string('title'), url: json.string('url'));

  Json toJson() => {
    'title': title,
    'url': url,
    'type': {'key': '/type/link'},
  };

  /// Only https links are opened; Open Library still has old http ones.
  Uri? get uri {
    final parsed = Uri.tryParse(url);
    if (parsed == null || !parsed.hasAuthority) return null;
    return parsed.replace(scheme: 'https');
  }
}
