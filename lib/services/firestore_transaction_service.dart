import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction.dart';

/// FirestoreTransactionService - Manages transactions in Firestore
/// All transactions are user-specific and belong to a wallet
/// Uses FirebaseAuth.currentUser.uid for user data isolation
class FirestoreTransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Firestore collection path for transactions
  String _getTransactionsPath() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');
    return 'users/$userId/transactions';
  }

  /// Get stream of all transactions for current user (real-time)
  Stream<List<Transaction>> getTransactionsStream() {
    return _firestore
        .collection(_getTransactionsPath())
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Transaction.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get stream of transactions for a specific wallet (real-time)
  Stream<List<Transaction>> getWalletTransactionsStream(String walletId) {
    return _firestore
        .collection(_getTransactionsPath())
        .where('walletId', isEqualTo: walletId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Transaction.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get all transactions (one-time query)
  Future<List<Transaction>> getTransactions() async {
    final snapshot = await _firestore
        .collection(_getTransactionsPath())
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Transaction.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  /// Get transactions for a specific wallet
  Future<List<Transaction>> getWalletTransactions(String walletId) async {
    final snapshot = await _firestore
        .collection(_getTransactionsPath())
        .where('walletId', isEqualTo: walletId)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Transaction.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  /// Get transactions by date range
  Future<List<Transaction>> getTransactionsByDateRange(
      String walletId, DateTime start, DateTime end) async {
    final startOfDay = DateTime(start.year, start.month, start.day);
    final endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59);

    final snapshot = await _firestore
        .collection(_getTransactionsPath())
        .where('walletId', isEqualTo: walletId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Transaction.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  /// Get daily transactions
  Future<List<Transaction>> getDailyTransactions(
      String walletId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return getTransactionsByDateRange(walletId, startOfDay, endOfDay);
  }

  /// Get weekly transactions (last 7 days)
  Future<List<Transaction>> getWeeklyTransactions(String walletId) async {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return getTransactionsByDateRange(walletId, weekAgo, now);
  }

  /// Get monthly transactions
  Future<List<Transaction>> getMonthlyTransactions(
      String walletId, DateTime month) async {
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth =
        DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    return getTransactionsByDateRange(walletId, startOfMonth, endOfMonth);
  }

  /// Add a new transaction to Firestore
  /// Also updates the wallet balance
  Future<String> addTransaction(Transaction transaction) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final transactionWithUserId =
        transaction.copyWith(userId: userId, id: '');

    final docRef = _firestore.collection(_getTransactionsPath()).doc();
    final transactionData = <String, dynamic>{
      ...transactionWithUserId.toFirestoreMap(),
      'id': docRef.id,
    };

    // Convert dates to Timestamps for Firestore
    transactionData['date'] = Timestamp.fromDate(transaction.date);
    transactionData['createdAt'] = Timestamp.fromDate(transaction.createdAt);

    await docRef.set(transactionData);

    // Update wallet balance (this will be handled by the calling service)
    return docRef.id;
  }

  /// Update an existing transaction
  Future<void> updateTransaction(Transaction transaction) async {
    final transactionData = transaction.toFirestoreMap();
    transactionData['date'] = Timestamp.fromDate(transaction.date);
    transactionData['createdAt'] = Timestamp.fromDate(transaction.createdAt);

    await _firestore
        .collection(_getTransactionsPath())
        .doc(transaction.id)
        .update(transactionData);
  }

  /// Delete a transaction
  Future<void> deleteTransaction(String transactionId) async {
    await _firestore
        .collection(_getTransactionsPath())
        .doc(transactionId)
        .delete();
  }

  // Calculate totals from Firestore transactions
  static Map<String, double> calculateTotals(
      List<Transaction> transactions) {
    double income = 0.0;
    double expenses = 0.0;

    for (var transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expenses += transaction.amount;
      }
    }

    return {
      'income': income,
      'expenses': expenses,
      'balance': income - expenses,
    };
  }
}
