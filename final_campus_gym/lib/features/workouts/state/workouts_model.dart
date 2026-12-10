import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/state/view_state.dart';
import '../data/workout_repository.dart';
import '../models/exercise_progress.dart';
import '../models/workout.dart';

/// My workouts. Takes its repository through the constructor and knows
/// nothing about widgets.
///
/// Writes wait for the server and then show its answer — no optimistic
/// guess. They throw to the caller, which owns the SnackBar.
class WorkoutsModel extends ChangeNotifier {
  WorkoutsModel(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final WorkoutRepository _repository;
  final DateTime Function() _clock;

  ViewState<List<Workout>> _state = const ViewLoading();
  ViewState<List<Workout>> get state => _state;

  bool _disposed = false;

  /// In the server's order. Never sorted in place.
  List<Workout> get workouts => switch (_state) {
    ViewLoaded(:final data) => data,
    _ => const [],
  };

  /// Display order: newest first. A sorted copy.
  List<Workout> get newestFirst =>
      [...workouts]..sort((a, b) => b.date.compareTo(a.date));

  /// Workouts since Monday of the current week: the badge on the tab.
  int get thisWeekCount {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return workouts.where((w) => !w.date.isBefore(monday)).length;
  }

  ExerciseProgress progressOf(int exerciseId) =>
      ExerciseProgress.of(exerciseId, workouts);

  Future<void> load() async {
    _set(const ViewLoading());
    try {
      _set(ViewLoaded(await _repository.getAll()));
    } on ApiException catch (e) {
      _set(ViewFailed(e));
    }
  }

  /// Creates or updates; returns the workout as the server stored it.
  Future<Workout> save(Workout workout) async {
    final saved = workout.isNew
        ? await _repository.create(workout)
        : await _repository.update(workout);
    final current = workouts;
    _set(
      ViewLoaded([
        for (final w in current) w.id == saved.id ? saved : w,
        if (!current.any((w) => w.id == saved.id)) saved,
      ]),
    );
    return saved;
  }

  /// Removes from the list only after the server confirmed the delete.
  Future<void> delete(String id) async {
    await _repository.delete(id);
    _set(
      ViewLoaded([
        for (final w in workouts)
          if (w.id != id) w,
      ]),
    );
  }

  void _set(ViewState<List<Workout>> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
