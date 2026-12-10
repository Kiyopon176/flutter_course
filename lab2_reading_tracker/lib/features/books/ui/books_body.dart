import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../state/books_model.dart';
import 'books_results.dart';

/// The four states of the catalogue, through the shared view widgets (R21).
class BooksBody extends StatelessWidget {
  const BooksBody({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<BooksModel>();
    return switch (model.state) {
      ViewLoading() => const LoadingView(),
      ViewFailed(:final error) => ErrorView(
        error: error,
        onRetry: () => context.read<BooksModel>().load(),
      ),
      ViewLoaded(:final data) when data.items.isEmpty => EmptyView(
        icon: Icons.menu_book_outlined,
        message: model.query.isEmpty
            ? 'No books in ${model.subject.label} right now.'
            : 'No ${model.subject.label} books match "${model.query}".',
        actionLabel: 'Show all ${model.subject.label}',
        onAction: () => context.read<BooksModel>().search(''),
      ),
      ViewLoaded(:final data) => BooksResults(page: data),
    };
  }
}
