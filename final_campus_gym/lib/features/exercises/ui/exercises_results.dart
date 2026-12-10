import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/widgets/stale_banner.dart';
import '../models/exercise_page.dart';
import '../state/exercises_model.dart';
import 'exercise_card.dart';
import 'exercise_tile.dart';
import 'load_more_footer.dart';

/// The data state: a list on phones, a grid from 600 px (F6), pull to
/// refresh, infinite scroll (F4), and the stale banner only for the cache.
class ExercisesResults extends StatelessWidget {
  const ExercisesResults({super.key});

  static const gridBreakpoint = 600.0;

  /// Start the next page this far before the end, so it is usually there
  /// before the user reaches it.
  static const prefetchExtent = 400.0;

  bool _onScroll(BuildContext context, ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical &&
        n.metrics.extentAfter < prefetchExtent) {
      context.read<ExercisesModel>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.select<ExercisesModel, ViewState<ExercisePage>>(
      (m) => m.state,
    );
    if (state is! ViewLoaded<ExercisePage>) return const SizedBox.shrink();
    final page = state.data;
    final savedAt = page.savedAt;
    return Column(
      children: [
        if (savedAt != null) StaleBanner(savedAt: savedAt),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<ExercisesModel>().refresh(),
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) => _onScroll(context, n),
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    constraints.maxWidth >= gridBreakpoint
                    ? _grid(page, constraints.maxWidth)
                    : _list(page),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _list(ExercisePage page) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    itemCount: page.items.length + 1,
    separatorBuilder: (_, _) => const Divider(height: 1),
    itemBuilder: (context, i) => i == page.items.length
        ? LoadMoreFooter(page: page)
        : ExerciseTile(exercise: page.items[i]),
  );

  Widget _grid(ExercisePage page, double width) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.all(12),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: (width / 240).floor().clamp(2, 6),
            childAspectRatio: 0.9,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: page.items.length,
          itemBuilder: (context, i) => ExerciseCard(exercise: page.items[i]),
        ),
      ),
      SliverToBoxAdapter(child: LoadMoreFooter(page: page)),
    ],
  );
}
