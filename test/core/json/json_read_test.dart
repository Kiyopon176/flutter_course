import 'package:flutter_test/flutter_test.dart';
import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/core/json/json_body.dart';
import 'package:campus_gym/core/json/json_field_exception.dart';
import 'package:campus_gym/core/json/json_read.dart';

void main() {
  test('numbers are read as num: an int works where a double is wanted', () {
    final Json json = {'rating': 4};
    expect(json.decimalOrNull('rating'), 4.0);
  });

  test('a wrong type names the field', () {
    final Json json = {'pages': '604'};
    expect(
      () => json.integer('pages'),
      throwsA(
        isA<JsonFieldException>().having((e) => e.field, 'field', 'pages'),
      ),
    );
  });

  test('errors inside nested objects carry the full path', () {
    final Json json = {
      'links': [
        {'title': 'ok', 'url': 'https://a'},
        {'title': 'bad', 'url': 42},
      ],
    };
    expect(
      () => json.objects('links', (j) => j.string('url')),
      throwsA(
        isA<JsonFieldException>().having(
          (e) => e.field,
          'field',
          'links[1].url',
        ),
      ),
    );
  });

  test('parseObject turns a field error into BadResponseException', () {
    expect(
      () => parseObject({'sets': 'x'}, 'workouts', (j) => j.integer('sets')),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          allOf(contains('workouts'), contains('sets')),
        ),
      ),
    );
  });
}
