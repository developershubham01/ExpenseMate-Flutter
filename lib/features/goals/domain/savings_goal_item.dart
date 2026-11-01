/// Savings Goal model adhering to DATABASE.md savings_goals table
class SavingsGoalItem {
  const SavingsGoalItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0.0,
    this.currency = 'USD',
    required this.targetDate,
    this.status = 'active', // 'active' | 'paused' | 'completed' | 'archived'
    this.createdAt,
  });

  final String id;
  final String userId;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final String currency;
  final DateTime targetDate;
  final String status;
  final DateTime? createdAt;

  double get remainingAmount => (targetAmount - currentAmount).clamp(0.0, targetAmount);
  double get progressRatio => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
  int get progressPercentage => (progressRatio * 100).round();

  SavingsGoalItem copyWith({
    String? id,
    String? userId,
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? currency,
    DateTime? targetDate,
    String? status,
    DateTime? createdAt,
  }) {
    return SavingsGoalItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      currency: currency ?? this.currency,
      targetDate: targetDate ?? this.targetDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'currency': currency,
      'target_date': targetDate.toIso8601String().substring(0, 10),
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory SavingsGoalItem.fromMap(Map<String, dynamic> map) {
    return SavingsGoalItem(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      name: map['name'] as String,
      targetAmount: (map['target_amount'] as num?)?.toDouble() ?? 0.0,
      currentAmount: (map['current_amount'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] as String? ?? 'USD',
      targetDate: DateTime.parse(map['target_date'] as String),
      status: map['status'] as String? ?? 'active',
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
    );
  }
}

