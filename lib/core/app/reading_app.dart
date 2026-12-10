import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/state/settings_model.dart';
import '../../features/account/ui/about_screen.dart';
import '../../features/account/ui/login_screen.dart';
import '../../features/books/data/book_repository.dart';
import '../../features/books/models/book.dart';
import '../../features/books/state/book_details_model.dart';
import '../../features/books/ui/book_details_screen.dart';
import '../../features/shelf/models/shelf_entry.dart';
import '../../features/shelf/ui/shelf_form_screen.dart';
import 'home_shell.dart';
import 'routes.dart';

/// The one MaterialApp. The first route depends on the stored token: main()
/// passes [Routes.home] or [Routes.login] as [initialRoute] (R28).
class ReadingApp extends StatelessWidget {
  const ReadingApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((s) => s.darkMode);
    return MaterialApp(
      title: 'Shelf Life',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: initialRoute,
      onGenerateRoute: generateRoute,
    );
  }

  /// Typed routes: the form's route is a `MaterialPageRoute<ShelfEntry>`
  /// so `pushNamed<ShelfEntry>` gets the saved entry back. Unknown names
  /// (including the implicit "/" before the initial route) give null.
  static Route<Object?>? generateRoute(RouteSettings settings) => switch ((
    settings.name,
    settings.arguments,
  )) {
    (Routes.login, _) => _page(settings, const LoginScreen()),
    (Routes.home, _) => _page(settings, const HomeShell()),
    (Routes.about, _) => _page(settings, const AboutScreen()),
    (Routes.bookDetails, final Book book) => _page(
      settings,
      ChangeNotifierProvider(
        create: (context) =>
            BookDetailsModel(context.read<BookRepository>(), book.workKey)
              ..load(),
        child: BookDetailsScreen(book: book),
      ),
    ),
    (Routes.shelfForm, final ShelfEntry entry) => MaterialPageRoute<ShelfEntry>(
      settings: settings,
      builder: (_) => ShelfFormScreen(initial: entry),
    ),
    _ => null,
  };

  static MaterialPageRoute<void> _page(RouteSettings settings, Widget page) =>
      MaterialPageRoute<void>(settings: settings, builder: (_) => page);
}
