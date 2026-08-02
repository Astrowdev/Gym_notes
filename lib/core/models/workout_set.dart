import 'package:gym_notes/core/models/tracking_type.dart';

class WorkoutSet {
  final int? id;
  final int? sessionId;
  final int exerciseId;
  final int setNumber;
  final TrackingType trackingType;
  final double? weightKg;
  final double? plateKg;
  final double? barWeightKg;
  final int? reps;
  final int? durationSecs;
  final DateTime loggedAt;

  const WorkoutSet({
    this.id,
    this.sessionId,
    required this.exerciseId,
    required this.setNumber,
    required this.trackingType,
    this.weightKg,
    this.plateKg,
    this.barWeightKg,
    this.reps,
    this.durationSecs,
    required this.loggedAt,
  });

  bool get isPlateBased => trackingType == TrackingType.plateBased;

  double? get effectiveWeightKg {
    if (trackingType == TrackingType.plateBased) {
      if (plateKg == null || barWeightKg == null) return null;
      return barWeightKg! + (plateKg! * 2);
    }
    return weightKg;
  }

  WorkoutSet toggleTrackingType() {
    final TrackingType next = isPlateBased
        ? TrackingType.standard
        : TrackingType.plateBased;
    return copyWith(
      trackingType: next,
      weightKg: null,
      plateKg: null,
      barWeightKg: null,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        if (sessionId != null) 'session_id': sessionId,
        'exercise_id': exerciseId,
        'set_number': setNumber,
        'tracking_type': trackingType.value,
        'weight_kg': weightKg,
        'plate_kg': plateKg,
        'bar_weight_kg': barWeightKg,
        'reps': reps,
        'duration_secs': durationSecs,
        'logged_at': loggedAt.toIso8601String(),
      };

  factory WorkoutSet.fromMap(Map<String, dynamic> map) => WorkoutSet(
        id: map['id'] as int,
        sessionId: map['session_id'] as int?,
        exerciseId: map['exercise_id'] as int,
        setNumber: map['set_number'] as int,
        trackingType: TrackingTypeExtension.fromString(
          map['tracking_type'] as String,
        ),
        weightKg: map['weight_kg'] as double?,
        plateKg: map['plate_kg'] as double?,
        barWeightKg: map['bar_weight_kg'] as double?,
        reps: map['reps'] as int?,
        durationSecs: map['duration_secs'] as int?,
        loggedAt: DateTime.parse(map['logged_at'] as String),
      );

  WorkoutSet copyWith({
    int? id,
    int? sessionId,
    int? exerciseId,
    int? setNumber,
    TrackingType? trackingType,
    Object? weightKg = _sentinel,
    Object? plateKg = _sentinel,
    Object? barWeightKg = _sentinel,
    int? reps,
    int? durationSecs,
    DateTime? loggedAt,
  }) =>
      WorkoutSet(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        exerciseId: exerciseId ?? this.exerciseId,
        setNumber: setNumber ?? this.setNumber,
        trackingType: trackingType ?? this.trackingType,
        weightKg: weightKg == _sentinel ? this.weightKg : weightKg as double?,
        plateKg: plateKg == _sentinel ? this.plateKg : plateKg as double?,
        barWeightKg: barWeightKg == _sentinel
            ? this.barWeightKg
            : barWeightKg as double?,
        reps: reps ?? this.reps,
        durationSecs: durationSecs ?? this.durationSecs,
        loggedAt: loggedAt ?? this.loggedAt,
      );
}

const Object _sentinel = Object();
