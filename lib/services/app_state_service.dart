import 'package:firebase_auth/firebase_auth.dart';
import '../models/wallet.dart';
import 'wallet_service.dart';

/// AppStateService - Manages global app state (currently selected wallet)
/// Simple singleton pattern for wallet selection
class AppStateService {
  static final AppStateService _instance = AppStateService._internal();
  factory AppStateService() => _instance;
  AppStateService._internal();

  final WalletService _walletService = WalletService();
  Wallet? _selectedWallet;
  final List<Wallet> _wallets = [];

  // Getters
  Wallet? get selectedWallet => _selectedWallet;
  List<Wallet> get wallets => List.unmodifiable(_wallets);

  /// Initialize app state - ensures default wallet exists and selects it
  Future<void> initialize() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Ensure default wallet exists
    final defaultWallet = await _walletService.ensureDefaultWallet();
    _selectedWallet = defaultWallet;

    // Load all wallets
    await loadWallets();
  }

  /// Load all wallets for current user
  Future<void> loadWallets() async {
    // Load wallets from service and deduplicate by id to avoid showing
    // the same wallet multiple times if upstream returns duplicates
    final fetched = await _walletService.getWallets();
    _wallets.clear();
    final seen = <String>{};
    for (final w in fetched) {
      if (!seen.contains(w.id)) {
        _wallets.add(w);
        seen.add(w.id);
      }
    }
    
    // If no wallet is selected but wallets exist, select the first one
    if (_selectedWallet == null && _wallets.isNotEmpty) {
      _selectedWallet = _wallets.first;
    }
  }

  /// Select a wallet
  void selectWallet(Wallet wallet) {
    _selectedWallet = wallet;
  }

  /// Get selected wallet ID (returns empty string if none selected)
  String get selectedWalletId => _selectedWallet?.id ?? '';

  /// Clear state (on logout)
  void clear() {
    _selectedWallet = null;
    _wallets.clear();
  }
}
