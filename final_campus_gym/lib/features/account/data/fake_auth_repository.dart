import 'dart:convert';

import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import '../models/account.dart';
import 'auth_repository.dart';
import 'session_reader.dart';

/// Offline sign-in with the same demo credentials as dummyjson
/// (`emilys` / `emilyspass`); anything else is "Invalid credentials".
/// Still writes a token to secure storage, so restart behaves the same.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(
    this._store, {
    this.delay = const Duration(milliseconds: 400),
  });

  final SecureStore _store;
  final Duration delay;

  /// Set to make sign-in throw it; set back to null to recover.
  ApiException? failWith;

  static const demoAccount = Account(
    id: 1,
    username: 'emilys',
    firstName: 'Emily',
    lastName: 'Johnson',
    email: 'emily.johnson@x.dummyjson.com',
  );

  @override
  Future<Account?> restore() => readSavedAccount(_store);

  @override
  Future<Account> signIn({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
    if (username != 'emilys' || password != 'emilyspass') {
      throw const ClientErrorException(400, 'Invalid credentials');
    }
    await _store.writeSession(
      token: 'fake-token',
      accountJson: jsonEncode(demoAccount.toJson()),
    );
    return demoAccount;
  }

  @override
  Future<void> signOut() => _store.clear();
}
