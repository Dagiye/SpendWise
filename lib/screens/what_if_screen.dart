import 'package:flutter/material.dart';
import 'package:spendwise/services/summary_service.dart';
import 'package:spendwise/theme/app_theme.dart';
import 'package:intl/intl.dart';

class WhatIfScreen extends StatefulWidget {
  final String? walletId;
  final String currency;

  const WhatIfScreen({super.key, this.walletId, this.currency = 'Birr'});

  @override
  State<WhatIfScreen> createState() => _WhatIfScreenState();
}

class _WhatIfScreenState extends State<WhatIfScreen> {
  final SummaryService _summaryService = SummaryService();
  double _income = 0.0;
  double _expenses = 0.0;
  double _goal = 0.0;
  bool _loadingDefaults = true;

  final NumberFormat _currencyFormatter = NumberFormat.currency(symbol: '');

  @override
  void initState() {
    super.initState();
    _loadDefaults();
  }

  Future<void> _loadDefaults() async {
    if (widget.walletId == null) {
      setState(() => _loadingDefaults = false);
      return;
    }

    try {
      final now = DateTime.now();
      final summary = await _summaryService.getMonthlySummary(widget.walletId!, now);
      setState(() {
        _income = summary.income;
        _expenses = summary.expenses;
        _goal = (_income - _expenses) * 3; // sensible default: 3 months of balance
        _loadingDefaults = false;
      });
    } catch (_) {
      setState(() => _loadingDefaults = false);
    }
  }

  String _formatCurrency(double value) => '${widget.currency} ${_currencyFormatter.format(value)}';

  double get _balance => _income - _expenses;

  String _riskLabel() {
    if (_balance <= 0) return 'Unrecoverable';
    final ratio = (_balance / (_income == 0 ? 1 : _income)) * 100;
    if (ratio < 10) return 'High Risk';
    if (ratio < 30) return 'Medium Risk';
    return 'Safe';
  }

  Color _riskColor() {
    final label = _riskLabel();
    if (label == 'High Risk') return Colors.red;
    if (label == 'Medium Risk') return Colors.orange;
    if (label == 'Safe') return Colors.green;
    return Colors.grey;
  }

  String _monthsToGoal() {
    if (_goal <= 0) return '-';
    if (_balance <= 0) return '∞';
    final months = (_goal / _balance).ceil();
    return '$months';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: _loadingDefaults
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('What-If Machine',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              )),
                      const SizedBox(height: 20),

                      // Income card
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Monthly Income', style: _cardTitleStyle()),
                            const SizedBox(height: 8),
                            Text(_formatCurrency(_income), style: _cardValueStyle()),
                            Slider(
                              min: 0,
                              max: (_income * 3 + 1000).clamp(1000, double.infinity),
                              value: _income.clamp(0, double.infinity),
                              onChanged: (v) => setState(() => _income = v),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Expenses card
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Monthly Expenses', style: _cardTitleStyle()),
                            const SizedBox(height: 8),
                            Text(_formatCurrency(_expenses), style: _cardValueStyle()),
                            Slider(
                              min: 0,
                              max: (_expenses * 3 + 1000).clamp(1000, double.infinity),
                              value: _expenses.clamp(0, double.infinity),
                              onChanged: (v) => setState(() => _expenses = v),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Goal input
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Savings Goal', style: _cardTitleStyle()),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    initialValue: _goal.toStringAsFixed(0),
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      prefixText: '${widget.currency} ',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onChanged: (v) {
                                      final parsed = double.tryParse(v) ?? 0.0;
                                      setState(() => _goal = parsed);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Result Card
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Simulation Result', style: _cardTitleStyle()),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Monthly Balance', style: _smallLabel()),
                                Text(_formatCurrency(_balance), style: _cardValueStyle()),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Months to Goal', style: _smallLabel()),
                                Text(_monthsToGoal(), style: _cardValueStyle()),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: _riskColor(),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(_riskLabel(), style: TextStyle(color: _riskColor())),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_balance <= 0)
                              Text(
                                'You cannot reach this goal with current values',
                                style: TextStyle(color: AppTheme.accentPink),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  TextStyle _cardTitleStyle() => const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: AppTheme.textPrimary,
      );

  TextStyle _cardValueStyle() => const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 18,
        color: AppTheme.textPrimary,
      );

  TextStyle _smallLabel() => const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 13,
      );

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: child,
    );
  }
}
