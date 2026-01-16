import 'transaction.dart';

/// Recurrence interval for recurring transactions
enum RecurrenceInterval {
  daily,
  weekly,
  monthly,
}

/// RecurringTransaction model for storing recurring transactions in Firestore
/// These are automatically applied based on their interval
class RecurringTransaction {
  final String id;
  final String userId; // Firebase Auth UID
  final String walletId; // Wallet this recurring transaction belongs to
  final TransactionType type;
  final double amount;
  final String category;
  final RecurrenceInterval interval;
  final DateTime startDate;
  final DateTime? endDate; // Optional end date
  final String? note;
  final DateTime lastApplied; // Last time this transaction was applied
  final DateTime createdAt;
  final bool isActive; // Whether this recurring transaction is active

  RecurringTransaction({
    required this.id,
    required this.userId,
    required this.walletId,
    required this.type,
    required this.amount,
    required this.category,
    required this.interval,
    required this.startDate,
    this.endDate,
    this.note,
    DateTime? lastApplied,
    DateTime? createdAt,
    this.isActive = true,
  })  : lastApplied = lastApplied ?? startDate,
        createdAt = createdAt ?? DateTime.now();

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'walletId': walletId,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'amount': amount,
      'category': category,
      'interval': interval.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'note': note,
      'lastApplied': lastApplied.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  // Create from Firestore document
  factory RecurringTransaction.fromMap(Map<String, dynamic> map) {
    RecurrenceInterval parseInterval(String interval) {
      switch (interval) {
        case 'daily':
          return RecurrenceInterval.daily;
        case 'weekly':
          return RecurrenceInterval.weekly;
        case 'monthly':
          return RecurrenceInterval.monthly;
        default:
          return RecurrenceInterval.monthly;
      }
    }

    return RecurringTransaction(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      walletId: map['walletId'] ?? '',
      type: map['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      amount: (map['amount'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      interval: parseInterval(map['interval'] ?? 'monthly'),
      startDate: DateTime.parse(map['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      note: map['note'],
      lastApplied: DateTime.parse(
          map['lastApplied'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(
          map['createdAt'] ?? DateTime.now().toIso8601String()),
      isActive: map['isActive'] ?? true,
    );
  }

  // Create from Firestore document snapshot
  factory RecurringTransaction.fromFirestore(
      Map<String, dynamic> data, String id) {
    RecurrenceInterval parseInterval(String interval) {
      switch (interval) {
        case 'daily':
          return RecurrenceInterval.daily;
        case 'weekly':
          return RecurrenceInterval.weekly;
        case 'monthly':
          return RecurrenceInterval.monthly;
        default:
          return RecurrenceInterval.monthly;
      }
    }

    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) {
        return DateTime.parse(value);
      }
      return (value as dynamic).toDate();
    }

    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      if (value is String) {
        return DateTime.parse(value);
      }
      return (value as dynamic).toDate();
    }

    return RecurringTransaction(
      id: id,
      userId: data['userId'] ?? '',
      walletId: data['walletId'] ?? '',
      type: data['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      amount: (data['amount'] ?? 0).toDouble(),
      category: data['category'] ?? '',
      interval: parseInterval(data['interval'] ?? 'monthly'),
      startDate: parseDate(data['startDate']),
      endDate: parseNullableDate(data['endDate']),
      note: data['note'],
      lastApplied: parseDate(data['lastApplied']),
      createdAt: parseDate(data['createdAt']),
      isActive: data['isActive'] ?? true,
    );
  }

  // Check if this recurring transaction should be applied today
  bool shouldApplyToday() {
    if (!isActive) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastAppliedDay = DateTime(
        lastApplied.year, lastApplied.month, lastApplied.day);

    // Check if end date has passed
    if (endDate != null) {
      final endDateDay = DateTime(endDate!.year, endDate!.month, endDate!.day);
      if (today.isAfter(endDateDay)) return false;
    }

    // Check if start date has passed
    final startDateDay =
        DateTime(startDate.year, startDate.month, startDate.day);
    if (today.isBefore(startDateDay)) return false;

    // Check if already applied today
    if (today.isAtSameMomentAs(lastAppliedDay)) return false;

    // Check interval
    switch (interval) {
      case RecurrenceInterval.daily:
        return true;
      case RecurrenceInterval.weekly:
        return now.difference(lastApplied).inDays >= 7;
      case RecurrenceInterval.monthly:
        final monthsDifference = (now.year - lastApplied.year) * 12 +
            (now.month - lastApplied.month);
        return monthsDifference >= 1;
    }
  }

  // Copy with method
  RecurringTransaction copyWith({
    String? id,
    String? userId,
    String? walletId,
    TransactionType? type,
    double? amount,
    String? category,
    RecurrenceInterval? interval,
    DateTime? startDate,
    DateTime? endDate,
    String? note,
    DateTime? lastApplied,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      walletId: walletId ?? this.walletId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      interval: interval ?? this.interval,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      note: note ?? this.note,
      lastApplied: lastApplied ?? this.lastApplied,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
