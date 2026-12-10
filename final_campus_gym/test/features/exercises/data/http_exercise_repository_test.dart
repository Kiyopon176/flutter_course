import 'dart:convert';
import 'dart:io';

import 'package:campus_gym/core/api/api_client.dart';
import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/features/exercises/data/exercises_cache.dart';
import 'package:campus_gym/features/exercises/data/http_exercise_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../models/exercise_test.dart' show realBenchPress;

void main() {
  late Directory dir;
  late List<Uri> requests;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('gym_cache_');
    requests = [];
  });
  tearDown(() => dir.deleteSync(recursive: true));

  HttpExerciseRepository repo(http.Response Function(http.Request) answer) =>
      HttpExerciseRepository(
        ApiClient(
          MockClient((r) async {
            requests.add(r.url);
            return answer(r);
          }),
          host: 'wger.test',
        ),
        ExercisesCache(dir),
      );

  http.Response page({String? next, int count = 40}) => http.Response(
    jsonEncode({
      'count': count,
      'next': next,
      'previous': null,
      'results': [realBenchPress()],
    }),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  test('paging and the category filter are the API\'s own query', () async {
    final r = repo((_) => page(next: 'https://wger.test/…?offset=21'));
    final result = await r.page(categoryId: 11, offset: 20);

    expect(requests.single.path, '/api/v2/exerciseinfo/');
    expect(requests.single.queryParameters, {
      'limit': '20',
      'offset': '20',
      'category': '11',
    });
    expect(result.total, 40);
    expect(result.nextOffset, 21); // offset + items received
  });

  test('no "next" means no more pages', () async {
    final result = await repo((_) => page()).page();
    expect(result.hasMore, isFalse);
  });

  test('404 on one exercise → NotFoundException', () async {
    final r = repo((_) => http.Response('{"detail":"Not found."}', 404));
    expect(r.byId(9999999), throwsA(isA<NotFoundException>()));
  });

  test('a broken contract → BadResponseException with the field', () async {
    final r = repo(
      (_) => http.Response(
        jsonEncode({'count': '40', 'next': null, 'results': []}),
        200,
      ),
    );
    expect(
      r.page(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('exercises.count'),
        ),
      ),
    );
  });

  test('offline: the first page comes from the cache, flagged', () async {
    var online = true;
    final r = repo((_) {
      if (!online) throw const SocketException('no route');
      return page();
    });
    await r.page(categoryId: 11);
    online = false;

    final cached = await r.page(categoryId: 11);
    expect(cached.fromCache, isTrue);
    expect(cached.items.single.name, 'Bench Press');
    expect(cached.hasMore, isFalse);
  });

  test('offline with no cache, or on page 2: the honest error', () async {
    final r = repo((_) => throw const SocketException('no route'));
    expect(r.page(), throwsA(isA<NoConnectionException>()));
    expect(r.page(offset: 20), throwsA(isA<NoConnectionException>()));
  });
}
