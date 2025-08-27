enum StockLogType {
  sale,
  restock,
  adjustment,
  initialStock,
}

class StockLog {
  final int? id;
  final int productId;
  final StockLogType type;
  final int quantityChange; // positive for restock/adjustment, negative for sales
  final int previousStock;
  final int newStock;
  final String reason;
  final String? notes;
  final DateTime timestamp;

  StockLog({
    this.id,
    required this.productId,
    required this.type,
    required this.quantityChange,
    required this.previousStock,
    required this.newStock,
    required this.reason,
    this.notes,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'type': type.name,
      'quantity_change': quantityChange,
      'previous_stock': previousStock,
      'new_stock': newStock,
      'reason': reason,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory StockLog.fromMap(Map<String, dynamic> map) {
    return StockLog(
      id: map['id']?.toInt(),
      productId: map['product_id']?.toInt() ?? 0,
      type: StockLogType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => StockLogType.adjustment,
      ),
      quantityChange: map['quantity_change']?.toInt() ?? 0,
      previousStock: map['previous_stock']?.toInt() ?? 0,
      newStock: map['new_stock']?.toInt() ?? 0,
      reason: map['reason'] ?? '',
      notes: map['notes'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  StockLog copyWith({
    int? id,
    int? productId,
    StockLogType? type,
    int? quantityChange,
    int? previousStock,
    int? newStock,
    String? reason,
    String? notes,
    DateTime? timestamp,
  }) {
    return StockLog(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      type: type ?? this.type,
      quantityChange: quantityChange ?? this.quantityChange,
      previousStock: previousStock ?? this.previousStock,
      newStock: newStock ?? this.newStock,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'StockLog(id: $id, productId: $productId, type: ${type.name}, quantityChange: $quantityChange, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StockLog && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}