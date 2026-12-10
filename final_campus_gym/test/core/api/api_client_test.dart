import 'dart:async';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:campus_gym/core/api/api_client.dart';
import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/core/storage/secure_store.dart';

ApiClient _client(
  MockClientHandler handler, {
  SecureStore? store,
  Duration timeout = const Duration(seconds: 10),
}) => ApiClient(
  MockClient(handler),
  host: 'api.test',
  store: store,
  timeout: timeout,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ApiClient maps the wire to ApiException', () {
    test('200 decodes JSON', () async {
      final api = _client((_) async => http.Response('{"ok": true}', 200));
      expect(await api.get('/x'), {'ok': true});
    });

    test('404 → NotFoundException', () {
      final api = _client((_) async => http.Response('{}', 404));
      expect(api.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException with the status', () {
      final api = _client((_) async => http.Response('oops', 500));
      expect(
        api.get('/x'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'code', 500),
        ),
      );
    });

    test('401 → UnauthorizedException', () {
      final api = _client((_) async => http.Response('{}', 401));
      expect(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    });

    test('400 keeps the server message', () {
      final api = _client(
        (_) async => http.Response('{"message":"Invalid credentials"}', 400),
      );
      expect(
        api.post('/login', {}, expect: {200}),
        throwsA(
          isA<ClientErrorException>().having(
            (e) => e.message,
            'message',
            'Invalid credentials',
          ),
        ),
      );
    });

    test('SocketException → NoConnectionException', () {
      final api = _client((_) => throw const SocketException('down'));
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a server that never answers → NoConnectionException', () {
      final never = Completer<http.Response>(); // never completed
      final api = _client(
        (_) => never.future,
        timeout: const Duration(milliseconds: 50),
      );
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a body that is not JSON → BadResponseException', () {
      final api = _client((_) async => http.Response('<html>', 200));
      expect(api.get('/x'), throwsA(isA<BadResponseException>()));
    });

    test('POST expecting 201 but getting 200 → BadResponseException', () {
      final api = _client((_) async => http.Response('{}', 200));
      expect(api.post('/x', {}), throwsA(isA<BadResponseException>()));
    });

    test('DELETE accepts 204 with an empty body', () async {
      final api = _client((_) async => http.Response('', 204));
      await expectLater(api.delete('/x/1'), completes);
    });
  });

  group('scheme', () {
    test('https by default', () async {
      Uri? sent;
      final api = _client((r) async {
        sent = r.url;
        return http.Response('[]', 200);
      });
      await api.get('/workouts');
      expect(sent?.scheme, 'https');
    });

    test('secure: false talks plain http to a local mock, port kept', () async {
      Uri? sent;
      final api = ApiClient(
        MockClient((r) async {
          sent = r.url;
          return http.Response('[]', 200);
        }),
        host: '10.0.2.2:3000',
        secure: false,
      );
      await api.get('/workouts');
      expect(sent.toString(), 'http://10.0.2.2:3000/workouts');
    });
  });

  group('Authorization header', () {
    test('is added from SecureStore when a token is stored', () async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 'abc'});
      http.BaseRequest? sent;
      final api = _client((request) async {
        sent = request;
        return http.Response('[]', 200);
      }, store: SecureStore());
      await api.get('/workouts');
      expect(sent?.headers['Authorization'], 'Bearer abc');
    });

    test('is never sent by a client without a store', () async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 'abc'});
      http.BaseRequest? sent;
      final api = _client((request) async {
        sent = request;
        return http.Response('[]', 200);
      });
      await api.get('/search.json');
      expect(sent?.headers.containsKey('Authorization'), isFalse);
    });

    test('POST sends JSON with Content-Type', () async {
      http.Request? sent;
      final api = _client((request) async {
        sent = request;
        return http.Response('{"id":"1"}', 201);
      });
      await api.post('/workouts', {'title': 'Push day'});
      expect(sent?.method, 'POST');
      expect(sent?.headers['Content-Type'], startsWith('application/json'));
      expect(sent?.body, '{"title":"Push day"}');
      expect(sent?.url.toString(), 'https://api.test/workouts');
    });
  });
}
