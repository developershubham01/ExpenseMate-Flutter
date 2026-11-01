/// Budget representation adhering to DATABASE.md budgets table
class BudgetItem {
  const BudgetItem({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.amount,
    this.currency = 'USD',
    required this.periodStart,
    required this.periodEnd,
    this.createdAt,
    this.categoryName,
    this.categoryIconKey,
    this.categoryColorHex,
  });

  final String id;
  final String userId;
  final String? categoryId; // null = overall monthly budget
  final double amount;
  final String currency;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime? createdAt;

  final String? categoryName;
  final String? categoryIconKey;
  final String? categoryColorHex;

  bool get isOverall => categoryId == null;

  BudgetItem copyWith({
    String? id,
    String? userId,
    String? categoryId,
    double? amount,
    String? currency,
    DateTime? periodStart,
    DateTime? periodEnd,
    DateTime? createdAt,
    String? categoryName,
    String? categoryIconKey,
    String? categoryColorHex,
  }) {
    return BudgetItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      createdAt: createdAt ?? this.createdAt,
      categoryName: categoryName ?? this.categoryName,
      categoryIconKey: categoryIconKey ?? this.categoryIconKey,
      categoryColorHex: categoryColorHex ?? this.categoryColorHex,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'currency': currency,
      'period_start': periodStart.toIso8601String().substring(0, 10),
      'period_end': periodEnd.toIso8601String().substring(0, 10),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory BudgetItem.fromMap(Map<String, dynamic> map) {
    return BudgetItem(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      categoryId: map['category_id'] as String?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] as String? ?? 'USD',
      periodStart: DateTime.parse(map['period_start'] as String),
      periodEnd: () {
        final parsed = DateTime.parse(map['period_end'] as String);
        return DateTime(parsed.year, parsed.month, parsed.day, 23, 59, 59, 999);
      }(),
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
      categoryName: map['category_name'] as String?,
      categoryIconKey: map['category_icon_key'] as String?,
      categoryColorHex: map['category_color_hex'] as String?,
    );
  }
}

class BudgetProgressData {
  const BudgetProgressData({
    required this.budget,
    required this.spentAmount,
    required this.limit,
    required this.remaining,
    required this.percentage,
    required this.isExceeded,
    required this.isApproaching,
  });

  final BudgetItem budget;
  final double spentAmount;
  final double limit;
  final double remaining;
  final int percentage;
  final bool isExceeded;
  final bool isApproaching;
}

