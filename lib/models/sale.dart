class Sale {
  final int? id;
  final int productId;
  final int quantity;
  final double unitPrice;
  final double totalAmount;
  final String paymentMethod; // cash, card, mobile_money, etc.
  final String? customerName;
  final String? notes;
  final DateTime saleDate;
  final DateTime createdAt;

  Sale({
    this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    required this.paymentMethod,
    this.customerName,
    this.notes,
    DateTime? saleDate,
    DateTime? createdAt,
  }) : saleDate = saleDate ?? DateTime.now(),
       createdAt = createdAt ?? DateTime.now();

  double get profit => (unitPrice * quantity);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'customer_name': customerName,
      'notes': notes,
      'sale_date': saleDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id']?.toInt(),
      productId: map['product_id']?.toInt() ?? 0,
      quantity: map['quantity']?.toInt() ?? 0,
      unitPrice: map['unit_price']?.toDouble() ?? 0.0,
      totalAmount: map['total_amount']?.toDouble() ?? 0.0,
      paymentMethod: map['payment_method'] ?? 'cash',
      customerName: map['customer_name'],
      notes: map['notes'],
      saleDate: DateTime.parse(map['sale_date']),
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Sale copyWith({
    int? id,
    int? productId,
    int? quantity,
    double? unitPrice,
    double? totalAmount,
    String? paymentMethod,
    String? customerName,
    String? notes,
    DateTime? saleDate,
    DateTime? createdAt,
  }) {
    return Sale(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      customerName: customerName ?? this.customerName,
      notes: notes ?? this.notes,
      saleDate: saleDate ?? this.saleDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Sale(id: $id, productId: $productId, quantity: $quantity, totalAmount: $totalAmount, saleDate: $saleDate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Sale && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
   }