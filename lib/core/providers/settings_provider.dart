import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _keyIsKg = 'pref_is_kg';
  static const String _keyIsWeeklyStreak = 'pref_is_weekly_streak';
  static const String _keyWorkoutsPerWeekGoal = 'pref_workouts_per_week_goal';

  bool _isKg = true;
  bool _isWeeklyStreak = true;
  int _workoutsPerWeekGoal = 3;

  bool get isKg => _isKg;
  bool get isWeeklyStreak => _isWeeklyStreak;
  int get workoutsPerWeekGoal => _workoutsPerWeekGoal;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isKg = prefs.getBool(_keyIsKg) ?? true;
    _isWeeklyStreak = prefs.getBool(_keyIsWeeklyStreak) ?? true;
    _workoutsPerWeekGoal = prefs.getInt(_keyWorkoutsPerWeekGoal) ?? 3;
    notifyListeners();
  }

  Future<void> setUnit({required bool isKg}) async {
    _isKg = isKg;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsKg, isKg);
  }

  Future<void> setStreakPreference({required bool isWeekly}) async {
    _isWeeklyStreak = isWeekly;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsWeeklyStreak, isWeekly);
  }

  Future<void> setWorkoutsPerWeekGoal(int value) async {
    _workoutsPerWeekGoal = value.clamp(1, 7);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWorkoutsPerWeekGoal, _workoutsPerWeekGoal);
  }

  void toggleUnit() => setUnit(isKg: !_isKg);
  void toggleStreakPreference() => setStreakPreference(isWeekly: !_isWeeklyStreak);
}
