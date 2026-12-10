import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/shelf_model.dart';

/// The shelf tab's icon with the number of books on it.
class ShelfBadgeIcon extends StatelessWidget {
  const ShelfBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch (R18): this tiny widget depends on one int. watch
    // would rebuild it on every ShelfModel change (loading, an edit that
    // keeps the count); select rebuilds it only when the count changes.
    final count = context.select<ShelfModel, int>((m) => m.count);
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: const Icon(Icons.collections_bookmark),
    );
  }
}
