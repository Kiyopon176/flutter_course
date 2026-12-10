import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/models/reading_status.dart';
import 'package:reading_tracker/features/shelf/models/shelf_validators.dart';

void main() {
  test('pages read cannot exceed the total (depends on another field)', () {
    expect(ShelfValidators.pagesRead('100', totalPages: '604'), isNull);
    expect(ShelfValidators.pagesRead('700', totalPages: '604'), isNotNull);
    expect(ShelfValidators.pagesRead('-1', totalPages: '604'), isNotNull);
  });

  test('finish date cannot be before the start date', () {
    final start = DateTime(2026, 11, 10);
    expect(
      ShelfValidators.finishedOn(
        DateTime(2026, 11, 1),
        started: start,
        status: ReadingStatus.finished,
      ),
      'Cannot be before the start date',
    );
    expect(
      ShelfValidators.finishedOn(
        DateTime(2026, 11, 20),
        started: start,
        status: ReadingStatus.finished,
      ),
      isNull,
    );
  });

  test('a finished book needs a finish date; others do not', () {
    expect(
      ShelfValidators.finishedOn(
        null,
        started: DateTime(2026),
        status: ReadingStatus.finished,
      ),
      isNotNull,
    );
    expect(
      ShelfValidators.finishedOn(
        null,
        started: DateTime(2026),
        status: ReadingStatus.reading,
      ),
      isNull,
    );
  });

  test('total pages must be a positive whole number', () {
    expect(ShelfValidators.totalPages('604'), isNull);
    expect(ShelfValidators.totalPages('0'), isNotNull);
    expect(ShelfValidators.totalPages('abc'), isNotNull);
  });
}
