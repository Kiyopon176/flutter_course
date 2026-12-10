/// The rule "a book cannot be added to the shelf twice", broken.
///
/// Not an ApiException: nothing went wrong on the wire — the model refused
/// before sending anything.
class DuplicateEntryException implements Exception {
  const DuplicateEntryException(this.title);

  final String title;

  String get message => '"$title" is already on your shelf.';

  @override
  String toString() => 'DuplicateEntryException($title)';
}
