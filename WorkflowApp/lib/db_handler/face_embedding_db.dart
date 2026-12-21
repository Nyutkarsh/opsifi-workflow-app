import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:opsifi_flutter/model/local_db/face_embedding/face_embedding.dart';

class FaceEmbeddingDb {
  static const String _dbName = 'face_recognition.db';
  static const String _tableName = 'face_embeddings';
  static const int _dbVersion = 1;

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(path, version: _dbVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL,
        embeddingJson TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertEmbedding(FaceEmbedding embedding) async {
    final db = await database;
    return db.insert(_tableName, embedding.toMap()..remove('id'));
  }

  Future<List<FaceEmbedding>> getEmbeddingsByUserId(String userId) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return maps.map((m) => FaceEmbedding.fromMap(m)).toList();
  }

  /// Get ALL embeddings from database (for face matching against all users)
  /// This mirrors Android behavior - matches any user, not just current user
  Future<List<FaceEmbedding>> getAllEmbeddings() async {
    final db = await database;
    final maps = await db.query(_tableName);
    return maps.map((m) => FaceEmbedding.fromMap(m)).toList();
  }

  Future<bool> hasEmbedding(String userId) async {
    final db = await database;
    final result = await db.query(
      _tableName,
      where: 'userId = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<void> deleteEmbeddingsByUserId(String userId) async {
    final db = await database;
    await db.delete(_tableName, where: 'userId = ?', whereArgs: [userId]);
  }

  /// Delete all face embeddings from the database (used during logout)
  Future<void> deleteAllEmbeddings() async {
    final db = await database;
    await db.delete(_tableName);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
