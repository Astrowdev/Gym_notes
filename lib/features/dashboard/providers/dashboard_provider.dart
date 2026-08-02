import 'package:flutter/foundation.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/workout_session.dart';

class SessionCardData {
  final WorkoutSession session;
  final List<ExercisePreviewRow> exercises;
  final List<String> tags;

  const SessionCardData({
    required this.session,
    required this.exercises,
    required this.tags,
  });
}

class DashboardProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  int _currentStreak = 0;
  int get currentStreak => _currentStreak;

  String? _nextWorkout;
  String? get nextWorkout => _nextWorkout;

  List<double> _weeklyVolumeKg = List.filled(7, 0.0);
  List<double> get weeklyVolumeKg => _weeklyVolumeKg;

  List<SessionCardData> _recentSessions = [];
  List<SessionCardData> get recentSessions => _recentSessions;

  Future<void> loadDashboardData(bool isWeeklyStreak) async {
    _isLoading = true;
    notifyListeners();

    final rawSessions = await _dbHelper.fetchRecentSessions(limit: 10);

    // Build enriched session cards with real exercise previews + derived tags
    final List<SessionCardData> enriched = [];
    for (final session in rawSessions) {
      if (session.id == null) continue;
      final previews = await _dbHelper.fetchExercisePreviewForSession(session.id!);
      // Derive unique tags from muscle_group values of logged exercises
      final tags = previews
          .map((e) => e.muscleGroup)
          .where((g) => g.isNotEmpty && g != 'Unknown')
          .toSet()
          .toList();
      enriched.add(SessionCardData(session: session, exercises: previews, tags: tags));
    }
    _recentSessions = enriched;

    // Calculate weekly volume (Mon–Sun)
    final now = DateTime.now();
    final startOfWeek = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek
        .add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    final setsThisWeek =
        await _dbHelper.fetchSetsForDateRange(startOfWeek, endOfWeek);
    _weeklyVolumeKg = List.filled(7, 0.0);

    for (final s in setsThisWeek) {
      if (s.effectiveWeightKg != null && s.reps != null) {
        final dayIndex = s.loggedAt.weekday - 1;
        _weeklyVolumeKg[dayIndex] += s.effectiveWeightKg! * s.reps!;
      }
    }

    _currentStreak = await _calculateStreak(isWeeklyStreak);

    // Bug 6: query scheduled_workouts; show null (renders as '/') if empty
    _nextWorkout = await _dbHelper.fetchNextScheduledRoutineName();

    _isLoading = false;
    notifyListeners();
  }

  Future<int> _calculateStreak(bool isWeekly) async {
    final allSessions = await _dbHelper.fetchAllWorkoutSessions();
    if (allSessions.isEmpty) return 0;

    final sortedDates = allSessions.map((s) => s.startedAt).toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;

    DateTime getPeriodStart(DateTime d) {
      if (isWeekly) {
        return DateTime(d.year, d.month, d.day)
            .subtract(Duration(days: d.weekday - 1));
      } else {
        return DateTime(d.year, d.month, d.day);
      }
    }

    final now = DateTime.now();
    final currentPeriod = getPeriodStart(now);
    final previousPeriod = isWeekly
        ? currentPeriod.subtract(const Duration(days: 7))
        : currentPeriod.subtract(const Duration(days: 1));

    final latestSessionPeriod = getPeriodStart(sortedDates.first);

    if (latestSessionPeriod.isBefore(previousPeriod)) {
      return 0;
    }

    DateTime expectedPeriod = latestSessionPeriod;

    for (final date in sortedDates) {
      final period = getPeriodStart(date);
      if (period.isAtSameMomentAs(expectedPeriod)) {
        streak++;
        expectedPeriod = isWeekly
            ? expectedPeriod.subtract(const Duration(days: 7))
            : expectedPeriod.subtract(const Duration(days: 1));
      } else if (period.isAfter(expectedPeriod)) {
        continue;
      } else {
        break;
      }
    }
    return streak;
  }
  Future<void> refreshNextWorkout() async {
    _nextWorkout = await _dbHelper.fetchNextScheduledRoutineName();
    notifyListeners();
  }
}
