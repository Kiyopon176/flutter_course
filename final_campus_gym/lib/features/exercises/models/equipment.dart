import '../../../core/json/json_read.dart';

/// What an exercise needs ("Barbell", "none (bodyweight exercise)").
class Equipment {
  const Equipment({required this.id, required this.name});

  /// wger's id for "none (bodyweight exercise)".
  static const bodyweightId = 7;

  final int id;
  final String name;

  bool get isBodyweight => id == bodyweightId;

  factory Equipment.fromJson(Json json) =>
      Equipment(id: json.integer('id'), name: json.string('name'));

  Json toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is Equipment && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
