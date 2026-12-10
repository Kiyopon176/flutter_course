import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/json/json_field_exception.dart';
import 'package:reading_tracker/features/account/models/account.dart';

/// dummyjson /auth/login answer, tokens removed.
final Map<String, Object?> loginJson = {
  'id': 1,
  'username': 'emilys',
  'email': 'emily.johnson@x.dummyjson.com',
  'firstName': 'Emily',
  'lastName': 'Johnson',
  'gender': 'female',
  'image': 'https://dummyjson.com/icon/emilys/128',
};

void main() {
  test('fromJson reads the login answer', () {
    final account = Account.fromJson(loginJson);
    expect(account.displayName, 'Emily Johnson');
  });

  test('a wrong type names the field', () {
    expect(
      () => Account.fromJson({...loginJson, 'id': '1'}),
      throwsA(isA<JsonFieldException>().having((e) => e.field, 'field', 'id')),
    );
  });

  test('round-trips through toJson', () {
    final account = Account.fromJson(loginJson);
    expect(Account.fromJson(account.toJson()).toJson(), account.toJson());
  });
}
