import 'package:flutter/material.dart';

import '../models/shelf_entry.dart';
import 'delete_shelf_entry.dart';
import 'open_shelf_form.dart';

/// One shelf entry: status, progress bar, rating; tap to edit, menu to edit
/// or delete.
class ShelfTile extends StatelessWidget {
  const ShelfTile({super.key, required this.entry});

  final ShelfEntry entry;

  @override
  Widget build(BuildContext context) {
    final rating = entry.rating;
    return ListTile(
      onTap: () => openShelfForm(context, entry),
      title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              entry.author,
              entry.status.label,
              if (rating != null) '★' * rating,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: LinearProgressIndicator(value: entry.progress)),
              const SizedBox(width: 8),
              Text(entry.progressLabel),
            ],
          ),
        ],
      ),
      trailing: PopupMenuButton<_Action>(
        tooltip: 'Actions',
        onSelected: (action) => switch (action) {
          _Action.edit => openShelfForm(context, entry),
          _Action.delete => deleteShelfEntry(context, entry),
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: _Action.edit, child: Text('Edit')),
          PopupMenuItem(value: _Action.delete, child: Text('Delete')),
        ],
      ),
    );
  }
}

enum _Action { edit, delete }
