import '../../../core/json/json_read.dart';
import 'exercise_category.dart';
import 'equipment.dart';
import 'html_text.dart';
import 'muscle.dart';

/// One exercise from wger's `/exerciseinfo/`. Name and description live in
/// the nested `translations[]`; the model picks English and turns the HTML
/// description into plain text, so screens never see wger's shape.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    this.description,
    this.muscles = const [],
    this.musclesSecondary = const [],
    this.equipment = const [],
    this.imageUrl,
  });

  /// wger's language id for English.
  static const english = 2;

  final int id;
  final String name;
  final ExerciseCategory category;

  /// Plain text; null when wger has none.
  final String? description;
  final List<Muscle> muscles;
  final List<Muscle> musclesSecondary;
  final List<Equipment> equipment;

  /// The main image; many exercises have none.
  final String? imageUrl;

  bool get isBodyweight =>
      equipment.isEmpty || equipment.every((e) => e.isBodyweight);

  /// "Chest · Triceps" for a list subtitle.
  String get musclesLabel => muscles.map((m) => m.label).join(' · ');

  factory Exercise.fromJson(Json json) {
    final id = json.integer('id');
    final translations = json.objects('translations', _Translation.fromJson);
    final translation =
        translations.where((t) => t.language == english).firstOrNull ??
        translations.firstOrNull;
    final images = json.objects('images', _Image.fromJson);
    final image =
        images.where((i) => i.isMain).firstOrNull ?? images.firstOrNull;
    final description = switch (translation?.description) {
      final String html => htmlToText(html),
      null => '',
    };
    return Exercise(
      id: id,
      name: translation?.name ?? 'Exercise #$id',
      category: json.object('category', ExerciseCategory.fromJson),
      description: description.isEmpty ? null : description,
      muscles: json.objects('muscles', Muscle.fromJson),
      musclesSecondary: json.objects('muscles_secondary', Muscle.fromJson),
      equipment: json.objects('equipment', Equipment.fromJson),
      imageUrl: image?.url,
    );
  }

  /// wger's own shape, so the cache file is read back by [Exercise.fromJson].
  Json toJson() => {
    'id': id,
    'category': category.toJson(),
    'muscles': [for (final m in muscles) m.toJson()],
    'muscles_secondary': [for (final m in musclesSecondary) m.toJson()],
    'equipment': [for (final e in equipment) e.toJson()],
    'images': [
      if (imageUrl case final String url) {'image': url, 'is_main': true},
    ],
    'translations': [
      {'language': english, 'name': name, 'description': description},
    ],
  };

  Exercise copyWith({String? name, String? description}) => Exercise(
    id: id,
    name: name ?? this.name,
    category: category,
    description: description ?? this.description,
    muscles: muscles,
    musclesSecondary: musclesSecondary,
    equipment: equipment,
    imageUrl: imageUrl,
  );
}

/// Private nested shapes: only [Exercise] reads them.
class _Translation {
  const _Translation(this.language, this.name, this.description);

  final int language;
  final String name;
  final String? description;

  factory _Translation.fromJson(Json json) => _Translation(
    json.integer('language'),
    json.string('name'),
    json.stringOrNull('description'),
  );
}

class _Image {
  const _Image(this.url, this.isMain);

  final String url;
  final bool isMain;

  factory _Image.fromJson(Json json) => _Image(
    json.string('image'),
    json['is_main'] == null ? false : json.boolean('is_main'),
  );
}
