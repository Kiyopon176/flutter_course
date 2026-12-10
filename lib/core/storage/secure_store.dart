import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keychain / Keystore wrapper. The token lives here and only here (R29):
/// never in SharedPreferences, never in a model, never in a log.
///
/// Readers: [ApiClient] (to add the Authorization header).
/// Writers: the auth repository (after sign-in) and sign-out.
class SecureStore {
  SecureStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';
  static const _accountKey = 'auth_account';

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  /// The signed-in account as JSON (no secrets in it), for the profile.
  Future<String?> readAccount() => _storage.read(key: _accountKey);

  Future<void> writeSession({
    required String token,
    required String accountJson,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _accountKey, value: accountJson);
  }

  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _accountKey);
  }
}
