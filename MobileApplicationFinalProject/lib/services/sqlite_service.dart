// SQLite Service - handles local database operations
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pharmacy_model.dart';
import '../models/medicine_model.dart';
import '../models/cart_item_model.dart';

class SqliteService extends GetxService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pharmalink.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Session table
    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        token TEXT,
        role TEXT,
        updated_at INTEGER
      )
    ''');

    // Pharmacies cache table
    await db.execute('''
      CREATE TABLE pharmacies_cache (
        id TEXT PRIMARY KEY,
        owner_id TEXT,
        name TEXT,
        logo_url TEXT,
        address TEXT,
        lat REAL,
        lng REAL,
        phone TEXT,
        hours TEXT,
        rating_avg REAL,
        is_featured INTEGER,
        cached_at INTEGER
      )
    ''');

    // Medicines cache table
    await db.execute('''
      CREATE TABLE medicines_cache (
        id TEXT PRIMARY KEY,
        pharmacy_id TEXT,
        name TEXT,
        category TEXT,
        description TEXT,
        dosage TEXT,
        price REAL,
        stock_qty INTEGER,
        expiry_date TEXT,
        image_urls TEXT,
        created_at TEXT,
        cached_at INTEGER
      )
    ''');

    // Recent searches table
    await db.execute('''
      CREATE TABLE recent_searches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        query TEXT,
        search_type TEXT,
        created_at INTEGER
      )
    ''');

    // Cart table
    await db.execute('''
      CREATE TABLE cart (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id TEXT,
        medicine_name TEXT,
        pharmacy_id TEXT,
        pharmacy_name TEXT,
        price REAL,
        quantity INTEGER,
        image_url TEXT,
        created_at INTEGER
      )
    ''');
  }

  // Session Management
  Future<void> saveSessionToken(String token) async {
    final db = await database;
    await db.delete('session');
    await db.insert('session', {
      'token': token,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> saveUserRole(String role) async {
    final db = await database;
    await db.update('session', {
      'role': role,
    }, where: 'id = (SELECT id FROM session LIMIT 1)');
  }

  Future<String?> getSessionToken() async {
    final db = await database;
    final result = await db.query('session', limit: 1);
    if (result.isEmpty) return null;
    return result.first['token'] as String?;
  }

  Future<String?> getUserRole() async {
    final db = await database;
    final result = await db.query('session', limit: 1);
    if (result.isEmpty) return null;
    return result.first['role'] as String?;
  }

  Future<void> clearSession() async {
    final db = await database;
    await db.delete('session');
  }

  // Pharmacies Cache
  Future<void> cachePharmacies(List<Pharmacy> pharmacies) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (var pharmacy in pharmacies) {
      batch.insert('pharmacies_cache', {
        'id': pharmacy.id,
        'owner_id': pharmacy.ownerId,
        'name': pharmacy.name,
        'logo_url': pharmacy.logoUrl,
        'address': pharmacy.address,
        'lat': pharmacy.lat,
        'lng': pharmacy.lng,
        'phone': pharmacy.phone,
        'hours': pharmacy.hours?.toString(),
        'rating_avg': pharmacy.ratingAvg,
        'is_featured': pharmacy.isFeatured ? 1 : 0,
        'cached_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Pharmacy>> getCachedPharmacies() async {
    final db = await database;
    final results = await db.query(
      'pharmacies_cache',
      orderBy: 'cached_at DESC',
      limit: 100,
    );
    return results
        .map(
          (row) => Pharmacy.fromJson({
            'id': row['id'],
            'ownerId': row['owner_id'],
            'name': row['name'],
            'logoUrl': row['logo_url'],
            'address': row['address'],
            'lat': row['lat'],
            'lng': row['lng'],
            'phone': row['phone'],
            'hours': row['hours'],
            'ratingAvg': row['rating_avg'],
            'isFeatured': (row['is_featured'] as int?) == 1,
          }),
        )
        .toList();
  }

  // Medicines Cache
  Future<void> cacheMedicines(List<Medicine> medicines) async {
    final db = await database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (var medicine in medicines) {
      batch.insert('medicines_cache', {
        'id': medicine.id,
        'pharmacy_id': medicine.pharmacyId,
        'name': medicine.name,
        'category': medicine.category,
        'description': medicine.description,
        'dosage': medicine.dosage,
        'price': medicine.price,
        'stock_qty': medicine.stockQty,
        'expiry_date': medicine.expiryDate?.toIso8601String(),
        'image_urls': medicine.imageUrls.join(','),
        'created_at': medicine.createdAt?.toIso8601String(),
        'cached_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Medicine>> getCachedMedicines({String? pharmacyId}) async {
    final db = await database;
    List<Map<String, dynamic>> results;
    if (pharmacyId != null) {
      results = await db.query(
        'medicines_cache',
        where: 'pharmacy_id = ?',
        whereArgs: [pharmacyId],
      );
    } else {
      results = await db.query('medicines_cache', limit: 100);
    }

    return results
        .map(
          (row) => Medicine.fromJson({
            'id': row['id'],
            'pharmacyId': row['pharmacy_id'],
            'name': row['name'],
            'category': row['category'],
            'description': row['description'],
            'dosage': row['dosage'],
            'price': row['price'],
            'stockQty': row['stock_qty'],
            'expiryDate': row['expiry_date'],
            'imageUrls': (row['image_urls'] as String?)?.split(',') ?? [],
            'createdAt': row['created_at'],
          }),
        )
        .toList();
  }

  // Recent Searches
  Future<void> saveRecentSearch(String query, String searchType) async {
    final db = await database;
    await db.insert('recent_searches', {
      'query': query,
      'search_type': searchType,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });

    // Keep only last 20 searches
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM recent_searches'),
        ) ??
        0;
    if (count > 20) {
      await db.delete(
        'recent_searches',
        where:
            'id NOT IN (SELECT id FROM recent_searches ORDER BY created_at DESC LIMIT 20)',
      );
    }
  }

  Future<List<String>> getRecentSearches({String? searchType}) async {
    final db = await database;
    List<Map<String, dynamic>> results;
    if (searchType != null) {
      results = await db.query(
        'recent_searches',
        where: 'search_type = ?',
        whereArgs: [searchType],
        orderBy: 'created_at DESC',
        limit: 10,
      );
    } else {
      results = await db.query(
        'recent_searches',
        orderBy: 'created_at DESC',
        limit: 10,
      );
    }
    return results.map((row) => row['query'] as String).toList();
  }

  // Cart Management
  Future<void> addToCart(CartItem item) async {
    final db = await database;
    // Check if item already exists
    final existing = await db.query(
      'cart',
      where: 'medicine_id = ?',
      whereArgs: [item.medicineId],
    );
    if (existing.isNotEmpty) {
      // Update quantity
      await db.update(
        'cart',
        {'quantity': (existing.first['quantity'] as int) + item.quantity},
        where: 'medicine_id = ?',
        whereArgs: [item.medicineId],
      );
    } else {
      // Insert new item
      await db.insert('cart', {
        'medicine_id': item.medicineId,
        'medicine_name': item.medicineName,
        'pharmacy_id': item.pharmacyId,
        'pharmacy_name': item.pharmacyName,
        'price': item.price,
        'quantity': item.quantity,
        'image_url': item.imageUrl,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  Future<List<CartItem>> getCartItems() async {
    final db = await database;
    final results = await db.query('cart', orderBy: 'created_at DESC');
    return results
        .map(
          (row) => CartItem.fromJson({
            'medicineId': row['medicine_id'],
            'medicineName': row['medicine_name'],
            'pharmacyId': row['pharmacy_id'],
            'pharmacyName': row['pharmacy_name'],
            'price': row['price'],
            'quantity': row['quantity'],
            'imageUrl': row['image_url'],
          }),
        )
        .toList();
  }

  Future<void> updateCartItemQuantity(String medicineId, int quantity) async {
    final db = await database;
    if (quantity <= 0) {
      await db.delete(
        'cart',
        where: 'medicine_id = ?',
        whereArgs: [medicineId],
      );
    } else {
      await db.update(
        'cart',
        {'quantity': quantity},
        where: 'medicine_id = ?',
        whereArgs: [medicineId],
      );
    }
  }

  Future<void> removeFromCart(String medicineId) async {
    final db = await database;
    await db.delete('cart', where: 'medicine_id = ?', whereArgs: [medicineId]);
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }

  Future<String?> getCartPharmacyId() async {
    final db = await database;
    final result = await db.query('cart', limit: 1);
    if (result.isEmpty) return null;
    return result.first['pharmacy_id'] as String?;
  }
}
