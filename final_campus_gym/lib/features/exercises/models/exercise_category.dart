import '../../../core/json/json_read.dart';

/// A wger exercise category ("Chest", "Legs"). Also the filter chips.
class ExerciseCategory {
  const ExerciseCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory ExerciseCategory.fromJson(Json json) =>
      ExerciseCategory(id: json.integer('id'), name: json.string('name'));

  Json toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is ExerciseCategory && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
