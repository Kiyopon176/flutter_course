import 'dart:convert';
import 'dart:io';

import 'package:campus_gym/core/json/json_field_exception.dart';
import 'package:campus_gym/core/json/json_read.dart';
import 'package:campus_gym/features/exercises/models/exercise.dart';
import 'package:flutter_test/flutter_test.dart';

/// A real wger /exerciseinfo/73/ answer, trimmed (German translation first).
Json realBenchPress() =>
    jsonDecode(File('test/fixtures/exerciseinfo_73.json').readAsStringSync())
        as Json;

void main() {
  test('parses a real wger exercise: English name, nested objects', () {
    final e = Exercise.fromJson(realBenchPress());

    expect(e.id, 73);
    expect(e.name, 'Bench Press'); // not "Bankdrücken LH", which comes first
    expect(e.category.name, 'Chest');
    expect(e.muscles.single.label, 'Chest');
    expect(e.musclesSecondary, hasLength(2));
    expect(e.equipment.map((q) => q.name), ['Barbell', 'Bench']);
    expect(e.imageUrl, endsWith('Bench-press-1.png'));
    expect(e.isBodyweight, isFalse);
  });

  test('the HTML description becomes plain text', () {
    final e = Exercise.fromJson(realBenchPress());
    expect(e.description, startsWith('Lay down on a bench'));
    expect(e.description, isNot(contains('<')));
  });

  test('no English translation → the first one; none at all → "#id"', () {
    final json = realBenchPress();
    final german = (json['translations'] as List).first;
    expect(
      Exercise.fromJson({
        ...json,
        'translations': [german],
      }).name,
      'Bankdrücken LH',
    );
    expect(
      Exercise.fromJson({...json, 'translations': const []}).name,
      'Exercise #73',
    );
  });

  test('no images and no description are null, not a crash', () {
    final e = Exercise.fromJson({
      ...realBenchPress(),
      'images': const [],
      'translations': const [
        {'language': 2, 'name': 'Plank', 'description': ''},
      ],
    });
    expect(e.imageUrl, isNull);
    expect(e.description, isNull);
  });

  test('a wrong type names the nested field', () {
    final json = realBenchPress();
    json['muscles'] = [
      {'id': '4', 'name': 'Pectoralis major'},
    ];
    expect(
      () => Exercise.fromJson(json),
      throwsA(
        isA<JsonFieldException>().having(
          (e) => e.field,
          'field',
          'muscles[0].id',
        ),
      ),
    );
  });

  test('toJson round-trips through fromJson (the cache relies on it)', () {
    final e = Exercise.fromJson(realBenchPress());
    final back = Exercise.fromJson(e.toJson());
    expect(back.name, e.name);
    expect(back.description, e.description);
    expect(back.category, e.category);
    expect(back.muscles, e.muscles);
    expect(back.musclesSecondary, e.musclesSecondary);
    expect(back.equipment, e.equipment);
    expect(back.imageUrl, e.imageUrl);
  });
}
