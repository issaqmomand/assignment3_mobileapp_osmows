import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import 'seed_data.dart';

/// Single access point to the app's local SQLite database (sqflite).
///
/// Tables:
///  - food_items       (id, name, cost)
///  - order_plans      (id, plan_date UNIQUE, target_cost)
///  - order_plan_items (id, plan_id -> order_plans.id, food_item_id, name, cost)
class DatabaseHelper {
  DatabaseHelper._();

  /// Shared instance so the whole app uses one open connection.
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'osmows_order_planner.db';
  static const int _databaseVersion = 2;

  static const String tableFoodItems = 'food_items';
  static const String tableOrderPlans = 'order_plans';
  static const String tableOrderPlanItems = 'order_plan_items';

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
      // Needed so ON DELETE CASCADE removes a plan's items with the plan.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Runs once on a fresh install: creates every table and seeds the menu.
  Future<void> _onCreate(Database db, int version) async {
    await _createFoodItemsTable(db);
    await _createOrderPlanTables(db);
    await _seedFoodItems(db);
  }

  /// Migrates databases created by an older version of the app.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createOrderPlanTables(db);
    }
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

  Future<void> _createOrderPlanTables(Database db) async {
    await db.execute('''
      CREATE TABLE $tableOrderPlans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_date TEXT NOT NULL UNIQUE,
        target_cost REAL NOT NULL CHECK (target_cost > 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE $tableOrderPlanItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_item_id INTEGER,
        name TEXT NOT NULL,
        cost REAL NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES $tableOrderPlans (id)
          ON DELETE CASCADE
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

  /// Adds a new food item and returns its new id.
  Future<int> insertFoodItem(FoodItem item) async {
    final db = await database;
    return db.insert(tableFoodItems, item.toMap());
  }

  /// Saves changes to an existing food item.
  Future<int> updateFoodItem(FoodItem item) async {
    final db = await database;
    return db.update(
      tableFoodItems,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Removes a food item. Saved plans keep their copy of its name/cost.
  Future<int> deleteFoodItem(int id) async {
    final db = await database;
    return db.delete(tableFoodItems, where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------
  // Order plans
  // ---------------------------------------------------------------------

  /// Saves a new plan and its items in one transaction; returns the plan id.
  Future<int> insertOrderPlan(OrderPlan plan) async {
    final db = await database;
    return db.transaction((txn) async {
      final planId = await txn.insert(tableOrderPlans, plan.toMap());
      await _insertPlanItems(txn, planId, plan.items);
      return planId;
    });
  }

  /// Returns the plan saved for [date], or null if there is none.
  Future<OrderPlan?> getOrderPlanByDate(DateTime date) async {
    final db = await database;
    final rows = await db.query(
      tableOrderPlans,
      where: 'plan_date = ?',
      whereArgs: [toDatabaseDate(date)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _attachItems(db, rows.first);
  }

  /// Returns every saved plan, newest date first.
  Future<List<OrderPlan>> getOrderPlans() async {
    final db = await database;
    final rows = await db.query(tableOrderPlans, orderBy: 'plan_date DESC');
    return Future.wait(rows.map((row) => _attachItems(db, row)));
  }

  /// Replaces a plan's date, target and items in one transaction.
  Future<void> updateOrderPlan(OrderPlan plan) async {
    final planId = plan.id;
    if (planId == null) {
      throw ArgumentError('Cannot update a plan that has no id.');
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        tableOrderPlans,
        plan.toMap(),
        where: 'id = ?',
        whereArgs: [planId],
      );
      await txn.delete(
        tableOrderPlanItems,
        where: 'plan_id = ?',
        whereArgs: [planId],
      );
      await _insertPlanItems(txn, planId, plan.items);
    });
  }

  /// Deletes a plan; its items are removed by ON DELETE CASCADE.
  Future<int> deleteOrderPlan(int id) async {
    final db = await database;
    return db.delete(tableOrderPlans, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _insertPlanItems(
    DatabaseExecutor executor,
    int planId,
    List<OrderPlanItem> items,
  ) async {
    final batch = executor.batch();
    for (final item in items) {
      batch.insert(tableOrderPlanItems, item.toMap(planId));
    }
    await batch.commit(noResult: true);
  }

  /// Loads the items for one plan row and builds the OrderPlan.
  Future<OrderPlan> _attachItems(
      Database db, Map<String, Object?> planRow) async {
    final itemRows = await db.query(
      tableOrderPlanItems,
      where: 'plan_id = ?',
      whereArgs: [planRow['id']],
      orderBy: 'id ASC',
    );
    return OrderPlan.fromMap(
      planRow,
      itemRows.map(OrderPlanItem.fromMap).toList(),
    );
  }
}
