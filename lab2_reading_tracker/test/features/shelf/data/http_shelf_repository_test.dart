import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/data/http_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/models/shelf_entry.dart';

import '../models/shelf_entry_test.dart' show entryJson;

HttpShelfRepository _repo(MockClientHandler handler) => HttpShelfRepository(
  ApiClient(MockClient(handler), host: 'x.mockapi.io'),
  path: '/api/v1/shelf',
);

void main() {
  test('getAll: GET the collection', () async {
    late http.Request sent;
    final repo = _repo((r) async {
      sent = r;
      return http.Response(jsonEncode([entryJson]), 200);
    });
    final all = await repo.getAll();
    expect(sent.method, 'GET');
    expect(sent.url.path, '/api/v1/shelf');
    expect(all.single.title, 'Dune');
  });

  test('create: POST JSON, expects 201, returns the server copy', () async {
    late http.Request sent;
    final repo = _repo((r) async {
      sent = r;
      return http.Response(jsonEncode({...entryJson, 'id': '42'}), 201);
    });
    final draft = ShelfEntry.fromJson(entryJson).copyWith(id: '');
    final saved = await repo.create(draft);
    expect(sent.method, 'POST');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), isNot(contains('id')));
    expect(saved.id, '42');
  });

  test('update: PUT to /shelf/:id', () async {
    late http.Request sent;
    final repo = _repo((r) async {
      sent = r;
      return http.Response(jsonEncode(entryJson), 200);
    });
    await repo.update(ShelfEntry.fromJson(entryJson));
    expect(sent.method, 'PUT');
    expect(sent.url.path, '/api/v1/shelf/7');
  });

  test('delete: DELETE /shelf/:id, 200 or 204 are both fine', () async {
    for (final status in [200, 204]) {
      final repo = _repo((r) async {
        expect(r.method, 'DELETE');
        return http.Response(status == 200 ? '{}' : '', status);
      });
      await expectLater(repo.delete('7'), completes);
    }
  });

  test('getById of a missing entry → NotFoundException', () {
    final repo = _repo((_) async => http.Response('"Not found"', 404));
    expect(repo.getById('999'), throwsA(isA<NotFoundException>()));
  });

  test('a broken field → BadResponseException naming shelf and field', () {
    final repo = _repo(
      (_) async => http.Response(
        jsonEncode([
          {...entryJson, 'startedOn': 'yesterday'},
        ]),
        200,
      ),
    );
    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('shelf[0]'), contains('startedOn')),
        ),
      ),
    );
  });
}
