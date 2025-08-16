// db_helper.dart

import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

import 'migrations.dart';
import '../models/user_model.dart';
import '../models/item_model.dart';
import '../models/order_model.dart';
import '../models/order_lineitem_model.dart';
import '../models/reservation_model.dart';
import '../models/shift_log_model.dart';
import '../models/daily_inventory_model.dart';
import '../models/inventoy_lineitem_model.dart';
import '../models/TourismCompany.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._internal();
  static Database? _database;

  DBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory dir = await getApplicationDocumentsDirectory();
    String path = join(dir.path, 'app_data.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        for (final m in migrations) {
          await db.execute(m);
        }
      },
    );
  }

  // =================== User Operations ===================
  // Insert a new user (auto-calculates bonus + totalPay before storing)
Future<int> insertUser(User user) async {
  final db = await database;
  try {
    return await db.insert('users', user.toMap());
  } catch (e) {
    print("❌ Error inserting user: $e");
    rethrow;
  }
}


// Get all users (includes bonus & totalPay)
Future<List<User>> getAllUsers() async {
  final db = await database;
  final result = await db.query('users');
  return result.map((e) => User.fromMap(e)).toList();
}

// Get a user by username
Future<User?> getUserByUsername(String username) async {
  final db = await database;
  final result = await db.query('users', where: 'username = ?', whereArgs: [username]);
  return result.isNotEmpty ? User.fromMap(result.first) : null;
}

