import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:spendwise/models/recurring_transaction.dart';
import 'package:spendwise/models/transaction.dart';
import 'package:spendwise/models/wallet.dart';
import 'package:spendwise/services/recurring_transaction_service.dart';
import 'package:spendwise/services/app_state_service.dart';
import 'package:spendwise/services/wallet_service.dart';
import 'package:spendwise/theme/app_theme.dart';
import 'package:intl/intl.dart';

/// Recurring Transactions Screen - Manage recurring transactions
class RecurringTransactionsScreen extends StatefulWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  State<RecurringTransactionsScreen> createState() =>
      _RecurringTransactionsScreenState();
}

class _RecurringTransactionsScreenState
    extends State<RecurringTransactionsScreen> {
  final RecurringTransactionService _recurringService =
      RecurringTransactionService();
  final WalletService _walletService = WalletService();
  final AppStateService _appState = AppStateService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Wallet? _selectedWalletForRecurring;
  TransactionType _selectedType = TransactionType.expense;
  RecurrenceInterval _selectedInterval = RecurrenceInterval.monthly;
  String _selectedCategory = '';
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final List<String> _incomeCategories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Bonus',
    'Other',
  ];

  final List<String> _expenseCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Healthcare',
    'Education',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _selectedWalletForRecurring = _appState.selectedWallet;
    _selectedCategory = _expenseCategories[0];
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _createRecurringTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedWalletForRecurring == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a wallet')),
      );
      return;
    }

    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not authenticated')),
      );
      return;
    }

    try {
      final recurring = RecurringTransaction(
        id: '',
        userId: userId,
        walletId: _selectedWalletForRecurring!.id,
        type: _selectedType,
        amount: double.parse(_amountController.text),
        category: _selectedCategory,
        interval: _selectedInterval,
        startDate: DateTime.now(),
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      await _recurringService.addRecurringTransaction(recurring);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recurring transaction created')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _showCreateDialog() async {
    _amountController.clear();
    _noteController.clear();
    _selectedCategory = _expenseCategories[0];
    _selectedType = TransactionType.expense;
    _selectedInterval = RecurrenceInterval.monthly;
    _selectedWalletForRecurring = _appState.selectedWallet;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create Recurring Transaction'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Type selection
                  Row(
                    children: [
                      Expanded(
                        child: _buildTypeButton(
                          TransactionType.income,
                          'Income',
                          AppTheme.accentGreen,
                          setDialogState,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildTypeButton(
                          TransactionType.expense,
                          'Expense',
                          AppTheme.accentPink,
                          setDialogState,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Wallet selection
                  StreamBuilder<List<Wallet>>(
                    stream: _walletService.getWalletsStream(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const SizedBox();
                      }
                      final wallets = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        value: _selectedWalletForRecurring?.id,
                        decoration: const InputDecoration(
                          labelText: 'Wallet',
                          prefixIcon: Icon(Icons.account_balance_wallet),
                        ),
                        items: wallets.map((wallet) {
                          return DropdownMenuItem(
                            value: wallet.id,
                            child: Text('${wallet.name} (${wallet.currency})'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              _selectedWalletForRecurring =
                                  wallets.firstWhere((w) => w.id == value);
                            });
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Amount
                  TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixIcon: Icon(Icons.currency_exchange),
                      prefixText: 'Birr ',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter an amount';
                      }
                      final amount = double.tryParse(value);
                      if (amount == null || amount <= 0) {
                        return 'Please enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  // Category
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: (_selectedType == TransactionType.income
                            ? _incomeCategories
                            : _expenseCategories)
                        .map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          _selectedCategory = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  // Interval
                  DropdownButtonFormField<RecurrenceInterval>(
                    value: _selectedInterval,
                    decoration: const InputDecoration(
                      labelText: 'Repeat',
                      prefixIcon: Icon(Icons.repeat),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: RecurrenceInterval.daily,
                        child: Text('Daily'),
                      ),
                      DropdownMenuItem(
                        value: RecurrenceInterval.weekly,
                        child: Text('Weekly'),
                      ),
                      DropdownMenuItem(
                        value: RecurrenceInterval.monthly,
                        child: Text('Monthly'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          _selectedInterval = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  // Note
                  TextFormField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Note (Optional)',
                      prefixIcon: Icon(Icons.note),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _createRecurringTransaction,
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton(
    TransactionType type,
    String label,
    Color color,
    StateSetter setDialogState,
  ) {
    final isSelected = _selectedType == type;
    return InkWell(
      onTap: () {
        setDialogState(() {
          _selectedType = type;
          _selectedCategory = type == TransactionType.income
              ? _incomeCategories[0]
              : _expenseCategories[0];
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? (type == TransactionType.income
                  ? AppTheme.incomeGradient
                  : AppTheme.expenseGradient)
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.transparent : color.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(
              type == TransactionType.income
                  ? Icons.arrow_downward
                  : Icons.arrow_upward,
              color: isSelected ? Colors.white : color,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: const Text('Recurring Transactions'),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<RecurringTransaction>>(
                  stream: _recurringService.getRecurringTransactionsStream(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final recurringTransactions = snapshot.data!;

                    if (recurringTransactions.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.repeat_outlined,
                                size: 64,
                                color: AppTheme.textSecondary.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No recurring transactions',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Set up recurring income or expenses',
                                style: TextStyle(
                                  color: AppTheme.textSecondary.withOpacity(0.7),
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: _showCreateDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Create Recurring Transaction'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: recurringTransactions.length,
                      itemBuilder: (context, index) {
                        final recurring = recurringTransactions[index];
                        final isIncome = recurring.type == TransactionType.income;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            gradient: AppTheme.cardGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    (isIncome
                                            ? AppTheme.accentGreen
                                            : AppTheme.accentPink)
                                        .withOpacity(0.3),
                                    (isIncome
                                            ? AppTheme.accentGreen
                                            : AppTheme.accentPink)
                                        .withOpacity(0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isIncome
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: isIncome
                                    ? AppTheme.accentGreen
                                    : AppTheme.accentPink,
                                size: 24,
                              ),
                            ),
                            title: Text(
                              recurring.category,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  '${NumberFormat.currency(symbol: "Birr ").format(recurring.amount)} • ${recurring.interval.name}',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (recurring.note != null &&
                                    recurring.note!.isNotEmpty)
                                  Text(
                                    recurring.note!,
                                    style: TextStyle(
                                      color: AppTheme.textSecondary.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  NumberFormat.currency(
                                    symbol: isIncome ? '+' : '-',
                                    decimalDigits: 0,
                                  ).format(recurring.amount),
                                  style: TextStyle(
                                    color: isIncome
                                        ? AppTheme.accentGreen
                                        : AppTheme.accentPink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20),
                                  color: AppTheme.accentPink,
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Delete Recurring Transaction'),
                                        content: const Text(
                                            'Are you sure you want to delete this recurring transaction?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            style: TextButton.styleFrom(
                                              foregroundColor: AppTheme.accentPink,
                                            ),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      await _recurringService
                                          .deleteRecurringTransaction(recurring.id);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: _showCreateDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Create Recurring Transaction'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
