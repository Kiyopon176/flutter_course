import '../../../core/json/json_field_exception.dart';
import '../../../core/json/json_read.dart';
import '../../books/models/book.dart';
import 'reading_status.dart';

/// One book on the user's shelf — the resource of the CRUD backend.
///
/// Immutable; == compares every field, which is how the form knows it is
/// dirty (current values != the ones it opened with).
class ShelfEntry {
  const ShelfEntry({
    this.id = '',
    this.workKey = '',
    required this.title,
    required this.author,
    this.status = ReadingStatus.wantToRead,
    this.pagesRead = 0,
    required this.totalPages,
    this.rating,
    this.review,
    required this.startedOn,
    this.finishedOn,
  });

  /// A new entry for [book], not yet on the server (id is empty).
  factory ShelfEntry.draft(Book book, {required DateTime today}) => ShelfEntry(
    workKey: book.workKey,
    title: book.title,
    author: book.authorLine,
    totalPages: book.pages ?? 0,
    startedOn: DateTime(today.year, today.month, today.day),
  );

  /// Server id; '' until the server has created the entry.
  final String id;

  /// Open Library work id, or '' for a book typed in by hand.
  final String workKey;
  final String title;
  final String author;
  final ReadingStatus status;
  final int pagesRead;
  final int totalPages;

  /// 1..5, null until the user rates it.
  final int? rating;
  final String? review;
  final DateTime startedOn;
  final DateTime? finishedOn;

  bool get isNew => id.isEmpty;

  /// Derived value, in the model and not in build() (R16): 0.0 .. 1.0.
  double get progress {
    if (status == ReadingStatus.finished) return 1;
    if (totalPages <= 0) return 0;
    return (pagesRead / totalPages).clamp(0, 1).toDouble();
  }

  /// "42 %"
  String get progressLabel => '${(progress * 100).round()} %';

  factory ShelfEntry.fromJson(Json json) => ShelfEntry(
    id: _id(json['id']),
    workKey: json.stringOrNull('workKey') ?? '',
    title: json.string('title'),
    author: json.string('author'),
    status: _status(json.string('status')),
    pagesRead: json.integer('pagesRead'),
    totalPages: json.integer('totalPages'),
    rating: json.integerOrNull('rating'),
    review: json.stringOrNull('review'),
    startedOn: json.date('startedOn'),
    finishedOn: json.dateOrNull('finishedOn'),
  );

  /// The body for POST / PUT. No id: the server owns it.
  Json toJson() => {
    'workKey': workKey,
    'title': title,
    'author': author,
    'status': status.wire,
    'pagesRead': pagesRead,
    'totalPages': totalPages,
    'rating': rating,
    'review': review,
    'startedOn': _day(startedOn),
    'finishedOn': switch (finishedOn) {
      final DateTime day => _day(day),
      null => null,
    },
  };

  ShelfEntry copyWith({
    String? id,
    String? title,
    String? author,
    ReadingStatus? status,
    int? pagesRead,
    int? totalPages,
    int? Function()? rating,
    String? Function()? review,
    DateTime? startedOn,
    DateTime? Function()? finishedOn,
  }) => ShelfEntry(
    id: id ?? this.id,
    workKey: workKey,
    title: title ?? this.title,
    author: author ?? this.author,
    status: status ?? this.status,
    pagesRead: pagesRead ?? this.pagesRead,
    totalPages: totalPages ?? this.totalPages,
    rating: rating == null ? this.rating : rating(),
    review: review == null ? this.review : review(),
    startedOn: startedOn ?? this.startedOn,
    finishedOn: finishedOn == null ? this.finishedOn : finishedOn(),
  );

  /// MockAPI sends ids as strings, json-server as numbers: accept both.
  static String _id(Object? raw) => switch (raw) {
    final String s => s,
    final num n => '${n.toInt()}',
    _ => throw JsonFieldException('id', 'String or num', raw),
  };

  static ReadingStatus _status(String wire) =>
      ReadingStatus.fromWire(wire) ??
      (throw JsonFieldException('status', 'want|reading|finished', wire));

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  bool operator ==(Object other) =>
      other is ShelfEntry &&
      other.id == id &&
      other.workKey == workKey &&
      other.title == title &&
      other.author == author &&
      other.status == status &&
      other.pagesRead == pagesRead &&
      other.totalPages == totalPages &&
      other.rating == rating &&
      other.review == review &&
      other.startedOn == startedOn &&
      other.finishedOn == finishedOn;

  @override
  int get hashCode => Object.hash(
    id,
    workKey,
    title,
    author,
    status,
    pagesRead,
    totalPages,
    rating,
    review,
    startedOn,
    finishedOn,
  );

  @override
  String toString() => 'ShelfEntry($id, $title, ${status.wire})';
}
