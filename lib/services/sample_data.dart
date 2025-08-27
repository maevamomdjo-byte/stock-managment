import 'package:store_and_sales_system/models/category.dart';
import 'package:store_and_sales_system/models/product.dart';
import 'package:store_and_sales_system/models/sale.dart';
import 'package:store_and_sales_system/services/database_helper.dart';

class SampleDataService {
  static final SampleDataService _instance = SampleDataService._internal();
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  SampleDataService._internal();

  factory SampleDataService() => _instance;

  Future<void> initializeSampleData() async {
    try {
      // Check if data already exists
      final existingCategories = await _dbHelper.getCategories();
      if (existingCategories.isNotEmpty) {
        print('Sample data already exists');
        return;
      }

      print('Creating sample data...');

      // Create categories
      final categories = await _createSampleCategories();
      print('Created ${categories.length} categories');

      // Create products
      final products = await _createSampleProducts(categories);
      print('Created ${products.length} products');

      // Create some sample sales
      await _createSampleSales(products);
      print('Created sample sales');

      print('Sample data initialization completed');
    } catch (e) {
      print('Error initializing sample data: $e');
    }
  }

  Future<List<int>> _createSampleCategories() async {
    final categories = [
      Category(
        name: 'Groceries',
        description: 'Food and grocery items',
        color: '#4CAF50',
      ),
      Category(
        name: 'Electronics',
        description: 'Electronic devices and accessories',
        color: '#2196F3',
      ),
      Category(
        name: 'Beverages',
        description: 'Drinks and beverages',
        color: '#FF9800',
      ),
      Category(
        name: 'Personal Care',
        description: 'Personal hygiene and care products',
        color: '#9C27B0',
      ),
      Category(
        name: 'Household',
        description: 'Household items and supplies',
        color: '#795548',
      ),
    ];

    List<int> categoryIds = [];
    for (var category in categories) {
      final id = await _dbHelper.insertCategory(category);
      categoryIds.add(id);
    }

    return categoryIds;
  }

  Future<List<int>> _createSampleProducts(List<int> categoryIds) async {
    final products = [
      // Groceries
      Product(
        name: 'Rice (5kg)',
        description: 'Premium quality rice',
        purchasePrice: 2500,
        sellingPrice: 3000,
        unit: 'bag',
        currentStock: 50,
        minStockLevel: 10,
        categoryId: categoryIds[0],
        barcode: '1234567890123',
      ),
      Product(
        name: 'Cooking Oil (1L)',
        description: 'Vegetable cooking oil',
        purchasePrice: 800,
        sellingPrice: 1000,
        unit: 'bottle',
        currentStock: 25,
        minStockLevel: 5,
        categoryId: categoryIds[0],
      ),
      Product(
        name: 'Bread',
        description: 'Fresh white bread',
        purchasePrice: 300,
        sellingPrice: 400,
        unit: 'loaf',
        currentStock: 20,
        minStockLevel: 5,
        categoryId: categoryIds[0],
      ),

      // Electronics
      Product(
        name: 'Mobile Phone Charger',
        description: 'Universal USB charger',
        purchasePrice: 1500,
        sellingPrice: 2500,
        unit: 'piece',
        currentStock: 15,
        minStockLevel: 3,
        categoryId: categoryIds[1],
      ),
      Product(
        name: 'Earphones',
        description: 'In-ear headphones',
        purchasePrice: 800,
        sellingPrice: 1200,
        unit: 'piece',
        currentStock: 8,
        minStockLevel: 5,
        categoryId: categoryIds[1],
      ),

      // Beverages
      Product(
        name: 'Coca Cola (350ml)',
        description: 'Soft drink',
        purchasePrice: 150,
        sellingPrice: 200,
        unit: 'bottle',
        currentStock: 100,
        minStockLevel: 20,
        categoryId: categoryIds[2],
      ),
      Product(
        name: 'Bottled Water (75cl)',
        description: 'Pure drinking water',
        purchasePrice: 100,
        sellingPrice: 150,
        unit: 'bottle',
        currentStock: 200,
        minStockLevel: 50,
        categoryId: categoryIds[2],
      ),

      // Personal Care
      Product(
        name: 'Toothpaste',
        description: 'Fluoride toothpaste',
        purchasePrice: 500,
        sellingPrice: 700,
        unit: 'tube',
        currentStock: 12,
        minStockLevel: 5,
        categoryId: categoryIds[3],
      ),
      Product(
        name: 'Soap',
        description: 'Antibacterial soap bar',
        purchasePrice: 200,
        sellingPrice: 300,
        unit: 'bar',
        currentStock: 30,
        minStockLevel: 10,
        categoryId: categoryIds[3],
      ),

      // Household
      Product(
        name: 'Detergent (1kg)',
        description: 'Washing powder',
        purchasePrice: 800,
        sellingPrice: 1000,
        unit: 'pack',
        currentStock: 18,
        minStockLevel: 8,
        categoryId: categoryIds[4],
      ),
    ];

    List<int> productIds = [];
    for (var product in products) {
      final id = await _dbHelper.insertProduct(product);
      productIds.add(id);
    }

    return productIds;
  }

  Future<void> _createSampleSales(List<int> productIds) async {
    final now = DateTime.now();
    
    // Create sales for the past few days
    final sales = [
      // Today's sales
      Sale(
        productId: productIds[5], // Coca Cola
        quantity: 5,
        unitPrice: 200,
        totalAmount: 1000,
        paymentMethod: 'cash',
        saleDate: now,
      ),
      Sale(
        productId: productIds[6], // Water
        quantity: 10,
        unitPrice: 150,
        totalAmount: 1500,
        paymentMethod: 'card',
        customerName: 'John Doe',
        saleDate: now,
      ),
      Sale(
        productId: productIds[2], // Bread
        quantity: 3,
        unitPrice: 400,
        totalAmount: 1200,
        paymentMethod: 'cash',
        saleDate: now,
      ),

      // Yesterday's sales
      Sale(
        productId: productIds[0], // Rice
        quantity: 2,
        unitPrice: 3000,
        totalAmount: 6000,
        paymentMethod: 'cash',
        saleDate: now.subtract(Duration(days: 1)),
      ),
      Sale(
        productId: productIds[1], // Cooking Oil
        quantity: 1,
        unitPrice: 1000,
        totalAmount: 1000,
        paymentMethod: 'mobile_money',
        saleDate: now.subtract(Duration(days: 1)),
      ),

      // 2 days ago
      Sale(
        productId: productIds[3], // Phone Charger
        quantity: 1,
        unitPrice: 2500,
        totalAmount: 2500,
        paymentMethod: 'card',
        customerName: 'Jane Smith',
        saleDate: now.subtract(Duration(days: 2)),
      ),
      Sale(
        productId: productIds[4], // Earphones
        quantity: 2,
        unitPrice: 1200,
        totalAmount: 2400,
        paymentMethod: 'cash',
        saleDate: now.subtract(Duration(days: 2)),
      ),
    ];

    for (var sale in sales) {
      try {
        await _dbHelper.insertSale(sale);
      } catch (e) {
        print('Error inserting sample sale: $e');
      }
    }
  }
}