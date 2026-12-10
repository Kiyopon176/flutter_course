import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/app/reading_app.dart';
import 'core/app/routes.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/account/data/auth_repository.dart';
import 'features/account/data/fake_auth_repository.dart';
import 'features/account/data/http_auth_repository.dart';
import 'features/account/data/photo_picker.dart';
import 'features/account/state/auth_model.dart';
import 'features/account/state/settings_model.dart';
import 'features/books/data/book_repository.dart';
import 'features/books/data/books_cache.dart';
import 'features/books/data/fake_book_repository.dart';
import 'features/books/data/http_book_repository.dart';
import 'features/books/state/books_model.dart';
import 'features/shelf/data/fake_shelf_repository.dart';
import 'features/shelf/data/http_shelf_repository.dart';
import 'features/shelf/data/shelf_repository.dart';
import 'features/shelf/state/shelf_model.dart';

/// The composition root (R19): the only file that names an Http… class or
/// a Fake… class. Everything else receives interfaces through providers.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read before runApp, so the first frame already has the stored theme
  // and the right first screen (R20, R28).
  final prefs = await SharedPreferences.getInstance();
  final documents = await getApplicationDocumentsDirectory();
  final store = SecureStore();
  final settings = SettingsModel(prefs, documents);
  final repos = Env.useFakes ? _fakes(store) : _http(store, documents);
  final account = await repos.auth.restore();

  runApp(
    MultiProvider(
      providers: [
        Provider<BookRepository>.value(value: repos.books),
        Provider<ShelfRepository>.value(value: repos.shelf),
        Provider<PhotoPicker>.value(value: PhotoPicker(documents)),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthModel(repos.auth, account: account),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              BooksModel(repos.books, subject: settings.defaultSubject)..load(),
        ),
        ChangeNotifierProvider(create: (_) => ShelfModel(repos.shelf)),
      ],
      child: ReadingApp(
        initialRoute: account == null ? Routes.login : Routes.home,
      ),
    ),
  );
}

typedef _Repositories = ({
  AuthRepository auth,
  BookRepository books,
  ShelfRepository shelf,
});

_Repositories _http(SecureStore store, Directory documents) {
  final client = createHttpClient();
  return (
    // Sign-in host: no store, the token does not exist yet.
    auth: HttpAuthRepository(ApiClient(client, host: Env.authHost), store),
    // Public catalogue: no store, the token never goes to a third party.
    books: HttpBookRepository(
      ApiClient(client, host: Env.catalogueHost),
      BooksCache(documents),
    ),
    // Our own backend: the only client that sends Authorization: Bearer.
    shelf: HttpShelfRepository(
      ApiClient(
        client,
        host: Env.shelfHost,
        store: store,
        secure: Env.shelfSecure,
      ),
      path: Env.shelfPath,
    ),
  );
}

_Repositories _fakes(SecureStore store) => (
  auth: FakeAuthRepository(store),
  books: FakeBookRepository(),
  shelf: FakeShelfRepository(),
);
