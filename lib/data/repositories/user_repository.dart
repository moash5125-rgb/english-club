import '../local/app_database.dart';
import '../models/user_model.dart';
import '../sync/sync_engine.dart';

abstract class UserRepository {
  Future<UserModel?> getUserById(String id);
  Future<void> updateUser(UserModel user);
}

class AppUserRepository implements UserRepository {
  final AppDatabase _db;
  final SyncEngine _syncEngine;

  AppUserRepository({
    AppDatabase? db,
    SyncEngine? syncEngine,
  })  : _db = db ?? AppDatabase(),
        _syncEngine = syncEngine ?? SyncEngine();

  @override
  Future<UserModel?> getUserById(String id) {
    return _db.getUserById(id);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final updated = user.copyWith(
      updatedAt: DateTime.now().toUtc().toIso8601String(),
      syncStatus: 'pending_push',
    );
    await _db.updateUser(updated);
    _syncEngine.triggerSync();
  }
}
