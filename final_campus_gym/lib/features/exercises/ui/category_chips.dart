import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/exercise_category.dart';
import '../state/exercises_model.dart';

/// "All" plus one chip per wger category. The filter is the server's
/// `?category=`: a tap reloads from the API, never filters locally.
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    // select: the chips rebuild only when the categories or the selection
    // change, not on every page the list loads.
    final categories = context.select<ExercisesModel, List<ExerciseCategory>>(
      (m) => m.categories,
    );
    final selected = context.select<ExercisesModel, int?>((m) => m.categoryId);
    // Nine chips at most: a Row in a scroll view builds them all, so every
    // chip exists for tests and screen readers (a ListView would not).
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _chip(context, 'All', null, selected),
          for (final c in categories) _chip(context, c.name, c.id, selected),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, int? id, int? selected) =>
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: id == selected,
          onSelected: (_) => context.read<ExercisesModel>().selectCategory(id),
        ),
      );
}
