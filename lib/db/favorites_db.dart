

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBService {
  static Database? _db;

  // Initialize database
  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    String dbPath = await getDatabasesPath();
    String path = join(dbPath, 'favorites.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            lat REAL,
            lng REAL
          )
        ''');
      },
    );
  }

  static Future<int> addFavorite(String name, double lat, double lng) async {
    final db = await database;
    return await db.insert(
      'favorites',
      {'name': name, 'lat': lat, 'lng': lng},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<int> removeFavorite(String name) async {
    final db = await database;
    return await db.delete('favorites', where: 'name = ?', whereArgs: [name]);
  }

  static Future<List<Map<String, dynamic>>> getFavorites() async {
    final db = await database;
    return await db.query('favorites');
  }
}
