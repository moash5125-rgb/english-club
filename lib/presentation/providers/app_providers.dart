import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_themes.dart';
import '../../data/local/app_database.dart';
import '../../data/local/admin_secure_storage.dart';
import '../../data/sync/sync_engine.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/admin_auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/curriculum_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/settings_repository.dart';

// Database & Storage Providers
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final adminSecureStorageProvider = Provider<AdminSecureStorage>((ref) {
  return AdminSecureStorage();
});

// Sync Engine Provider
final syncEngineProvider = Provider<SyncEngine>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final engine = SyncEngine(db: db);
  engine.initialize();
  ref.onDispose(() => engine.dispose());
  return engine;
});

final syncStateProvider = StreamProvider<SyncConnectionState>((ref) {
  final engine = ref.watch(syncEngineProvider);
  return engine.statusStream;
});

// Repository Providers
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final adminStorage = ref.watch(adminSecureStorageProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  return AppAuthRepository(
    db: db,
    adminStorage: adminStorage,
    syncEngine: syncEngine,
  );
});

final adminAuthRepositoryProvider = Provider<AdminAuthRepository>((ref) {
  final adminStorage = ref.watch(adminSecureStorageProvider);
  return AppAdminAuthRepository(storage: adminStorage);
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  return AppUserRepository(db: db, syncEngine: syncEngine);
});

final curriculumRepositoryProvider = Provider<CurriculumRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AppCurriculumRepository(db: db);
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  return AppProgressRepository(db: db, syncEngine: syncEngine);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AppSettingsRepository(db: db);
});

final businessComingSoonProvider = FutureProvider<bool>((ref) async {
  final settingsRepo = ref.watch(settingsRepositoryProvider);
  final val = await settingsRepo.getSetting('business_coming_soon');
  return val == null || val == 'true';
});

// Active Session State
class SessionState {
  final UserModel? user;
  final bool isAdmin;
  final bool isAuthenticated;

  const SessionState({
    this.user,
    this.isAdmin = false,
    this.isAuthenticated = false,
  });
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  void setStudentUser(UserModel user) {
    state = SessionState(user: user, isAdmin: false, isAuthenticated: true);
  }

  void updateUser(UserModel user) {
    if (state.isAuthenticated) {
      state = SessionState(
        user: user,
        isAdmin: state.isAdmin,
        isAuthenticated: true,
      );
    }
  }

  void awardStars(int stars) {
    if (state.user != null) {
      final updated = state.user!.copyWith(stars: state.user!.stars + stars);
      updateUser(updated);
    }
  }

  void setAdminUser() {
    state = SessionState(
      isAdmin: true,
      isAuthenticated: true,
      user: UserModel(
        id: 'admin',
        fullName: 'Super Administrator',
        username: 'admin',
        role: 'admin',
        avatarPath: 'assets/avatars/avatar_lion.png',
        pinHash: '',
        pinSalt: '',
        stars: 999,
        trophies: 99,
        streak: 30,
        currentKidsLevel: 5,
        currentYouthLevel: 10,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        updatedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  void logout() {
    state = const SessionState();
  }
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

// Dynamic Active Theme Provider
class ActiveThemeNotifier extends Notifier<AppTrackTheme> {
  @override
  AppTrackTheme build() => AppTrackTheme.luxuryEmerald;

  void setTheme(AppTrackTheme theme) => state = theme;
}

final activeThemeTrackProvider =
    NotifierProvider<ActiveThemeNotifier, AppTrackTheme>(ActiveThemeNotifier.new);
