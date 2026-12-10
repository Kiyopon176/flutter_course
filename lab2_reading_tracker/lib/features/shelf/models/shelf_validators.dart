import 'reading_status.dart';

/// The form's rules as plain functions: the form calls them, the tests call
/// them, and the two can never disagree. null = valid.
abstract final class ShelfValidators {
  static String? required(String? value, String what) =>
      (value == null || value.trim().isEmpty) ? 'Enter the $what' : null;

  static String? totalPages(String? value) {
    final pages = int.tryParse(value?.trim() ?? '');
    if (pages == null) return 'Enter a whole number';
    if (pages <= 0) return 'A book has at least one page';
    if (pages > 20000) return 'That is a lot of pages — check the number';
    return null;
  }

  /// Depends on another field: pages read cannot exceed the total.
  static String? pagesRead(String? value, {required String? totalPages}) {
    final read = int.tryParse(value?.trim() ?? '');
    if (read == null) return 'Enter a whole number';
    if (read < 0) return 'Cannot be negative';
    final total = int.tryParse(totalPages?.trim() ?? '');
    if (total != null && read > total) return 'More than the $total pages';
    return null;
  }

  /// Depends on two other fields: a finished book needs a finish date, and
  /// it cannot be before the start date. The error shows under this field.
  static String? finishedOn(
    DateTime? finished, {
    required DateTime? started,
    required ReadingStatus status,
  }) {
    if (finished == null) {
      return status == ReadingStatus.finished
          ? 'When did you finish it?'
          : null;
    }
    if (started != null && finished.isBefore(started)) {
      return 'Cannot be before the start date';
    }
    return null;
  }
}
