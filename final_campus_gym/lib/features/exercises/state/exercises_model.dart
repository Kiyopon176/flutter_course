import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/state/view_state.dart';
import '../data/exercise_repository.dart';
import '../models/exercise_category.dart';
import '../models/exercise_page.dart';

/// The catalogue list: the selected category, the pages loaded so far, and
/// the state of "load more". No BuildContext, no Navigator, no SnackBar.
class ExercisesModel extends ChangeNotifier {
  ExercisesModel(this._repository, {int? categoryId})
    : _categoryId = categoryId;

  final ExerciseRepository _repository;

  ViewState<ExercisePage> _state = const ViewLoading();
  ViewState<ExercisePage> get state => _state;

  int? _categoryId;

  /// null = all categories.
  int? get categoryId => _categoryId;

  List<ExerciseCategory> _categories = const [];

  /// The chips. Empty until loaded, and stays empty if that failed: the
  /// list still works with "All".
  List<ExerciseCategory> get categories => _categories;

  bool _loadingMore = false;
  bool get loadingMore => _loadingMore;

  ApiException? _moreError;

  /// Why the last "load more" failed; the list stays, a Retry row shows.
  ApiException? get moreError => _moreError;

  /// Bumped by every new first-page load: a late answer for an older
  /// category is dropped instead of overwriting the newer one.
  int _generation = 0;
  bool _disposed = false;

  Future<void> load() async {
    final generation = ++_generation;
    _loadingMore = false;
    _moreError = null;
    _set(const ViewLoading());
    if (_categories.isEmpty) await _loadCategories();
    await _fetchFirst(generation);
  }

  /// Pull to refresh: the current list stays on screen while it reloads.
  Future<void> refresh() => _fetchFirst(++_generation);

  Future<void> selectCategory(int? categoryId) {
    _categoryId = categoryId;
    return load();
  }

  /// Infinite scroll. Ignored while a page is in flight, when there is no
  /// next page, or when the list is not loaded — so a fast scroll sends
  /// one request, not five.
  Future<void> loadMore() async {
    final current = _state;
    if (current is! ViewLoaded<ExercisePage>) return;
    final next = current.data.nextOffset;
    if (_loadingMore || next == null) return;
    final generation = _generation;
    _loadingMore = true;
    _moreError = null;
    _notify();
    try {
      final more = await _repository.page(
        categoryId: _categoryId,
        offset: next,
      );
      if (generation == _generation) {
        _state = ViewLoaded(current.data.append(more));
      }
    } on ApiException catch (e) {
      if (generation == _generation) _moreError = e;
    } finally {
      if (generation == _generation) _loadingMore = false;
      _notify();
    }
  }

  Future<void> _fetchFirst(int generation) async {
    try {
      final page = await _repository.page(categoryId: _categoryId);
      if (generation == _generation) _set(ViewLoaded(page));
    } on ApiException catch (e) {
      if (generation == _generation) _set(ViewFailed(e));
    }
  }

  Future<void> _loadCategories() async {
    try {
      _categories = await _repository.categories();
    } on ApiException {
      // Chips are optional: the list below reports the real error.
      _categories = const [];
    }
  }

  void _set(ViewState<ExercisePage> state) {
    _state = state;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
