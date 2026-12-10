import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/json/json_read.dart';
import '../models/exercise.dart';
import '../models/exercise_page.dart';

/// The last good first page per category, in the documents directory (not
/// the temporary one, which the OS may wipe). The file holds the time it
/// was written, so the banner can say how old it is.
class ExercisesCache {
  ExercisesCache(this._directory);

  final Directory _directory;

  File _file(int? categoryId) =>
      File(p.join(_directory.path, 'exercises_${categoryId ?? 'all'}.json'));

  Future<void> write(
    int? categoryId,
    ExercisePage page, {
    DateTime? now,
  }) async {
    final payload = {
      'savedAt': (now ?? DateTime.now()).toIso8601String(),
      'total': page.total,
      'results': [for (final e in page.items) e.toJson()],
    };
    await _file(categoryId).writeAsString(jsonEncode(payload));
  }

  /// null when there is no cache or it cannot be read: a corrupt cache is
  /// no cache, never a crash.
  Future<ExercisePage?> read(int? categoryId) async {
    final file = _file(categoryId);
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is! Json) return null;
      return ExercisePage(
        items: json.objects('results', Exercise.fromJson),
        total: json.integer('total'),
        savedAt: json.date('savedAt'),
      );
    } on Exception {
      // FormatException, JsonFieldException, FileSystemException: all mean
      // "no usable cache".
      return null;
    }
  }
}
