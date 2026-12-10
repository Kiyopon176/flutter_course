import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../models/shelf_entry.dart';
import '../state/shelf_model.dart';

/// Asks first (`showDialog<bool>`), then deletes on the server; the entry
/// leaves the list only when the server said yes (R23).
Future<void> deleteShelfEntry(BuildContext context, ShelfEntry entry) async {
  final sure = await confirm(
    context,
    title: 'Remove from shelf?',
    message: '"${entry.title}" and your notes on it will be deleted.',
    yes: 'Remove',
  );
  if (!sure || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await context.read<ShelfModel>().delete(entry.id);
    messenger.showSnackBar(SnackBar(content: Text('Removed "${entry.title}"')));
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(apiErrorText(e))));
  }
}
