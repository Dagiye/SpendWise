import '../models/transaction.dart';

class TransactionService {
  static final TransactionService _instance = TransactionService._internal();
  factory TransactionService() => _instance;
  TransactionService._internal();

  final List<Transaction> _transactions = [];

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  // Add transaction
  void addTransaction(Transaction transaction) {
    _transactions.add(transaction);
  }

  // Update transaction
  void updateTransaction(Transaction updatedTransaction) {
    final index =
        _transactions.indexWhere((t) => t.id == updatedTransaction.id);
    if (index != -1) {
      _transactions[index] = updatedTransaction;
    }
  }

  // Delete transaction
  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
  }

  // Get transactions by type
  List<Transaction> getTransactionsByType(TransactionType type) {
    return _transactions.where((t) => t.type == type).toList();
  }

  // Get total income
  double getTotalIncome() {
    return _transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Get total expenses
  double getTotalExpenses() {
    return _transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Get balance
  double getBalance() {
    return getTotalIncome() - getTotalExpenses();
  }

  // Get recent transactions
  List<Transaction> getRecentTransactions({int limit = 10}) {
    final sorted = List<Transaction>.from(_transactions);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }

  // Get transactions by date range
  List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return _transactions.where((t) {
      return t.date.isAfter(start.subtract(const Duration(days: 1))) &&
          t.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  // Get daily transactions
  List<Transaction> getDailyTransactions(DateTime date) {
    return _transactions.where((t) {
      return t.date.year == date.year &&
          t.date.month == date.month &&
          t.date.day == date.day;
    }).toList();
  }

  // Get weekly transactions (last 7 days)
  List<Transaction> getWeeklyTransactions() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return getTransactionsByDateRange(weekAgo, now);
  }

  // Clear all transactions (for testing/logout)
  void clearAll() {
    _transactions.clear();
  }
}
