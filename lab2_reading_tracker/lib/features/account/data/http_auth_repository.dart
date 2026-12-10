import 'dart:convert';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json/json_body.dart';
import '../../../core/storage/secure_store.dart';
import '../models/account.dart';
import 'auth_repository.dart';
import 'session_reader.dart';

/// Real sign-in against dummyjson.com: POST /auth/login → 200 with a JWT in
/// `accessToken`. Try `emilys` / `emilyspass`.
///
/// The only class that touches the token as a value: it moves it from the
/// response straight into [SecureStore]. ApiClient is the only reader.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  @override
  Future<Account?> restore() => readSavedAccount(_store);

  @override
  Future<Account> signIn({
    required String username,
    required String password,
  }) async {
    final body = await _api.post(
      '/auth/login',
      {'username': username, 'password': password, 'expiresInMins': 60},
      expect: const {200},
    );
    final token = switch (body) {
      {'accessToken': final String token} => token,
      _ => throw const BadResponseException('login: no accessToken'),
    };
    final account = parseObject(body, 'login', Account.fromJson);
    await _store.writeSession(
      token: token,
      accountJson: jsonEncode(account.toJson()),
    );
    return account;
  }

  @override
  Future<void> signOut() => _store.clear();
}
