import 'package:flutter/material.dart';
import 'package:spendwise/services/auth_service.dart';
import 'package:spendwise/services/firestore_transaction_service.dart';
import 'package:spendwise/services/wallet_service.dart';
import 'package:spendwise/services/app_state_service.dart';
import 'package:spendwise/services/recurring_transaction_service.dart';
import 'package:spendwise/models/transaction.dart';
import 'package:spendwise/theme/app_theme.dart';
import 'package:spendwise/widgets/balance_card.dart';
import 'package:spendwise/widgets/transaction_card.dart';
import 'package:spendwise/widgets/wallet_selector.dart';
import 'package:spendwise/widgets/smart_alerts_section.dart';
import 'package:intl/intl.dart';
import 'add_transaction_screen.dart';
import 'summary_screen.dart';
import 'what_if_screen.dart';
import 'settings_screen.dart';
import 'sign_in_screen.dart';
import 'manage_wallets_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreTransactionService _transactionService =
      FirestoreTransactionService();
  final WalletService _walletService = WalletService();
  final AppStateService _appState = AppStateService();
  final RecurringTransactionService _recurringService =
      RecurringTransactionService();
  final AuthService _authService = AuthService();
  int _currentIndex = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  // Initialize app state and check recurring transactions
  Future<void> _initialize() async {
    try {
      // Ensure default wallet exists and is selected
      await _appState.initialize();
      
      // Load wallets
      await _appState.loadWallets();

      // Check and apply recurring transactions
      await _recurringService.checkAndApplyRecurringTransactions();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Initialization error: $e');
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  // Delete transaction and update wallet balance
  Future<void> _deleteTransaction(Transaction transaction) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.accentPink,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Get wallet and update balance
        final wallet = await _walletService.getWallet(transaction.walletId);
        if (wallet != null) {
          final adjustment = transaction.type == TransactionType.income
              ? -transaction.amount // Reduce balance (income was added)
              : transaction.amount; // Increase balance (expense was deducted)
          final newBalance = wallet.balance + adjustment;
          
          // Delete transaction
          await _transactionService.deleteTransaction(transaction.id);
          
          // Update wallet balance
          await _walletService.updateWalletBalance(transaction.walletId, newBalance);
          
          // Reload wallets to update UI
          await _appState.loadWallets();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting transaction: $e')),
          );
        }
      }
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getUserName() {
    final user = _authService.currentUser;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!.split(' ').first;
    }
    return user?.email?.split('@').first ?? 'User';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.backgroundGradient,
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    final selectedWallet = _appState.selectedWallet;

    final screens = [
      _buildHomeTab(),
      Container(), // Placeholder for Add tab (handled by navigation)
      SummaryScreen(selectedWallet: selectedWallet),
      WhatIfScreen(
        walletId: selectedWallet?.id,
        currency: selectedWallet?.currency ?? 'Birr',
      ),
      SettingsScreen(
        onLogout: () async {
          _appState.clear();
          await _authService.signOut();
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SignInScreen()),
              (route) => false,
            );
          }
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == 1) {
              // Navigate to Add Transaction screen
              final selectedWallet = _appState.selectedWallet;
              if (selectedWallet == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select a wallet first')),
                );
                return;
              }
              Navigator.of(context)
                  .push(
                MaterialPageRoute(
                  builder: (_) => const AddTransactionScreen(),
                ),
              )
                  .then((_) {
                if (mounted) {
                  setState(() {
                    _currentIndex = 0; // Return to Home tab
                  });
                }
              });
            } else {
              setState(() {
                _currentIndex = index;
              });
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle),
              label: 'Add',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics),
              label: 'Summary',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_graph_outlined),
              activeIcon: Icon(Icons.auto_graph),
              label: 'What-If',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }

  // Build home tab with real-time Firestore data
  Widget _buildHomeTab() {
    final selectedWallet = _appState.selectedWallet;

    if (selectedWallet == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.backgroundGradient,
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 64,
                      color: AppTheme.textSecondary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No wallet selected',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ManageWalletsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create Wallet'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await _appState.loadWallets();
              await _recurringService.checkAndApplyRecurringTransactions();
            },
            child: StreamBuilder<List<Transaction>>(
              stream: _transactionService
                  .getWalletTransactionsStream(selectedWallet.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

        final transactions = snapshot.data!;
        
        // Calculate totals from Firestore transactions
        double income = 0.0;
        double expenses = 0.0;
        
        for (var transaction in transactions) {
          if (transaction.type == TransactionType.income) {
            income += transaction.amount;
          } else {
            expenses += transaction.amount;
          }
        }

                // Use a ListView so the whole page is a single scrollable
                // area with proper height constraints (prevents RenderFlex
                // overflow when the content reaches the bottom).
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                      // Greeting
                      Text(
                        '${_getGreeting()}, ${_getUserName()} 👋',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                              fontSize: 24,
                            ),
                      ),
                      const SizedBox(height: 24),
                      // Wallet Selector
                      WalletSelector(
                        wallets: _appState.wallets,
                        selectedWallet: selectedWallet,
                        onWalletSelected: (wallet) {
                          _appState.selectWallet(wallet);
                          setState(() {});
                        },
                        onAddWallet: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ManageWalletsScreen(),
                            ),
                          ).then((_) {
                            setState(() {});
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      // Balance Card - Use wallet balance
                      BalanceCard(
                        balance: selectedWallet.balance,
                        currency: selectedWallet.currency,
                      ),
                      const SizedBox(height: 24),
                      // Income & Expense Summary
                      Row(
                        children: [
                          Expanded(
                            child: _buildSummaryCard(
                              'Income',
                              income,
                              AppTheme.accentGreen,
                              Icons.arrow_downward,
                              selectedWallet.currency,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSummaryCard(
                              'Expense',
                              expenses,
                              AppTheme.accentPink,
                              Icons.arrow_upward,
                              selectedWallet.currency,
                            ),
                          ),
                        ],
                      ),
                      // Smart Alerts Section (uses monthly transaction data)
                      SmartAlertsSection(
                        walletId: selectedWallet.id,
                        currency: selectedWallet.currency,
                      ),
                      const SizedBox(height: 32),
                      // Recent Transactions Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Transactions',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                  fontSize: 20,
                                ),
                          ),
                          if (transactions.isEmpty)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _currentIndex = 1; // Go to Add Transaction
                                });
                              },
                              child: const Text('Add Transaction'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Transactions List (real-time from Firestore)
                      if (transactions.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            gradient: AppTheme.cardGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 64,
                                color: AppTheme.textSecondary.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No transactions yet',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Start by adding your first transaction',
                                style: TextStyle(
                                  color: AppTheme.textSecondary.withOpacity(0.7),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...transactions.take(10).map((transaction) =>
                            TransactionCard(
                              transaction: transaction,
                              currency: selectedWallet.currency,
                              onDelete: () => _deleteTransaction(transaction),
                            )),
                      SizedBox(
                        height: MediaQuery.of(context).viewPadding.bottom + kBottomNavigationBarHeight + 16,
                      ), // Dynamic space for bottom nav and safe area
                    ],
                  
                );
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final wallet = _appState.selectedWallet;
          if (wallet == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please select a wallet first')),
            );
            return;
          }
          Navigator.of(context)
              .push(
            MaterialPageRoute(
              builder: (_) => const AddTransactionScreen(),
            ),
          )
              .then((_) {
            if (mounted) {
              setState(() {});
            }
          });
        },
        backgroundColor: AppTheme.primaryPurple,
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
        elevation: 6,
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    double amount,
    Color color,
    IconData icon,
    String currency,
  ) {
    final formatter = NumberFormat.currency(
      symbol: '$currency ',
      decimalDigits: 2,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: title == 'Income'
            ? AppTheme.incomeGradient
            : AppTheme.expenseGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            formatter.format(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
