import 'json_field_exception.dart';

typedef Json = Map<String, Object?>;

/// Typed reads for `fromJson` (R14): numbers come in as `num` and are
/// converted, nullable JSON is `T?`, dates go through DateTime.parse, and
/// there is no `!` and no bare `as` anywhere — a wrong type becomes a
/// [JsonFieldException] that names the field.
extension JsonRead on Json {
  T _req<T extends Object>(String key, String expected) {
    final value = this[key];
    if (value is T) return value;
    throw JsonFieldException(key, expected, value);
  }

  T? _opt<T extends Object>(String key, String expected) {
    final value = this[key];
    if (value == null) return null;
    if (value is T) return value;
    throw JsonFieldException(key, expected, value);
  }

  String string(String key) => _req<String>(key, 'String');
  String? stringOrNull(String key) => _opt<String>(key, 'String');

  int integer(String key) => _req<num>(key, 'num').toInt();
  int? integerOrNull(String key) => _opt<num>(key, 'num')?.toInt();

  double? decimalOrNull(String key) => _opt<num>(key, 'num')?.toDouble();

  bool boolean(String key) => _req<bool>(key, 'bool');

  DateTime date(String key) {
    final raw = string(key);
    try {
      return DateTime.parse(raw);
    } on FormatException {
      throw JsonFieldException(key, 'ISO-8601 date', raw);
    }
  }

  DateTime? dateOrNull(String key) => this[key] == null ? null : date(key);

  List<String> strings(String key) {
    final list = _opt<List<Object?>>(key, 'List') ?? const [];
    return [
      for (final (i, item) in list.indexed)
        if (item is String)
          item
        else
          throw JsonFieldException('$key[$i]', 'String', item),
    ];
  }

  List<int> integers(String key) {
    final list = _opt<List<Object?>>(key, 'List') ?? const [];
    return [
      for (final (i, item) in list.indexed)
        if (item is num)
          item.toInt()
        else
          throw JsonFieldException('$key[$i]', 'num', item),
    ];
  }

  /// A nested object parsed by its own `fromJson`; errors inside it get the
  /// parent's name in front.
  T object<T>(String key, T Function(Json) parse) {
    final json = _req<Json>(key, 'object');
    try {
      return parse(json);
    } on JsonFieldException catch (e) {
      throw e.under(key);
    }
  }

  List<T> objects<T>(String key, T Function(Json) parse) {
    final list = _opt<List<Object?>>(key, 'List') ?? const [];
    return [
      for (final (i, item) in list.indexed)
        if (item is Json)
          _parseAt(item, '$key[$i]', parse)
        else
          throw JsonFieldException('$key[$i]', 'object', item),
    ];
  }
}

T _parseAt<T>(Json json, String path, T Function(Json) parse) {
  try {
    return parse(json);
  } on JsonFieldException catch (e) {
    throw e.under(path);
  }
}
