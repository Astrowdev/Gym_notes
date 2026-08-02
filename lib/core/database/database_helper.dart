import 'package:gym_notes/core/models/exercise.dart';
import 'package:gym_notes/core/models/routine.dart';
import 'package:gym_notes/core/models/workout_set.dart';
import 'package:gym_notes/core/models/workout_session.dart';
import 'package:gym_notes/core/models/tracking_type.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class ExercisePreviewRow {
  final String exerciseName;
  final double? weightKg;
  final int? reps;
  final TrackingType trackingType;
  final String muscleGroup;

  const ExercisePreviewRow({
    required this.exerciseName,
    required this.weightKg,
    required this.reps,
    required this.trackingType,
    required this.muscleGroup,
  });
}

class DatabaseHelper {
  static const String _dbName = 'gym_notes.db';
  static const int _dbVersion = 5;

  static Database? _db;

  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final String path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE exercises ADD COLUMN set_count INTEGER NOT NULL DEFAULT 3');
      await db.execute('ALTER TABLE exercises ADD COLUMN target_reps TEXT');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE workout_sessions (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        routine_name  TEXT    NOT NULL,
        started_at    TEXT    NOT NULL,
        ended_at      TEXT,
        has_pr        INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE scheduled_workouts (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        routine_id    INTEGER NOT NULL,
        scheduled_date TEXT   NOT NULL,
        FOREIGN KEY (routine_id) REFERENCES routines (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE weekly_schedule (
        day_of_week   INTEGER PRIMARY KEY,
        routine_id    INTEGER,
        time_of_day   TEXT,
        FOREIGN KEY (routine_id) REFERENCES routines (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE routines (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT    NOT NULL,
        created_at  TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exercises (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        routine_id    INTEGER NOT NULL,
        name          TEXT    NOT NULL,
        muscle_group  TEXT    NOT NULL,
        tracking_type TEXT    NOT NULL DEFAULT 'standard',
        sort_order    INTEGER NOT NULL DEFAULT 0,
        set_count     INTEGER NOT NULL DEFAULT 3,
        target_reps   TEXT,
        FOREIGN KEY (routine_id) REFERENCES routines (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_sets (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id    INTEGER,
        exercise_id   INTEGER NOT NULL,
        set_number    INTEGER NOT NULL,
        tracking_type TEXT    NOT NULL,
        weight_kg     REAL,
        plate_kg      REAL,
        bar_weight_kg REAL,
        reps          INTEGER,
        duration_secs INTEGER,
        logged_at     TEXT    NOT NULL,
        FOREIGN KEY (session_id) REFERENCES workout_sessions (id) ON DELETE CASCADE,
        FOREIGN KEY (exercise_id) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');
  }

  // ── Workout Sessions ──────────────────────────────────────────────────────

  Future<int> insertWorkoutSession(WorkoutSession session) async {
    final Database db = await database;
    return db.insert('workout_sessions', session.toMap());
  }

  Future<List<WorkoutSession>> fetchRecentSessions({int limit = 10}) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'workout_sessions',
      orderBy: 'started_at DESC',
      limit: limit,
    );
    return rows.map(WorkoutSession.fromMap).toList();
  }

  Future<List<WorkoutSession>> fetchAllWorkoutSessions() async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'workout_sessions',
      orderBy: 'started_at DESC',
    );
    return rows.map(WorkoutSession.fromMap).toList();
  }

  Future<int> updateWorkoutSession(WorkoutSession session) async {
    final Database db = await database;
    return db.update(
      'workout_sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<int> deleteWorkoutSession(int id) async {
    final Database db = await database;
    return db.delete('workout_sessions', where: 'id = ?', whereArgs: [id]);
  }

  // ── Weekly Schedule ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchWeeklySchedule() async {
    final Database db = await database;
    return db.rawQuery('''
      SELECT w.day_of_week, w.routine_id, w.time_of_day, r.name as routine_name
      FROM weekly_schedule w
      LEFT JOIN routines r ON w.routine_id = r.id
      ORDER BY w.day_of_week ASC
    ''');
  }

  Future<void> upsertWeeklySchedule(int dayOfWeek, int? routineId, String? timeOfDay) async {
    final Database db = await database;
    if (routineId == null) {
      await db.delete('weekly_schedule', where: 'day_of_week = ?', whereArgs: [dayOfWeek]);
    } else {
      await db.insert(
        'weekly_schedule',
        {
          'day_of_week': dayOfWeek,
          'routine_id': routineId,
          'time_of_day': timeOfDay,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // ── Scheduled Workouts ────────────────────────────────────────────────────

  Future<int?> fetchNextScheduledRoutineId() async {
    final Database db = await database;
    final now = DateTime.now().toIso8601String();
    final List<Map<String, dynamic>> rows = await db.query(
      'scheduled_workouts',
      where: 'scheduled_date >= ?',
      whereArgs: [now],
      orderBy: 'scheduled_date ASC',
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return rows.first['routine_id'] as int;
    }
    return null;
  }

  // ── Routines ──────────────────────────────────────────────────────────────

  Future<int> insertRoutine(Routine routine) async {
    final Database db = await database;
    return db.insert('routines', routine.toMap());
  }

  Future<List<Routine>> fetchAllRoutines() async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'routines',
      where: "name != '__adhoc__'",
      orderBy: 'created_at DESC',
    );
    return rows.map(Routine.fromMap).toList();
  }

  Future<int> updateRoutine(Routine routine) async {
    final Database db = await database;
    return db.update(
      'routines',
      routine.toMap(),
      where: 'id = ?',
      whereArgs: [routine.id],
    );
  }

  Future<int> deleteRoutine(int id) async {
    final Database db = await database;
    return db.delete('routines', where: 'id = ?', whereArgs: [id]);
  }

  // ── Exercises ─────────────────────────────────────────────────────────────

  Future<int> insertExercise(Exercise exercise) async {
    final Database db = await database;
    return db.insert('exercises', exercise.toMap());
  }

  Future<List<Exercise>> fetchExercisesForRoutine(int routineId) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'exercises',
      where: 'routine_id = ?',
      whereArgs: [routineId],
      orderBy: 'sort_order ASC',
    );
    return rows.map(Exercise.fromMap).toList();
  }

  Future<int> updateExercise(Exercise exercise) async {
    final Database db = await database;
    return db.update(
      'exercises',
      exercise.toMap(),
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
  }

  Future<int> deleteExercise(int id) async {
    final Database db = await database;
    return db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }

  // ── WorkoutSets ───────────────────────────────────────────────────────────

  Future<int> insertWorkoutSet(WorkoutSet set) async {
    final Database db = await database;
    return db.insert('workout_sets', set.toMap());
  }

  Future<List<WorkoutSet>> fetchSetsForExercise(int exerciseId) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'workout_sets',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      orderBy: 'set_number ASC',
    );
    return rows.map(WorkoutSet.fromMap).toList();
  }

  Future<List<WorkoutSet>> fetchRecentSetsForExercise(
    int exerciseId, {
    int limit = 20,
  }) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'workout_sets',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      orderBy: 'logged_at DESC',
      limit: limit,
    );
    return rows.map(WorkoutSet.fromMap).toList();
  }

  Future<int> updateWorkoutSet(WorkoutSet set) async {
    final Database db = await database;
    return db.update(
      'workout_sets',
      set.toMap(),
      where: 'id = ?',
      whereArgs: [set.id],
    );
  }

  Future<int> deleteWorkoutSet(int id) async {
    final Database db = await database;
    return db.delete('workout_sets', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<WorkoutSet>> fetchSetsForDateRange(DateTime start, DateTime end) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'workout_sets',
      where: 'logged_at >= ? AND logged_at <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'logged_at ASC',
    );
    return rows.map(WorkoutSet.fromMap).toList();
  }

  Future<List<WorkoutSet>> fetchSetsForSession(int sessionId) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'workout_sets',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'logged_at ASC',
    );
    return rows.map(WorkoutSet.fromMap).toList();
  }

  Future<List<Exercise>> fetchExercisesForSession(int sessionId) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.rawQuery('''
      SELECT DISTINCT e.* 
      FROM exercises e
      INNER JOIN workout_sets ws ON ws.exercise_id = e.id
      WHERE ws.session_id = ?
    ''', [sessionId]);
    return rows.map(Exercise.fromMap).toList();
  }

  Future<void> close() async {
    final Database db = await database;
    await db.close();
    _db = null;
  }

  // ── Exercise Preview (for Dashboard feed) ─────────────────────────────────

  /// Returns up to 3 distinct exercises logged in a session, with the
  /// first completed set's weight/reps as a preview line.
  Future<List<ExercisePreviewRow>> fetchExercisePreviewForSession(
    int sessionId,
  ) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.rawQuery('''
      SELECT
        e.name        AS exercise_name,
        e.muscle_group AS muscle_group,
        ws.tracking_type,
        ws.weight_kg,
        ws.reps
      FROM workout_sets ws
      INNER JOIN exercises e ON e.id = ws.exercise_id
      WHERE ws.session_id = ?
      GROUP BY e.id
      ORDER BY ws.set_number ASC
      LIMIT 3
    ''', [sessionId]);

    return rows.map((r) => ExercisePreviewRow(
      exerciseName: r['exercise_name'] as String,
      muscleGroup: r['muscle_group'] as String,
      weightKg: r['weight_kg'] as double?,
      reps: r['reps'] as int?,
      trackingType: TrackingTypeExtension.fromString(
        r['tracking_type'] as String,
      ),
    )).toList();
  }

  // ── Scheduled Workouts: next routine name ─────────────────────────────────

  Future<String?> fetchNextScheduledRoutineName() async {
    final Database db = await database;
    // weekly_schedule uses day_of_week 1=Mon … 7=Sun (matching DateTime.weekday)
    final today = DateTime.now().weekday; // 1=Mon … 7=Sun

    // Build an ordered list of the next 7 day indices starting from today
    final orderedDays = List.generate(7, (i) => ((today - 1 + i) % 7) + 1);

    final rows = await db.rawQuery('''
      SELECT r.name, ws.day_of_week
      FROM weekly_schedule ws
      INNER JOIN routines r ON r.id = ws.routine_id
      WHERE ws.routine_id IS NOT NULL AND r.name != '__adhoc__'
    ''');

    if (rows.isEmpty) return null;

    final scheduled = {for (final r in rows) r['day_of_week'] as int: r['name'] as String};

    for (final day in orderedDays) {
      if (scheduled.containsKey(day)) {
        return scheduled[day];
      }
    }
    return null;
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('workout_sets');
      await txn.delete('workout_sessions');
      await txn.delete('exercises');
      await txn.delete('routines');
      await txn.delete('scheduled_workouts');
      await txn.delete('weekly_schedule');
    });
  }
}

