import '../../../core/json/json_read.dart';

/// A muscle as wger names it: Latin [name] and an optional plain-English
/// [nameEn] ("Pectoralis major" / "Chest").
class Muscle {
  const Muscle({
    required this.id,
    required this.name,
    this.nameEn,
    this.isFront = true,
  });

  final int id;
  final String name;
  final String? nameEn;
  final bool isFront;

  /// What the screen shows: the English name when wger has one.
  String get label => switch (nameEn) {
    final String en when en.isNotEmpty => en,
    _ => name,
  };

  factory Muscle.fromJson(Json json) => Muscle(
    id: json.integer('id'),
    name: json.string('name'),
    nameEn: json.stringOrNull('name_en'),
    isFront: json['is_front'] == null ? true : json.boolean('is_front'),
  );

  Json toJson() => {
    'id': id,
    'name': name,
    'name_en': nameEn,
    'is_front': isFront,
  };

  @override
  bool operator ==(Object other) =>
      other is Muscle &&
      other.id == id &&
      other.name == name &&
      other.nameEn == nameEn &&
      other.isFront == isFront;

  @override
  int get hashCode => Object.hash(id, name, nameEn, isFront);
}
