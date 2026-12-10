import '../../../core/json/json_read.dart';
import 'set_entry.dart';

/// One training session on the CRUD backend, with its sets nested inside
/// (one document per workout: one request per save, no orphan sets).
class Workout {
  const Workout({
    required this.id,
    required this.date,
    required this.title,
    required this.durationMin,
    this.note,
    this.photo,
    this.entries = const [],
  });

  /// A draft for the form: no id until the server assigns one.
  factory Workout.draft(DateTime date) =>
      Workout(id: '', date: date, title: '', durationMin: 0);

  /// MockAPI's id: a string; empty for a workout not yet saved.
  final String id;

  /// The calendar day (no time).
  final DateTime date;
  final String title;
  final int durationMin;
  final String? note;

  /// File name of a progress photo in the documents directory.
  final String? photo;
  final List<SetEntry> entries;

  bool get isNew => id.isEmpty;

  int get setsCount => entries.length;

  /// Total kg lifted: the number the list shows under each workout.
  double get volumeKg => entries.fold(0, (sum, e) => sum + e.volumeKg);

  /// Distinct exercises in the order they were first done.
  List<int> get exerciseIds => [
    for (final (i, e) in entries.indexed)
      if (entries.indexWhere((x) => x.exerciseId == e.exerciseId) == i)
        e.exerciseId,
  ];

  factory Workout.fromJson(Json json) => Workout(
    id: json.string('id'),
    date: json.date('date'),
    title: json.string('title'),
    durationMin: json.integer('durationMin'),
    note: json.stringOrNull('note'),
    photo: json.stringOrNull('photo'),
    entries: json.objects('entries', SetEntry.fromJson),
  );

  /// The body for POST / PUT. No id: MockAPI owns it.
  Json toJson() => {
    'date': _day(date),
    'title': title,
    'durationMin': durationMin,
    'note': note,
    'photo': photo,
    'entries': [for (final e in entries) e.toJson()],
  };

  Workout copyWith({
    String? id,
    DateTime? date,
    String? title,
    int? durationMin,
    String? note,
    String? photo,
    List<SetEntry>? entries,
  }) => Workout(
    id: id ?? this.id,
    date: date ?? this.date,
    title: title ?? this.title,
    durationMin: durationMin ?? this.durationMin,
    note: note ?? this.note,
    photo: photo ?? this.photo,
    entries: entries ?? this.entries,
  );

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
