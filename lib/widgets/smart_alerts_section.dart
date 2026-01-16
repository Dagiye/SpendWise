import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:spendwise/models/transaction.dart';
import 'package:spendwise/services/firestore_transaction_service.dart';
import 'package:spendwise/theme/app_theme.dart';

/// SmartAlertsSection
/// - Fetches monthly transactions for the given wallet
/// - Generates up to 3 alerts: highest expense category, category >25% above average,
///   weekend-heavy spending
class SmartAlertsSection extends StatelessWidget {
  final String walletId;
  final String currency;
  final FirestoreTransactionService _transactionService = FirestoreTransactionService();

  SmartAlertsSection({super.key, required this.walletId, this.currency = 'Birr'});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);

    return FutureBuilder<List<Transaction>>(
      future: _transactionService.getMonthlyTransactions(walletId, month),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final transactions = snapshot.data!.where((t) => t.type == TransactionType.expense).toList();
        if (transactions.isEmpty) return const SizedBox.shrink();

        // Calculate total expenses per category
        final Map<String, double> categoryTotals = {};
        double totalExpenses = 0.0;
        int weekendCount = 0;
        int weekdayCount = 0;

        for (final t in transactions) {
          categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.amount;
          totalExpenses += t.amount;
          final weekday = t.date.weekday; // 6=Sat,7=Sun
          if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
            weekendCount++;
          } else {
            weekdayCount++;
          }
        }

        if (categoryTotals.isEmpty) return const SizedBox.shrink();

        // Highest expense category
        final sorted = categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final highest = sorted.first;

        // Average per-category (simple mean across categories)
        final avgPerCategory = totalExpenses / categoryTotals.length;

        final alerts = <Widget>[];

        // Alert 1: highest expense category
        alerts.add(_buildAlertCard(
          context,
          icon: Icons.local_dining,
          title: '${highest.key} is your highest expense this month',
          subtitle: '${_formatCurrency(highest.value)} spent',
          color: AppTheme.accentPink,
        ));

        // Alert 2: spending exceeds average by >= 25%
        final aboveAvg = sorted.where((e) => e.value >= avgPerCategory * 1.25).toList();
        if (aboveAvg.isNotEmpty) {
          final e = aboveAvg.first;
          final percent = ((e.value / avgPerCategory - 1) * 100).round();
          alerts.add(_buildAlertCard(
            context,
            icon: Icons.trending_up,
            title: '${e.key} spending is $percent% higher than your average',
            subtitle: '${_formatCurrency(e.value)} vs avg ${_formatCurrency(avgPerCategory)}',
            color: AppTheme.accentOrange,
          ));
        }

        // Alert 3: weekend-heavy
        if (weekendCount > weekdayCount) {
          alerts.add(_buildAlertCard(
            context,
            icon: Icons.calendar_today,
            title: 'Most expenses occurred during weekends',
            subtitle: '$weekendCount weekend transactions',
            color: AppTheme.primaryPurple,
          ));
        }

        // Limit to 3 alerts
        final displayAlerts = alerts.take(3).toList();

        if (displayAlerts.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text('Smart Alerts',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    )),
            const SizedBox(height: 12),
            Column(
              children: displayAlerts,
            ),
          ],
        );
      },
    );
  }

  String _formatCurrency(double value) {
    final formatter = NumberFormat.currency(symbol: '$currency ', decimalDigits: 2);
    return formatter.format(value);
  }

  Widget _buildAlertCard(BuildContext context,
      {required IconData icon,
      required String title,
      required String subtitle,
      required Color color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        )),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        )),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: AppTheme.textSecondary.withValues(alpha: 0.6)),
        ],
      ),
    );
  }
}