// Increase revenue and auto-update bonus + totalPay
Future<void> increvenue(int amount, int userId) async {
  final db = await database;

  // Get current user
  final result = await db.query(
    'users',
    columns: ['salary', 'revenueThisMonth', 'deduction'],
    where: 'id = ?',
    whereArgs: [userId],
  );

  if (result.isNotEmpty) {
    final user = result.first;

    final currentRevenue = (user['revenueThisMonth'] ?? 0) as num;
    final newRevenue = currentRevenue + amount;

    final salary = (user['salary'] ?? 0) as num;
    final deduction = (user['deduction'] ?? 0) as num;

    final bonus = newRevenue >= 200000 ? newRevenue / 100 : 0.0;
    final totalPay = salary + bonus - deduction;

    await db.update(
      'users',
      {
        'revenueThisMonth': newRevenue,
        'bonus': bonus,
        'totalPay': totalPay,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
}

// Delete a user by ID
Future<void> deleteUser(int id) async {
  final db = await database;
  await db.delete('users', where: 'id = ?', whereArgs: [id]);
}

// Update a user (auto-calculates bonus + totalPay from current data)
Future<void> updateUser(User user) async {
  final db = await database;
  await db.update(
    'users',
    user.toMap(), // will include bonus + totalPay
    where: 'id = ?',
    whereArgs: [user.id],
  );
}

  // =================== Item Operations ===================
  Future<int> insertItem(Item item) async {
    final db = await database;
    return await db.insert('items', item.toMap());
  }

  Future<int> insertCustomItem(String name, double price , int id) async {
    final db = await database;
    return await db.insert('items', {'name': name, 'price': price , 'id': id});
  }

  Future<List<Item>> getAllItems() async {
    final db = await database;
    final result = await db.query('items');
    return result.map((e) => Item.fromMap(e)).toList();
  }

  Future<int> updateItem(Item item) async {
    final db = await database;
    return await db.update('items', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> deleteItem(int id) async {
    final db = await database;
    await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  // =================== Order Operations ===================
  Future<int> insertOrder(Order order) async {
    final db = await database;
    return await db.insert('orders', order.toMap());
  }

  Future<List<Order>> getAllOrders() async {
    final db = await database;
    final result = await db.query('orders');
    return result.map((e) => Order.fromMap(e)).toList();
  }

  // =================== Order Line Item Operations ===================
  Future<int> insertOrderLineItem(OrderLineItem lineItem) async {
    final db = await database;
    return await db.insert('order_line_items', lineItem.toMap());
  }

  Future<List<OrderLineItem>> getLineItemsForOrder(int orderId) async {
    final db = await database;
    final result = await db.query('order_line_items', where: 'orderId = ?', whereArgs: [orderId]);
    return result.map((e) => OrderLineItem.fromMap(e)).toList();
  }

  // =================== Reservation Operations ===================
  Future<int> insertReservation(Reservation reservation) async {
    final db = await database;
    return await db.insert('reservations', reservation.toMap());
  }

  Future<List<Reservation>> getAllReservations() async {
    final db = await database;
    final result = await db.query('reservations');
    return result.map((e) => Reservation.fromMap(e)).toList();
  }

  Future<int> updateReservation(Reservation reservation) async {
    final db = await database;
    return await db.update('reservations', reservation.toMap(), where: 'id = ?', whereArgs: [reservation.id]);
  }

  Future<int> deleteReservation(int id) async {
    final db = await database;
    return await db.delete('reservations', where: 'id = ?', whereArgs: [id]);
  }

  // =================== Shift Log Operations ===================
  Future<int> insertShiftLog(ShiftLog log) async {
    final db = await database;
    return await db.insert('shift_logs', log.toMap());
  }

  Future<List<ShiftLog>> getAllShiftLogs() async {
    final db = await database;
    final result = await db.query('shift_logs');
    return result.map((e) => ShiftLog.fromMap(e)).toList();
  }

  // =================== Daily Inventory Operations ===================
  Future<int> insertDailyInventory(DailyInventory inventory) async {
    final db = await database;
    return await db.insert('daily_inventory', inventory.toMap());
  }

  Future<List<DailyInventory>> getAllDailyInventories() async {
    final db = await database;
    final result = await db.query('daily_inventory');
    return result.map((e) => DailyInventory.fromMap(e)).toList();
  }

  // =================== Inventory Line Item Operations ===================
  Future<int> insertInventoryLineItem(InventoryLineItem item) async {
    final db = await database;
    return await db.insert('inventory_line_items', item.toMap());
  }

  Future<List<InventoryLineItem>> getLineItemsForInventory(int dailyInventoryId) async {
    final db = await database;
    final result = await db.query('inventory_line_items', where: 'dailyInventoryId = ?', whereArgs: [dailyInventoryId]);
    return result.map((e) => InventoryLineItem.fromMap(e)).toList();
  }

  Future<List<Map<String, dynamic>>> getInventoryWithItemDetails() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT ili.id, ili.itemId, ili.startingQty, ili.endingQty, i.name, i.name_ar, i.price
      FROM inventory_line_items ili
      JOIN items i ON ili.itemId = i.id
    ''');
  }

  Future<int> updateEndingQty(int lineItemId, int newQty) async {
    final db = await database;
    return await db.update(
      'inventory_line_items',
      {'endingQty': newQty},
      where: 'id = ?',
      whereArgs: [lineItemId],
    );
  }

  Future<void> deleteInventoryLineItem(int id) async {
    final db = await database;
    await db.delete('inventory_line_items', where: 'id = ?', whereArgs: [id]);
  }

Future<void> addInventoryQty(int itemId, int qtyToAdd) async {
  final db = await database;
  final inventoryId = await getCurrentInventoryId();

  if (inventoryId == null) {
    throw Exception('No active daily inventory record found.');
  }

  // Check if the item already exists for today
  final existing = await db.query(
    'inventory_line_items',
    where: 'dailyInventoryId = ? AND itemId = ?',
    whereArgs: [inventoryId, itemId],
  );

  if (existing.isNotEmpty) {
    final current = existing.first;

    final rawQty = current['endingQty'];
    final currentQty = (rawQty is int)
        ? rawQty
        : int.tryParse(rawQty.toString()) ?? 0;

    final newQty = currentQty + qtyToAdd;

    await db.update(
      'inventory_line_items',
      {'endingQty': newQty},
      where: 'id = ?',
      whereArgs: [current['id']],
    );
  } else {
    await db.insert('inventory_line_items', {
      'dailyInventoryId': inventoryId,
      'itemId': itemId,
      'startingQty': 0,
      'endingQty': qtyToAdd,
    });
  }
}

Future<Map<String, dynamic>> getCurrentUser() async {
  final db = await database;
  final result = await db.query('users', where: 'isLoggedIn = ?', whereArgs: [1]);
  return result.isNotEmpty ? result.first : {};
}

Future<void> resetLineItems() async {
  final db = await database;
  await db.delete('order_line_items'); // or use your table name
}

Future<void> resetInventoryToZero() async {
  final db = await database;
  await db.update('inventory_line_items', {'endingQty': 0});
}


Future<Map<int, int>> getLatestInventoryQuantities() async {
  final db = await database;
  final result = await db.rawQuery('''
    SELECT itemId, endingQty
    FROM inventory_line_items
    WHERE dailyInventoryId = (SELECT MAX(id) FROM daily_inventory)
  ''');

  return {
    for (var row in result) row['itemId'] as int: row['endingQty'] as int
  };
}


  // =================== Dashboard & Utility Queries ===================
  Future<List<Map<String, dynamic>>> getEndingQuantitiesWithNames() async {
    final db = await database;
    try {
      return await db.rawQuery('''
        SELECT items.name, ili.endingQty as ending_quantity
        FROM inventory_line_items ili
        JOIN items ON items.id = ili.itemId
        WHERE ili.dailyInventoryId = (
          SELECT MAX(id) FROM daily_inventory
        )
      ''');
    } catch (e) {
      print('Error loading ending quantities: \$e');
      return [];
    }
  }

 Future<List<Map<String, dynamic>>> getAllSales() async {
  final db = await database;
  return await db.rawQuery('''
    SELECT 
      oli.quantity, 
      oli.totalPrice AS total_price, 
      o.payment_method, 
      COALESCE(i.name, 'Custom Order') AS name
    FROM order_line_items oli
    JOIN orders o ON oli.orderId = o.id
    LEFT JOIN items i ON oli.itemId = i.id
    WHERE DATE(o.timestamp) = DATE('now')
  ''');
}


  Future<int?> getCurrentInventoryId() async {
    final db = await database;
    final result = await db.rawQuery('SELECT MAX(id) as id FROM daily_inventory');
    if (result.isNotEmpty) {
      return result.first['id'] as int?;
    }
    return null;
  }

  Future<void> updateInventoryQtyOnOrder(String itemName, int quantity) async {
    final db = await database;
    final item = await db.query('items', where: 'name = ?', whereArgs: [itemName]);
    if (item.isEmpty) return;

    final itemId = item.first['id'];
    final inventoryId = await getCurrentInventoryId();
    if (inventoryId == null) return;

    await db.rawUpdate('''
      UPDATE inventory_line_items
      SET endingQty = endingQty - ?
      WHERE itemId = ? AND dailyInventoryId = ?
    ''', [quantity, itemId, inventoryId]);
  }

 Future<void> updateEndingQtyByItem(int itemId, int qty) async {
  final db = await database;

  // Get today's inventory ID
  final dailyInventoryId = await getTodayInventoryId();
  if (dailyInventoryId == null) {
    throw Exception('No daily inventory record for today');
  }

  // Check if item exists in today's inventory
  final existing = await db.query(
    'inventory_line_items',
    where: 'itemId = ? AND dailyInventoryId = ?',
    whereArgs: [itemId, dailyInventoryId],
  );

  if (existing.isEmpty) {
    // Insert new line item with qty deducted from 0 (negative stock)
    await db.insert('inventory_line_items', {
      'itemId': itemId,
      'startingQty': 0,
      'endingQty': 0 - qty,
      'dailyInventoryId': dailyInventoryId,
    });
  } else {
    // Subtract qty from current endingQty
    final currentEndingQty = (existing.first['endingQty'] as int?) ?? 0;
    final newEndingQty = currentEndingQty - qty;

    await db.update(
      'inventory_line_items',
      {'endingQty': newEndingQty},
      where: 'itemId = ? AND dailyInventoryId = ?',
      whereArgs: [itemId, dailyInventoryId],
    );
  }
}

  Future<List<TourismCompany>> getAllTourismCompanies() async {
  final db = await database;
  final result = await db.query('tourism_companies');
  return result.map((e) => TourismCompany.fromMap(e)).toList();
}


// insert
Future<int> insertTourismCompany(TourismCompany company) async {
  final db = await instance.database;
  return await db.insert('tourism_companies', company.toMap());
}

// get all


// update
Future<int> updateTourismCompany(TourismCompany company) async {
  final db = await instance.database;
  return await db.update(
    'tourism_companies',
    company.toMap(),
    where: 'id = ?',
    whereArgs: [company.id],
  );
}

// delete
Future<int> deleteTourismCompany(int id) async {
  final db = await instance.database;
  return await db.delete('tourism_companies', where: 'id = ?', whereArgs: [id]);
}

Future<int> ensureTodayInventoryExists() async {
  final db = await database;
  final today = DateTime.now().toIso8601String().split('T')[0];

  final result = await db.query(
    'daily_inventory',
    where: 'date = ?',
    whereArgs: [today],
  );

  if (result.isNotEmpty) {
    return result.first['id'] as int;
  }

  // If not found, insert today's inventory
  return await db.insert('daily_inventory', {'date': today});
}


Future<int?> getTodayInventoryId() async {
  final db = await database;
  final today = DateTime.now().toIso8601String().substring(0, 10); // "YYYY-MM-DD"
  final result = await db.query(
    'daily_inventory',
    where: 'date = ?',
    whereArgs: [today],
  );
  if (result.isNotEmpty) {
    return result.first['id'] as int;
  }
  return null;
}


Future<void> updateInventoryAfterSale(int itemId, int quantitySold) async {
  final db = await database;

  // Get today's inventory record
  final today = DateTime.now().toIso8601String().split('T').first;
  final dailyInventory = await db.query(
    'daily_inventory',
    where: 'date = ?',
    whereArgs: [today],
  );

  if (dailyInventory.isEmpty) {
    print('❌ No daily inventory found for today!');
    return;
  }

  final dailyInventoryId = dailyInventory.first['id'];

  // Fetch the inventory_line_item for this item
  final result = await db.query(
    'inventory_line_items',
    where: 'dailyInventoryId = ? AND itemId = ?',
    whereArgs: [dailyInventoryId, itemId],
  );

  if (result.isEmpty) {
   
    return;
  }

  final inventoryId = result.first['id'] as int;
  final currentEndingQty = result.first['endingQty'] as int;

  final newQty = currentEndingQty - quantitySold;

  // Update the ending quantity
  await db.update(
    'inventory_line_items',
    {'endingQty': newQty},
    where: 'id = ?',
    whereArgs: [inventoryId],
  );
}
Future<void> updateEmployeeRevenue(int userId, double amount) async {
  final db = await database;

  final result = await db.query(
    'users',
    columns: ['revenueThisMonth'],
    where: 'id = ?',
    whereArgs: [userId],
  );

  if (result.isEmpty) {
   
    return;
  }

  final currentRevenue = (result.first['revenueThisMonth'] as num).toDouble();
  final newRevenue = currentRevenue + amount;

  await db.update(
    'users',
    {'revenueThisMonth': newRevenue},
    where: 'id = ?',
    whereArgs: [userId],
  );
}


Future<double> getRevenueThisMonth(int userId) async {
  final db = await database;
  final result = await db.query(
    'users',
    columns: ['revenueThisMonth'],
    where: 'id = ?',
    whereArgs: [userId],
  );
  if (result.isEmpty) return 0.0;
  return (result.first['revenueThisMonth'] as num).toDouble();
}


Future<void> setCurrentUser(int userId) async {
  final db = await instance.database;
  await 
  
  db.update('users', {'isLoggedIn': 0}); // reset all
  await db.update('users', {'isLoggedIn': 1}, where: 'id = ?', whereArgs: [userId]);
}



Future<void> clearAllLineItems() async {
  final db = await database;
  await db.delete('order_line_items');
}


Future<List<Map<String, dynamic>>> getTopSoldItemsToday() async {
  final db = await database;

  return await db.rawQuery('''
    SELECT 
      i.name, 
      SUM(oli.quantity) AS total_quantity
    FROM order_line_items oli
    LEFT JOIN items i ON oli.itemId = i.id
    JOIN orders o ON o.id = oli.orderId
    WHERE DATE(o.timestamp) = DATE('now')
    GROUP BY oli.itemId
    ORDER BY total_quantity DESC
    LIMIT 5
  ''');
}



} 
