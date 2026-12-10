import '../api/api_exception.dart';
import 'json_field_exception.dart';
import 'json_read.dart';

/// The bridge between decoded bodies and models, used by repositories only:
/// a body of the wrong shape or a [JsonFieldException] from `fromJson`
/// becomes a [BadResponseException] with the resource and field (R15).
T parseObject<T>(Object? body, String resource, T Function(Json) parse) {
  if (body is! Json) {
    throw BadResponseException('$resource: expected an object');
  }
  try {
    return parse(body);
  } on JsonFieldException catch (e) {
    throw BadResponseException('$resource.${e.message}');
  }
}

List<T> parseList<T>(Object? body, String resource, T Function(Json) parse) {
  if (body is! List<Object?>) {
    throw BadResponseException('$resource: expected a list');
  }
  return [
    for (final (i, item) in body.indexed)
      parseObject(item, '$resource[$i]', parse),
  ];
}
