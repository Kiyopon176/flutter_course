import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/data/http_auth_repository.dart';

import '../models/account_test.dart' show loginJson;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('sign-in stores the token; restore() finds the account', () async {
    final store = SecureStore();
    final repo = HttpAuthRepository(
      ApiClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode({...loginJson, 'accessToken': 'jwt.abc'}),
            200,
          ),
        ),
        host: 'dummyjson.com',
      ),
      store,
    );
    final account = await repo.signIn(username: 'emilys', password: 'pw');
    expect(account.username, 'emilys');
    expect(await store.readToken(), 'jwt.abc');
    expect((await repo.restore())?.username, 'emilys');

    await repo.signOut();
    expect(await store.readToken(), isNull);
    expect(await repo.restore(), isNull);
  });

  test('wrong password → ClientErrorException with the server text', () {
    final repo = HttpAuthRepository(
      ApiClient(
        MockClient(
          (_) async => http.Response('{"message":"Invalid credentials"}', 400),
        ),
        host: 'dummyjson.com',
      ),
      SecureStore(),
    );
    expect(
      repo.signIn(username: 'emilys', password: 'nope'),
      throwsA(
        isA<ClientErrorException>().having(
          (e) => e.message,
          'message',
          'Invalid credentials',
        ),
      ),
    );
  });
}
