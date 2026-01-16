import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:spendwise/models/transaction.dart';
import 'package:spendwise/models/wallet.dart';
import 'package:spendwise/models/summary_model.dart';
import 'package:spendwise/services/firestore_transaction_service.dart';
import 'package:spendwise/services/summary_service.dart';
import 'package:spendwise/theme/app_theme.dart';
import 'package:intl/intl.dart';

/// Summary Screen - Shows Today, Weekly, and Monthly totals from Firestore
/// Includes monthly spending comparison feature
class SummaryScreen extends StatefulWidget {
  final Wallet? selectedWallet;

  const SummaryScreen({super.key, this.selectedWallet});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreTransactionService _transactionService =
      FirestoreTransactionService();
  final SummaryService _summaryService = SummaryService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // Change to 3 tabs: Today, Weekly, Monthly
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedWallet = widget.selectedWallet;

    if (selectedWallet == null) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.backgroundGradient,
          ),
          child: const SafeArea(
            child: Center(
              child: Text(
                'Please select a wallet',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Summary'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryPurple,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryPurple,
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildTodayView(selectedWallet.id, selectedWallet.currency),
            _buildWeeklyView(selectedWallet.id, selectedWallet.currency),
            _buildMonthlyView(
                selectedWallet.id, selectedWallet.currency),
          ],
        ),
      ),
    );
  }

  // Build Today's view with Firestore data
  Widget _buildTodayView(String walletId, String currency) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return StreamBuilder<List<Transaction>>(
      stream: _transactionService.getWalletTransactionsStream(walletId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final allTransactions = snapshot.data!;
        final transactions = allTransactions.where((t) =>
          t.date.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(endOfDay)
        ).toList();

        final summary = SummaryData.fromTransactions(transactions, startOfDay, endOfDay);
        final income = summary.income;
        final expenses = summary.expenses;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Today's Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Today\'s Income',
                      income,
                      AppTheme.accentGreen,
                      currency,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      'Today\'s Expenses',
                      expenses,
                      AppTheme.accentPink,
                      currency,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Pie Chart
              if (income > 0 || expenses > 0)
                _buildPieChart(income, expenses)
              else
                _buildEmptyState('No transactions today'),
              const SizedBox(height: 24),
              // Category Breakdown
              _buildCategoryBreakdown(summary.recentTransactions, currency),
            ],
          ),
        );
      },
    );
  }

  // Build Weekly view with Firestore data
  Widget _buildWeeklyView(String walletId, String currency) {
    return FutureBuilder<SummaryData>(
      future: _summaryService.getWeeklySummary(walletId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final summary = snapshot.data!;
        final income = summary.income;
        final expenses = summary.expenses;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Weekly Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Weekly Income',
                      income,
                      AppTheme.accentGreen,
                      currency,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      'Weekly Expenses',
                      expenses,
                      AppTheme.accentPink,
                      currency,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Bar Chart
              if (income > 0 || expenses > 0)
                _buildBarChart(income, expenses)
              else
                _buildEmptyState('No transactions this week'),
              const SizedBox(height: 24),
              // Category Breakdown
              _buildCategoryBreakdown(summary.recentTransactions, currency),
            ],
          ),
        );
      },
    );
  }

  // Build Monthly view with Firestore data and monthly comparison
  Widget _buildMonthlyView(String walletId, String currency) {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);

    return FutureBuilder<Map<String, SummaryData>>(
      future: _summaryService.getMonthlyComparison(walletId, thisMonth, lastMonth),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final summaries = snapshot.data!;
        final thisMonthSummary = summaries['current']!;
        final lastMonthSummary = summaries['previous']!;

        final thisMonthIncome = thisMonthSummary.income;
        final thisMonthExpenses = thisMonthSummary.expenses;
        final lastMonthExpenses = lastMonthSummary.expenses;

        // Monthly comparison feature
        final expenseChange = thisMonthExpenses - lastMonthExpenses;
        final expenseChangePercent = lastMonthExpenses > 0
            ? (expenseChange / lastMonthExpenses * 100)
            : 0.0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // This Month Summary
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'This Month Income',
                      thisMonthIncome,
                      AppTheme.accentGreen,
                      currency,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      'This Month Expenses',
                      thisMonthExpenses,
                      AppTheme.accentPink,
                      currency,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Monthly Comparison Card (Creative Enhancement)
              _buildMonthlyComparisonCard(
                thisMonthExpenses,
                lastMonthExpenses,
                expenseChange,
                expenseChangePercent,
                currency,
              ),
              const SizedBox(height: 24),
              // Pie Chart for this month
              if (thisMonthIncome > 0 || thisMonthExpenses > 0)
                _buildPieChart(thisMonthIncome, thisMonthExpenses)
              else
                _buildEmptyState('No transactions this month'),
              const SizedBox(height: 24),
              // Category Breakdown
              _buildCategoryBreakdown(thisMonthSummary.recentTransactions, currency),
            ],
          ),
        );
      },
    );
  }

  // Calculate totals from transactions
  // ignore: unused_element
  Map<String, double> _calculateTotals(List<Transaction> transactions) {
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

  Widget _buildSummaryCard(
      String title, double amount, Color color, String currency) {
    final formatter = NumberFormat.currency(
      symbol: '$currency ',
      decimalDigits: 2,
    );

    final isIncome = title.toLowerCase().contains('income');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient:
            isIncome ? AppTheme.incomeGradient : AppTheme.expenseGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            formatter.format(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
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

  // Monthly Comparison Card (Creative Enhancement)
  Widget _buildMonthlyComparisonCard(
    double thisMonthExpenses,
    double lastMonthExpenses,
    double change,
    double changePercent,
    String currency,
  ) {
    final formatter = NumberFormat.currency(
      symbol: '$currency ',
      decimalDigits: 2,
    );

    final isIncrease = change > 0;
    final hasData = lastMonthExpenses > 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(
          color: isIncrease
              ? AppTheme.accentPink.withValues(alpha: 0.3)
              : AppTheme.accentGreen.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      (isIncrease ? AppTheme.accentPink : AppTheme.accentGreen)
                          .withValues(alpha: 0.3),
                      (isIncrease ? AppTheme.accentPink : AppTheme.accentGreen)
                          .withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isIncrease ? Icons.trending_up : Icons.trending_down,
                  color: isIncrease
                      ? AppTheme.accentPink
                      : AppTheme.accentGreen,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Spending',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'vs Last Month',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (!hasData)
            Text(
              'No data from last month to compare',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This Month',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatter.format(thisMonthExpenses),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentPink,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Last Month',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatter.format(lastMonthExpenses),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isIncrease
                        ? AppTheme.accentPink
                        : AppTheme.accentGreen)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isIncrease ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isIncrease
                        ? AppTheme.accentPink
                        : AppTheme.accentGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${isIncrease ? '+' : ''}${formatter.format(change.abs())} (${changePercent.abs().toStringAsFixed(1)}%)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isIncrease
                          ? AppTheme.accentPink
                          : AppTheme.accentGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPieChart(double income, double expenses) {
    final total = income + expenses;
    if (total == 0) return const SizedBox.shrink();

    return Container(
      height: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.cardShadow,
      ),
      child: PieChart(
        PieChartData(
          sections: [
            if (income > 0)
              PieChartSectionData(
                value: income,
                color: AppTheme.accentGreen,
                title: '${((income / total) * 100).toStringAsFixed(1)}%',
                radius: 100,
                titleStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            if (expenses > 0)
              PieChartSectionData(
                value: expenses,
                color: AppTheme.accentPink,
                title: '${((expenses / total) * 100).toStringAsFixed(1)}%',
                radius: 100,
                titleStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
          ],
          sectionsSpace: 3,
          centerSpaceRadius: 50,
        ),
      ),
    );
  }

  Widget _buildBarChart(double income, double expenses) {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.cardShadow,
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (income > expenses ? income : expenses) * 1.2,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() == 0) return const Text('Income');
                  if (value.toInt() == 1) return const Text('Expenses');
                  return const Text('');
                },
                reservedSize: 40,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: income,
                  color: AppTheme.accentGreen,
                  width: 50,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: expenses,
                  color: AppTheme.accentPink,
                  width: 50,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(
      List<Transaction> transactions, String currency) {
    if (transactions.isEmpty) return const SizedBox.shrink();

    final categoryMap = <String, double>{};
    for (var transaction in transactions) {
      categoryMap[transaction.category] =
          (categoryMap[transaction.category] ?? 0) + transaction.amount;
    }

    final sortedCategories = categoryMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category Breakdown',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
                fontSize: 20,
              ),
        ),
        const SizedBox(height: 16),
        ...sortedCategories.map((entry) {
          final isIncome = transactions
              .any((t) => t.category == entry.key && t.type == TransactionType.income);
          return _buildCategoryItem(
            entry.key,
            entry.value,
            isIncome ? AppTheme.accentGreen : AppTheme.accentPink,
            currency,
          );
        }),
      ],
    );
  }

  Widget _buildCategoryItem(
      String category, double amount, Color color, String currency) {
    final formatter = NumberFormat.currency(
      symbol: '$currency ',
      decimalDigits: 2,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.3),
                      color.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.category,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                category,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          Text(
            formatter.format(amount),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 64,
              color: AppTheme.textSecondary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
