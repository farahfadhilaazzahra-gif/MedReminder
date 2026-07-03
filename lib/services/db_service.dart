import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBService {
  static final DBService instance = DBService._internal();

  factory DBService() => instance;

  DBService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('reminder_obat.db');

    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, filePath);

    return openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE obat(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_obat TEXT NOT NULL,
        dosis TEXT NOT NULL,
        waktu TEXT NOT NULL,
        status INTEGER NOT NULL DEFAULT 0,
        user_id INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE obat ADD COLUMN status INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  Future<int> registerUser(
    String username,
    String password,
  ) async {
    final db = await database;

    return db.insert(
      'user',
      {
        'username': username.trim(),
        'password': password,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<Map<String, dynamic>?> loginUser(
    String username,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'user',
      where: 'username = ? AND password = ?',
      whereArgs: [
        username.trim(),
        password,
      ],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first;
  }

  Future<int> insertObat({
    required String namaObat,
    required String dosis,
    required String waktu,
    required int userId,
  }) async {
    final db = await database;

    return db.insert(
      'obat',
      {
        'nama_obat': namaObat.trim(),
        'dosis': dosis.trim(),
        'waktu': waktu.trim(),
        'status': 0,
        'user_id': userId,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getObatByUser(int userId) async {
    final db = await database;

    return db.query(
      'obat',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  Future<int> updateObat({
    required int id,
    required String namaObat,
    required String dosis,
    required String waktu,
  }) async {
    final db = await database;

    return db.update(
      'obat',
      {
        'nama_obat': namaObat.trim(),
        'dosis': dosis.trim(),
        'waktu': waktu.trim(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateStatus(
    int id,
    int status,
  ) async {
    final db = await database;

    return db.update(
      'obat',
      {
        'status': status,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteObat(int id) async {
    final db = await database;

    return db.delete(
      'obat',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}