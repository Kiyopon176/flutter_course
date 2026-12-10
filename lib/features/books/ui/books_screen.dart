import 'package:flutter/material.dart';

import 'books_body.dart';
import 'books_search_bar.dart';

/// Catalogue tab: search Open Library, filter by subject, open a book.
class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find books')),
      body: const Column(
        children: [
          BooksSearchBar(),
          Expanded(child: BooksBody()),
        ],
      ),
    );
  }
}
