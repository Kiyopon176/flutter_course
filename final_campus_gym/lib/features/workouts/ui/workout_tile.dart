import 'package:flutter/material.dart';

import '../models/workout.dart';

/// One workout in the list: title, day, sets and volume.
class WorkoutTile extends StatelessWidget {
  const WorkoutTile({super.key, required this.workout});

  final Workout workout;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final d = workout.date;
    final volume = workout.volumeKg;
    return ListTile(
      leading: CircleAvatar(child: Text('${d.day}')),
      title: Text(workout.title),
      subtitle: Text(
        [
          '${d.day} ${_months[d.month - 1]}',
          '${workout.setsCount} sets',
          if (volume > 0) '${volume.toStringAsFixed(0)} kg',
          '${workout.durationMin} min',
        ].join(' · '),
      ),
    );
  }
}
