import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/state/view_state.dart';
import '../data/book_repository.dart';
import '../models/book_details.dart';

/// State of one detail screen. Created with the route and disposed with it.
///
/// R12: if the user pops while the request is in flight, the answer arrives
/// after dispose(). It is ignored instead of calling notifyListeners() on a
/// disposed notifier, so the console stays clean.
class BookDetailsModel extends ChangeNotifier {
  BookDetailsModel(this._repository, this.workKey);

  final BookRepository _repository;
  final String workKey;

  ViewState<BookDetails> _state = const ViewLoading();
  ViewState<BookDetails> get state => _state;

  bool _disposed = false;

  Future<void> load() async {
    _set(const ViewLoading());
    try {
      _set(ViewLoaded(await _repository.details(workKey)));
    } on ApiException catch (e) {
      _set(ViewFailed(e));
    }
  }

  void _set(ViewState<BookDetails> state) {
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
