import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_account.dart';
import 'database_service.dart';
import 'security_helper.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Manages local user registration, salted PBKDF2 login verification,
/// and encrypted session storage via Android Keystore (flutter_secure_storage).
class AuthService {
  AuthService({
    DatabaseService? db,
    FlutterSecureStorage? secureStorage,
  })  : _db = db ?? DatabaseService.instance,
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _sessionUserIdKey = 'firewise_session_user_id';
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final DatabaseService _db;
  final FlutterSecureStorage _secureStorage;

  Future<UserAccount?> restoreSession() async {
    final userId = await _secureStorage.read(key: _sessionUserIdKey);
    if (userId == null || userId.isEmpty) return null;
    return _db.getUserById(userId);
  }

  Future<UserAccount> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final cleanName = fullName.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.length < 2) {
      throw const AuthException('Please enter your full name.');
    }
    if (!_emailRegex.hasMatch(cleanEmail)) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }
    if (password != confirmPassword) {
      throw const AuthException('Passwords do not match.');
    }

    final existing = await _db.getUserByEmail(cleanEmail);
    if (existing != null) {
      throw const AuthException('An account with this email already exists.');
    }

    final salt = SecurityHelper.generateSalt();
    final hash = SecurityHelper.deriveKeyHex(
      password: password,
      salt: salt,
      iterations: SecurityHelper.defaultIterations,
    );

    final user = UserAccount(
      id: SecurityHelper.generateId('u'),
      fullName: cleanName,
      email: cleanEmail,
      passwordHash: hash,
      salt: salt,
      hashIterations: SecurityHelper.defaultIterations,
      createdAtIso: DateTime.now().toIso8601String(),
    );

    await _db.insertUser(user);
    await _secureStorage.write(key: _sessionUserIdKey, value: user.id);
    return user;
  }

  Future<UserAccount> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!_emailRegex.hasMatch(cleanEmail)) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }

    final user = await _db.getUserByEmail(cleanEmail);
    if (user == null) {
      throw const AuthException('No account found for this email. Switch to Register.');
    }

    final candidate = SecurityHelper.deriveKeyHex(
      password: password,
      salt: user.salt,
      iterations: user.hashIterations,
    );
    if (!SecurityHelper.constantTimeEquals(candidate, user.passwordHash)) {
      throw const AuthException('Incorrect password. Please try again.');
    }

    await _secureStorage.write(key: _sessionUserIdKey, value: user.id);
    return user;
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: _sessionUserIdKey);
  }
}
