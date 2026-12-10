import 'exercise.dart';

/// Everything loaded so far for one category: the exercises, where the next
/// page starts, and whether the list came from the offline cache.
class ExercisePage {
  const ExercisePage({
    required this.items,
    required this.total,
    this.nextOffset,
    this.savedAt,
  });

  final List<Exercise> items;

  /// wger's `count`: how many exist on the server for this filter.
  final int total;

  /// Where the next page starts; null when the server said there is no
  /// `next` (or the page is the cached one, which is never extended).
  final int? nextOffset;

  /// Set only when the page is the cached one; the stale banner shows then.
  final DateTime? savedAt;

  bool get hasMore => nextOffset != null;
  bool get fromCache => savedAt != null;

  /// This page followed by [next], keeping [next]'s paging cursor. A new
  /// list: neither page is mutated.
  ExercisePage append(ExercisePage next) => ExercisePage(
    items: [...items, ...next.items],
    total: next.total,
    nextOffset: next.nextOffset,
  );
}
