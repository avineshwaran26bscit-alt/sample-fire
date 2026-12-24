import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/checklist_and_quiz_models.dart';
import '../models/user_account.dart';

/// Offline-first SQLite relational database (`firewise.db`, v1).
/// Uses parameterized queries and foreign keys (ON DELETE CASCADE) throughout.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'firewise.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id TEXT PRIMARY KEY,
            full_name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            salt TEXT NOT NULL,
            hash_iterations INTEGER NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE quiz_attempts (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            score INTEGER NOT NULL,
            total INTEGER NOT NULL,
            category TEXT NOT NULL,
            taken_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE learning_progress (
            user_id TEXT NOT NULL,
            module_key TEXT NOT NULL,
            completed INTEGER NOT NULL,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (user_id, module_key),
            FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE checklist_states (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            category TEXT NOT NULL,
            label TEXT NOT NULL,
            is_custom INTEGER NOT NULL,
            checked INTEGER NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE go_bag_items (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            category TEXT NOT NULL,
            label TEXT NOT NULL,
            is_custom INTEGER NOT NULL,
            checked INTEGER NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
          )
        ''');
      },
    );
    return _db!;
  }

  // --- Users ---
  Future<void> insertUser(UserAccount user) async {
    final db = await database;
    await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<UserAccount?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<UserAccount?> getUserById(String id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  // --- Quiz Attempts ---
  Future<void> insertQuizAttempt(QuizAttempt attempt) async {
    final db = await database;
    await db.insert('quiz_attempts', attempt.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<QuizAttempt>> getQuizAttempts(String userId) async {
    final db = await database;
    final rows = await db.query(
      'quiz_attempts',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'taken_at DESC',
    );
    return rows.map(QuizAttempt.fromMap).toList();
  }

  // --- Learning Progress (P.A.S.S. steps & reminders) ---
  Future<void> setModuleProgress(String userId, String moduleKey, bool completed) async {
    final db = await database;
    await db.insert(
      'learning_progress',
      {
        'user_id': userId,
        'module_key': moduleKey,
        'completed': completed ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, bool>> getModuleProgress(String userId) async {
    final db = await database;
    final rows = await db.query(
      'learning_progress',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return {
      for (final row in rows) row['module_key'] as String: (row['completed'] as int) == 1,
    };
  }

  // --- Life Safety Checklist & Go-Bag ---
  Future<List<ChecklistEntry>> getEntries(String table, String userId) async {
    assert(table == 'checklist_states' || table == 'go_bag_items');
    final db = await database;
    final rows = await db.query(table, where: 'user_id = ?', whereArgs: [userId]);
    return rows.map(ChecklistEntry.fromMap).toList();
  }

  Future<void> upsertEntry(String table, String userId, ChecklistEntry entry) async {
    assert(table == 'checklist_states' || table == 'go_bag_items');
    final db = await database;
    await db.insert(table, entry.toMap(userId), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteEntry(String table, String userId, String id) async {
    assert(table == 'checklist_states' || table == 'go_bag_items');
    final db = await database;
    await db.delete(table, where: 'user_id = ? AND id = ?', whereArgs: [userId, id]);
  }
}
