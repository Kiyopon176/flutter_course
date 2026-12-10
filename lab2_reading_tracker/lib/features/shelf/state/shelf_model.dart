import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/state/view_state.dart';
import '../data/shelf_repository.dart';
import '../models/duplicate_entry_exception.dart';
import '../models/shelf_entry.dart';

/// State of the shelf. Takes its repository through the constructor and
/// knows nothing about widgets (R17).
///
/// Writes (save / delete) wait for the server and then show its answer:
/// no optimistic local guess (R23). They throw to the caller, which owns
/// the SnackBar.
class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repository);

  final ShelfRepository _repository;

  ViewState<List<ShelfEntry>> _state = const ViewLoading();
  ViewState<List<ShelfEntry>> get state => _state;

  bool _disposed = false;

  /// Entries in the server's order. Never sorted in place.
  List<ShelfEntry> get entries => switch (_state) {
    ViewLoaded(:final data) => data,
    _ => const [],
  };

  /// The display order: by title. A sorted copy — [entries] keeps the
  /// server's order (task 5 changes only this getter).
  List<ShelfEntry> get byTitle => [...entries]
    ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

  /// For the navigation badge (watched through select).
  int get count => entries.length;

  /// Rule: a book cannot be added twice. Hand-typed books (no workKey) are
  /// never duplicates of each other.
  bool isOnShelf(String workKey) =>
      workKey.isNotEmpty && entries.any((e) => e.workKey == workKey);

  Future<void> load() async {
    _set(const ViewLoading());
    try {
      _set(ViewLoaded(await _repository.getAll()));
    } on ApiException catch (e) {
      _set(ViewFailed(e));
    }
  }

  /// Creates or updates; returns the entry as the server stored it.
  ///
  /// Throws [DuplicateEntryException] before any request if the book is
  /// already on the shelf, and [ApiException] if the server says no.
  Future<ShelfEntry> save(ShelfEntry entry) async {
    if (entry.isNew && isOnShelf(entry.workKey)) {
      throw DuplicateEntryException(entry.title);
    }
    final saved = entry.isNew
        ? await _repository.create(entry)
        : await _repository.update(entry);
    final current = entries;
    _set(
      ViewLoaded([
        for (final e in current) e.id == saved.id ? saved : e,
        if (!current.any((e) => e.id == saved.id)) saved,
      ]),
    );
    return saved;
  }

  /// Removes from the list only after the server confirmed the delete.
  Future<void> delete(String id) async {
    await _repository.delete(id);
    _set(
      ViewLoaded([
        for (final e in entries)
          if (e.id != id) e,
      ]),
    );
  }

  void _set(ViewState<List<ShelfEntry>> state) {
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
