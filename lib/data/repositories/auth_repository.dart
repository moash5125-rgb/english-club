import 'package:uuid/uuid.dart';
import '../../core/security/pin_hasher.dart';
import '../../core/config/supabase_config.dart';
import '../local/admin_secure_storage.dart';
import '../local/app_database.dart';
import '../models/user_model.dart';
import '../sync/sync_engine.dart';

enum AuthUserType { admin, student, notFound }

class AuthLookupResult {
  final AuthUserType userType;
  final String? userId;
  final String? fullName;
  final String? username;
  final String? avatarPath;
  final UserModel? userModel;

  const AuthLookupResult({
    required this.userType,
    this.userId,
    this.fullName,
    this.username,
    this.avatarPath,
    this.userModel,
  });

  bool get exists => userType != AuthUserType.notFound;
  bool get isAdmin => userType == AuthUserType.admin;
}

class AuthVerificationResult {
  final bool isSuccess;
  final AuthUserType userType;
  final UserModel? userModel;
  final String? errorMessage;

  const AuthVerificationResult({
    required this.isSuccess,
    required this.userType,
    this.userModel,
    this.errorMessage,
  });
}

abstract class AuthRepository {
  Future<AuthLookupResult> lookupUsername(String username);
  Future<AuthVerificationResult> verifyPin(String username, String pin);
  Future<UserModel> registerStudent({
    required String fullName,
    required String username,
    required String avatarPath,
    required String pin,
  });
}

class AppAuthRepository implements AuthRepository {
  final AppDatabase _db;
  final AdminSecureStorage _adminStorage;
  final SyncEngine _syncEngine;
  final Uuid _uuid;

  AppAuthRepository({
    AppDatabase? db,
    AdminSecureStorage? adminStorage,
    SyncEngine? syncEngine,
  })  : _db = db ?? AppDatabase(),
        _adminStorage = adminStorage ?? AdminSecureStorage(),
        _syncEngine = syncEngine ?? SyncEngine(),
        _uuid = const Uuid();

  @override
  Future<AuthLookupResult> lookupUsername(String username) async {
    final cleanUsername = username.trim();
    if (cleanUsername.isEmpty) {
      return const AuthLookupResult(userType: AuthUserType.notFound);
    }

    // 1. Check Admin Credentials in Secure Storage
    final adminUsername = await _adminStorage.getAdminUsername();
    if (cleanUsername.toLowerCase() == adminUsername.toLowerCase()) {
      return AuthLookupResult(
        userType: AuthUserType.admin,
        userId: 'admin-vault-id',
        fullName: 'Academic Proctor / Admin',
        username: adminUsername,
        avatarPath: 'assets/avatars/avatar_scholar.png',
      );
    }

    // 2. Check local SQLite Database
    final localUser = await _db.getUserByUsername(cleanUsername);
    if (localUser != null) {
      return AuthLookupResult(
        userType: localUser.isAdmin ? AuthUserType.admin : AuthUserType.student,
        userId: localUser.id,
        fullName: localUser.fullName,
        username: localUser.username,
        avatarPath: localUser.avatarPath,
        userModel: localUser,
      );
    }

    // 3. If online & Supabase configured, check remote users
    if (SupabaseConfig.isConfigured) {
      final client = SupabaseConfig.client;
      if (client != null) {
        try {
          final res = await client
              .from('public_users')
              .select()
              .ilike('username', cleanUsername)
              .maybeSingle();

          if (res != null) {
            final remoteUser = UserModel.fromMap(res);
            // Cache locally
            await _db.insertUser(remoteUser.copyWith(syncStatus: 'synced'));
            return AuthLookupResult(
              userType: remoteUser.isAdmin ? AuthUserType.admin : AuthUserType.student,
              userId: remoteUser.id,
              fullName: remoteUser.fullName,
              username: remoteUser.username,
              avatarPath: remoteUser.avatarPath,
              userModel: remoteUser,
            );
          }
        } catch (_) {
          // Offline fallback
        }
      }
    }

    return const AuthLookupResult(userType: AuthUserType.notFound);
  }

