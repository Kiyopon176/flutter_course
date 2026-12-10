import 'package:campus_gym/core/json/json_field_exception.dart';
import 'package:campus_gym/core/json/json_read.dart';
import 'package:campus_gym/features/workouts/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

/// What MockAPI returns for one workout (id is a string, weightKg may be
/// null for a bodyweight set, numbers may arrive as int or double).
Json mockApiWorkout() => {
  'id': '7',
  'date': '2026-12-08',
  'title': 'Push day',
  'durationMin': 50,
  'note': null,
  'photo': null,
  'entries': <Json>[
    {'exerciseId': 73, 'reps': 8, 'weightKg': 60, 'order': 1},
    {'exerciseId': 73, 'reps': 6, 'weightKg': 62.5, 'order': 2},
    {'exerciseId': 194, 'reps': 12, 'weightKg': null, 'order': 3},
  ],
};

void main() {
  test('parses a MockAPI workout with nested sets', () {
    final w = Workout.fromJson(mockApiWorkout());
    expect(w.id, '7');
    expect(w.date, DateTime(2026, 12, 8));
    expect(w.entries, hasLength(3));
    expect(w.entries.first.weightKg, 60.0); // int on the wire → double
    expect(w.entries.last.weightKg, isNull); // bodyweight
    expect(w.note, isNull);
  });

  test('a wrong type names the nested field', () {
    final json = mockApiWorkout();
    (json['entries'] as List)[1] = {
      'exerciseId': 73,
      'reps': '6',
      'weightKg': 62.5,
      'order': 2,
    };
    expect(
      () => Workout.fromJson(json),
      throwsA(
        isA<JsonFieldException>().having(
          (e) => e.field,
          'field',
          'entries[1].reps',
        ),
      ),
    );
  });

  test('derived: sets, volume (bodyweight adds none), distinct exercises', () {
    final w = Workout.fromJson(mockApiWorkout());
    expect(w.setsCount, 3);
    expect(w.volumeKg, 8 * 60 + 6 * 62.5);
    expect(w.exerciseIds, [73, 194]);
  });

  test('toJson round-trips and sends no id (MockAPI owns it)', () {
    final w = Workout.fromJson(mockApiWorkout());
    final body = w.toJson();
    expect(body.containsKey('id'), isFalse);
    expect(body['date'], '2026-12-08');
    final back = Workout.fromJson({...body, 'id': w.id});
    expect(back.entries, w.entries);
    expect(back.date, w.date);
    expect(back.title, w.title);
  });
}
