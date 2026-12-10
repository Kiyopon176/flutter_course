import '../../../core/api/api_exception.dart';
import '../models/author_ref.dart';
import '../models/book.dart';
import '../models/book_details.dart';
import '../models/book_link.dart';
import '../models/book_subject.dart';
import '../models/books_page.dart';
import 'book_repository.dart';

/// The catalogue with no network: the same books every time (deterministic),
/// and a failure on demand through [failWith].
///
/// Runs the app with --dart-define=USE_FAKES=true, and backs every test that
/// is not about HTTP itself.
class FakeBookRepository implements BookRepository {
  FakeBookRepository({
    this.delay = const Duration(milliseconds: 300),
    List<Book>? books,
  }) : _books = books ?? seed;

  final Duration delay;
  final List<Book> _books;

  /// Set to make every call throw it; set back to null to recover.
  ApiException? failWith;

  /// How many search calls were made — lets tests prove one tap = one call.
  int searchCalls = 0;

  @override
  Future<BooksPage> search({
    required String query,
    required BookSubject subject,
  }) async {
    searchCalls++;
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
    final q = query.trim().toLowerCase();
    final hits = _books.where(
      (b) =>
          (_subjects[b.workKey] ?? const []).contains(subject) &&
          (q.isEmpty ||
              b.title.toLowerCase().contains(q) ||
              b.authors.any((a) => a.toLowerCase().contains(q))),
    );
    return BooksPage(items: hits.toList());
  }

  @override
  Future<BookDetails> details(String workKey) async {
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
    final book = _books.where((b) => b.workKey == workKey).firstOrNull;
    if (book == null) throw NotFoundException('/works/$workKey');
    return BookDetails(
      workKey: workKey,
      title: book.title,
      description: 'A fake description of "${book.title}" for offline demos.',
      subjects: [for (final s in _subjects[workKey] ?? const []) s.label],
      links: [BookLink(title: 'Open Library page', url: '${book.webUrl}')],
      authors: const [AuthorRef('OL0000000A')],
      firstPublishDate: '${book.firstPublishYear ?? ''}',
    );
  }

  static const seed = [
    Book(
      workKey: 'OL893414W',
      title: 'Dune',
      authors: ['Frank Herbert'],
      firstPublishYear: 1965,
      pages: 604,
      rating: 4.3,
      editionCount: 155,
    ),
    Book(
      workKey: 'OL27448W',
      title: 'The Lord of the Rings',
      authors: ['J.R.R. Tolkien'],
      firstPublishYear: 1954,
      pages: 1193,
      rating: 4.5,
    ),
    Book(
      workKey: 'OL82563W',
      title: "Harry Potter and the Philosopher's Stone",
      authors: ['J. K. Rowling'],
      firstPublishYear: 1997,
      pages: 223,
    ),
    Book(
      workKey: 'OL1168083W',
      title: 'Nineteen Eighty-Four',
      authors: ['George Orwell'],
      firstPublishYear: 1949,
      pages: 328,
      rating: 4.2,
    ),
    Book(
      workKey: 'OL15326W',
      title: 'Murder on the Orient Express',
      authors: ['Agatha Christie'],
      firstPublishYear: 1934,
      pages: 256,
    ),
    Book(
      workKey: 'OL66554W',
      title: 'Pride and Prejudice',
      authors: ['Jane Austen'],
      firstPublishYear: 1813,
      pages: 432,
    ),
    Book(
      workKey: 'OL8193508W',
      title: 'Sapiens',
      authors: ['Yuval Noah Harari'],
      firstPublishYear: 2011,
      pages: 443,
    ),
  ];

  static const _subjects = {
    'OL893414W': [BookSubject.fiction, BookSubject.scienceFiction],
    'OL27448W': [BookSubject.fiction, BookSubject.fantasy],
    'OL82563W': [BookSubject.fiction, BookSubject.fantasy],
    'OL1168083W': [BookSubject.fiction, BookSubject.scienceFiction],
    'OL15326W': [BookSubject.fiction, BookSubject.mystery],
    'OL66554W': [BookSubject.fiction, BookSubject.romance],
    'OL8193508W': [BookSubject.history],
  };
}
