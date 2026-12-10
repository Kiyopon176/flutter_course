import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';
import '../models/account.dart';

/// Who is signed in, and the state of a sign-in attempt.
class AuthModel extends ChangeNotifier {
  AuthModel(this._repository, {Account? account}) : _account = account;

  final AuthRepository _repository;

  Account? _account;
  Account? get account => _account;
  bool get isSignedIn => _account != null;

  bool _busy = false;

  /// True while sign-in is in flight: the button is disabled (R26).
  bool get busy => _busy;

  ApiException? _error;

  /// The last sign-in failure, shown under the form; cleared on retry.
  ApiException? get error => _error;

  /// true on success. A second call while one is in flight is ignored, so a
  /// double tap sends one request.
  Future<bool> signIn(String username, String password) async {
    if (_busy) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _account = await _repository.signIn(
        username: username.trim(),
        password: password,
      );
      return true;
    } on ApiException catch (e) {
      _error = e;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _account = null;
    notifyListeners();
  }
}
