import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/json/json_read.dart';
import '../models/book.dart';
import '../models/books_page.dart';

/// The last good search result, on disk in the documents directory (R30) —
/// not the temporary one, which the OS may wipe (R32).
///
/// The file holds the time it was written, so the banner can say how old
/// the list is.
class BooksCache {
  BooksCache(this._directory);

  final Directory _directory;

  File get _file => File(p.join(_directory.path, 'books_cache.json'));

  Future<void> write(List<Book> books, {DateTime? now}) async {
    final payload = {
      'savedAt': (now ?? DateTime.now()).toIso8601String(),
      'docs': [for (final book in books) book.toJson()],
    };
    await _file.writeAsString(jsonEncode(payload));
  }

  /// null when there is no cache or it cannot be read: a corrupt cache is
  /// treated as no cache, never as a crash.
  Future<BooksPage?> read() async {
    if (!await _file.exists()) return null;
    try {
      final json = jsonDecode(await _file.readAsString());
      if (json is! Json) return null;
      return BooksPage(
        items: json.objects('docs', Book.fromJson),
        savedAt: json.date('savedAt'),
      );
    } on Exception {
      // FormatException (not JSON), JsonFieldException (old shape),
      // FileSystemException (unreadable): all mean "no usable cache".
      return null;
    }
  }
}
