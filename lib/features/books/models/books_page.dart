import 'book.dart';

/// One answer to a search: the books, and whether they came from the
/// offline cache instead of the network.
class BooksPage {
  const BooksPage({required this.items, this.savedAt});

  final List<Book> items;

  /// Set only when the list is the cached one (network failed). The screen
  /// shows the stale banner exactly when this is not null.
  final DateTime? savedAt;

  bool get fromCache => savedAt != null;
}
