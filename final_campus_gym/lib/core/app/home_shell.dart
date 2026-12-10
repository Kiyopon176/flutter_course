import 'package:flutter/material.dart';

import '../../features/exercises/ui/exercises_screen.dart';
import '../../features/workouts/ui/this_week_badge.dart';
import '../../features/workouts/ui/workouts_screen.dart';

/// The signed-in app: tabs kept alive in an IndexedStack, so switching
/// keeps each one's scroll position and category.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [ExercisesScreen(), WorkoutsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fitness_center),
            label: 'Exercises',
          ),
          NavigationDestination(icon: ThisWeekBadge(), label: 'My workouts'),
        ],
      ),
    );
  }
}
