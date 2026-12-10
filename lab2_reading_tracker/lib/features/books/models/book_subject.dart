/// The filter chips on the catalogue: each is an Open Library subject, sent
/// to the API as `subject=<wire>` so the server does the filtering (R22).
enum BookSubject {
  fiction('fiction', 'Fiction'),
  fantasy('fantasy', 'Fantasy'),
  scienceFiction('science_fiction', 'Sci-fi'),
  mystery('mystery', 'Mystery'),
  romance('romance', 'Romance'),
  history('history', 'History');

  const BookSubject(this.wire, this.label);

  final String wire;
  final String label;

  /// Unknown or missing values (an old preference) fall back to fiction.
  static BookSubject fromWire(String? wire) => values.firstWhere(
    (s) => s.wire == wire,
    orElse: () => BookSubject.fiction,
  );
}
