import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/view_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../models/book.dart';
import '../state/book_details_model.dart';
import 'add_to_shelf_button.dart';
import 'book_details_body.dart';
import 'book_header.dart';

/// Everything about one book. The header comes from the list item and shows
/// at once; the rest (description, subjects, links) loads from /works/{id}.
class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BookDetailsModel>().state;
    return Scaffold(
      appBar: AppBar(title: Text(book.title, overflow: TextOverflow.ellipsis)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: AddToShelfButton(book: book),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BookHeader(book: book),
          const SizedBox(height: 24),
          switch (state) {
            ViewLoading() => const SizedBox(height: 160, child: LoadingView()),
            ViewFailed(:final error) => ErrorView(
              error: error,
              onRetry: () => context.read<BookDetailsModel>().load(),
            ),
            ViewLoaded(:final data) => BookDetailsBody(
              book: book,
              details: data,
            ),
          },
        ],
      ),
    );
  }
}
