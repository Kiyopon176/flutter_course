import 'package:flutter/material.dart';

import '../../../core/app/routes.dart';
import '../models/shelf_entry.dart';

/// Opens the form and handles what it pops (R25): null means the user left
/// without saving; otherwise the entry the server saved. The caller's
/// context may be gone by then — checked with `mounted` before use.
Future<void> openShelfForm(BuildContext context, ShelfEntry entry) async {
  final saved = await Navigator.pushNamed<ShelfEntry>(
    context,
    Routes.shelfForm,
    arguments: entry,
  );
  if (saved == null || !context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('Saved "${saved.title}"')));
}
