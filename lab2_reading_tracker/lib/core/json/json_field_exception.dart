/// A JSON field was missing or had the wrong type.
///
/// Thrown by the [JsonRead] helpers inside `fromJson`; the repository turns
/// it into a BadResponseException naming the resource and the field (R15).
/// Models therefore never depend on core/api.
class JsonFieldException implements Exception {
  const JsonFieldException(this.field, this.expected, this.actual);

  /// Dotted path, e.g. `links[0].url`.
  final String field;
  final String expected;
  final Object? actual;

  /// The same error one level deeper: `url` → `links[0].url`.
  JsonFieldException under(String parent) =>
      JsonFieldException('$parent.$field', expected, actual);

  String get message =>
      '$field: expected $expected, got ${actual?.runtimeType ?? 'null'}';

  @override
  String toString() => 'JsonFieldException($message)';
}
