enum TransactionType {
  income,
  expense,
}

class Transaction {
  final String id;
  final String userId; // Firebase Auth UID - ensures user data separation
  final String walletId; // Wallet this transaction belongs to
  final TransactionType type;
  final double amount;
  final String category;
  final DateTime date;
  final String? note;
  final String? recurringTransactionId; // If created from recurring transaction
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.userId,
    required this.walletId,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
    this.recurringTransactionId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'walletId': walletId,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
      'recurringTransactionId': recurringTransactionId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Convert to Map for Firestore (with Timestamps)
  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'userId': userId,
      'walletId': walletId,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'amount': amount,
      'category': category,
      'date': date,
      'note': note,
      'recurringTransactionId': recurringTransactionId,
      'createdAt': createdAt,
    };
  }

  // Create from Firestore document snapshot
  factory Transaction.fromFirestore(Map<String, dynamic> data, String id) {
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) {
        return DateTime.parse(value);
      }
      return (value as dynamic).toDate();
    }

    return Transaction(
      id: id,
      userId: data['userId'] ?? '',
      walletId: data['walletId'] ?? '',
      type: data['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      amount: (data['amount'] ?? 0).toDouble(),
      category: data['category'] ?? '',
      date: parseDate(data['date']),
      note: data['note'],
      recurringTransactionId: data['recurringTransactionId'],
      createdAt: parseDate(data['createdAt']),
    );
  }

  // Create from Map (for backward compatibility)
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      walletId: map['walletId'] ?? '',
      type: map['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      amount: (map['amount'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      note: map['note'],
      recurringTransactionId: map['recurringTransactionId'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  // Copy with method for editing
  Transaction copyWith({
    String? id,
    String? userId,
    String? walletId,
    TransactionType? type,
    double? amount,
    String? category,
    DateTime? date,
    String? note,
    String? recurringTransactionId,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      walletId: walletId ?? this.walletId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      recurringTransactionId: recurringTransactionId ?? this.recurringTransactionId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
