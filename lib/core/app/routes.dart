/// Every route name in the app, as constants (R28). Never a string literal
/// at a call site.
abstract final class Routes {
  static const login = '/login';
  static const home = '/home';

  /// arguments: the Book from the list.
  static const bookDetails = '/book';

  /// arguments: the ShelfEntry to edit, or a draft with an empty id to
  /// create. Pops the saved ShelfEntry, or null.
  static const shelfForm = '/shelf-form';
  static const about = '/about';
}
