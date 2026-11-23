import 'package:flutter_test/flutter_test.dart';
import 'package:english_academy_app/core/security/pin_hasher.dart';
import 'package:english_academy_app/data/local/admin_secure_storage.dart';

void main() {
  group('PinHasher (PBKDF2-HMAC-SHA256)', () {
    test('generateSalt returns 16-byte hex string (32 characters)', () {
      final salt1 = PinHasher.generateSalt();
      final salt2 = PinHasher.generateSalt();
      expect(salt1.length, equals(32));
      expect(salt2.length, equals(32));
      expect(salt1, isNot(equals(salt2)));
    });

    test('constantTimeEquals correctly compares equal and unequal strings', () {
      expect(PinHasher.constantTimeEquals('abcdef123456', 'abcdef123456'), isTrue);
      expect(PinHasher.constantTimeEquals('abcdef123456', 'abcdef123457'), isFalse);
      expect(PinHasher.constantTimeEquals('short', 'longer_string'), isFalse);
    });

    test('hashPin produces deterministic 256-bit (64 hex characters) hash for same salt', () {
      const pin = '987654';
      final salt = PinHasher.generateSalt();
      final hash1 = PinHasher.hashPin(pin, saltHex: salt);
      final hash2 = PinHasher.hashPin(pin, saltHex: salt);

      expect(hash1.hashHex.length, equals(64));
      expect(hash1.hashHex, equals(hash2.hashHex));
    });

    test('hashPin produces different hashes for different PINs with same salt', () {
      final salt = PinHasher.generateSalt();
      final hash1 = PinHasher.hashPin('111111', saltHex: salt);
      final hash2 = PinHasher.hashPin('222222', saltHex: salt);

      expect(hash1.hashHex, isNot(equals(hash2.hashHex)));
    });

    test('Default admin credentials validate cleanly with 123456 and reject wrong PINs', () {
      // Precomputed salt and hash stored in admin secure storage
      const defaultSalt = kDefaultAdminSaltHex;
      const defaultHash = kDefaultAdminPinHashHex;

      // 1. Verify correct provisioned PIN ('123456') validates cleanly
      final isCorrectPinValid = PinHasher.verifyPin(
        pin: '123456',
        saltHex: defaultSalt,
        expectedHashHex: defaultHash,
      );
      expect(isCorrectPinValid, isTrue, reason: 'Provisioned default PIN should validate cleanly');

      // 2. Verify that incorrect PINs fail validation
      expect(
        PinHasher.verifyPin(pin: '000000', saltHex: defaultSalt, expectedHashHex: defaultHash),
        isFalse,
      );
      expect(
        PinHasher.verifyPin(pin: '123455', saltHex: defaultSalt, expectedHashHex: defaultHash),
        isFalse,
      );
      expect(
        PinHasher.verifyPin(pin: '654321', saltHex: defaultSalt, expectedHashHex: defaultHash),
        isFalse,
      );
      expect(
        PinHasher.verifyPin(pin: '1234567', saltHex: defaultSalt, expectedHashHex: defaultHash),
        isFalse,
      );
      expect(
        PinHasher.verifyPin(pin: '', saltHex: defaultSalt, expectedHashHex: defaultHash),
        isFalse,
      );
    });
  });
}
