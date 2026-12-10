import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/data/fake_book_repository.dart';
import 'package:reading_tracker/features/books/state/books_model.dart';
import 'package:reading_tracker/features/books/ui/book_card.dart';
import 'package:reading_tracker/features/books/ui/books_screen.dart';

Future<FakeBookRepository> _pump(
  WidgetTester tester, {
  ApiException? failWith,
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = FakeBookRepository(delay: Duration.zero)
    ..failWith = failWith;
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => BooksModel(repository)..load(),
      child: const MaterialApp(home: BooksScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('error state shows the message and Retry recovers', (
    tester,
  ) async {
    final repository = await _pump(
      tester,
      failWith: const ServerException(503),
    );
    expect(find.textContaining('(503)'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsNothing);
    expect(find.text('Dune'), findsOneWidget);
  });

  testWidgets('offline with no cache shows the honest offline view', (
    tester,
  ) async {
    await _pump(tester, failWith: const NoConnectionException());
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    expect(find.textContaining("You're offline"), findsOneWidget);
  });

  testWidgets('empty state has a sentence and an action', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.textContaining('match "zzzz"'), findsOneWidget);

    await tester.tap(find.text('Show all Fiction'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsOneWidget);
  });

  testWidgets('becomes a grid at 600 px and wider', (tester) async {
    await _pump(tester, size: const Size(800, 900));
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(BookCard), findsWidgets);
  });

  testWidgets('typing is debounced: one search for one word', (tester) async {
    final repository = await _pump(tester);
    final before = repository.searchCalls;
    for (final text in ['d', 'du', 'dun', 'dune']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(repository.searchCalls - before, 1);
  });
}
