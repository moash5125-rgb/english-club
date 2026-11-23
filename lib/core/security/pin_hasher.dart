import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// High-Security PIN Hasher implementing PBKDF2-HMAC-SHA256
/// with 50,000 iterations, 16-byte secure random salts,
/// and constant-time byte comparisons to eliminate timing attacks.
class PinHasher {
  static const int iterations = 50000;
  static const int keyLength = 32; // 256 bits
  static const int saltLength = 16; // 128 bits

  /// Generates a cryptographically secure 16-byte random salt as a hex string.
  static String generateSalt([int length = saltLength]) {
    final random = Random.secure();
    final saltBytes = Uint8List(length);
    for (int i = 0; i < length; i++) {
      saltBytes[i] = random.nextInt(256);
    }
    return _bytesToHex(saltBytes);
  }

  /// Hashes a PIN with PBKDF2-HMAC-SHA256.
  /// If [saltHex] is omitted, a new secure random salt is generated.
  static PinHashResult hashPin(String pin, {String? saltHex}) {
    final salt = saltHex != null ? _hexToBytes(saltHex) : _hexToBytes(generateSalt());
    final hashBytes = _pbkdf2(
      pin: pin,
      salt: salt,
      iterations: iterations,
      keyLength: keyLength,
    );
    return PinHashResult(
      hashHex: _bytesToHex(hashBytes),
      saltHex: _bytesToHex(salt),
    );
  }

  /// Verifies a PIN against an expected hash using constant-time comparison.
  static bool verifyPin({
    required String pin,
    required String saltHex,
    required String expectedHashHex,
  }) {
    try {
      final actualHash = hashPin(pin, saltHex: saltHex).hashHex;
      return constantTimeEquals(actualHash, expectedHashHex);
    } catch (_) {
      return false;
    }
  }

  /// Constant-time string comparison to prevent side-channel timing attacks.
  static bool constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }

  /// PBKDF2 with HMAC-SHA256 core routine
  static Uint8List _pbkdf2({
    required String pin,
    required Uint8List salt,
    required int iterations,
    required int keyLength,
  }) {
    final hmac = Hmac(sha256, utf8.encode(pin));
    final numBlocks = (keyLength / 32).ceil();
    final result = Uint8List(keyLength);
    var offset = 0;

    for (int block = 1; block <= numBlocks; block++) {
      final blockBytes = ByteData(4)..setUint32(0, block, Endian.big);
      final saltWithBlock = Uint8List(salt.length + 4)
        ..setRange(0, salt.length, salt)
        ..setRange(salt.length, salt.length + 4, blockBytes.buffer.asUint8List());

      var u = hmac.convert(saltWithBlock).bytes;
      final f = Uint8List.fromList(u);

      for (int iter = 1; iter < iterations; iter++) {
        u = hmac.convert(u).bytes;
        for (int i = 0; i < 32; i++) {
          f[i] ^= u[i];
        }
      }

      final copyLen = (offset + 32 > keyLength) ? keyLength - offset : 32;
      result.setRange(offset, offset + copyLen, f);
      offset += copyLen;
    }

    return result;
  }

  static String _bytesToHex(List<int> bytes) {
    final buffer = StringBuffer();
    for (final byte in bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static Uint8List _hexToBytes(String hex) {
    final cleanHex = hex.trim();
    final length = cleanHex.length;
    final bytes = Uint8List(length ~/ 2);
    for (int i = 0; i < length; i += 2) {
      bytes[i ~/ 2] = int.parse(cleanHex.substring(i, i + 2), radix: 16);
    }
    return bytes;
  }
}

class PinHashResult {
  final String hashHex;
  final String saltHex;

  const PinHashResult({
    required this.hashHex,
    required this.saltHex,
  });
}
