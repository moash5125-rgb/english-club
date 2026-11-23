import '../../core/config/supabase_config.dart';
import '../local/admin_secure_storage.dart';

abstract class AdminAuthRepository {
  Future<String> getAdminUsername();
  Future<bool> verifyAdminPin(String pin);
  Future<void> updateAdminCredentials({
    required String currentPin,
    String? newUsername,
    String? newPin,
  });
}

class AppAdminAuthRepository implements AdminAuthRepository {
  final AdminSecureStorage _storage;

  AppAdminAuthRepository({AdminSecureStorage? storage})
      : _storage = storage ?? AdminSecureStorage();

  @override
  Future<String> getAdminUsername() async {
    return _storage.getAdminUsername();
  }

  @override
  Future<bool> verifyAdminPin(String pin) async {
    return _storage.verifyAdminPin(pin);
  }

  @override
  Future<void> updateAdminCredentials({
    required String currentPin,
    String? newUsername,
    String? newPin,
  }) async {
    final isValid = await _storage.verifyAdminPin(currentPin);
    if (!isValid) {
      throw Exception('Current admin passcode is invalid.');
    }

    final oldSalt = await _storage.getAdminPinSalt();
    final oldHash = await _storage.getAdminPinHash();

    // Re-hash and update locally in secure storage
    await _storage.updateCredentials(
      newUsername: newUsername,
      newPin: newPin,
    );

    // If online and Supabase is configured, sync update via RPC
    if (SupabaseConfig.isConfigured && oldHash != null && oldSalt != null) {
      final client = SupabaseConfig.client;
      if (client != null) {
        try {
          String? updatedPinHash;
          String? updatedPinSalt;
          if (newPin != null && newPin.isNotEmpty) {
            updatedPinSalt = await _storage.getAdminPinSalt();
            updatedPinHash = await _storage.getAdminPinHash();
          }

          await client.rpc('update_admin_credentials', params: {
            'p_old_pin_hash': oldHash,
            'p_new_username': newUsername,
            'p_new_pin_hash': updatedPinHash,
            'p_new_pin_salt': updatedPinSalt,
          });
        } catch (_) {
          // Local update succeeded, remote sync failed or offline
        }
      }
    }
  }
}
