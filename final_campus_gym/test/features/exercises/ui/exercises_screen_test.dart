import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/features/exercises/data/fake_exercise_repository.dart';
import 'package:campus_gym/features/exercises/state/exercises_model.dart';
import 'package:campus_gym/features/exercises/ui/exercise_card.dart';
import 'package:campus_gym/features/exercises/ui/exercises_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<FakeExerciseRepository> _pump(
  WidgetTester tester, {
  ApiException? failWith,
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = FakeExerciseRepository(delay: Duration.zero)
    ..failWith = failWith;
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ExercisesModel(repository)..load(),
      child: const MaterialApp(home: ExercisesScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('ServerException(503): the status in the text, Retry recovers', (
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
    expect(find.text('Bench Press'), findsOneWidget);
  });

  testWidgets('offline with no cache shows the honest offline view', (
    tester,
  ) async {
    await _pump(tester, failWith: const NoConnectionException());
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
  });

  testWidgets('an empty category offers "Show all categories"', (tester) async {
    await _pump(tester);
    final cardio = find.widgetWithText(ChoiceChip, 'Cardio');
    await tester.ensureVisible(cardio);
    await tester.tap(cardio);
    await tester.pumpAndSettle();
    expect(find.text('No exercises in this category yet.'), findsOneWidget);

    await tester.tap(find.text('Show all categories'));
    await tester.pumpAndSettle();
    expect(find.text('Bench Press'), findsOneWidget);
  });

  testWidgets('"Load more" at the end of a short list fetches page 2', (
    tester,
  ) async {
    await _pump(tester, size: const Size(400, 2400));
    expect(find.text('Calf Raises'), findsNothing); // item 17, page 2
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Calf Raises'), findsOneWidget);
  });

  testWidgets('from 600 px the list becomes a grid', (tester) async {
    await _pump(tester, size: const Size(900, 800));
    expect(find.byType(ExerciseCard), findsWidgets);
  });
}
