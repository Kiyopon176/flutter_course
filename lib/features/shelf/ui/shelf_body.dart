import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../state/shelf_model.dart';
import 'open_shelf_form.dart';
import 'shelf_screen.dart';
import 'shelf_tile.dart';

/// The four states of the shelf, through the same shared view widgets as
/// the catalogue (R21).
class ShelfBody extends StatelessWidget {
  const ShelfBody({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShelfModel>();
    final sorted = model.byTitle; // one sorted copy per build, not per row
    return switch (model.state) {
      ViewLoading() => const LoadingView(),
      ViewFailed(:final error) => ErrorView(
        error: error,
        onRetry: () => context.read<ShelfModel>().load(),
      ),
      ViewLoaded(:final data) when data.isEmpty => EmptyView(
        icon: Icons.collections_bookmark_outlined,
        message:
            'Your shelf is empty. Add a book from the catalogue, '
            'or type one in.',
        actionLabel: 'Add a book',
        onAction: () =>
            openShelfForm(context, ShelfScreen.blank(DateTime.now())),
      ),
      ViewLoaded() => RefreshIndicator(
        onRefresh: () => context.read<ShelfModel>().load(),
        child: ListView.separated(
          padding: const EdgeInsets.only(bottom: 88), // room for the FAB
          itemCount: sorted.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) => ShelfTile(entry: sorted[i]),
        ),
      ),
    };
  }
}
