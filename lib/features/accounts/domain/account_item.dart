/// Account representation adhering to DATABASE.md accounts table
class AccountItem {
  const AccountItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.type, // 'cash' | 'bank' | 'upi' | 'card' | 'other'
    this.openingBalance = 0.0,
    this.currency = 'USD',
    this.archivedAt,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String name;
  final String type;
  final double openingBalance;
  final String currency;
  final DateTime? archivedAt;
  final DateTime? createdAt;

  bool get isArchived => archivedAt != null;

  AccountItem copyWith({
    String? id,
    String? userId,
    String? name,
    String? type,
    double? openingBalance,
    String? currency,
    DateTime? archivedAt,
    DateTime? createdAt,
  }) {
    return AccountItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalance: openingBalance ?? this.openingBalance,
      currency: currency ?? this.currency,
      archivedAt: archivedAt ?? this.archivedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'opening_balance': openingBalance,
      'currency': currency,
      'archived_at': archivedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory AccountItem.fromMap(Map<String, dynamic> map) {
    return AccountItem(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      name: map['name'] as String,
      type: map['type'] as String? ?? 'cash',
      openingBalance: (map['opening_balance'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] as String? ?? 'USD',
      archivedAt: map['archived_at'] != null ? DateTime.tryParse(map['archived_at'] as String) : null,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
    );
  }
}

