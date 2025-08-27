class Product {

  final int? id;

  final String name;

  final String description;

  final String? barcode;

  final String? qrCode;

  final double purchasePrice;

  final double sellingPrice;

  final String unit; // e.g., 'pieces', 'kg', 'liters'

  final int currentStock;

  final int minStockLevel;

  final String? imagePath;

  final int categoryId;

  final bool isActive;

  final DateTime createdAt;

  final DateTime? updatedAt;


  Product({

    this.id,

    required this.name,

    required this.description,

    this.barcode,

    this.qrCode,

    required this.purchasePrice,

    required this.sellingPrice,

    required this.unit,

    required this.currentStock,

    required this.minStockLevel,

    this.imagePath,

    required this.categoryId,

    this.isActive = true,

    DateTime? createdAt,

    this.updatedAt,

  }) : createdAt = createdAt ?? DateTime.now();


  double get profitMargin => sellingPrice - purchasePrice;

  double get profitPercentage => purchasePrice > 0 ? (profitMargin / purchasePrice) * 100 : 0;

  bool get isLowStock => currentStock <= minStockLevel;


  String get sellingPriceFranc => '${sellingPrice.toStringAsFixed(0)} F';

  String get purchasePriceFranc => '${purchasePrice.toStringAsFixed(0)} F';


  Map<String, dynamic> toMap() {

    return {

      'id': id,

      'name': name,

      'description': description,

      'barcode': barcode,

      'qr_code': qrCode,

      'purchase_price': purchasePrice,

      'selling_price': sellingPrice,

      'unit': unit,

      'current_stock': currentStock,

      'min_stock_level': minStockLevel,

      'image_path': imagePath,

      'category_id': categoryId,

      'is_active': isActive ? 1 : 0,

      'created_at': createdAt.toIso8601String(),

      'updated_at': updatedAt?.toIso8601String(),

    };

  }


  factory Product.fromMap(Map<String, dynamic> map) {

    return Product(

      id: map['id']?.toInt(),

      name: map['name'] ?? '',

      description: map['description'] ?? '',

      barcode: map['barcode'],

      qrCode: map['qr_code'],

      purchasePrice: map['purchase_price']?.toDouble() ?? 0.0,

      sellingPrice: map['selling_price']?.toDouble() ?? 0.0,

      unit: map['unit'] ?? 'pieces',

      currentStock: map['current_stock']?.toInt() ?? 0,

      minStockLevel: map['min_stock_level']?.toInt() ?? 0,

      imagePath: map['image_path'],

      categoryId: map['category_id']?.toInt() ?? 0,

      isActive: map['is_active'] == 1,

      createdAt: DateTime.parse(map['created_at']),

      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at']) : null,

    );

  }


  Product copyWith({

    int? id,

    String? name,

    String? description,

    String? barcode,

    String? qrCode,

    double? purchasePrice,

    double? sellingPrice,

    String? unit,

    int? currentStock,

    int? minStockLevel,

    String? imagePath,

    int? categoryId,

    bool? isActive,

    DateTime? createdAt,

    DateTime? updatedAt,

  }) {

    return Product(

      id: id ?? this.id,

      name: name ?? this.name,

      description: description ?? this.description,

      barcode: barcode ?? this.barcode,

      qrCode: qrCode ?? this.qrCode,

      purchasePrice: purchasePrice ?? this.purchasePrice,

      sellingPrice: sellingPrice ?? this.sellingPrice,

      unit: unit ?? this.unit,

      currentStock: currentStock ?? this.currentStock,

      minStockLevel: minStockLevel ?? this.minStockLevel,

      imagePath: imagePath ?? this.imagePath,

      categoryId: categoryId ?? this.categoryId,

      isActive: isActive ?? this.isActive,

      createdAt: createdAt ?? this.createdAt,

      updatedAt: updatedAt ?? DateTime.now(),

    );

  }


  @override

  String toString() {

    return 'Product(id: $id, name: $name, sellingPrice: $sellingPrice, currentStock: $currentStock)';

  }


  @override

  bool operator ==(Object other) {

    if (identical(this, other)) return true;

    return other is Product && other.id == id;

  }


  @override

  int get hashCode => id.hashCode;

} 