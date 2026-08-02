import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:gym_notes/core/database/database_helper.dart';
import 'package:gym_notes/core/models/exercise.dart';
import 'package:gym_notes/core/models/routine.dart';
import 'package:gym_notes/core/models/tracking_type.dart';
import 'package:gym_notes/core/models/workout_session.dart';
import 'package:gym_notes/core/models/workout_set.dart';
import 'package:gym_notes/core/models/input_unit.dart';


enum SetType { standard, warmup, failure, left, right }

class ActiveSet {
  TrackingType trackingType;
  InputUnit inputUnit;
  String? weight;
  String? reps;
  String? durationSecs;
  bool isCompleted;
  SetType setType;

  // Baseline data from previous session
  final String? baselineWeight;
  final String? baselineReps;
  final String? baselineDuration;

  ActiveSet({
    required this.trackingType,
    this.inputUnit = InputUnit.kg,
    this.weight,
    this.reps,
    this.durationSecs,
    this.isCompleted = false,
    this.setType = SetType.standard,
    this.baselineWeight,
    this.baselineReps,
    this.baselineDuration,
  });

  ActiveSet copyWith({
    TrackingType? trackingType,
    InputUnit? inputUnit,
    String? weight,
    String? reps,
    String? durationSecs,
    bool? isCompleted,
    SetType? setType,
  }) {
    return ActiveSet(
      trackingType: trackingType ?? this.trackingType,
      inputUnit: inputUnit ?? this.inputUnit,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      durationSecs: durationSecs ?? this.durationSecs,
      isCompleted: isCompleted ?? this.isCompleted,
      setType: setType ?? this.setType,
      baselineWeight: baselineWeight,
      baselineReps: baselineReps,
      baselineDuration: baselineDuration,
    );
  }
}

class ActiveExercise {
  final int? dbExerciseId; // null if added mid-blank-workout before save
  final String name;
  final String muscleGroup;
  bool isExpanded;
  List<ActiveSet> sets;

  ActiveExercise({
    this.dbExerciseId,
    required this.name,
    required this.muscleGroup,
    this.isExpanded = true,
    required this.sets,
  });
}

class ActiveWorkoutProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  bool _isActive = false;
  bool get isActive => _isActive;

  String _routineName = 'BLANK WORKOUT';
  String get routineName => _routineName;

  // _startTime isn't strictly used beyond init, keeping it around just in case
  // DateTime? _startTime;
  Timer? _timer;
  int _elapsedSeconds = 0;
  int get elapsedSeconds => _elapsedSeconds;
  
  bool _isPaused = false;
  bool get isPaused => _isPaused;

  bool _defaultIsKg = true;

  List<ActiveExercise> _exercises = [];
  List<ActiveExercise> get exercises => _exercises;

  // ── Initialization ────────────────────────────────────────────────────────

  void updateRoutineName(String newName) {
    _routineName = newName.trim();
    notifyListeners();
  }

  Future<void> initFromRoutine(int routineId, String name, {bool isKg = true}) async {
    _routineName = name;
    _isActive = true;
    _elapsedSeconds = 0;
    _isPaused = false;
    _defaultIsKg = isKg;
    _exercises = [];
    _startTimer();
    notifyListeners();

    final dbExercises = await _dbHelper.fetchExercisesForRoutine(routineId);
    
    for (final ex in dbExercises) {
      final recentSets = await _dbHelper.fetchRecentSetsForExercise(ex.id!, limit: 5);
      // Group by date or just take the latest batch to form baseline
      List<ActiveSet> initialSets = [];
      
      final defaultUnit = isKg ? InputUnit.kg : InputUnit.lbs;

      if (recentSets.isEmpty) {
        // No baseline
        initialSets = List.generate(
          ex.setCount,
          (_) => ActiveSet(
            trackingType: ex.trackingType,
            inputUnit: defaultUnit,
            baselineReps: ex.targetReps,
          ),
        );
      } else {
        // Find sets from the latest date
        final latestDate = recentSets.first.loggedAt.toIso8601String().split('T').first;
        final latestSessionSets = recentSets
            .where((s) => s.loggedAt.toIso8601String().startsWith(latestDate))
            .toList()
            ..sort((a, b) => a.setNumber.compareTo(b.setNumber));
            
        initialSets = latestSessionSets.map((s) {
          // Baseline values from DB are in kg, we must convert for display if in LBS mode
          final wKg = s.weightKg;
          final baselineW = wKg != null ? defaultUnit.fromKg(wKg).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '') : null;
          
          return ActiveSet(
            trackingType: s.trackingType,
            inputUnit: defaultUnit,
            baselineWeight: baselineW,
            baselineReps: s.reps?.toString(),
            baselineDuration: s.durationSecs?.toString(),
          );
        }).toList();
        
        // Ensure at least one set
        if (initialSets.isEmpty) {
           initialSets.add(ActiveSet(trackingType: ex.trackingType, inputUnit: defaultUnit));
        }
      }

      _exercises.add(ActiveExercise(
        dbExerciseId: ex.id,
        name: ex.name,
        muscleGroup: ex.muscleGroup,
        sets: initialSets,
        isExpanded: false, // Collapse by default when loading from routine
      ));
    }
    
    if (_exercises.isNotEmpty) {
      _exercises.first.isExpanded = true;
    }

    notifyListeners();
  }

  void initBlank({bool isKg = true}) {
    _routineName = 'BLANK WORKOUT';
    _isActive = true;
    _elapsedSeconds = 0;
    _isPaused = false;
    _defaultIsKg = isKg;
    _exercises = [];
    _startTimer();
    notifyListeners();
  }

  // ── Timer Logic ───────────────────────────────────────────────────────────

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        _elapsedSeconds++;
        notifyListeners();
      }
    });
  }

  void togglePause() {
    _isPaused = !_isPaused;
    notifyListeners();
  }

  void stopAndClear() {
    _timer?.cancel();
    _isActive = false;
    _elapsedSeconds = 0;
    _exercises = [];
    notifyListeners();
  }

  String get formattedTime {
    final hours = _elapsedSeconds ~/ 3600;
    final minutes = (_elapsedSeconds % 3600) ~/ 60;
    final seconds = _elapsedSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // ── Exercise Operations ───────────────────────────────────────────────────

  void addBlankExercise(String name, String muscleGroup, TrackingType trackingType) {
    final defaultUnit = _defaultIsKg ? InputUnit.kg : InputUnit.lbs;
    _exercises.add(ActiveExercise(
      name: name,
      muscleGroup: muscleGroup,
      sets: [ActiveSet(trackingType: trackingType, inputUnit: defaultUnit)],
      isExpanded: true,
    ));
    notifyListeners();
  }

  void removeExercise(int index) {
    if (index >= 0 && index < _exercises.length) {
      _exercises.removeAt(index);
      notifyListeners();
    }
  }

  void reorderExercise(int oldIndex, int newIndex) {
    final item = _exercises.removeAt(oldIndex);
    _exercises.insert(newIndex, item);
    notifyListeners();
  }

  void toggleExerciseExpanded(int index) {
    if (index >= 0 && index < _exercises.length) {
      _exercises[index].isExpanded = !_exercises[index].isExpanded;
      notifyListeners();
    }
  }

  void changeExerciseUnit(int exerciseIndex, TrackingType? newType, InputUnit? newUnit) {
    if (exerciseIndex >= 0 && exerciseIndex < _exercises.length) {
      final ex = _exercises[exerciseIndex];
      for (final s in ex.sets) {
        if (newType != null) {
          s.trackingType = newType;
          if (newType == TrackingType.bodyweight) {
            s.weight = null; // Bug 7: show 'BW' hint, not '0'
          }
        }
        if (newUnit != null) {
          s.inputUnit = newUnit;
        }
      }
      notifyListeners();
    }
  }

  void changeSingleSetUnit(
    int exerciseIndex,
    int setIndex,
    TrackingType? newType,
    InputUnit? newUnit,
  ) {
    if (exerciseIndex >= 0 && exerciseIndex < _exercises.length) {
      final ex = _exercises[exerciseIndex];
      if (setIndex >= 0 && setIndex < ex.sets.length) {
        if (newType != null) {
          ex.sets[setIndex].trackingType = newType;
          if (newType == TrackingType.bodyweight) {
            ex.sets[setIndex].weight = null;
          }
        }
        if (newUnit != null) {
          ex.sets[setIndex].inputUnit = newUnit;
        }
        notifyListeners();
      }
    }
  }

  // ── Set Operations ────────────────────────────────────────────────────────

  void addSet(int exerciseIndex) {
    if (exerciseIndex >= 0 && exerciseIndex < _exercises.length) {
      final ex = _exercises[exerciseIndex];
      final lastType = ex.sets.isNotEmpty ? ex.sets.last.trackingType : TrackingType.standard;
      final lastUnit = ex.sets.isNotEmpty ? ex.sets.last.inputUnit : (_defaultIsKg ? InputUnit.kg : InputUnit.lbs);
      ex.sets.add(ActiveSet(trackingType: lastType, inputUnit: lastUnit));
      notifyListeners();
    }
  }

  void removeSet(int exerciseIndex, int setIndex) {
    if (exerciseIndex >= 0 && exerciseIndex < _exercises.length) {
      final ex = _exercises[exerciseIndex];
      if (setIndex >= 0 && setIndex < ex.sets.length) {
        ex.sets.removeAt(setIndex);
        notifyListeners();
      }
    }
  }

  void updateSet(int exerciseIndex, int setIndex, {String? weight, String? reps, String? duration}) {
    if (exerciseIndex >= 0 && exerciseIndex < _exercises.length) {
      final ex = _exercises[exerciseIndex];
      if (setIndex >= 0 && setIndex < ex.sets.length) {
        final s = ex.sets[setIndex];
        if (weight != null) s.weight = weight;
        if (reps != null) s.reps = reps;
        if (duration != null) s.durationSecs = duration;
        notifyListeners();
      }
    }
  }

  void cycleSetType(int exerciseIndex, int setIndex) {
    if (exerciseIndex >= 0 && exerciseIndex < _exercises.length) {
      final ex = _exercises[exerciseIndex];
      if (setIndex >= 0 && setIndex < ex.sets.length) {
        final current = ex.sets[setIndex].setType;
        const order = SetType.values;
        final nextIndex = (order.indexOf(current) + 1) % order.length;
        ex.sets[setIndex].setType = order[nextIndex];
        notifyListeners();
      }
    }
  }

  void toggleSetCompletion(int exerciseIndex, int setIndex) {
    if (exerciseIndex >= 0 && exerciseIndex < _exercises.length) {
      final ex = _exercises[exerciseIndex];
      if (setIndex >= 0 && setIndex < ex.sets.length) {
        final s = ex.sets[setIndex];
        
        // If checking and empty, inherit baseline
        if (!s.isCompleted) {
          if ((s.weight == null || s.weight!.isEmpty) && s.baselineWeight != null) {
            s.weight = s.baselineWeight;
          }
          if ((s.reps == null || s.reps!.isEmpty) && s.baselineReps != null) {
            s.reps = s.baselineReps;
          }
          if ((s.durationSecs == null || s.durationSecs!.isEmpty) && s.baselineDuration != null) {
            s.durationSecs = s.baselineDuration;
          }
        }
        
        s.isCompleted = !s.isCompleted;
        notifyListeners();
      }
    }
  }

  // ── Finalization ──────────────────────────────────────────────────────────

  Future<void> finishWorkout() async {
    _timer?.cancel();
    
    // 1. Create Workout Session
    final endTime = DateTime.now();
    final actualStart = endTime.subtract(Duration(seconds: _elapsedSeconds));
    
    final session = WorkoutSession(
      routineName: _routineName,
      startedAt: actualStart,
      endedAt: endTime,
    );
    final sessionId = await _dbHelper.insertWorkoutSession(session);

    // 2. We need a routine for custom exercises if it was a blank workout.
    // For simplicity, we create a hidden "history_log" routine or just use Routine 0 if we allowed nulls.
    // But schema requires routine_id for exercises.
    // Let's create an "Ad-hoc Session [Date]" routine if there are no dbExerciseIds
    int? defaultRoutineId;

    // 3. Save all completed sets
    for (int i = 0; i < _exercises.length; i++) {
      final ex = _exercises[i];
      int exId;
      
      if (ex.dbExerciseId != null) {
        exId = ex.dbExerciseId!;
      } else {
        // Need to create an exercise. Wait, we need a routine_id.
        if (defaultRoutineId == null) {
           final r = Routine(name: '__adhoc__', createdAt: actualStart);
           defaultRoutineId = await _dbHelper.insertRoutine(r);
        }
        exId = await _dbHelper.insertExercise(Exercise(
          routineId: defaultRoutineId,
          name: ex.name,
          muscleGroup: ex.muscleGroup,
          trackingType: ex.sets.isNotEmpty ? ex.sets.first.trackingType : TrackingType.standard,
          sortOrder: i,
        ));
      }

      int setNum = 1;
      for (final s in ex.sets) {
        if (s.isCompleted) {
          final w = double.tryParse(s.weight ?? '') ?? 0.0;
          final wKg = s.inputUnit.toKg(w);
          final r = int.tryParse(s.reps ?? '') ?? 0;
          final d = int.tryParse(s.durationSecs ?? '') ?? 0;
          
          await _dbHelper.insertWorkoutSet(WorkoutSet(
            sessionId: sessionId,
            exerciseId: exId,
            setNumber: setNum,
            trackingType: s.trackingType,
            weightKg: s.trackingType != TrackingType.bodyweight ? wKg : null,
            reps: r > 0 ? r : null,
            durationSecs: d > 0 ? d : null,
            loggedAt: endTime,
          ));
          setNum++;
        }
      }
    }

    _isActive = false;
    _elapsedSeconds = 0;
    _exercises = [];
    notifyListeners();
  }
}
