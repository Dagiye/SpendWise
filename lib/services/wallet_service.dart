import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/wallet.dart';

/// WalletService - Manages wallets in Firestore
/// All wallets are user-specific using FirebaseAuth.currentUser.uid
class WalletService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Firestore collection path for wallets
  String _getWalletsPath() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');
    return 'users/$userId/wallets';
  }

  /// Get stream of all wallets for current user
  /// Real-time updates when wallets change
  Stream<List<Wallet>> getWalletsStream() {
    return _firestore
        .collection(_getWalletsPath())
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Wallet.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get all wallets for current user (one-time)
  Future<List<Wallet>> getWallets() async {
    final snapshot = await _firestore
        .collection(_getWalletsPath())
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Wallet.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  /// Get a specific wallet by ID
  Future<Wallet?> getWallet(String walletId) async {
    final doc = await _firestore
        .collection(_getWalletsPath())
        .doc(walletId)
        .get();
    if (!doc.exists) return null;
    return Wallet.fromFirestore(doc.data()!, doc.id);
  }

  /// Create a new wallet in Firestore
  Future<String> createWallet(Wallet wallet) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final walletWithUserId = wallet.copyWith(userId: userId);
    final docRef = _firestore.collection(_getWalletsPath()).doc();
    
    await docRef.set({
      ...walletWithUserId.toMap(),
      'id': docRef.id,
    });
    
    return docRef.id;
  }

  /// Update wallet balance and metadata
  Future<void> updateWallet(Wallet wallet) async {
    await _firestore
        .collection(_getWalletsPath())
        .doc(wallet.id)
        .update({
      'name': wallet.name,
      'balance': wallet.balance,
      'currency': wallet.currency,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update wallet balance (used when transactions are added/removed)
  Future<void> updateWalletBalance(String walletId, double newBalance) async {
    await _firestore
        .collection(_getWalletsPath())
        .doc(walletId)
        .update({
      'balance': newBalance,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete a wallet
  Future<void> deleteWallet(String walletId) async {
    await _firestore.collection(_getWalletsPath()).doc(walletId).delete();
  }

  /// Check if user has any wallets, create default wallet if not
  Future<Wallet> ensureDefaultWallet() async {
    final wallets = await getWallets();
    if (wallets.isEmpty) {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('User not authenticated');
      
      final defaultWallet = Wallet(
        id: '', // Will be set by Firestore
        userId: userId,
        name: 'My Wallet',
        balance: 0.0,
        currency: 'Birr',
      );
      
      final walletId = await createWallet(defaultWallet);
      return (await getWallet(walletId))!;
    }
    return wallets.first;
  }
}
