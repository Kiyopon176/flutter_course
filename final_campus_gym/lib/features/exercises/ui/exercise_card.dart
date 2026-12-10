import 'package:flutter/material.dart';

import '../models/exercise.dart';
import 'exercise_image.dart';

/// One cell of the tablet grid.
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ExerciseImage(url: exercise.imageUrl, size: 120)),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(exercise.category.name, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
