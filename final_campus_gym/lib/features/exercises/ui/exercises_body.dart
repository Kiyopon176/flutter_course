import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../models/exercise_page.dart';
import '../state/exercises_model.dart';
import 'exercises_results.dart';

/// The four states of the catalogue through the shared view widgets.
class ExercisesBody extends StatelessWidget {
  const ExercisesBody({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select<ExercisesModel, ViewState<ExercisePage>>(
      (m) => m.state,
    );
    return switch (state) {
      ViewLoading() => const LoadingView(),
      ViewFailed(:final error) => ErrorView(
        error: error,
        onRetry: () => context.read<ExercisesModel>().load(),
      ),
      ViewLoaded(:final data) when data.items.isEmpty => EmptyView(
        icon: Icons.fitness_center,
        message: 'No exercises in this category yet.',
        actionLabel: 'Show all categories',
        onAction: () => context.read<ExercisesModel>().selectCategory(null),
      ),
      ViewLoaded() => const ExercisesResults(),
    };
  }
}
