import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/app/reading_app.dart';
import 'package:reading_tracker/features/shelf/data/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/state/shelf_model.dart';
import 'package:reading_tracker/features/shelf/ui/shelf_screen.dart';

Future<FakeShelfRepository> _pump(
  WidgetTester tester, {
  ApiException? failWith,
}) async {
  final repository = FakeShelfRepository(delay: Duration.zero)
    ..failWith = failWith;
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ShelfModel(repository)..load(),
      child: const MaterialApp(
        home: ShelfScreen(),
        onGenerateRoute: ReadingApp.generateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('error state with Retry, then the data', (tester) async {
    final repository = await _pump(
      tester,
      failWith: const NoConnectionException(),
    );
    expect(find.text('Retry'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('35 %'), findsOneWidget);
  });

  testWidgets('delete asks first; Cancel keeps the entry', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Remove from shelf?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsNothing);
  });

  testWidgets('a clean form leaves without asking; a dirty one asks', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Dune'));
    await tester.pumpAndSettle();
    expect(find.text('Edit entry'), findsOneWidget);

    // Clean: back goes straight out.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('My shelf'), findsOneWidget);

    // Dirty: back asks.
    await tester.tap(find.text('Dune'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Dune'), 'Dune!');
    await tester.pump(); // the frame a real user always gets before Back
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
  });

  testWidgets('Save never asks and the list shows the saved entry', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Dune'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dune'),
      'Dune Messiah',
    );
    await tester.pump();
    // The form is a ListView: Save is built only once scrolled into view.
    await tester.scrollUntilVisible(
      find.text('Save'),
      200,
      scrollable: find
          .descendant(of: find.byType(Form), matching: find.byType(Scrollable))
          .first,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Dune Messiah'), findsOneWidget);
    expect(find.text('Saved "Dune Messiah"'), findsOneWidget);
  });
}
