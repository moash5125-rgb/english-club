import '../local/app_database.dart';
import '../models/user_model.dart';
import '../models/user_progress_model.dart';
import '../sync/sync_engine.dart';

class LevelUnlockResult {
  final bool isSkillCompleted;
  final bool isLevelUnlocked;
  final int? newLevelNumber;
  final int starsEarned;
  final int totalStars;
  final int totalTrophies;
  final UserModel updatedUser;

  const LevelUnlockResult({
    required this.isSkillCompleted,
    required this.isLevelUnlocked,
    this.newLevelNumber,
    required this.starsEarned,
    required this.totalStars,
    required this.totalTrophies,
    required this.updatedUser,
  });
}

abstract class ProgressRepository {
  Future<void> recordProgress(UserProgressModel progress);
  Future<List<UserProgressModel>> getUserProgress(String userId);
  Future<List<UserProgressModel>> getLevelProgress(String userId, String levelId);
  Future<LevelUnlockResult> completeSkillAndCheckLevelUnlock({
    required String userId,
    required String levelId,
    required String track,
    required int levelNumber,
    required String skill,
    required int score,
    int starsEarned = 10,
  });
}

class AppProgressRepository implements ProgressRepository {
  final AppDatabase _db;
  final SyncEngine _syncEngine;

  AppProgressRepository({
    AppDatabase? db,
    SyncEngine? syncEngine,
  })  : _db = db ?? AppDatabase(),
        _syncEngine = syncEngine ?? SyncEngine();

  @override
  Future<void> recordProgress(UserProgressModel progress) async {
    await _db.upsertUserProgress(progress);
    _syncEngine.triggerSync();
  }

  @override
  Future<List<UserProgressModel>> getUserProgress(String userId) {
    return _db.getUserProgress(userId);
  }

  @override
  Future<List<UserProgressModel>> getLevelProgress(String userId, String levelId) {
    return _db.getLevelProgress(userId, levelId);
  }

  @override
  Future<LevelUnlockResult> completeSkillAndCheckLevelUnlock({
    required String userId,
    required String levelId,
    required String track,
    required int levelNumber,
    required String skill,
    required int score,
    int starsEarned = 10,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();

    // 1. Record skill completion in user_progress
    final progressId = '${userId}_${levelId}_$skill';
    final progress = UserProgressModel(
      id: progressId,
      userId: userId,
      levelId: levelId,
      skill: skill,
      completed: true,
      score: score,
      updatedAt: now,
      syncStatus: 'pending_push',
    );
    await _db.upsertUserProgress(progress);

    // 2. Fetch current user
    final user = await _db.getUserById(userId);
    if (user == null) {
      throw StateError('User with ID $userId not found.');
    }

    // 3. Check level progress for all 4 skills
    final levelProgressList = await _db.getLevelProgress(userId, levelId);
    final completedSkills = levelProgressList
        .where((p) => p.completed)
        .map((p) => p.skill.toLowerCase())
        .toSet();

    const requiredSkills = {'listening', 'speaking', 'reading', 'writing'};
    final isLevelMastered = requiredSkills.every((s) => completedSkills.contains(s));

    bool isLevelUnlocked = false;
    int? nextLevelNumber;
    int newStars = user.stars + starsEarned;
    int newTrophies = user.trophies;
    int newKidsLevel = user.currentKidsLevel;
    int newYouthLevel = user.currentYouthLevel;

    if (isLevelMastered) {
      newTrophies += 1;
      if (track == 'kids') {
        if (levelNumber >= user.currentKidsLevel && user.currentKidsLevel < 10) {
          newKidsLevel = levelNumber + 1;
          nextLevelNumber = newKidsLevel;
          isLevelUnlocked = true;
        }
      } else if (track == 'youth') {
        if (levelNumber >= user.currentYouthLevel && user.currentYouthLevel < 10) {
          newYouthLevel = levelNumber + 1;
          nextLevelNumber = newYouthLevel;
          isLevelUnlocked = true;
        }
      }
    }

    // 4. Update User with new stars, trophies, unlocked levels
    final updatedUser = user.copyWith(
      stars: newStars,
      trophies: newTrophies,
      currentKidsLevel: newKidsLevel,
      currentYouthLevel: newYouthLevel,
      updatedAt: now,
      syncStatus: 'pending_push',
    );
    await _db.updateUser(updatedUser);

    // 5. Trigger cloud sync in background
    _syncEngine.triggerSync();

    return LevelUnlockResult(
      isSkillCompleted: true,
      isLevelUnlocked: isLevelUnlocked,
      newLevelNumber: nextLevelNumber,
      starsEarned: starsEarned,
      totalStars: newStars,
      totalTrophies: newTrophies,
      updatedUser: updatedUser,
    );
  }
}
