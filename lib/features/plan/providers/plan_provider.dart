import 'package:flutter/foundation.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/weekly_schedule.dart';
import 'package:gym_notes/core/models/workout_session.dart';
import 'package:gym_notes/core/services/notification_service.dart';

class PlanProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final NotificationService _notificationService = NotificationService();

  List<WeeklySchedule> _weeklySchedule = [];
  List<WeeklySchedule> get weeklySchedule => _weeklySchedule;

  DateTime _selectedDate = DateTime.now();
  DateTime get selectedDate => _selectedDate;

  List<DateTime> _activeDatesInMonth = [];
  List<DateTime> get activeDatesInMonth => _activeDatesInMonth;

  List<WorkoutSession> _sessionsForSelectedDate = [];
  List<WorkoutSession> get sessionsForSelectedDate => _sessionsForSelectedDate;

  int _monthlySessionsCount = 0;
  int get monthlySessionsCount => _monthlySessionsCount;

  double _monthlyTotalVolumeKg = 0;
  double get monthlyTotalVolumeKg => _monthlyTotalVolumeKg;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  DatabaseHelper get dbHelper => _dbHelper;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
  
    try{
      
    await _notificationService.init();
    await _notificationService.requestPermissions();

    }catch (e){print("Ignored notification error: $e");}

    await Future.wait([
      _loadWeeklySchedule(),
      _loadMonthData(_selectedDate),
      _loadSessionsForDate(_selectedDate),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadWeeklySchedule() async {
    final data = await _dbHelper.fetchWeeklySchedule();
    _weeklySchedule = data.map((map) => WeeklySchedule.fromMap(map)).toList();
  }

  Future<void> _loadMonthData(DateTime date) async {
    final startOfMonth = DateTime(date.year, date.month, 1);
    final endOfMonth = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    final allSessions = await _dbHelper.fetchAllWorkoutSessions();
    
    final sessionsInMonth = allSessions.where((s) =>
        s.startedAt.isAfter(startOfMonth) &&
        (s.startedAt.isBefore(endOfMonth) || s.startedAt.isAtSameMomentAs(endOfMonth))).toList();

    _monthlySessionsCount = sessionsInMonth.length;
    
    // Determine active dates
    _activeDatesInMonth = sessionsInMonth
        .map((s) => DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day))
        .toSet()
        .toList();

    // Calculate total volume
    _monthlyTotalVolumeKg = 0;
    for (final session in sessionsInMonth) {
      if (session.id != null) {
        final sets = await _dbHelper.fetchSetsForDateRange(
          session.startedAt,
          session.endedAt ?? DateTime.now(), // Estimate if not ended
        );
        // Note: fetchSetsForDateRange is currently generic, but we should really fetch sets for session.id
        // Wait, DatabaseHelper doesn't have fetchSetsForSession, only fetchSetsForDateRange or fetchSetsForExercise.
        // For accurate volume, I will use fetchSetsForDateRange for this session's bounds.
        for (final s in sets) {
          if (s.weightKg != null && s.reps != null) {
            _monthlyTotalVolumeKg += s.weightKg! * s.reps!;
          }
        }
      }
    }
  }

  Future<void> _loadSessionsForDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final allSessions = await _dbHelper.fetchAllWorkoutSessions();
    _sessionsForSelectedDate = allSessions.where((s) =>
        s.startedAt.isAfter(startOfDay) &&
        s.startedAt.isBefore(endOfDay)).toList();
  }

  Future<void> selectDate(DateTime date) async {
    _selectedDate = date;
    notifyListeners();
    await _loadSessionsForDate(date);
    // If the month changed, reload the month data
    if (date.month != _activeDatesInMonth.firstOrNull?.month ||
        date.year != _activeDatesInMonth.firstOrNull?.year) {
      await _loadMonthData(date);
    }
    notifyListeners();
  }

  Future<void> updateWeeklySchedule(int dayOfWeek, int? routineId, String? timeOfDay) async {
    await _dbHelper.upsertWeeklySchedule(dayOfWeek, routineId, timeOfDay);
    await _loadWeeklySchedule();
    await _notificationService.scheduleWeeklyWorkouts(_weeklySchedule);
    notifyListeners();
  }
}
