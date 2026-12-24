import 'package:flutter_test/flutter_test.dart';
import 'package:firewise_awareness/services/security_helper.dart';

void main() {
  group('SecurityHelper', () {
    test('generateSalt produces unique hex strings of requested length', () {
      final s1 = SecurityHelper.generateSalt(byteLength: 16);
      final s2 = SecurityHelper.generateSalt(byteLength: 16);
      expect(s1.length, 32);
      expect(s2.length, 32);
      expect(s1, isNot(equals(s2)));
    });

    test('PBKDF2-HMAC-SHA256 is deterministic for same password and salt', () {
      const salt = '00112233445566778899aabbccddeeff';
      final h1 = SecurityHelper.deriveKeyHex(
        password: 'password123',
        salt: salt,
        iterations: 1000,
      );
      final h2 = SecurityHelper.deriveKeyHex(
        password: 'password123',
        salt: salt,
        iterations: 1000,
      );
      final h3 = SecurityHelper.deriveKeyHex(
        password: 'wrongpassword',
        salt: salt,
        iterations: 1000,
      );
      expect(h1, equals(h2));
      expect(h1, isNot(equals(h3)));
      expect(h1.length, 64);
    });

    test('constantTimeEquals compares accurately', () {
      expect(SecurityHelper.constantTimeEquals('abcdef', 'abcdef'), isTrue);
      expect(SecurityHelper.constantTimeEquals('abcdef', 'abcdeg'), isFalse);
      expect(SecurityHelper.constantTimeEquals('short', 'longer'), isFalse);
    });
  });
}
