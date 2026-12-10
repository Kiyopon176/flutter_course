import 'dart:convert';

import '../../../core/json/json_read.dart';
import '../../../core/storage/secure_store.dart';
import '../models/account.dart';

/// Shared by both auth repositories: the saved account, if a token is there
/// too. A broken saved value counts as signed out, never as a crash.
Future<Account?> readSavedAccount(SecureStore store) async {
  if (await store.readToken() == null) return null;
  final raw = await store.readAccount();
  if (raw == null) return null;
  try {
    final json = jsonDecode(raw);
    return json is Json ? Account.fromJson(json) : null;
  } on Exception {
    return null;
  }
}
