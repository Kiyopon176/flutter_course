import 'package:campus_gym/core/api/api_exception.dart';
import 'package:campus_gym/features/workouts/data/fake_workout_repository.dart';
import 'package:campus_gym/features/workouts/state/workouts_model.dart';
import 'package:campus_gym/features/workouts/ui/workouts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<FakeWorkoutRepository> _pump(
  WidgetTester tester, {
  ApiException? failWith,
  bool empty = false,
}) async {
  final repository = FakeWorkoutRepository(
    delay: Duration.zero,
    seed: empty ? const [] : null,
  )..failWith = failWith;
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => WorkoutsModel(repository)..load(),
      child: const MaterialApp(home: WorkoutsScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('data: newest workout first with sets and volume', (
    tester,
  ) async {
    await _pump(tester);
    final titles = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((t) => (t.title as Text).data);
    expect(titles, ['Push day', 'Legs', 'Push day']);
    expect(find.textContaining('3 sets · 1135 kg'), findsOneWidget);
  });

  testWidgets('ServerException(503) shows the status; Retry recovers', (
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
    expect(find.text('Legs'), findsOneWidget);
  });

  testWidgets('empty: a sentence and an action', (tester) async {
    await _pump(tester, empty: true);
    expect(find.textContaining('No workouts yet'), findsOneWidget);
  });
}
