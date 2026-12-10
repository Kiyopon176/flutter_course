import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json/json_body.dart';
import '../models/book.dart';
import '../models/book_details.dart';
import '../models/book_subject.dart';
import '../models/books_page.dart';
import 'book_repository.dart';
import 'books_cache.dart';

/// Open Library over [ApiClient]. Search goes through the API's own query
/// (`q`, `subject`, `fields`, `limit`) — the app never downloads everything
/// and filters locally (R22).
class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache);

  final ApiClient _api;
  final BooksCache _cache;

  static const pageSize = 30;

  @override
  Future<BooksPage> search({
    required String query,
    required BookSubject subject,
  }) async {
    final Object? body;
    try {
      body = await _api.get(
        '/search.json',
        query: {
          if (query.trim().isNotEmpty) 'q': query.trim(),
          'subject': subject.wire,
          'fields': Book.fields,
          'limit': '$pageSize',
        },
      );
    } on NoConnectionException {
      final cached = await _cache.read();
      if (cached == null) rethrow; // Honest offline view, no fake data.
      return cached;
    }
    final docs = switch (body) {
      {'docs': final Object? docs} => docs,
      _ => throw const BadResponseException('books: no "docs" list'),
    };
    final books = parseList(docs, 'books', Book.fromJson);
    await _cache.write(books);
    return BooksPage(items: books);
  }

  @override
  Future<BookDetails> details(String workKey) async {
    final body = await _api.get('/works/$workKey.json');
    return parseObject(body, 'work $workKey', BookDetails.fromJson);
  }
}
