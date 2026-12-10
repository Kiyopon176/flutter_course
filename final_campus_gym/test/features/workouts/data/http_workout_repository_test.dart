import 'dart:convert';
import 'dart:io';

import 'package:campus_gym/core/api/api_client.dart';
import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/features/workouts/data/http_workout_repository.dart';
import 'package:campus_gym/features/workouts/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../models/workout_test.dart' show mockApiWorkout;

void main() {
  late List<http.Request> sent;

  setUp(() => sent = []);

  HttpWorkoutRepository repo(http.Response Function(http.Request) answer) =>
      HttpWorkoutRepository(
        ApiClient(
          MockClient((r) async {
            sent.add(r);
            return answer(r);
          }),
          host: 'mock.test',
        ),
        path: '/api/v1/workouts',
      );

  http.Response json(Object body, int status) =>
      http.Response(jsonEncode(body), status);

  test(
    'create: POST with JSON, expects 201, returns the server copy',
    () async {
      final r = repo((_) => json(mockApiWorkout(), 201));
      final draft = Workout.fromJson(mockApiWorkout()).copyWith(id: '');
      final saved = await r.create(draft);

      expect(sent.single.method, 'POST');
      expect(sent.single.url.path, '/api/v1/workouts');
      expect(
        sent.single.headers['Content-Type'],
        startsWith('application/json'),
      );
      expect(jsonDecode(sent.single.body), isNot(contains('id')));
      expect(saved.id, '7');
    },
  );

  test('update: PUT to /workouts/{id}', () async {
    final r = repo((_) => json(mockApiWorkout(), 200));
    await r.update(Workout.fromJson(mockApiWorkout()));
    expect(sent.single.method, 'PUT');
    expect(sent.single.url.path, '/api/v1/workouts/7');
  });

  test('delete: 200 is success', () async {
    final r = repo((_) => json(mockApiWorkout(), 200));
    await r.delete('7');
    expect(sent.single.method, 'DELETE');
  });

  test('404 → NotFoundException, 500 → ServerException(500)', () async {
    expect(
      repo((_) => json('Not found', 404)).getById('9'),
      throwsA(isA<NotFoundException>()),
    );
    expect(
      repo((_) => json({}, 500)).getAll(),
      throwsA(isA<ServerException>().having((e) => e.statusCode, 'code', 500)),
    );
  });

  test('SocketException → NoConnectionException', () async {
    final r = repo((_) => throw const SocketException('no route'));
    expect(r.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test('a broken item names its index and field', () async {
    final broken = {...mockApiWorkout(), 'durationMin': 'fifty'};
    final r = repo((_) => json([mockApiWorkout(), broken], 200));
    expect(
      r.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('workouts[1].durationMin'),
        ),
      ),
    );
  });
}
