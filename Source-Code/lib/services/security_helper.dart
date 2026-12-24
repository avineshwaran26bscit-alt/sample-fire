import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Cryptographic helper using CSPRNG salt + PBKDF2-HMAC-SHA256 (100,000 iterations).
/// Passwords are never stored or compared in plain text.
class SecurityHelper {
  const SecurityHelper._();

  static const int defaultIterations = 100000;
  static const int derivedKeyBytes = 32;

  static String generateSalt({int byteLength = 16}) {
    final rng = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => rng.nextInt(256));
    return _toHex(bytes);
  }

  static String generateId(String prefix) {
    final rng = Random.secure();
    final rand = List<int>.generate(8, (_) => rng.nextInt(256));
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_toHex(rand)}';
  }

  /// Pure-Dart PBKDF2-HMAC-SHA256 (RFC 2898 / RFC 8018).
  static String deriveKeyHex({
    required String password,
    required String salt,
    int iterations = defaultIterations,
    int keyLength = derivedKeyBytes,
  }) {
    final passwordBytes = utf8.encode(password);
    final saltBytes = utf8.encode(salt);
    final hmac = Hmac(sha256, passwordBytes);
    const hashLen = 32;
    final blocks = (keyLength / hashLen).ceil();
    final out = <int>[];

    for (var block = 1; block <= blocks; block++) {
      final intBlock = [
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ];
      var u = hmac.convert([...saltBytes, ...intBlock]).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }
      out.addAll(t);
    }
    return _toHex(out.sublist(0, keyLength));
  }

  /// Constant-time string comparison to resist timing attacks.
  static bool constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;
    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }

  static String _toHex(List<int> bytes) {
    final sb = StringBuffer();
    for (final b in bytes) {
      sb.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }
}
