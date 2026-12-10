import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/api/api_exception.dart';
import '../models/exercise_page.dart';
import '../state/exercises_model.dart';

/// The last row of the list: a spinner while the next page loads, the
/// error with Retry if it failed, a "Load more" button when the list is too
/// short to scroll, and "all N shown" at the end.
class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({super.key, required this.page});

  final ExercisePage page;

  @override
  Widget build(BuildContext context) {
    final loading = context.select<ExercisesModel, bool>((m) => m.loadingMore);
    final error = context.select<ExercisesModel, ApiException?>(
      (m) => m.moreError,
    );
    void more() => context.read<ExercisesModel>().loadMore();
    final Widget child;
    if (loading) {
      child = const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else if (error != null) {
      child = Column(
        children: [
          Text(apiErrorText(error), textAlign: TextAlign.center),
          TextButton(onPressed: more, child: const Text('Retry')),
        ],
      );
    } else if (page.hasMore) {
      child = TextButton(onPressed: more, child: const Text('Load more'));
    } else {
      child = Text(
        'All ${page.items.length} exercises shown',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    );
  }
}
