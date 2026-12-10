import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/routes.dart';
import '../../../core/widgets/stale_banner.dart';
import '../models/book.dart';
import '../models/books_page.dart';
import '../state/books_model.dart';
import 'book_card.dart';
import 'book_tile.dart';

/// The data state: a list on phones, a grid from 600 px (R27), pull to
/// refresh, and the stale banner only when the list came from the cache.
class BooksResults extends StatelessWidget {
  const BooksResults({super.key, required this.page});

  final BooksPage page;

  static const gridBreakpoint = 600.0;

  void _open(BuildContext context, Book book) =>
      Navigator.pushNamed(context, Routes.bookDetails, arguments: book);

  @override
  Widget build(BuildContext context) {
    final savedAt = page.savedAt;
    return Column(
      children: [
        if (savedAt != null) StaleBanner(savedAt: savedAt),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<BooksModel>().refresh(),
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth >= gridBreakpoint
                  ? _grid(context, constraints.maxWidth)
                  : _list(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    itemCount: page.items.length,
    separatorBuilder: (_, _) => const Divider(height: 1),
    itemBuilder: (context, i) => BookTile(
      book: page.items[i],
      onTap: () => _open(context, page.items[i]),
    ),
  );

  Widget _grid(BuildContext context, double width) => GridView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(12),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: (width / 220).floor().clamp(2, 6),
      childAspectRatio: 0.62,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    ),
    itemCount: page.items.length,
    itemBuilder: (context, i) => BookCard(
      book: page.items[i],
      onTap: () => _open(context, page.items[i]),
    ),
  );
}
