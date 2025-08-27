class Category {
  final int? id;
  final String name;
  final String description;
  final String? color;
  final DateTime createdAt;

  Category({
    this.id,
    required this.name,
    required this.description,
    this.color,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
   
   
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      color: map['color'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Category copyWith({
    int? id,
    String? name,
    String? description,
    String? color,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, description: $description, color: $color, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category && other.id == id && other.name == name;
  }

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}

