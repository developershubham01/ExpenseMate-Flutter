/// Category model adhering to DATABASE.md categories table
class CategoryItem {
  const CategoryItem({
    required this.id,
    this.userId,
    required this.name,
    required this.transactionType, // 'income' | 'expense'
    required this.iconKey,
    required this.colorKey,
    this.isDefault = false,
    this.createdAt,
  });

  final String id;
  final String? userId;
  final String name;
  final String transactionType;
  final String iconKey;
  final String colorKey;
  final bool isDefault;
  final DateTime? createdAt;

  bool get isSystemDefault => userId == null || isDefault;

  CategoryItem copyWith({
    String? id,
    String? userId,
    String? name,
    String? transactionType,
    String? iconKey,
    String? colorKey,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return CategoryItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      transactionType: transactionType ?? this.transactionType,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'transaction_type': transactionType,
      'icon_key': iconKey,
      'color_key': colorKey,
      'is_default': isDefault,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory CategoryItem.fromMap(Map<String, dynamic> map) {
    return CategoryItem(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      name: map['name'] as String,
      transactionType: map['transaction_type'] as String,
      iconKey: map['icon_key'] as String? ?? 'more_horiz',
      colorKey: map['color_key'] as String? ?? '#7C3224',
      isDefault: map['is_default'] as bool? ?? false,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
    );
  }
}

