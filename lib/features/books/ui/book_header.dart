import 'package:flutter/material.dart';

import '../models/book.dart';
import 'book_cover.dart';

/// Cover, title, authors and the numbers we already have from the search.
class BookHeader extends StatelessWidget {
  const BookHeader({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rating = book.rating;
    final facts = [
      if (book.firstPublishYear != null)
        'First published ${book.firstPublishYear}',
      if (book.pages != null) '${book.pages} pages',
      if (book.editionCount != null) '${book.editionCount} editions',
      if (rating != null) '★ ${rating.toStringAsFixed(1)}',
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: BookCover(book: book, size: 'L', width: 110, height: 165),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.title, style: text.titleLarge),
              const SizedBox(height: 4),
              Text(book.authors.join(', '), style: text.titleSmall),
              const SizedBox(height: 8),
              for (final fact in facts) Text(fact, style: text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
