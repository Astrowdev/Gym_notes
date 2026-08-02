import 'package:flutter/foundation.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/routine.dart';

class RoutineDisplayModel {
  final Routine routine;
  final int exerciseCount;
  final List<String> focusTags;
  final String lastDone;
  final bool isNextPlanned;

  const RoutineDisplayModel({
    required this.routine,
    required this.exerciseCount,
    required this.focusTags,
    required this.lastDone,
    required this.isNextPlanned,
  });
}

class DraftsProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<RoutineDisplayModel> _routines = [];
  List<RoutineDisplayModel> get routines => _routines;

  Future<void> loadDrafts() async {
    _isLoading = true;
    notifyListeners();

    final allRoutines = await _dbHelper.fetchAllRoutines();
    final nextRoutineId = await _dbHelper.fetchNextScheduledRoutineId();
    final allSessions = await _dbHelper.fetchAllWorkoutSessions();

    final List<RoutineDisplayModel> displayModels = [];

    for (final routine in allRoutines) {
      final exercises = await _dbHelper.fetchExercisesForRoutine(routine.id!);

      // Derive focus tags from unique muscle groups
      final tags = exercises.map((e) => e.muscleGroup).toSet().toList();

      // Find last done date
      final routineSessions = allSessions
          .where((s) => s.routineName == routine.name)
          .toList();
      String lastDoneStr = 'Never';
      if (routineSessions.isNotEmpty) {
        routineSessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
        final diff = DateTime.now().difference(routineSessions.first.startedAt);
        if (diff.inDays == 0) {
          lastDoneStr = 'Today';
        } else if (diff.inDays == 1) {
          lastDoneStr = 'Yesterday';
        } else {
          lastDoneStr = '${diff.inDays} days ago';
        }
      }

      displayModels.add(
        RoutineDisplayModel(
          routine: routine,
          exerciseCount: exercises.length,
          focusTags: tags,
          lastDone: lastDoneStr,
          isNextPlanned: routine.id == nextRoutineId,
        ),
      );
    }

    _routines = displayModels;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteRoutine(int id) async {
    await _dbHelper.deleteRoutine(id);
    await loadDrafts();
  }
}
