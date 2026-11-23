import '../local/app_database.dart';
import '../models/level_model.dart';
import '../models/exercise_model.dart';

abstract class CurriculumRepository {
  Future<List<LevelModel>> getLevels(String track);
  Future<List<ExerciseModel>> getExercises(String levelId, {String? skill});
  Future<void> saveLevels(List<LevelModel> levels);
  Future<void> saveExercises(List<ExerciseModel> exercises);
  Future<void> insertLevel(LevelModel level);
  Future<void> updateLevel(LevelModel level);
  Future<void> deleteLevel(String levelId);
  Future<void> insertExercise(ExerciseModel exercise);
  Future<void> updateExercise(ExerciseModel exercise);
  Future<void> deleteExercise(String exerciseId);
}

class AppCurriculumRepository implements CurriculumRepository {
  final AppDatabase _db;

  AppCurriculumRepository({AppDatabase? db}) : _db = db ?? AppDatabase();

  @override
  Future<List<LevelModel>> getLevels(String track) {
    return _db.getLevelsByTrack(track);
  }

  @override
  Future<List<ExerciseModel>> getExercises(String levelId, {String? skill}) {
    return _db.getExercisesByLevel(levelId, skill: skill);
  }

  @override
  Future<void> saveLevels(List<LevelModel> levels) {
    return _db.upsertLevels(levels);
  }

  @override
  Future<void> saveExercises(List<ExerciseModel> exercises) {
    return _db.upsertExercises(exercises);
  }

  @override
  Future<void> insertLevel(LevelModel level) {
    return _db.insertLevel(level);
  }

  @override
  Future<void> updateLevel(LevelModel level) {
    return _db.updateLevel(level);
  }

  @override
  Future<void> deleteLevel(String levelId) {
    return _db.deleteLevel(levelId);
  }

  @override
  Future<void> insertExercise(ExerciseModel exercise) {
    return _db.insertExercise(exercise);
  }

  @override
  Future<void> updateExercise(ExerciseModel exercise) {
    return _db.updateExercise(exercise);
  }

  @override
  Future<void> deleteExercise(String exerciseId) {
    return _db.deleteExercise(exerciseId);
  }
}
