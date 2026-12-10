import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/workouts_model.dart';

/// The tab icon with "workouts this week".
class ThisWeekBadge extends StatelessWidget {
  const ThisWeekBadge({super.key});

  @override
  Widget build(BuildContext context) {
    // select, not watch: the bottom bar rebuilds only when the count
    // changes, not on every state change of the workouts list.
    final count = context.select<WorkoutsModel, int>((m) => m.thisWeekCount);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.event_note),
    );
  }
}
