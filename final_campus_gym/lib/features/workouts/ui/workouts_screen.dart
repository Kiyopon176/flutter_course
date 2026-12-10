import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../state/workouts_model.dart';
import 'workout_tile.dart';

/// My workouts in their four states. Week 14: read-only list; the form,
/// delete and progress come with the next PRs.
class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<WorkoutsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My workouts')),
      body: switch (model.state) {
        ViewLoading() => const LoadingView(),
        ViewFailed(:final error) => ErrorView(
          error: error,
          onRetry: () => context.read<WorkoutsModel>().load(),
        ),
        ViewLoaded(:final data) when data.isEmpty => EmptyView(
          icon: Icons.event_note,
          message: 'No workouts yet. Pick exercises from the catalogue.',
          actionLabel: 'Reload',
          onAction: () => context.read<WorkoutsModel>().load(),
        ),
        ViewLoaded() => RefreshIndicator(
          onRefresh: () => context.read<WorkoutsModel>().load(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              for (final w in model.newestFirst) WorkoutTile(workout: w),
            ],
          ),
        ),
      },
    );
  }
}
