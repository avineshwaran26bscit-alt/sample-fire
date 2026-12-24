class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.hashIterations,
    required this.createdAtIso,
  });

  final String id;
  final String fullName;
  final String email;
  final String passwordHash;
  final String salt;
  final int hashIterations;
  final String createdAtIso;

  String get firstName => fullName.trim().split(' ').first;

  Map<String, Object?> toMap() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'password_hash': passwordHash,
        'salt': salt,
        'hash_iterations': hashIterations,
        'created_at': createdAtIso,
      };

  factory UserAccount.fromMap(Map<String, Object?> map) => UserAccount(
        id: map['id'] as String,
        fullName: map['full_name'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        salt: map['salt'] as String,
        hashIterations: (map['hash_iterations'] as int?) ?? 100000,
        createdAtIso: map['created_at'] as String,
      );
}
