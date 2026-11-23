import '../local/app_database.dart';

abstract class SettingsRepository {
  Future<String?> getSetting(String key);
  Future<void> setSetting(String key, String value);
}

class AppSettingsRepository implements SettingsRepository {
  final AppDatabase _db;

  AppSettingsRepository({AppDatabase? db}) : _db = db ?? AppDatabase();

  @override
  Future<String?> getSetting(String key) {
    return _db.getSetting(key);
  }

  @override
  Future<void> setSetting(String key, String value) {
    return _db.setSetting(key, value);
  }
}
