import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/json/json_field_exception.dart';
import 'package:reading_tracker/features/shelf/models/reading_status.dart';
import 'package:reading_tracker/features/shelf/models/shelf_entry.dart';

/// What MockAPI returns for one shelf entry.
final Map<String, Object?> entryJson = {
  'id': '7',
  'workKey': 'OL893414W',
  'title': 'Dune',
  'author': 'Frank Herbert',
  'status': 'reading',
  'pagesRead': 151,
  'totalPages': 604,
  'rating': null,
  'review': null,
  'startedOn': '2026-11-01',
  'finishedOn': null,
};

void main() {
  test('fromJson reads a valid object', () {
    final entry = ShelfEntry.fromJson(entryJson);
    expect(entry.id, '7');
    expect(entry.status, ReadingStatus.reading);
    expect(entry.startedOn, DateTime(2026, 11, 1));
    expect(entry.finishedOn, isNull);
  });

  test('a numeric id (json-server) is accepted as well', () {
    expect(ShelfEntry.fromJson({...entryJson, 'id': 7}).id, '7');
  });

  test('a double where an int is expected is converted, not a crash', () {
    expect(
      ShelfEntry.fromJson({...entryJson, 'pagesRead': 151.0}).pagesRead,
      151,
    );
  });

  test('a wrong type names the field', () {
    expect(
      () => ShelfEntry.fromJson({...entryJson, 'totalPages': '604'}),
      throwsA(
        isA<JsonFieldException>().having((e) => e.field, 'field', 'totalPages'),
      ),
    );
  });

  test('an unknown status is rejected', () {
    expect(
      () => ShelfEntry.fromJson({...entryJson, 'status': 'lost'}),
      throwsA(isA<JsonFieldException>()),
    );
  });

  test('toJson → fromJson round-trips (id is the server\'s, not sent)', () {
    final entry = ShelfEntry.fromJson(entryJson);
    final json = entry.toJson();
    expect(json.containsKey('id'), isFalse);
    expect(ShelfEntry.fromJson({...json, 'id': '7'}), entry);
  });

  group('progress (derived in the model)', () {
    test('is pages read over total', () {
      expect(ShelfEntry.fromJson(entryJson).progress, closeTo(0.25, 0.001));
      expect(ShelfEntry.fromJson(entryJson).progressLabel, '25 %');
    });

    test('is 0 when the total is unknown, never a division by zero', () {
      final entry = ShelfEntry.fromJson({...entryJson, 'totalPages': 0});
      expect(entry.progress, 0);
    });

    test('is 100 % once finished', () {
      final entry = ShelfEntry.fromJson({...entryJson, 'status': 'finished'});
      expect(entry.progress, 1);
    });
  });
}
