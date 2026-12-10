import 'package:flutter/material.dart';

import 'core/env.dart';

/// Week-12 skeleton: core/ from Lab 2 and nothing else. Features are built
/// only after PROPOSAL.md is approved (final brief, section 1).
void main() => runApp(const CampusGymApp());

class CampusGymApp extends StatelessWidget {
  const CampusGymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Gym',
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
      ),
      home: const Scaffold(
        body: Center(child: Text('Campus Gym — skeleton (ENV: ${Env.name})')),
      ),
    );
  }
}
