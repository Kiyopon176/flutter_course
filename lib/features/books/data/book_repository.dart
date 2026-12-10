import '../models/book_details.dart';
import '../models/book_subject.dart';
import '../models/books_page.dart';

/// The catalogue, as the rest of the app sees it. Two implementations:
/// HttpBookRepository (Open Library) and FakeBookRepository (no network).
///
/// Every method throws only ApiException.
abstract interface class BookRepository {
  /// Search by free text inside one subject. An empty [query] lists the
  /// subject. On no connection returns the last good list, flagged stale,
  /// if there is one.
  Future<BooksPage> search({
    required String query,
    required BookSubject subject,
  });

  Future<BookDetails> details(String workKey);
}
