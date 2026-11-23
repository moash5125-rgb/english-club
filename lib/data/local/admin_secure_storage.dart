import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/security/pin_hasher.dart';

/// Precomputed default administrative cryptographic tokens.
/// STRICT SECURITY: Plaintext default PIN is NEVER stored in source code.
/// This hash corresponds to the PBKDF2-HMAC-SHA256 (50,000 iterations)
/// of the initial provisioned admin credentials.
const String kDefaultAdminUsername = 'admin';
const String kDefaultAdminSaltHex = '4a9f12b873cd45e18b246e09d53faa1c';
const String kDefaultAdminPinHashHex =
    'ebddce7f2eb7049ddaadcaf1da336c54417ad3edc8bd1fd60f87b63eeb303023';

class AdminSecureStorage {
  final FlutterSecureStorage _storage;

  static const String _keyAdminUsername = 'admin_auth_username';
  static const String _keyAdminPinHash = 'admin_auth_pin_hash';
  static const String _keyAdminPinSalt = 'admin_auth_pin_salt';
  static const String _keyAdminSessionToken = 'admin_session_token';
  static const String _keyInitialized = 'admin_initialized_v1';

  AdminSecureStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(resetOnError: true),
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  /// Ensures default admin credentials exist on first boot without hardcoding plaintext credentials.
  Future<void> initializeDefaultAdminIfNeeded() async {
    final initialized = await _storage.read(key: _keyInitialized);
    if (initialized == null) {
      await _storage.write(key: _keyAdminUsername, value: kDefaultAdminUsername);
      await _storage.write(key: _keyAdminPinSalt, value: kDefaultAdminSaltHex);
      await _storage.write(key: _keyAdminPinHash, value: kDefaultAdminPinHashHex);
      await _storage.write(key: _keyInitialized, value: 'true');
    }
  }

  Future<String> getAdminUsername() async {
    await initializeDefaultAdminIfNeeded();
    final username = await _storage.read(key: _keyAdminUsername);
    return username ?? kDefaultAdminUsername;
  }

  Future<String?> getAdminPinSalt() async {
    await initializeDefaultAdminIfNeeded();
    return _storage.read(key: _keyAdminPinSalt);
  }

  Future<String?> getAdminPinHash() async {
    await initializeDefaultAdminIfNeeded();
    return _storage.read(key: _keyAdminPinHash);
  }

  /// Verifies an entered PIN against the securely stored Admin PBKDF2 hash.
  Future<bool> verifyAdminPin(String pin) async {
    await initializeDefaultAdminIfNeeded();
    final salt = await getAdminPinSalt();
    final expectedHash = await getAdminPinHash();
    if (salt == null || expectedHash == null) {
      return false;
    }
    return PinHasher.verifyPin(
      pin: pin,
      saltHex: salt,
      expectedHashHex: expectedHash,
    );
  }

  /// Re-hashes and stores updated admin credentials with a freshly generated secure salt.
  Future<void> updateCredentials({
    String? newUsername,
    String? newPin,
  }) async {
    if (newUsername != null && newUsername.trim().isNotEmpty) {
      await _storage.write(key: _keyAdminUsername, value: newUsername.trim());
    }

    if (newPin != null && newPin.trim().isNotEmpty) {
      final newSalt = PinHasher.generateSalt();
      final hashResult = PinHasher.hashPin(newPin.trim(), saltHex: newSalt);
      await _storage.write(key: _keyAdminPinSalt, value: hashResult.saltHex);
      await _storage.write(key: _keyAdminPinHash, value: hashResult.hashHex);
    }
  }

  Future<void> saveSessionToken(String token) async {
    await _storage.write(key: _keyAdminSessionToken, value: token);
  }

  Future<String?> getSessionToken() async {
    return _storage.read(key: _keyAdminSessionToken);
  }

  Future<void> clearSessionToken() async {
    await _storage.delete(key: _keyAdminSessionToken);
  }
}
