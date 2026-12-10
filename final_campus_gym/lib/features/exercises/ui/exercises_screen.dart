import 'package:flutter/material.dart';

import 'category_chips.dart';
import 'exercises_body.dart';

/// The catalogue tab: category chips over the list in its four states.
class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercises')),
      body: const Column(
        children: [
          CategoryChips(),
          Expanded(child: ExercisesBody()),
        ],
      ),
    );
  }
}
