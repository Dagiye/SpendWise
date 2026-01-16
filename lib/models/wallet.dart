/// Wallet model for storing wallet information in Firestore
/// Each wallet belongs to a user and contains multiple transactions
class Wallet {
  final String id;
  final String userId; // Firebase Auth UID
  final String name;
  final double balance;
  final String currency;
  final DateTime createdAt;
  final DateTime updatedAt;

  Wallet({
    required this.id,
    required this.userId,
    required this.name,
    required this.balance,
    this.currency = 'Birr',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'balance': balance,
      'currency': currency,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from Firestore document
  factory Wallet.fromMap(Map<String, dynamic> map) {
    return Wallet(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      balance: (map['balance'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'Birr',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  // Create from Firestore document snapshot
  //
  // Note: We support both legacy string dates (saved with toIso8601String)
  // and Firestore Timestamp objects to avoid crashes when the schema evolves.
  factory Wallet.fromFirestore(Map<String, dynamic> data, String id) {
    DateTime _parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      // Firestore Timestamp
      if (value is DateTime) return value;
      try {
        // For Timestamp-like objects with toDate()
        // ignore: avoid_dynamic_calls
        if (value.toDate is Function) {
          // ignore: avoid_dynamic_calls
          return value.toDate() as DateTime;
        }
      } catch (_) {
        // Fallback to string parsing below
      }
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (_) {
          return DateTime.now();
        }
      }
      return DateTime.now();
    }

    return Wallet(
      id: id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      balance: (data['balance'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'Birr',
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  // Copy with method
  Wallet copyWith({
    String? id,
    String? userId,
    String? name,
    double? balance,
    String? currency,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
