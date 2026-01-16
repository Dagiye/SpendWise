import 'package:spendwise/models/transaction.dart';

class SummaryData {
  final double income;
  final double expenses;
  final double balance;
  final Map<String, double> categoryBreakdown;
  final List<Transaction> recentTransactions;
  final DateTime periodStart;
  final DateTime periodEnd;

  const SummaryData({
    required this.income,
    required this.expenses,
    required this.balance,
    required this.categoryBreakdown,
    required this.recentTransactions,
    required this.periodStart,
    required this.periodEnd,
  });

  factory SummaryData.empty() {
    return SummaryData(
      income: 0.0,
      expenses: 0.0,
      balance: 0.0,
      categoryBreakdown: {},
      recentTransactions: [],
      periodStart: DateTime.now(),
      periodEnd: DateTime.now(),
    );
  }

  factory SummaryData.fromTransactions(
    List<Transaction> transactions,
    DateTime periodStart,
    DateTime periodEnd,
  ) {
    // Filter transactions within the period
    final periodTransactions = transactions.where((t) =>
      t.date.isAfter(periodStart.subtract(const Duration(seconds: 1))) &&
      t.date.isBefore(periodEnd.add(const Duration(seconds: 1)))
    ).toList();

    double income = 0.0;
    double expenses = 0.0;
    Map<String, double> categoryBreakdown = {};

    for (final transaction in periodTransactions) {
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expenses += transaction.amount;
        categoryBreakdown[transaction.category] =
            (categoryBreakdown[transaction.category] ?? 0.0) + transaction.amount;
      }
    }

    // Sort transactions by date descending for recent transactions
    final recentTransactions = periodTransactions
        .where((t) => t.date.isAfter(periodStart) && t.date.isBefore(periodEnd))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // Take the most recent 10 transactions
    final limitedRecent = recentTransactions.take(10).toList();

    return SummaryData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      categoryBreakdown: categoryBreakdown,
      recentTransactions: limitedRecent,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
  }
}