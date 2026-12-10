import 'package:flutter/material.dart';

import '../models/shelf_entry.dart';
import 'open_shelf_form.dart';
import 'shelf_body.dart';

/// Shelf tab: the user's own collection from the CRUD backend.
class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  /// A blank entry for a book typed in by hand.
  static ShelfEntry blank(DateTime today) => ShelfEntry(
    title: '',
    author: '',
    totalPages: 0,
    startedOn: DateTime(today.year, today.month, today.day),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My shelf')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openShelfForm(context, blank(DateTime.now())),
        icon: const Icon(Icons.add),
        label: const Text('Add a book'),
      ),
      body: const ShelfBody(),
    );
  }
}
