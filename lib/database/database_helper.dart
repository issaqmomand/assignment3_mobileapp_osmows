import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'seed_data.dart';

/// Single access point to the app's local SQLite database (sqflite).
///
/// Tables:
///  - food_items (id, name, cost)
class DatabaseHelper {
  DatabaseHelper._();

  /// Shared instance so the whole app uses one open connection.
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'osmows_order_planner.db';
  static const int _databaseVersion = 1;

  static const String tableFoodItems = 'food_items';

  Database? _database;

  /// Opens the database the first time it is needed, then reuses it.
  Future<Database> get database async {
    return _database ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// Runs once on a fresh install: creates the table and seeds the menu.
  Future<void> _onCreate(Database db, int version) async {
    await _createFoodItemsTable(db);
    await _seedFoodItems(db);
  }

  Future<void> _createFoodItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE $tableFoodItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cost REAL NOT NULL CHECK (cost >= 0)
      )
    ''');
  }

  /// Inserts the starter menu in one batch.
  Future<void> _seedFoodItems(Database db) async {
    final batch = db.batch();
    for (final item in seedFoodItems) {
      batch.insert(tableFoodItems, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------
  // Food items
  // ---------------------------------------------------------------------

  /// Returns every food item, sorted by name.
  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final rows =
        await db.query(tableFoodItems, orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(FoodItem.fromMap).toList();
  }
}
