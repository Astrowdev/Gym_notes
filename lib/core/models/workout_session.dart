
class WorkoutSession {
  final int? id;
  final String routineName;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool hasPr;

  const WorkoutSession({
    this.id,
    required this.routineName,
    required this.startedAt,
    this.endedAt,
    this.hasPr = false,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'routine_name': routineName,
        'started_at': startedAt.toIso8601String(),
        'ended_at': endedAt?.toIso8601String(),
        'has_pr': hasPr ? 1 : 0,
      };

  factory WorkoutSession.fromMap(Map<String, dynamic> map) => WorkoutSession(
        id: map['id'] as int,
        routineName: map['routine_name'] as String,
        startedAt: DateTime.parse(map['started_at'] as String),
        endedAt: map['ended_at'] != null ? DateTime.parse(map['ended_at'] as String) : null,
        hasPr: (map['has_pr'] as int?) == 1,
      );
}
