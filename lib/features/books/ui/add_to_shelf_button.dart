import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shelf/models/shelf_entry.dart';
import '../../shelf/state/shelf_model.dart';
import '../../shelf/ui/open_shelf_form.dart';
import '../models/book.dart';

/// "Add to my shelf" — or a disabled "On your shelf" when it already is
/// there (a book cannot be added twice).
class AddToShelfButton extends StatelessWidget {
  const AddToShelfButton({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when this one book's membership changes, not on
    // every change of the shelf.
    final onShelf = context.select<ShelfModel, bool>(
      (m) => m.isOnShelf(book.workKey),
    );
    return FilledButton.icon(
      onPressed: onShelf
          ? null
          : () => openShelfForm(
              context,
              ShelfEntry.draft(book, today: DateTime.now()),
            ),
      icon: Icon(onShelf ? Icons.check : Icons.add),
      label: Text(onShelf ? 'On your shelf' : 'Add to my shelf'),
    );
  }
}
