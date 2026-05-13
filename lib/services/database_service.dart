import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  /// Singleton instance — akses lewat [DatabaseService.instance]
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'spaceapp.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT    NOT NULL UNIQUE,
        password TEXT    NOT NULL
      )
    ''');
  }

  // ── CRUD helpers ────────────────────────────────────────────────────────────

  /// Memasukkan user baru. Mengembalikan id row jika berhasil, atau -1 jika
  /// username sudah ada (UNIQUE constraint violation).
  Future<int> insertUser(String username, String password) async {
    final db = await database;
    try {
      return await db.insert(
        'users',
        {'username': username, 'password': password},
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (_) {
      return -1; // username duplikat
    }
  }

  /// Mencari user berdasarkan username & password. Mengembalikan map row jika
  /// cocok, atau null jika tidak ditemukan.
  Future<Map<String, dynamic>?> getUser(
      String username, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  /// Cek apakah username sudah terdaftar (untuk validasi register).
  Future<bool> usernameExists(String username) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
