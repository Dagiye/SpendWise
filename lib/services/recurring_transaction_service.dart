import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recurring_transaction.dart';
import '../models/transaction.dart';
import 'firestore_transaction_service.dart';
import 'wallet_service.dart';

/// RecurringTransactionService - Manages recurring transactions in Firestore
/// Automatically applies recurring transactions based on their intervals
/// All recurring transactions are user-specific
class RecurringTransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreTransactionService _transactionService =
      FirestoreTransactionService();
  final WalletService _walletService = WalletService();

  // Firestore collection path for recurring transactions
  String _getRecurringPath() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');
    return 'users/$userId/recurring';
  }

  /// Get stream of all recurring transactions (real-time)
  Stream<List<RecurringTransaction>> getRecurringTransactionsStream() {
    return _firestore
        .collection(_getRecurringPath())
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              RecurringTransaction.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get all recurring transactions
  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    final snapshot = await _firestore
        .collection(_getRecurringPath())
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            RecurringTransaction.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  /// Get recurring transactions for a specific wallet
  Future<List<RecurringTransaction>> getWalletRecurringTransactions(
      String walletId) async {
    final snapshot = await _firestore
        .collection(_getRecurringPath())
        .where('walletId', isEqualTo: walletId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) =>
            RecurringTransaction.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  /// Add a new recurring transaction
  Future<String> addRecurringTransaction(
      RecurringTransaction recurring) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final recurringWithUserId = recurring.copyWith(userId: userId, id: '');
    final docRef = _firestore.collection(_getRecurringPath()).doc();

    final data = {
      ...recurringWithUserId.toMap(),
      'id': docRef.id,
      'date': Timestamp.fromDate(recurring.startDate),
      'lastApplied': Timestamp.fromDate(recurring.lastApplied),
      'createdAt': Timestamp.fromDate(recurring.createdAt),
      'endDate': recurring.endDate != null
          ? Timestamp.fromDate(recurring.endDate!)
          : null,
    };

    await docRef.set(data);
    return docRef.id;
  }

  /// Update a recurring transaction
  Future<void> updateRecurringTransaction(
      RecurringTransaction recurring) async {
    final data = {
      ...recurring.toMap(),
      'date': Timestamp.fromDate(recurring.startDate),
      'lastApplied': Timestamp.fromDate(recurring.lastApplied),
      'createdAt': Timestamp.fromDate(recurring.createdAt),
      'endDate': recurring.endDate != null
          ? Timestamp.fromDate(recurring.endDate!)
          : null,
    };

    await _firestore
        .collection(_getRecurringPath())
        .doc(recurring.id)
        .update(data);
  }

  /// Delete/deactivate a recurring transaction
  Future<void> deleteRecurringTransaction(String recurringId) async {
    await _firestore
        .collection(_getRecurringPath())
        .doc(recurringId)
        .update({'isActive': false});
  }

  /// Check and apply recurring transactions that are due
  /// This should be called periodically (e.g., when app opens or daily)
  Future<void> checkAndApplyRecurringTransactions() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final recurringTransactions = await getRecurringTransactions();
    final now = DateTime.now();

    for (var recurring in recurringTransactions) {
      if (recurring.shouldApplyToday()) {
        // Prevent duplicate application: ensure no transaction for this recurring
        // item was already created today (covers race conditions / multiple runs).
        final startOfDay = DateTime(now.year, now.month, now.day);
        final endOfDay = startOfDay.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));
        final existingQuery = await _firestore
            .collection('users/$userId/transactions')
            .where('recurringTransactionId', isEqualTo: recurring.id)
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
            .limit(1)
            .get();

        if (existingQuery.docs.isNotEmpty) {
          // Already applied today, skip
          continue;
        }
        // Create a transaction from this recurring transaction
        final transaction = Transaction(
          id: '',
          userId: userId,
          walletId: recurring.walletId,
          type: recurring.type,
          amount: recurring.amount,
          category: recurring.category,
          date: now,
          note: recurring.note,
          recurringTransactionId: recurring.id,
        );

        // Add transaction
        await _transactionService.addTransaction(transaction);

        // Update wallet balance
        final wallet = await _walletService.getWallet(recurring.walletId);
        if (wallet != null) {
          final newBalance = recurring.type == TransactionType.income
              ? wallet.balance + recurring.amount
              : wallet.balance - recurring.amount;
          await _walletService.updateWalletBalance(
              recurring.walletId, newBalance);
        }

        // Update lastApplied date
        await _firestore
            .collection(_getRecurringPath())
            .doc(recurring.id)
            .update({
          'lastApplied': Timestamp.fromDate(now),
        });
      }
    }
  }
}
