
import 'package:spendwise/models/summary_model.dart';
import 'package:spendwise/services/firestore_transaction_service.dart';

class SummaryService {
  final FirestoreTransactionService _transactionService = FirestoreTransactionService();

  // Get summary for a specific day
  Future<SummaryData> getDailySummary(String walletId, DateTime date) async {
    final transactions = await _transactionService.getDailyTransactions(walletId, date);
    
    // Define period as the full day
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));

    return SummaryData.fromTransactions(transactions, start, end);
  }

  // Get summary for a specific week
  Future<SummaryData> getWeeklySummary(String walletId) async {
    final transactions = await _transactionService.getWeeklyTransactions(walletId);
    
    // Calculate start/end based on current logic or helper, usually done inside transaction service
    // For now, we assume the transactions returned are correct for "this week"
    final now = DateTime.now();
    // Assuming week starts on Monday
    final start = now.subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 7));

    return SummaryData.fromTransactions(transactions, start, end);
  }

  // Get summary for a specific month
  Future<SummaryData> getMonthlySummary(String walletId, DateTime month) async {
    final transactions = await _transactionService.getMonthlyTransactions(walletId, month);
    
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    return SummaryData.fromTransactions(transactions, start, end);
  }

  // Get comparison between two months
  Future<Map<String, SummaryData>> getMonthlyComparison(
    String walletId, 
    DateTime currentMonth, 
    DateTime previousMonth
  ) async {
    final current = await getMonthlySummary(walletId, currentMonth);
    final previous = await getMonthlySummary(walletId, previousMonth);

    return {
      'current': current,
      'previous': previous,
    };
  }
}
