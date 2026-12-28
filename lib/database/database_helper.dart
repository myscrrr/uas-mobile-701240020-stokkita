
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('stokkita.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {

    // TABEL KATEGORI
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');
    
  // KATEGORI DEFAULT
  await db.insert('categories', {'name': 'Atasan'});
  await db.insert('categories', {'name': 'Bawahan'});
  await db.insert('categories', {'name': 'Dress'});
  await db.insert('categories', {'name': 'Kerudung'});
  await db.insert('categories', {'name': 'Aksesori'});
  await db.insert('categories', {'name': 'Lainnya'});


    // TABEL PRODUK
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        image TEXT,
        created_at TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (category_id)
          REFERENCES categories(id)
      )
    ''');

    // TABEL VARIASI PRODUK
    await db.execute('''
      CREATE TABLE product_variants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        variant_name TEXT NOT NULL,
        size TEXT,
        color TEXT,
        capital_price INTEGER NOT NULL DEFAULT 0,
        selling_price INTEGER NOT NULL DEFAULT 0,
        stock INTEGER NOT NULL DEFAULT 0,
        minimum_stock INTEGER NOT NULL DEFAULT 5,
        FOREIGN KEY (product_id)
          REFERENCES products(id)
      )
    ''');

    // TABEL RIWAYAT PERUBAHAN STOK
    await db.execute('''
      CREATE TABLE stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        variant_id INTEGER NOT NULL,
        type TEXT NOT NULL CHECK(type IN ('IN', 'OUT')),
        quantity INTEGER NOT NULL CHECK(quantity > 0),
        date TEXT NOT NULL,
        note TEXT NOT NULL,
        FOREIGN KEY (variant_id)
          REFERENCES product_variants(id)
      )
    ''');
  }

  // ==============================
  // CRUD KATEGORI
  // ==============================

  Future<int> insertCategory(String name) async {
    final db = await database;

    return await db.insert(
      'categories',
      {'name': name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return await db.query('categories', orderBy: 'name ASC');
  }

  // ==============================
  // CRUD PRODUK
  // ==============================

  Future<int> insertProduct(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('products', data);
  }
  Future<int> insertProductWithVariant({
  required Map<String, dynamic> productData,
  required String variantName,
  String? size,
  String? color,
  required int capitalPrice,
  required int sellingPrice,
  required int initialStock,
  required int minimumStock,
}) async {
  final db = await database;

  return await db.transaction((txn) async {
    // Simpan data produk
    final productId = await txn.insert(
      'products',
      productData,
    );

    // Simpan variasi produk
    final variantId = await txn.insert(
      'product_variants',
      {
        'product_id': productId,
        'variant_name': variantName,
        'size': size,
        'color': color,
        'capital_price': capitalPrice,
        'selling_price': sellingPrice,
        'stock': initialStock,
        'minimum_stock': minimumStock,
      },
    );

    // Catat stok awal jika jumlahnya lebih dari 0
    if (initialStock > 0) {
      await txn.insert(
        'stock_movements',
        {
          'variant_id': variantId,
          'type': 'IN',
          'quantity': initialStock,
          'date': DateTime.now().toIso8601String(),
          'note': 'Stok awal',
        },
      );
    }

    return productId;
  });
}

  Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await database;

    return await db.rawQuery('''
      SELECT
        products.*,
        categories.name AS category_name
      FROM products
      INNER JOIN categories
      ON products.category_id = categories.id
      WHERE products.is_active = 1
      ORDER BY products.id DESC
    ''');
  }

  Future<int> updateProduct(
    int id,
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.update(
      'products',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;

    return await db.update(
      'products',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==============================
  // VARIASI PRODUK
  // ==============================

  Future<int> insertVariant(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('product_variants', data);
  }

  Future<List<Map<String, dynamic>>> getVariants(
    int productId,
  ) async {
    final db = await database;

    return await db.query(
      'product_variants',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }
  Future<List<Map<String, dynamic>>> getAllStock() async {
  final db = await database;

  return await db.rawQuery('''
    SELECT
      product_variants.id AS variant_id,
      products.id AS product_id,
      products.name AS product_name,
      categories.name AS category_name,
      product_variants.variant_name,
      product_variants.size,
      product_variants.color,
      product_variants.stock,
      product_variants.minimum_stock
    FROM product_variants
    INNER JOIN products
      ON product_variants.product_id = products.id
    INNER JOIN categories
      ON products.category_id = categories.id
    WHERE products.is_active = 1
    ORDER BY products.name ASC
  ''');
}

  Future<int> updateVariant(
    int id,
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.update(
      'product_variants',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> changeStock({
  required int variantId,
  required String type,
  required int quantity,
  String note = '',
}) async {
  if (quantity <= 0) {
    throw Exception('Jumlah harus lebih dari 0');
  }

  if (type != 'IN' && type != 'OUT') {
    throw Exception('Jenis perubahan stok tidak valid');
  }

  final db = await database;

  await db.transaction((txn) async {
    final result = await txn.query(
      'product_variants',
      columns: ['stock'],
      where: 'id = ?',
      whereArgs: [variantId],
    );

    if (result.isEmpty) {
      throw Exception('Variasi produk tidak ditemukan');
    }

    final currentStock = result.first['stock'] as int;
    final newStock = type == 'IN'
        ? currentStock + quantity
        : currentStock - quantity;

    if (newStock < 0) {
      throw Exception('Stok tidak mencukupi');
    }

    await txn.update(
      'product_variants',
      {'stock': newStock},
      where: 'id = ?',
      whereArgs: [variantId],
    );

    await txn.insert('stock_movements', {
      'variant_id': variantId,
      'type': type,
      'quantity': quantity,
      'date': DateTime.now().toIso8601String(),
      'note': note.isEmpty ? (type == 'IN' ? 'Stok masuk' : 'Stok keluar') : note,
    });
  });
}

Future<List<Map<String, dynamic>>> getStockHistory() async {
  final db = await database;

  return await db.rawQuery('''
    SELECT
      stock_movements.id,
      stock_movements.type,
      stock_movements.quantity,
      stock_movements.date,
      stock_movements.note,
      products.name AS product_name,
      product_variants.variant_name,
      product_variants.size,
      product_variants.color
    FROM stock_movements
    INNER JOIN product_variants
      ON stock_movements.variant_id = product_variants.id
    INNER JOIN products
      ON product_variants.product_id = products.id
    ORDER BY stock_movements.date DESC
  ''');
}

Future<Map<String, dynamic>> getDashboardSummary() async {
  final db = await database;

  // Total produk aktif
  final productResult = await db.rawQuery('''
    SELECT COUNT(*) AS total
    FROM products
    WHERE is_active = 1
  ''');

  // Total seluruh stok
  final stockResult = await db.rawQuery('''
    SELECT COALESCE(SUM(product_variants.stock), 0) AS total
    FROM product_variants
    INNER JOIN products
      ON product_variants.product_id = products.id
    WHERE products.is_active = 1
  ''');

  // Jumlah varian dengan stok menyentuh batas minimum
  final lowStockResult = await db.rawQuery('''
    SELECT COUNT(*) AS total
    FROM product_variants
    INNER JOIN products
      ON product_variants.product_id = products.id
    WHERE products.is_active = 1
      AND product_variants.stock <= product_variants.minimum_stock
  ''');

  // Total kategori yang digunakan produk aktif
  final categoryResult = await db.rawQuery('''
    SELECT COUNT(DISTINCT category_id) AS total
    FROM products
    WHERE is_active = 1
  ''');

  // Daftar stok menipis
  final lowStockItems = await db.rawQuery('''
    SELECT
      products.name AS product_name,
      product_variants.variant_name,
      product_variants.size,
      product_variants.color,
      product_variants.stock,
      product_variants.minimum_stock
    FROM product_variants
    INNER JOIN products
      ON product_variants.product_id = products.id
    WHERE products.is_active = 1
      AND product_variants.stock <= product_variants.minimum_stock
    ORDER BY product_variants.stock ASC
  ''');

  return {
    'total_products': productResult.first['total'],
    'total_stock': stockResult.first['total'],
    'low_stock': lowStockResult.first['total'],
    'total_categories': categoryResult.first['total'],
    'low_stock_items': lowStockItems,
  };
}

  // Edit produk dan varian sekaligus
  Future<void> updateProductWithVariant({
  required int productId,
  required int variantId,
  required Map<String, dynamic> productData,
  required Map<String, dynamic> variantData,
}) async {
  final db = await database;

  await db.transaction((txn) async {
    final data = Map<String, dynamic>.from(productData);
    data.remove('id');

    debugPrint('DATA PRODUK: $data');
    debugPrint('DATA VARIASI: $variantData');

    await txn.update(
      'products',
      data,
      where: 'id = ?',
      whereArgs: [productId],
    );

    await txn.update(
      'product_variants',
      variantData,
      where: 'id = ? AND product_id = ?',
      whereArgs: [variantId, productId],
    );
  });
}

}
