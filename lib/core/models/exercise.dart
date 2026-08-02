import 'package:gym_notes/core/models/tracking_type.dart';

class Exercise {
  final int? id;
  final int routineId;
  final String name;
  final String muscleGroup;
  final TrackingType trackingType;
  final int sortOrder;
  final int setCount;
  final String? targetReps;

  const Exercise({
    this.id,
    required this.routineId,
    required this.name,
    required this.muscleGroup,
    this.trackingType = TrackingType.standard,
    this.sortOrder = 0,
    this.setCount = 3,
    this.targetReps,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'routine_id': routineId,
        'name': name,
        'muscle_group': muscleGroup,
        'tracking_type': trackingType.value,
        'sort_order': sortOrder,
        'set_count': setCount,
        'target_reps': targetReps,
      };

  factory Exercise.fromMap(Map<String, dynamic> map) => Exercise(
        id: map['id'] as int,
        routineId: map['routine_id'] as int,
        name: map['name'] as String,
        muscleGroup: map['muscle_group'] as String,
        trackingType: TrackingTypeExtension.fromString(
          map['tracking_type'] as String,
        ),
        sortOrder: map['sort_order'] as int,
        setCount: (map['set_count'] as int?) ?? 3,
        targetReps: map['target_reps'] as String?,
      );

  Exercise copyWith({
    int? id,
    int? routineId,
    String? name,
    String? muscleGroup,
    TrackingType? trackingType,
    int? sortOrder,
    int? setCount,
    String? targetReps,
  }) =>
      Exercise(
        id: id ?? this.id,
        routineId: routineId ?? this.routineId,
        name: name ?? this.name,
        muscleGroup: muscleGroup ?? this.muscleGroup,
        trackingType: trackingType ?? this.trackingType,
        sortOrder: sortOrder ?? this.sortOrder,
        setCount: setCount ?? this.setCount,
        targetReps: targetReps ?? this.targetReps,
      );
}
