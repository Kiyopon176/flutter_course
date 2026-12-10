import '../../../core/json/json_read.dart';

/// Who is signed in. Parsed from dummyjson's /auth/login answer; holds no
/// token — that one goes straight to secure storage.
class Account {
  const Account({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.email,
    this.image,
  });

  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String? email;
  final String? image;

  String get displayName => '$firstName $lastName'.trim();

  factory Account.fromJson(Json json) => Account(
    id: json.integer('id'),
    username: json.string('username'),
    firstName: json.string('firstName'),
    lastName: json.string('lastName'),
    email: json.stringOrNull('email'),
    image: json.stringOrNull('image'),
  );

  Json toJson() => {
    'id': id,
    'username': username,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'image': image,
  };

  Account copyWith({String? firstName, String? lastName, String? email}) =>
      Account(
        id: id,
        username: username,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        email: email ?? this.email,
        image: image,
      );
}
