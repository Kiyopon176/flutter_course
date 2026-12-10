import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/ui/settings_screen.dart';
import '../../features/books/ui/books_screen.dart';
import '../../features/shelf/state/shelf_model.dart';
import '../../features/shelf/ui/shelf_badge_icon.dart';
import '../../features/shelf/ui/shelf_screen.dart';

/// The signed-in app: three tabs kept alive in an IndexedStack, so switching
/// tabs keeps each one's scroll position and search.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Every sign-in builds a new shell: load this user's shelf. read, not
    // watch — this is a one-off action, not a rebuild dependency.
    unawaited(context.read<ShelfModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [BooksScreen(), ShelfScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Books'),
          NavigationDestination(icon: ShelfBadgeIcon(), label: 'My shelf'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
