import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/config/supabase_config.dart';
import '../local/app_database.dart';
import '../models/level_model.dart';
import '../models/exercise_model.dart';

enum SyncConnectionState {
  offline,
  online,
  syncing,
  synced,
  error,
}

class SyncEngine {
  final AppDatabase _db;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  SyncConnectionState _state = SyncConnectionState.offline;
  DateTime? _lastSyncedTime;
  String? _lastError;

  final _statusController = StreamController<SyncConnectionState>.broadcast();
  Stream<SyncConnectionState> get statusStream => _statusController.stream;
  SyncConnectionState get currentState => _state;
  DateTime? get lastSyncedTime => _lastSyncedTime;
  String? get lastError => _lastError;

  SyncEngine({
    AppDatabase? db,
    Connectivity? connectivity,
  })  : _db = db ?? AppDatabase(),
        _connectivity = connectivity ?? Connectivity();

  void initialize() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      final isConnected = results.any((r) => r != ConnectivityResult.none);
      if (isConnected) {
        _updateState(SyncConnectionState.online);
        triggerSync();
      } else {
        _updateState(SyncConnectionState.offline);
      }
    });

    // Check initial connectivity
    _connectivity.checkConnectivity().then((results) {
      final isConnected = results.any((r) => r != ConnectivityResult.none);
      if (isConnected) {
        _updateState(SyncConnectionState.online);
        triggerSync();
      } else {
        _updateState(SyncConnectionState.offline);
      }
    });
  }

  void _updateState(SyncConnectionState newState) {
    _state = newState;
    _statusController.add(newState);
  }

  /// Triggers a sync cycle (Push pending local writes -> Delta pull latest curriculum)
  Future<void> triggerSync() async {
    if (!SupabaseConfig.isConfigured) {
      // Supabase is not configured; running in 100% offline standalone mode.
      return;
    }

    final client = SupabaseConfig.client;
    if (client == null) return;

    if (_state == SyncConnectionState.syncing) return;
    _updateState(SyncConnectionState.syncing);

    try {
      // 1. PUSH: Sync pending users
      final pendingUsers = await _db.getPendingUsersToSync();
      for (final user in pendingUsers) {
        try {
          final res = await client.rpc('register_student', params: {
            'p_id': user.id,
            'p_full_name': user.fullName,
            'p_username': user.username,
            'p_avatar_path': user.avatarPath,
            'p_pin_hash': user.pinHash,
            'p_pin_salt': user.pinSalt,
          });
          if (res != null && res['success'] == true) {
            await _db.markUserSynced(user.id);
          }
        } catch (_) {
          // Keep as pending_push to retry on next cycle
        }
      }

      // 2. PUSH: Sync pending progress
      final pendingProgress = await _db.getPendingProgressToSync();
      for (final progress in pendingProgress) {
        try {
          await client.from('user_progress').upsert({
            'id': progress.id,
            'user_id': progress.userId,
            'level_id': progress.levelId,
            'skill': progress.skill,
            'completed': progress.completed,
            'score': progress.score,
            'updated_at': progress.updatedAt,
          });
          await _db.markProgressSynced(progress.id);
        } catch (_) {
          // Keep as pending_push to retry later
        }
      }

      // 3. PULL: Delta sync for Levels
      final lastPull = await _db.getLastPullTimestamp();
      var levelsQuery = client.from('levels').select();
      if (lastPull != null && lastPull.isNotEmpty) {
        levelsQuery = levelsQuery.gt('updated_at', lastPull);
      }
      final levelsData = await levelsQuery;
      if (levelsData.isNotEmpty) {
        final newLevels = levelsData
            .map((m) => LevelModel.fromMap(m))
            .toList();
        await _db.upsertLevels(newLevels);
      }

      // 4. PULL: Delta sync for Exercises
      var exercisesQuery = client.from('exercises').select();
      if (lastPull != null && lastPull.isNotEmpty) {
        exercisesQuery = exercisesQuery.gt('updated_at', lastPull);
      }
      final exercisesData = await exercisesQuery;
      if (exercisesData.isNotEmpty) {
        final newExercises = exercisesData
            .map((m) => ExerciseModel.fromMap(m))
            .toList();
        await _db.upsertExercises(newExercises);
      }

      // 5. PULL: App Settings
      final settingsData = await client.from('app_settings').select();
      if (settingsData.isNotEmpty) {
        for (final item in settingsData) {
          await _db.setSetting(item['key'] as String, item['value'] as String);
        }
      }

      // Record latest pull timestamp
      final currentUtc = DateTime.now().toUtc().toIso8601String();
      await _db.setLastPullTimestamp(currentUtc);

      _lastSyncedTime = DateTime.now();
      _lastError = null;
      _updateState(SyncConnectionState.synced);
    } catch (e) {
      _lastError = e.toString();
      _updateState(SyncConnectionState.online);
    }
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _statusController.close();
  }
}
