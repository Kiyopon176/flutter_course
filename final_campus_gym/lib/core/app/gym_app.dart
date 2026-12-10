import 'package:flutter/material.dart';

import 'home_shell.dart';

/// The one MaterialApp. Week 14: the fake-first skeleton opens straight on
/// the tabs; the auth gate (login ↔ home by the stored token) comes next.
class GymApp extends StatelessWidget {
  const GymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Gym',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
      ),
      home: const HomeShell(),
    );
  }
}
