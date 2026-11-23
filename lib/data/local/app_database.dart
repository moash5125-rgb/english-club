import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/user_model.dart';
import '../models/level_model.dart';
import '../models/exercise_model.dart';
import '../models/user_progress_model.dart';
import 'curriculum_seeds.dart';

class AppDatabase {
  static AppDatabase? _instance;
  static Database? _database;

  AppDatabase._internal();

  factory AppDatabase() {
    _instance ??= AppDatabase._internal();
    return _instance!;
  }

  /// Initialises sqflite for desktop platforms (Windows, Linux, macOS)
  static void initializePlatform() {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    initializePlatform();

    String dbPath;
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      final docDir = await getApplicationDocumentsDirectory();
      dbPath = p.join(docDir.path, 'english_academy_app', 'english_academy.db');
      final directory = Directory(p.dirname(dbPath));
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
    } else {
      final defaultDatabasesPath = await getDatabasesPath();
      dbPath = p.join(defaultDatabasesPath, 'english_academy.db');
    }

    return await openDatabase(
      dbPath,
      version: 7,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 7) {
      // Re-seed kids track levels and complete curriculum exercises
      await db.delete('levels', where: 'track = ?', whereArgs: ['kids']);
      await _seedDefaultLevels(db);
      await db.delete('exercises', where: 'level_id LIKE ?', whereArgs: ['kids_lvl_%']);
      await _seedDefaultExercises(db);
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Users Table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        username TEXT UNIQUE NOT NULL COLLATE NOCASE,
        role TEXT NOT NULL DEFAULT 'student',
        avatar_path TEXT NOT NULL,
        pin_hash TEXT NOT NULL,
        pin_salt TEXT NOT NULL,
        stars INTEGER NOT NULL DEFAULT 0,
        trophies INTEGER NOT NULL DEFAULT 0,
        streak INTEGER NOT NULL DEFAULT 1,
        current_kids_level INTEGER NOT NULL DEFAULT 1,
        current_youth_level INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending_push'
      );
    ''');
    await db.execute('CREATE INDEX idx_local_users_username ON users (username COLLATE NOCASE);');

    // 2. Levels Table
    await db.execute('''
      CREATE TABLE levels (
        id TEXT PRIMARY KEY,
        track TEXT NOT NULL,
        level_number INTEGER NOT NULL,
        title TEXT NOT NULL,
        map_x REAL NOT NULL DEFAULT 0.0,
        map_y REAL NOT NULL DEFAULT 0.0,
        is_unlocked_by_default INTEGER NOT NULL DEFAULT 0,
        version INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      );
    ''');
    await db.execute('CREATE INDEX idx_local_levels_track ON levels (track, level_number);');
    await db.execute('CREATE INDEX idx_local_levels_updated ON levels (updated_at);');

    // 3. Exercises Table
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY,
        level_id TEXT NOT NULL,
        skill TEXT NOT NULL,
        type TEXT NOT NULL,
        prompt_text TEXT NOT NULL,
        audio_text TEXT,
        options_json TEXT,
        correct_answer TEXT NOT NULL,
        order_index INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (level_id) REFERENCES levels (id) ON DELETE CASCADE
      );
    ''');
    await db.execute('CREATE INDEX idx_local_exercises_level ON exercises (level_id);');
    await db.execute('CREATE INDEX idx_local_exercises_skill ON exercises (skill);');

    // 4. User Progress Table
    await db.execute('''
      CREATE TABLE user_progress (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        level_id TEXT NOT NULL,
        skill TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        score INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending_push',
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (level_id) REFERENCES levels (id) ON DELETE CASCADE,
        UNIQUE (user_id, level_id, skill)
      );
    ''');
    await db.execute('CREATE INDEX idx_local_progress_user ON user_progress (user_id);');

    // 5. App Settings Table
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    ''');

    // 6. Sync Metadata Table (Tracks Delta Sync timestamps)
    await db.execute('''
      CREATE TABLE sync_meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      );
    ''');

    // Seed default settings
    final now = DateTime.now().toUtc().toIso8601String();
    await db.insert('app_settings', {
      'key': 'business_coming_soon',
      'value': 'true',
      'updated_at': now,
    });

    // Seed default levels
    await _seedDefaultLevels(db);

    // Seed default exercises
    await _seedDefaultExercises(db);
  }

  Future<void> _seedDefaultExercises(Database db) async {
    final exercises = CurriculumSeeds.generateAllExercises();
    final batch = db.batch();
    for (final exercise in exercises) {
      batch.insert(
        'exercises',
        exercise.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> _seedDefaultLevels(Database db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final batch = db.batch();

    // Kids Track (5 Progressive Levels on Phonics Island)
    final kidsData = [
      {'num': 1, 'title': 'Phonics Island (A–Z)', 'x': 0.46, 'y': 0.82, 'unlocked': 1},
      {'num': 2, 'title': 'Short Vowels Meadow', 'x': 0.64, 'y': 0.52, 'unlocked': 0},
      {'num': 3, 'title': 'Long Vowels Valley', 'x': 0.38, 'y': 0.34, 'unlocked': 0},
      {'num': 4, 'title': 'Blends & Digraphs Jungle', 'x': 0.66, 'y': 0.22, 'unlocked': 0},
      {'num': 5, 'title': 'Phonics Castle Summit', 'x': 0.48, 'y': 0.10, 'unlocked': 0},
    ];

    for (final item in kidsData) {
      batch.insert(
        'levels',
        {
          'id': 'kids_lvl_${item['num']}',
          'track': 'kids',
          'level_number': item['num'],
          'title': item['title'],
          'map_x': item['x'],
          'map_y': item['y'],
          'is_unlocked_by_default': item['unlocked'],
          'version': 1,
          'created_at': now,
          'updated_at': now,
          'deleted_at': null,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    // Youth Track (10 Levels)
    final youthData = [
      {'num': 1, 'title': 'Harbor Gate', 'x': 0.41, 'y': 0.80, 'unlocked': 1},
      {'num': 2, 'title': 'Neon Bridge', 'x': 0.55, 'y': 0.72, 'unlocked': 0},
      {'num': 3, 'title': 'Downtown Pulse', 'x': 0.37, 'y': 0.64, 'unlocked': 0},
      {'num': 4, 'title': 'Midtown Line', 'x': 0.54, 'y': 0.56, 'unlocked': 0},
      {'num': 5, 'title': 'West Avenue', 'x': 0.34, 'y': 0.48, 'unlocked': 0},
      {'num': 6, 'title': 'Central Park East', 'x': 0.59, 'y': 0.41, 'unlocked': 0},
      {'num': 7, 'title': 'Skyline Highway', 'x': 0.34, 'y': 0.34, 'unlocked': 0},
      {'num': 8, 'title': 'Cyber Junction', 'x': 0.66, 'y': 0.27, 'unlocked': 0},
      {'num': 9, 'title': 'North Loop', 'x': 0.49, 'y': 0.19, 'unlocked': 0},
      {'num': 10, 'title': 'Apex Summit', 'x': 0.62, 'y': 0.11, 'unlocked': 0},
    ];

    for (final item in youthData) {
      batch.insert(
        'levels',
        {
          'id': 'youth_lvl_${item['num']}',
          'track': 'youth',
          'level_number': item['num'],
          'title': item['title'],
          'map_x': item['x'],
          'map_y': item['y'],
          'is_unlocked_by_default': item['unlocked'],
          'version': 1,
          'created_at': now,
          'updated_at': now,
          'deleted_at': null,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  // ===========================================================================
  // USERS CRUD
  // ===========================================================================

  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserModel?> getUserByUsername(String username) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'username = ? COLLATE NOCASE',
      whereArgs: [username.trim()],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return UserModel.fromMap(results.first);
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return UserModel.fromMap(results.first);
  }

  Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<List<UserModel>> getPendingUsersToSync() async {
    final db = await database;
    final results = await db.query(
      'users',
      where: "sync_status = 'pending_push'",
    );
    return results.map((m) => UserModel.fromMap(m)).toList();
  }

  Future<void> markUserSynced(String id) async {
    final db = await database;
    await db.update(
      'users',
      {'sync_status': 'synced'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===========================================================================
  // LEVELS & EXERCISES CRUD
  // ===========================================================================

  Future<void> upsertLevels(List<LevelModel> levels) async {
    final db = await database;
    final batch = db.batch();
    for (final level in levels) {
      batch.insert(
        'levels',
        level.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<LevelModel>> getLevelsByTrack(String track) async {
    final db = await database;
    var results = await db.query(
      'levels',
      where: 'track = ? AND deleted_at IS NULL',
      whereArgs: [track],
      orderBy: 'level_number ASC',
    );
    if (results.isEmpty) {
      await _seedDefaultLevels(db);
      results = await db.query(
        'levels',
        where: 'track = ? AND deleted_at IS NULL',
        whereArgs: [track],
        orderBy: 'level_number ASC',
      );
    }
    return results.map((m) => LevelModel.fromMap(m)).toList();
  }

  Future<void> upsertExercises(List<ExerciseModel> exercises) async {
    final db = await database;
    final batch = db.batch();
    for (final exercise in exercises) {
      batch.insert(
        'exercises',
        exercise.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<ExerciseModel>> getExercisesByLevel(String levelId, {String? skill}) async {
    final db = await database;
    var results = await db.query(
      'exercises',
      where: skill != null
          ? 'level_id = ? AND skill = ? AND deleted_at IS NULL'
          : 'level_id = ? AND deleted_at IS NULL',
      whereArgs: skill != null ? [levelId, skill] : [levelId],
      orderBy: 'order_index ASC',
    );
    if (results.isEmpty) {
      final countResult = await db.rawQuery('SELECT COUNT(*) as count FROM exercises');
      final count = countResult.isNotEmpty ? (countResult.first['count'] as int?) : 0;
      if (count == null || count == 0) {
        await _seedDefaultExercises(db);
        results = await db.query(
          'exercises',
          where: skill != null
              ? 'level_id = ? AND skill = ? AND deleted_at IS NULL'
              : 'level_id = ? AND deleted_at IS NULL',
          whereArgs: skill != null ? [levelId, skill] : [levelId],
          orderBy: 'order_index ASC',
        );
      }
    }
    return results.map((m) => ExerciseModel.fromMap(m)).toList();
  }

  // ===========================================================================
  // PROGRESS CRUD
  // ===========================================================================

  Future<void> upsertUserProgress(UserProgressModel progress) async {
    final db = await database;
    await db.insert(
      'user_progress',
      progress.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<UserProgressModel>> getUserProgress(String userId) async {
    final db = await database;
    final results = await db.query(
      'user_progress',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return results.map((m) => UserProgressModel.fromMap(m)).toList();
  }

  Future<List<UserProgressModel>> getLevelProgress(String userId, String levelId) async {
    final db = await database;
    final results = await db.query(
      'user_progress',
      where: 'user_id = ? AND level_id = ?',
      whereArgs: [userId, levelId],
    );
    return results.map((m) => UserProgressModel.fromMap(m)).toList();
  }

  Future<List<UserProgressModel>> getPendingProgressToSync() async {
    final db = await database;
    final results = await db.query(
      'user_progress',
      where: "sync_status = 'pending_push'",
    );
    return results.map((m) => UserProgressModel.fromMap(m)).toList();
  }

  Future<void> markProgressSynced(String id) async {
    final db = await database;
    await db.update(
      'user_progress',
      {'sync_status': 'synced'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ===========================================================================
  // SETTINGS & SYNC META
  // ===========================================================================

  Future<String?> getSetting(String key) async {
    final db = await database;
    final results = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return results.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.insert(
      'app_settings',
      {'key': key, 'value': value, 'updated_at': now},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getLastPullTimestamp() async {
    final db = await database;
    final results = await db.query(
      'sync_meta',
      where: "key = 'last_pull_timestamp'",
      limit: 1,
    );
    if (results.isEmpty) return null;
    return results.first['value'] as String?;
  }

  Future<void> setLastPullTimestamp(String timestamp) async {
    final db = await database;
    await db.insert(
      'sync_meta',
      {'key': 'last_pull_timestamp', 'value': timestamp},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ===========================================================================
  // ADMIN DASHBOARD QUERIES & STATS
  // ===========================================================================

  Future<int> getTotalStudentsCount() async {
    final db = await database;
    final res = await db.rawQuery("SELECT COUNT(*) as c FROM users WHERE role = 'student' AND deleted_at IS NULL");
    return res.isNotEmpty ? (res.first['c'] as int? ?? 0) : 0;
  }

  Future<int> getTrackLevelsCount(String track) async {
    final db = await database;
    final res = await db.rawQuery("SELECT COUNT(*) as c FROM levels WHERE track = ? AND deleted_at IS NULL", [track]);
    return res.isNotEmpty ? (res.first['c'] as int? ?? 0) : 0;
  }

  Future<int> getTotalExercisesCount() async {
    final db = await database;
    final res = await db.rawQuery("SELECT COUNT(*) as c FROM exercises WHERE deleted_at IS NULL");
    return res.isNotEmpty ? (res.first['c'] as int? ?? 0) : 0;
  }

  Future<List<UserModel>> getAllStudents() async {
    final db = await database;
    final res = await db.query(
      'users',
      where: "role = 'student' AND deleted_at IS NULL",
      orderBy: 'created_at DESC',
    );
    return res.map((m) => UserModel.fromMap(m)).toList();
  }

  Future<void> deleteStudent(String studentId) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update('users', {
      'deleted_at': now,
      'sync_status': 'pending_push',
    }, where: 'id = ?', whereArgs: [studentId]);
    await db.delete('user_progress', where: 'user_id = ?', whereArgs: [studentId]);
  }

  Future<void> resetStudentProgress(String studentId) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.delete('user_progress', where: 'user_id = ?', whereArgs: [studentId]);
    await db.update('users', {
      'stars': 0,
      'trophies': 0,
      'current_kids_level': 1,
      'current_youth_level': 1,
      'updated_at': now,
      'sync_status': 'pending_push',
    }, where: 'id = ?', whereArgs: [studentId]);
  }

  Future<void> insertLevel(LevelModel level) async {
    final db = await database;
    await db.insert('levels', level.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateLevel(LevelModel level) async {
    final db = await database;
    await db.update('levels', level.toMap(), where: 'id = ?', whereArgs: [level.id]);
  }

  Future<void> deleteLevel(String levelId) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update('levels', {
      'deleted_at': now,
      'sync_status': 'pending_push',
    }, where: 'id = ?', whereArgs: [levelId]);
  }

  Future<void> insertExercise(ExerciseModel exercise) async {
    final db = await database;
    await db.insert('exercises', exercise.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateExercise(ExerciseModel exercise) async {
    final db = await database;
    await db.update('exercises', exercise.toMap(), where: 'id = ?', whereArgs: [exercise.id]);
  }

  Future<void> deleteExercise(String exerciseId) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update('exercises', {
      'deleted_at': now,
      'sync_status': 'pending_push',
    }, where: 'id = ?', whereArgs: [exerciseId]);
  }

  Future<int> getPendingSyncCount() async {
    final db = await database;
    final u = await db.rawQuery("SELECT COUNT(*) as c FROM users WHERE sync_status = 'pending_push'");
    final p = await db.rawQuery("SELECT COUNT(*) as c FROM user_progress WHERE sync_status = 'pending_push'");
    final l = await db.rawQuery("SELECT COUNT(*) as c FROM levels WHERE sync_status = 'pending_push'");
    final e = await db.rawQuery("SELECT COUNT(*) as c FROM exercises WHERE sync_status = 'pending_push'");
    final countU = u.isNotEmpty ? (u.first['c'] as int? ?? 0) : 0;
    final countP = p.isNotEmpty ? (p.first['c'] as int? ?? 0) : 0;
    final countL = l.isNotEmpty ? (l.first['c'] as int? ?? 0) : 0;
    final countE = e.isNotEmpty ? (e.first['c'] as int? ?? 0) : 0;
    return countU + countP + countL + countE;
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
