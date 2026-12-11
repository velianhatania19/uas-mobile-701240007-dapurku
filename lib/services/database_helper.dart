import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/recipe_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dapurku.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recipes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        prep_time INTEGER NOT NULL,
        servings INTEGER NOT NULL,
        ingredients TEXT NOT NULL,
        steps TEXT NOT NULL,
        is_favorite INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // CREATE: Tambah resep baru
  Future<int> insertRecipe(RecipeModel recipe) async {
    final db = await instance.database;
    return await db.insert('recipes', recipe.toMap());
  }

  // READ: Ambil semua resep (urutkan dari terbaru)
  Future<List<RecipeModel>> getAllRecipes() async {
    final db = await instance.database;
    final result = await db.query('recipes', orderBy: 'id DESC');
    return result.map((map) => RecipeModel.fromMap(map)).toList();
  }

  // UPDATE: Perbarui data resep
  Future<int> updateRecipe(RecipeModel recipe) async {
    final db = await instance.database;
    return await db.update(
      'recipes',
      recipe.toMap(),
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
  }

  // DELETE: Hapus resep berdasarkan ID
  Future<int> deleteRecipe(int id) async {
    final db = await instance.database;
    return await db.delete('recipes', where: 'id = ?', whereArgs: [id]);
  }
}
