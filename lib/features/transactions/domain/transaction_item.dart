/// Transaction entity adhering to DATABASE.md transactions table
class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.categoryId,
    required this.type, // 'income' | 'expense' | 'transfer'
    required this.amount,
    this.currency = 'USD',
    this.description = '',
    this.merchant,
    this.paymentMethod,
    required this.occurredAt,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    // Denormalized joins for fast UI display without cascading queries
    this.categoryName,
    this.categoryIconKey,
    this.categoryColorHex,
    this.accountName,
  });

  final String id;
  final String userId;
  final String accountId;
  final String categoryId;
  final String type;
  final double amount;
  final String currency;
  final String description;
  final String? merchant;
  final String? paymentMethod;
  final DateTime occurredAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  // Joined metadata for UI convenience
  final String? categoryName;
  final String? categoryIconKey;
  final String? categoryColorHex;
  final String? accountName;

  bool get isDeleted => deletedAt != null;

  TransactionItem copyWith({
    String? id,
    String? userId,
    String? accountId,
    String? categoryId,
    String? type,
    double? amount,
    String? currency,
    String? description,
    String? merchant,
    String? paymentMethod,
    DateTime? occurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? categoryName,
    String? categoryIconKey,
    String? categoryColorHex,
    String? accountName,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      merchant: merchant ?? this.merchant,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      categoryName: categoryName ?? this.categoryName,
      categoryIconKey: categoryIconKey ?? this.categoryIconKey,
      categoryColorHex: categoryColorHex ?? this.categoryColorHex,
      accountName: accountName ?? this.accountName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'account_id': accountId,
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'currency': currency,
      'description': description,
      'merchant': merchant,
      'payment_method': paymentMethod,
      'occurred_at': occurredAt.toUtc().toIso8601String(),
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
      'category_name': categoryName,
      'category_icon_key': categoryIconKey,
      'category_color_hex': categoryColorHex,
      'account_name': accountName,
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      accountId: map['account_id'] as String? ?? '',
      categoryId: map['category_id'] as String? ?? '',
      type: map['type'] as String? ?? 'expense',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] as String? ?? 'USD',
      description: map['description'] as String? ?? '',
      merchant: map['merchant'] as String?,
      paymentMethod: map['payment_method'] as String?,
      occurredAt: map['occurred_at'] != null
          ? DateTime.parse(map['occurred_at'] as String)
          : DateTime.now(),
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'] as String) : null,
      deletedAt: map['deleted_at'] != null ? DateTime.tryParse(map['deleted_at'] as String) : null,
      categoryName: map['category_name'] as String?,
      categoryIconKey: map['category_icon_key'] as String?,
      categoryColorHex: map['category_color_hex'] as String?,
      accountName: map['account_name'] as String?,
    );
  }
}

