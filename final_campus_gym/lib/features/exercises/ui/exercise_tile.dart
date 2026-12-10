import 'package:flutter/material.dart';

import '../models/exercise.dart';
import 'exercise_image.dart';

/// One row of the phone list.
class ExerciseTile extends StatelessWidget {
  const ExerciseTile({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ExerciseImage(url: exercise.imageUrl, size: 48),
      ),
      title: Text(exercise.name),
      subtitle: Text(
        [
          exercise.category.name,
          if (exercise.musclesLabel.isNotEmpty) exercise.musclesLabel,
        ].join(' — '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: exercise.isBodyweight
          ? const Tooltip(
              message: 'Bodyweight',
              child: Icon(Icons.accessibility_new),
            )
          : null,
    );
  }
}