  @override
  Future<AuthVerificationResult> verifyPin(String username, String pin) async {
    final cleanUsername = username.trim();

    // 1. Check Admin
    final adminUsername = await _adminStorage.getAdminUsername();
    if (cleanUsername.toLowerCase() == adminUsername.toLowerCase()) {
      final isValid = await _adminStorage.verifyAdminPin(pin);
      if (isValid) {
        return const AuthVerificationResult(
          isSuccess: true,
          userType: AuthUserType.admin,
        );
      } else {
        return const AuthVerificationResult(
          isSuccess: false,
          userType: AuthUserType.admin,
          errorMessage: 'Invalid Passcode',
        );
      }
    }

    // 2. Check local Student
    final localUser = await _db.getUserByUsername(cleanUsername);
    if (localUser != null) {
      final isValid = PinHasher.verifyPin(
        pin: pin,
        saltHex: localUser.pinSalt,
        expectedHashHex: localUser.pinHash,
      );
      if (isValid) {
        return AuthVerificationResult(
          isSuccess: true,
          userType: AuthUserType.student,
          userModel: localUser,
        );
      } else {
        return const AuthVerificationResult(
          isSuccess: false,
          userType: AuthUserType.student,
          errorMessage: 'Invalid Passcode',
        );
      }
    }

    // 3. Online RPC verification fallback
    if (SupabaseConfig.isConfigured) {
      final client = SupabaseConfig.client;
      if (client != null) {
        try {
          // Send candidate hash
          final saltRes = await client
              .from('users')
              .select('pin_salt')
              .ilike('username', cleanUsername)
              .maybeSingle();

          if (saltRes != null) {
            final salt = saltRes['pin_salt'] as String;
            final candidateHash = PinHasher.hashPin(pin, saltHex: salt).hashHex;
            final rpcRes = await client.rpc('verify_user_pin', params: {
              'p_username': cleanUsername,
              'p_pin_hash': candidateHash,
            });

            if (rpcRes != null && rpcRes['success'] == true) {
              final userData = rpcRes['user'] as Map<String, dynamic>;
              final syncedUser = UserModel.fromMap({
                ...userData,
                'pin_hash': candidateHash,
                'pin_salt': salt,
                'created_at': DateTime.now().toUtc().toIso8601String(),
                'updated_at': DateTime.now().toUtc().toIso8601String(),
                'sync_status': 'synced',
              });
              await _db.insertUser(syncedUser);
              return AuthVerificationResult(
                isSuccess: true,
                userType: syncedUser.isAdmin ? AuthUserType.admin : AuthUserType.student,
                userModel: syncedUser,
              );
            }
          }
        } catch (_) {}
      }
    }

    return const AuthVerificationResult(
      isSuccess: false,
      userType: AuthUserType.notFound,
      errorMessage: 'User not found or credentials invalid',
    );
  }

  @override
  Future<UserModel> registerStudent({
    required String fullName,
    required String username,
    required String avatarPath,
    required String pin,
  }) async {
    final cleanUsername = username.trim();

    // Check collision with Admin
    final adminUsername = await _adminStorage.getAdminUsername();
    if (cleanUsername.toLowerCase() == adminUsername.toLowerCase()) {
      throw Exception('This username is reserved for Academy Administration.');
    }

    // Check collision with existing local user
    final existingLocal = await _db.getUserByUsername(cleanUsername);
    if (existingLocal != null) {
      throw Exception('Username already registered. Please choose another.');
    }

    // Hash PIN with PBKDF2 and random 16-byte salt
    final salt = PinHasher.generateSalt();
    final hashResult = PinHasher.hashPin(pin, saltHex: salt);

    final now = DateTime.now().toUtc().toIso8601String();
    final newUser = UserModel(
      id: _uuid.v4(),
      fullName: fullName.trim(),
      username: cleanUsername,
      role: 'student',
      avatarPath: avatarPath,
      pinHash: hashResult.hashHex,
      pinSalt: hashResult.saltHex,
      stars: 0,
      trophies: 0,
      streak: 1,
      currentKidsLevel: 1,
      currentYouthLevel: 1,
      createdAt: now,
      updatedAt: now,
      syncStatus: 'pending_push',
    );

    // Save locally immediately
    await _db.insertUser(newUser);

    // Trigger sync engine asynchronously in background
    _syncEngine.triggerSync();

    return newUser;
  }
}
