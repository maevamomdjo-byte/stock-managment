import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:store_and_sales_system/models/category.dart';
import 'package:store_and_sales_system/models/product.dart';
import 'package:store_and_sales_system/models/sale.dart';
import 'package:store_and_sales_system/models/stock_log.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<int> insertCategory(Category category) async {
    final db = await database;
    return await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = await join(databasesPath, 'store_sales.db');

    print('Database path: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
      onOpen: (db) {
        print('Database opened successfully');
      },
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    print('Creating database tables...');

    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL,
        color TEXT,
        created_at TEXT
      )
    ''');
    List<Category> _categories = [
      Category(
        name: 'Fruits & Vegetables',
        description: 'Fresh fruits and vegetables',
        color: '#66CC66',
      ),
      Category(
        name: 'Dairy',
        description: 'Milk, cheese, yogurt, and other dairy products',
        color: '#FFCC99',
      ),
      Category(
        name: 'Bakery',
        description: 'Bread, cakes, pastries, and baked goods',
        color: '#FF9966',
      ),
      Category(
        name: 'Meat & Poultry',
        description: 'Fresh and frozen meat and poultry',
        color: '#CC6666',
      ),
      Category(
        name: 'Seafood',
        description: 'Fresh and frozen fish and seafood',
        color: '#3399FF',
      ),
      Category(
        name: 'Beverages',
        description: 'Soft drinks, juices, water, and other beverages',
        color: '#FFCC00',
      ),
      Category(
        name: 'Snacks',
        description: 'Chips, cookies, crackers, and snack foods',
        color: '#FF9966',
      ),
      Category(
        name: 'Canned & Jarred Goods',
        description: 'Canned vegetables, fruits, sauces, and spreads',
        color: '#FFCC99',
      ),
      Category(
        name: 'Frozen Foods',
        description: 'Frozen meals, vegetables, and desserts',
        color: '#66CCCC',
      ),
      Category(
        name: 'Dry Goods & Pasta',
        description: 'Rice, pasta, grains, and dry foods',
        color: '#CCCC66',
      ),
      Category(
        name: 'Breakfast & Cereals',
        description: 'Cereals, oats, and breakfast foods',
        color: '#FFCC66',
      ),
      Category(
        name: 'Condiments & Sauces',
        description: 'Ketchup, mayonnaise, spices, and sauces',
        color: '#CC9966',
      ),
      Category(
        name: 'Oils & Vinegars',
        description: 'Cooking oils, olive oil, and vinegars',
        color: '#FFCC99',
      ),
      Category(
        name: 'Confectionery',
        description: 'Chocolate, candy, and sweets',
        color: '#FF6666',
      ),
      Category(
        name: 'Personal Care',
        description: 'Shampoo, soap, toothpaste, and hygiene products',
        color: '#CC99FF',
      ),
      Category(
        name: 'Household Supplies',
        description: 'Cleaning products, detergents, and paper goods',
        color: '#99CC99',
      ),
      Category(
        name: 'Baby Products',
        description: 'Baby food, diapers, and baby care items',
        color: '#FF99CC',
      ),
      Category(
        name: 'Pet Supplies',
        description: 'Pet food and pet care products',
        color: '#66CCFF',
      ),
      Category(
        name: 'Health & Wellness',
        description: 'Vitamins, supplements, and health products',
        color: '#99FF66',
      ),
      Category(
        name: 'Alcoholic Beverages',
        description: 'Beer, wine, and spirits',
        color: '#FF9933',
      ),
      Category(
        name: 'International Foods',
        description: 'Ethnic and international food products',
        color: '#CC66FF',
      ),
      Category(
        name: 'Deli',
        description: 'Prepared foods, cold cuts, and cheeses',
        color: '#FFCC66',
      ),
      Category(
        name: 'Organic & Natural',
        description: 'Organic and natural food products',
        color: '#66CC66',
      ),
      Category(
        name: 'Stationery',
        description: 'Office and school supplies',
        color: '#FFCCFF',
      ),
      Category(
        name: 'Electronics',
        description: 'Small electronics and batteries',
        color: '#CCCCFF',
      ),
    ];
    for (var category in _categories) {
      await db.insert('categories', {
        'name': category.name,
        'description': category.description,
        'color': category.color,
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    // Products table
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        barcode TEXT,
        qr_code TEXT,
        purchase_price REAL NOT NULL,
        selling_price REAL NOT NULL,
        unit TEXT NOT NULL,
        current_stock INTEGER NOT NULL,
        min_stock_level INTEGER NOT NULL,
        image_path TEXT,
        category_id INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT,
        updated_at TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');
    // Récupérer l'id de la catégorie "Oils & Vinegars"
    final List<Map<String, dynamic>> categoryResult = await db.query(
      'categories',
      where: 'name = ?',
      whereArgs: ['Oils & Vinegars'],
    );

    int categoryId;
    if (categoryResult.isNotEmpty) {
      categoryId = categoryResult.first['id'] as int;
    } else {
      categoryId = await db.insert('categories', {
        'name': 'Oils & Vinegars',
        'description': 'Cooking oils, olive oil, and vinegars',
        'color': '#FFCC99',
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    // Insérer le produit "Mayor Oil"
    await db.insert('products', {
      'name': 'Mayor Oil',
      'description': 'High quality cooking oil',
      'barcode': 'BC0001',
      'qr_code': 'QR0001',
      'purchase_price': 500.0,
      'selling_price': 650.0,
      'unit': 'bottle',
      'current_stock': 100,
      'min_stock_level': 10,
      'image_path': null,
      'category_id': categoryId,
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': null,
    });

    // Sales table
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        total_amount REAL NOT NULL,
        payment_method TEXT NOT NULL,
        customer_name TEXT,
        notes TEXT,
        sale_date TEXT,
        created_at TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE user(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL,
        password INTEGER NOT NULL,
        phone_number INTEGER NOT NULL,
        location TEXT NOT NULL,
        OPTION TEXT NOT NULL
      )
    ''');

    // Stock logs table
    await db.execute('''
      CREATE TABLE stock_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        quantity_change INTEGER NOT NULL,
        previous_stock INTEGER NOT NULL,
        new_stock INTEGER NOT NULL,
        reason TEXT NOT NULL,
        notes TEXT,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_products_category ON products(category_id)');
    await db.execute('CREATE INDEX idx_sales_product ON sales(product_id)');
    await db.execute('CREATE INDEX idx_sales_date ON sales(sale_date)');
    await db.execute('CREATE INDEX idx_stock_logs_product ON stock_logs(product_id)');
    print('Database tables created successfully');
  }

  // Category CRUD operations
  Future<int> insertCategor(Category category) async {
    final db = await database;
    try {
      final id = await db.insert('categories', category.toMap());
      print('Category inserted with ID: $id');
      return id;
    } catch (e) {
      print('Error inserting category: $e');
      rethrow;
    }
  }

  Future<List<Category>> getCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  Future<Category?> getCategoryById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty ? Category.fromMap(maps.first) : null;
  }

  Future<int> updateCategory(Category category) async {
    final db = await database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Product CRUD operations
  Future<int> insertProduct(Product product) async {
    final db = await database;
    try {
      final id = await db.insert('products', product.toMap());

      // Create initial stock log
      if (product.currentStock > 0) {
        await insertStockLog(StockLog(
          productId: id,
          type: StockLogType.initialStock,
          quantityChange: product.currentStock,
          previousStock: 0,
          newStock: product.currentStock,
          reason: 'Initial stock',
        ));
      }

      print('Product inserted with ID: $id');
      return id;
    } catch (e) {
      print('Error inserting product: $e');
      rethrow;
    }
  }

  Future<List<Product>> getProducts({bool activeOnly = true}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: activeOnly ? 'is_active = ?' : null,
      whereArgs: activeOnly ? [1] : null,
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<List<Product>> getProductsByCategory(int categoryId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'category_id = ? AND is_active = ?',
      whereArgs: [categoryId, 1],
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<List<Product>> getLowStockProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT * FROM products WHERE current_stock <= min_stock_level AND is_active = 1 ORDER BY name ASC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<Product?> getProductById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty ? Product.fromMap(maps.first) : null;
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'barcode = ? AND is_active = ?',
      whereArgs: [barcode, 1],
    );
    return maps.isNotEmpty ? Product.fromMap(maps.first) : null;
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> updateProductStock(int productId, int newStock, String reason, {String? notes}) async {
    final db = await database;

    // Get current product
    final product = await getProductById(productId);
    if (product == null) throw Exception('Product not found');

    final previousStock = product.currentStock;
    final quantityChange = newStock - previousStock;

    // Update product stock
    await db.update(
      'products',
      {'current_stock': newStock, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [productId],
    );

    // Create stock log
    await insertStockLog(StockLog(
      productId: productId,
      type: StockLogType.adjustment,
      quantityChange: quantityChange,
      previousStock: previousStock,
      newStock: newStock,
      reason: reason,
      notes: notes,
    ));

    return 1;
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

  Future<void> seedCategories() async {
    final defaultCategories = [
      Category(name: 'Fruits & Vegetables', description: 'Fresh fruits and vegetables'),
      Category(name: 'Dairy', description: 'Milk, cheese, yogurt, and other dairy products'),
      Category(name: 'Bakery', description: 'Bread, cakes, pastries, and baked goods'),
      Category(name: 'Meat & Poultry', description: 'Fresh and frozen meat and poultry'),
      Category(name: 'Seafood', description: 'Fresh and frozen fish and seafood'),
      Category(name: 'Beverages', description: 'Soft drinks, juices, water, and other beverages'),
      Category(name: 'Snacks', description: 'Chips, cookies, crackers, and snack foods'),
      Category(name: 'Canned & Jarred Goods', description: 'Canned vegetables, fruits, sauces, and spreads'),
      Category(name: 'Frozen Foods', description: 'Frozen meals, vegetables, and desserts'),
      Category(name: 'Dry Goods & Pasta', description: 'Rice, pasta, grains, and dry foods'),
      Category(name: 'Breakfast & Cereals', description: 'Cereals, oats, and breakfast foods'),
      Category(name: 'Condiments & Sauces', description: 'Ketchup, mayonnaise, spices, and sauces'),
      Category(name: 'Oils & Vinegars', description: 'Cooking oils, olive oil, and vinegars'),
      Category(name: 'Confectionery', description: 'Chocolate, candy, and sweets'),
      Category(name: 'Personal Care', description: 'Shampoo, soap, toothpaste, and hygiene products'),
      Category(name: 'Household Supplies', description: 'Cleaning products, detergents, and paper goods'),
      Category(name: 'Baby Products', description: 'Baby food, diapers, and baby care items'),
      Category(name: 'Pet Supplies', description: 'Pet food and pet care products'),
      Category(name: 'Health & Wellness', description: 'Vitamins, supplements, and health products'),
      Category(name: 'Alcoholic Beverages', description: 'Beer, wine, and spirits'),
      Category(name: 'International Foods', description: 'Ethnic and international food products'),
      Category(name: 'Deli', description: 'Prepared foods, cold cuts, and cheeses'),
      Category(name: 'Organic & Natural', description: 'Organic and natural food products'),
      Category(name: 'Stationery', description: 'Office and school supplies'),
      Category(name: 'Electronics', description: 'Small electronics and batteries'),
    ];

    for (var category in defaultCategories) {
      try {
        await insertCategory(category);
      } catch (e) {
        print('Category "${category.name}" already exists, skipping...');
      }
    }

    print('Default categories seeded successfully!');
  }

  // Sale CRUD operations
  Future<int> insertSale(Sale sale) async {
    final db = await database;

    try {
      await db.transaction((txn) async {
        final saleId = await txn.insert('sales', sale.toMap());
        final product = await getProductById(sale.productId);
        if (product == null) throw Exception('Product not found');

        final newStock = product.currentStock - sale.quantity;
        if (newStock < 0) throw Exception('Insufficient stock');

        await txn.update(
          'products',
          {'current_stock': newStock, 'updated_at': DateTime.now().toIso8601String()},
          where: 'id = ?',
          whereArgs: [sale.productId],
        );

        await txn.insert('stock_logs', StockLog(
          productId: sale.productId,
          type: StockLogType.sale,
          quantityChange: -sale.quantity,
          previousStock: product.currentStock,
          newStock: newStock,
          reason: 'Sale transaction',
          notes: 'Sale ID: $saleId',
        ).toMap());

        print('Sale inserted with ID: $saleId');
      });

      return 1;
    } catch (e) {
      print('Error inserting sale: $e');
      rethrow;
    }
  }

  Future<List<Sale>> getSales({DateTime? startDate, DateTime? endDate}) async {
    final db = await database;
    String where = '';
    List<dynamic> whereArgs = [];

    if (startDate != null && endDate != null) {
      where = 'sale_date BETWEEN ? AND ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    } else if (startDate != null) {
      where = 'sale_date >= ?';
      whereArgs = [startDate.toIso8601String()];
    } else if (endDate != null) {
      where = 'sale_date <= ?';
      whereArgs = [endDate.toIso8601String()];
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'sales',
      where: where.isNotEmpty ? where : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'sale_date DESC',
    );

    return List.generate(maps.length, (i) => Sale.fromMap(maps[i]));
  }

  Future<List<Map<String, dynamic>>> getSalesWithProducts({DateTime? startDate, DateTime? endDate}) async {
    final db = await database;
    String where = '';
    List<dynamic> whereArgs = [];

    if (startDate != null && endDate != null) {
      where = 'WHERE s.sale_date BETWEEN ? AND ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    } else if (startDate != null) {
      where = 'WHERE s.sale_date >= ?';
      whereArgs = [startDate.toIso8601String()];
    } else if (endDate != null) {
      where = 'WHERE s.sale_date <= ?';
      whereArgs = [endDate.toIso8601String()];
    }

    return await db.rawQuery('''
      SELECT s.*, p.name as product_name, p.purchase_price, p.unit
      FROM sales s
      JOIN products p ON s.product_id = p.id
      $where
      ORDER BY s.sale_date DESC
    ''', whereArgs);
  }

  Future<Sale?> getSaleById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sales',
      where: 'id = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty ? Sale.fromMap(maps.first) : null;
  }

  // Stock log operations
  Future<int> insertStockLog(StockLog stockLog) async {
    final db = await database;
    return await db.insert('stock_logs', stockLog.toMap());
  }

  Future<List<StockLog>> getStockLogs({int? productId}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'stock_logs',
      where: productId != null ? 'product_id = ?' : null,
      whereArgs: productId != null ? [productId] : null,
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) => StockLog.fromMap(maps[i]));
  }

  // Analytics queries
  Future<Map<String, double>> getDailySales({DateTime? date}) async {
    final db = await database;
    final targetDate = date ?? DateTime.now();
    final startOfDay = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final endOfDay = startOfDay.add(Duration(days: 1));

    final result = await db.rawQuery('''
      SELECT
        COUNT(*) as transaction_count,
        SUM(total_amount) as total_revenue,
        SUM((unit_price - (SELECT purchase_price FROM products WHERE id = product_id)) * quantity) as total_profit
      FROM sales
      WHERE sale_date >= ? AND sale_date < ?
    ''', [startOfDay.toIso8601String(), endOfDay.toIso8601String()]);

    if (result.isNotEmpty) {
      return {
        'transaction_count': (result.first['transaction_count'] as int? ?? 0).toDouble(),
        'total_revenue': result.first['total_revenue'] as double? ?? 0.0,
        'total_profit': result.first['total_profit'] as double? ?? 0.0,
      };
    }

    return {'transaction_count': 0.0, 'total_revenue': 0.0, 'total_profit': 0.0};
  }

  Future<List<Map<String, dynamic>>> getTopSellingProducts({int limit = 10}) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT
        p.id, p.name, p.selling_price, p.purchase_price, p.unit,
        SUM(s.quantity) as total_sold,
        SUM(s.total_amount) as total_revenue,
        SUM((s.unit_price - p.purchase_price) * s.quantity) as total_profit
      FROM products p
      JOIN sales s ON p.id = s.product_id
      GROUP BY p.id, p.name, p.selling_price, p.purchase_price, p.unit
      ORDER BY total_sold DESC
      LIMIT ?
    ''', [limit]);
  }

  // Database maintenance
  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'store_sales.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}