import 'package:flutter/foundation.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/exercise.dart';
import 'package:gym_notes/core/models/routine.dart';
import 'package:gym_notes/core/models/tracking_type.dart';

const List<String> kFocusTagOptions = [
  'Chest',
  'Back',
  'Arms',
  'Shoulders',
  'Upper Body',
  'Lower Body',
  'Full Body',
  'Push',
  'Pull',
  'Legs',
  'Core',
  'Cardio / Mobility',
];

class DraftExercise {
  final String name;
  final int sets;
  final String targetReps;
  final TrackingType trackingType;

  const DraftExercise({
    required this.name,
    required this.sets,
    required this.targetReps,
    this.trackingType = TrackingType.standard,
  });

  DraftExercise copyWith({
    String? name,
    int? sets,
    String? targetReps,
    TrackingType? trackingType,
  }) =>
      DraftExercise(
        name: name ?? this.name,
        sets: sets ?? this.sets,
        targetReps: targetReps ?? this.targetReps,
        trackingType: trackingType ?? this.trackingType,
      );
}

class RoutineCreationProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  int? _editingRoutineId;
  int? get editingRoutineId => _editingRoutineId;
  bool get isEditMode => _editingRoutineId != null;

  String _routineName = '';
  String get routineName => _routineName;

  List<String> _focusTags = [];
  List<String> get focusTags => List.unmodifiable(_focusTags);

  List<DraftExercise> _exercises = [];
  List<DraftExercise> get exercises => List.unmodifiable(_exercises);

  bool _isDirty = false;
  bool get isDirty => _isDirty;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  void initNew() {
    _editingRoutineId = null;
    _routineName = '';
    _focusTags = [];
    _exercises = [];
    _isDirty = false;
    _isSaving = false;
    notifyListeners();
  }

  Future<void> initEdit(int routineId) async {
    _editingRoutineId = routineId;
    final allRoutines = await _dbHelper.fetchAllRoutines();
    final routine = allRoutines.firstWhere((r) => r.id == routineId);
    final dbExercises = await _dbHelper.fetchExercisesForRoutine(routineId);

    _routineName = routine.name;
    _focusTags = dbExercises.map((e) => e.muscleGroup).toSet().toList();
    if (_focusTags.length > 4) _focusTags = _focusTags.sublist(0, 4);
    _exercises = dbExercises
        .map((e) => DraftExercise(
              name: e.name,
              sets: 3,
              targetReps: '8-12',
              trackingType: e.trackingType,
            ))
        .toList();
    _isDirty = false;
    _isSaving = false;
    notifyListeners();
  }

  void setRoutineName(String value) {
    _routineName = value;
    _isDirty = true;
    notifyListeners();
  }

  void toggleTag(String tag) {
    if (_focusTags.contains(tag)) {
      _focusTags.remove(tag);
    } else if (_focusTags.length < 4) {
      _focusTags.add(tag);
    }
    _isDirty = true;
    notifyListeners();
  }

  void addExercise(DraftExercise exercise) {
    _exercises = List.from(_exercises)..add(exercise);
    _isDirty = true;
    notifyListeners();
  }

  void updateExercise(int index, DraftExercise updated) {
    if (index < 0 || index >= _exercises.length) return;
    final list = List<DraftExercise>.from(_exercises);
    list[index] = updated;
    _exercises = list;
    _isDirty = true;
    notifyListeners();
  }

  void removeExercise(int index) {
    if (index < 0 || index >= _exercises.length) return;
    _exercises = List.from(_exercises)..removeAt(index);
    _isDirty = true;
    notifyListeners();
  }

  void reorderExercise(int oldIndex, int newIndex) {
    _isDirty = true;
    final item = _exercises.removeAt(oldIndex);
    _exercises.insert(newIndex, item);
    notifyListeners();
  }

  Future<bool> saveRoutine() async {
    if (_routineName.trim().isEmpty) return false;
    _isSaving = true;
    notifyListeners();

    try {
      int routineId;
      if (isEditMode) {
        final updated = Routine(
          id: _editingRoutineId,
          name: _routineName.trim(),
          createdAt: DateTime.now(),
        );
        await _dbHelper.updateRoutine(updated);
        routineId = _editingRoutineId!;
        final oldExercises = await _dbHelper.fetchExercisesForRoutine(routineId);
        for (final e in oldExercises) {
          if (e.id != null) await _dbHelper.deleteExercise(e.id!);
        }
      } else {
        final routine = Routine(
          name: _routineName.trim(),
          createdAt: DateTime.now(),
        );
        routineId = await _dbHelper.insertRoutine(routine);
      }

      for (int i = 0; i < _exercises.length; i++) {
        final draft = _exercises[i];
        final muscleGroup = _focusTags.isNotEmpty ? _focusTags[0] : 'General';
        await _dbHelper.insertExercise(Exercise(
          routineId: routineId,
          name: draft.name.trim(),
          muscleGroup: muscleGroup,
          trackingType: draft.trackingType,
          sortOrder: i,
          setCount: draft.sets,
          targetReps: draft.targetReps,
        ));
      }

      _isDirty = false;
      return true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
