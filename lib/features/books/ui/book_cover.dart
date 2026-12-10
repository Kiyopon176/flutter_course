import 'package:flutter/material.dart';

import '../models/book.dart';

/// A cover from covers.openlibrary.org, or a placeholder when there is none
/// or it fails to load (no network → no broken-image icon).
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.size = 'M',
    this.width,
    this.height,
  });

  final Book book;
  final String size;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final url = book.coverUrl(size);
    final placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const Icon(Icons.menu_book),
    );
    if (url == null) return placeholder;
    return Image.network(
      '$url',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
