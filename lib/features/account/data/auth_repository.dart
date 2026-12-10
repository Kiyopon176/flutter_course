import '../models/account.dart';

/// Signing in and out. Implementations write the token into SecureStore and
/// never return it: screens and models only ever see an [Account] (R9).
abstract interface class AuthRepository {
  /// The account saved by the last sign-in, or null — decides the first
  /// screen after a restart (R28, R29).
  Future<Account?> restore();

  /// Throws ApiException; a wrong password is a ClientErrorException with
  /// the server's message.
  Future<Account> signIn({required String username, required String password});

  /// Deletes the token. Always succeeds locally.
  Future<void> signOut();
}
