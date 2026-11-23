import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:english_academy_app/data/models/user_model.dart';
import 'package:english_academy_app/data/models/level_model.dart';
import 'package:english_academy_app/data/models/exercise_model.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SQLite Database Schema & Relational Operations', () {
    late Database db;

    setUp(() async {
      db = await openDatabase(
        inMemoryDatabasePath,
        version: 1,
        onConfigure: (d) async {
          await d.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (d, v) async {
          await d.execute('''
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

          await d.execute('''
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

          await d.execute('''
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

          await d.execute('''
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

          await d.execute('''
            CREATE TABLE app_settings (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL,
              updated_at TEXT NOT NULL
            );
          ''');

          await d.execute('''
            CREATE TABLE sync_meta (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            );
          ''');
        },
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('Insert and query student user with case-insensitive username', () async {
      const user = UserModel(
        id: 'u-101',
        fullName: 'Archibald Sterling',
        username: 'Archibald.Sterling',
        pinHash: 'hash123',
        pinSalt: 'salt123',
        createdAt: '2026-11-19T10:00:00Z',
        updatedAt: '2026-11-19T10:00:00Z',
      );

      await db.insert('users', user.toMap());

      // Query with lowercase
      final queryLower = await db.query(
        'users',
        where: 'username = ? COLLATE NOCASE',
        whereArgs: ['archibald.sterling'],
      );
      expect(queryLower.length, equals(1));
      expect(queryLower.first['full_name'], equals('Archibald Sterling'));

      // Duplicate case-insensitive insert should fail
      expect(
        () async => await db.insert('users', {
          ...user.toMap(),
          'id': 'u-102',
          'username': 'ARCHIBALD.STERLING',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('Foreign key cascade deletes exercises when level is deleted', () async {
      const level = LevelModel(
        id: 'lvl-1',
        track: 'kids',
        levelNumber: 1,
        title: 'Phonics Castle',
        createdAt: '2026-11-19T10:00:00Z',
        updatedAt: '2026-11-19T10:00:00Z',
      );
      await db.insert('levels', level.toMap());

      const exercise = ExerciseModel(
        id: 'ex-1',
        levelId: 'lvl-1',
        skill: 'listening',
        type: 'quiz',
        promptText: 'Select the letter A',
        correctAnswer: 'A',
        createdAt: '2026-11-19T10:00:00Z',
        updatedAt: '2026-11-19T10:00:00Z',
      );
      await db.insert('exercises', exercise.toMap());

      final exercisesBefore = await db.query('exercises');
      expect(exercisesBefore.length, equals(1));

      // Delete parent level
      await db.delete('levels', where: 'id = ?', whereArgs: ['lvl-1']);

      final exercisesAfter = await db.query('exercises');
      expect(exercisesAfter.length, equals(0));
    });
  });
}
