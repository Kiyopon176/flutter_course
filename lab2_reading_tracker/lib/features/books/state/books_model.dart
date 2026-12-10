import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/state/view_state.dart';
import '../data/book_repository.dart';
import '../models/book_subject.dart';
import '../models/books_page.dart';

/// State of the catalogue list: the current query and subject, and what the
/// last search produced. No BuildContext, no Navigator, no SnackBar (R17).
class BooksModel extends ChangeNotifier {
  BooksModel(this._repository, {BookSubject subject = BookSubject.fiction})
    : _subject = subject;

  final BookRepository _repository;

  ViewState<BooksPage> _state = const ViewLoading();
  ViewState<BooksPage> get state => _state;

  String _query = '';
  String get query => _query;

  BookSubject _subject;
  BookSubject get subject => _subject;

  /// Bumped by every search: an answer for an older search arrives late
  /// (typing "du" then "dune") and is dropped instead of overwriting the
  /// newer one.
  int _generation = 0;
  bool _disposed = false;

  Future<void> load() async {
    final generation = ++_generation;
    _set(const ViewLoading());
    try {
      final page = await _repository.search(query: _query, subject: _subject);
      if (generation == _generation) _set(ViewLoaded(page));
    } on ApiException catch (e) {
      if (generation == _generation) _set(ViewFailed(e));
    }
  }

  /// Pull to refresh: keeps the current list on screen while it reloads.
  Future<void> refresh() async {
    final generation = ++_generation;
    try {
      final page = await _repository.search(query: _query, subject: _subject);
      if (generation == _generation) _set(ViewLoaded(page));
    } on ApiException catch (e) {
      if (generation == _generation) _set(ViewFailed(e));
    }
  }

  Future<void> search(String query) {
    _query = query.trim();
    return load();
  }

  Future<void> selectSubject(BookSubject subject) {
    _subject = subject;
    return load();
  }

  void _set(ViewState<BooksPage> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
