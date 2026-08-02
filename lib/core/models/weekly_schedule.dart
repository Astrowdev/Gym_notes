class WeeklySchedule {
  final int dayOfWeek; // 1 = Monday, 7 = Sunday
  final int? routineId;
  final String? routineName;
  final String? timeOfDay; // Format: "HH:mm"

  const WeeklySchedule({
    required this.dayOfWeek,
    this.routineId,
    this.routineName,
    this.timeOfDay,
  });

  factory WeeklySchedule.fromMap(Map<String, dynamic> map) {
    return WeeklySchedule(
      dayOfWeek: map['day_of_week'] as int,
      routineId: map['routine_id'] as int?,
      routineName: map['routine_name'] as String?,
      timeOfDay: map['time_of_day'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'day_of_week': dayOfWeek,
      'routine_id': routineId,
      'time_of_day': timeOfDay,
    };
  }
}
