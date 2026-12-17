import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food.dart';
import '../models/statistics.dart';

import 'food_store.dart';

class DatabaseHelper implements FoodStore {
  static final DatabaseHelper instance = DatabaseHelper._init();
  final String _fileName;
  DatabaseHelper._init() : _fileName = 'foodwise.db';
  DatabaseHelper.forTesting() : _fileName = 'foodwise_test.db';

  Database? _database;
  Future<Database> get database async {
    if (_database?.isOpen == true) return _database!;
    final path = join(await getDatabasesPath(), _fileName);
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE foods (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL CHECK(length(trim(name)) BETWEEN 1 AND 100),
          quantity REAL NOT NULL CHECK(quantity > 0),
          unit TEXT NOT NULL CHECK(unit IN ('piece','bottle','kg','g','l','ml')),
          category TEXT NOT NULL CHECK(category IN ('fridge','pantry','freezer')),
          expires TEXT NOT NULL,
          added TEXT NOT NULL,
          priceCents INTEGER CHECK(priceCents >= 0),
          status TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active','used','wasted')),
          completed TEXT
        )
      ''');
      },
    );
    return _database!;
  }

  @override
  Future<int> insertFood(Food food) async {
    final db = await database;
    return db.insert('foods', food.toMap());
  }

  @override
  Future<List<Food>> getFoods() async {
    final db = await database;
    final rows = await db.query(
      'foods',
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'expires ASC, id ASC',
    );
    return rows.map(Food.fromMap).toList();
  }

  @override
  Future<int> updateFood(Food food) async {
    final db = await database;
    return db.update(
      'foods',
      food.toMap(),
      where: 'id = ? AND status = ?',
      whereArgs: [food.id, 'active'],
    );
  }

  @override
  Future<int> deleteFood(int id) async {
    final db = await database;
    return db.delete(
      'foods',
      where: 'id = ? AND status = ?',
      whereArgs: [id, 'active'],
    );
  }

  @override
  Future<int> markFood(int id, String status) async {
    if (status != 'used' && status != 'wasted') {
      throw ArgumentError.value(status);
    }
    final db = await database;
    return db.update(
      'foods',
      {'status': status, 'completed': isoDate(DateTime.now())},
      where: 'id = ? AND status = ?',
      whereArgs: [id, 'active'],
    );
  }

  @override
  Future<Statistics> getStatistics() async {
    final db = await database;
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day - 29);
    final rows = await db.rawQuery(
      '''
      SELECT status, name, COUNT(*) AS amount, COUNT(priceCents) AS priced,
             SUM(priceCents) AS cents
      FROM foods WHERE completed BETWEEN ? AND ?
      GROUP BY status, name COLLATE NOCASE ORDER BY amount DESC, name
    ''',
      [isoDate(start), isoDate(today)],
    );
    return Statistics.fromRows(rows);
  }

  @override
  Future<int> deleteAllData() async {
    final db = await database;
    return db.delete('foods');
  }
}
