import 'package:ciations_app/models/citation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';


class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'citations.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE citations(id INTEGER PRIMARY KEY, texte TEXT, auteur TEXT)',
        );
      },
    );
  }

  Future<void> insertCitation(Citation citation) async {
    final db = await database;
    await db.insert('citations', citation.toMap());
  }

  Future<List<Citation>> getCitations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('citations');

    return List.generate(maps.length, (i) {
      return Citation(
        id: maps[i]['id'],
        quote: maps[i]['texte'],
        author: maps[i]['auteur'],
      );
    });
  }

  Future<void> deleteCitation(int id) async {
    final db = await database;
    await db.delete('citations', where: 'id = ?', whereArgs: [id]);
  }
}