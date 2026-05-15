import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_gastos.db');

    final db = await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );

    await _seedDefaultCategories(db);
    return db;
  }

  static Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        icon TEXT NOT NULL,
        color INTEGER NOT NULL
      )
    ''');
  }

  static Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          icon TEXT NOT NULL,
          color INTEGER NOT NULL
        )
      ''');
    }
  }

  static Future<void> _seedDefaultCategories(Database db) async {
    final defaults = [
      {'name': 'Alimentación', 'icon': 'restaurant', 'color': 0xFF4CAF50},
      {'name': 'Transporte', 'icon': 'bus', 'color': 0xFF2196F3},
      {'name': 'Ocio', 'icon': 'movie', 'color': 0xFF9C27B0},
      {'name': 'Salud', 'icon': 'health', 'color': 0xFFFF5252},
      {'name': 'Educación', 'icon': 'school', 'color': 0xFFFF9800},
      {'name': 'Otros', 'icon': 'more', 'color': 0xFF9E9E9E},
    ];

    for (final category in defaults) {
      await db.insert(
        'categories',
        category,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  static Future<int> insertExpense(Map<String, dynamic> expense) async {
    final db = await database;
    return await db.insert('expenses', expense);
  }

  static Future<List<Map<String, dynamic>>> getExpenses() async {
    final db = await database;
    return await db.query('expenses', orderBy: 'id DESC');
  }

  static Future<int> updateExpense(int id, Map<String, dynamic> expense) async {
    final db = await database;
    return await db.update(
      'expenses',
      expense,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> updateCategoryNameInExpenses(
    String oldName,
    String newName,
  ) async {
    final db = await database;

    await db.update(
      'expenses',
      {'category': newName},
      where: 'category = ?',
      whereArgs: [oldName],
    );
  }

  static Future<int> insertCategory(Map<String, dynamic> category) async {
    final db = await database;
    return await db.insert(
      'categories',
      category,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  static Future<int> updateCategory(
    int id,
    Map<String, dynamic> category,
  ) async {
    final db = await database;
    return await db.update(
      'categories',
      category,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return await db.query('categories', orderBy: 'id ASC');
  }

  static Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> getCategoryStats() async {
    final db = await database;

    return await db.rawQuery('''
      SELECT 
        c.id,
        c.name,
        c.icon,
        c.color,
        COUNT(e.id) AS count,
        IFNULL(SUM(e.amount), 0) AS total
      FROM categories c
      LEFT JOIN expenses e ON e.category = c.name
      GROUP BY c.id
      ORDER BY c.id ASC
    ''');
  }
}
