import 'package:flutter/material.dart';
import 'package:spendwise/models/wallet.dart';
import 'package:spendwise/theme/app_theme.dart';
import 'package:intl/intl.dart';

/// Wallet Selector Widget - Displays and allows selection of wallets
class WalletSelector extends StatelessWidget {
  final List<Wallet> wallets;
  final Wallet? selectedWallet;
  final Function(Wallet) onWalletSelected;
  final Function()? onAddWallet;

  const WalletSelector({
    super.key,
    required this.wallets,
    required this.selectedWallet,
    required this.onWalletSelected,
    this.onAddWallet,
  });

  @override
  Widget build(BuildContext context) {
    if (wallets.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            const Icon(
              Icons.account_balance_wallet_outlined,
              size: 48,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'No wallets yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            if (onAddWallet != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onAddWallet,
                icon: const Icon(Icons.add),
                label: const Text('Create Wallet'),
              ),
            ],
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => _showWalletPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow,
          border: Border.all(
            color: AppTheme.primaryPurple.withValues(alpha: 0.2),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedWallet?.name ?? 'Select Wallet',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${NumberFormat.currency(symbol: selectedWallet?.currency ?? 'Birr ').format(selectedWallet?.balance ?? 0)} • ${wallets.length} ${wallets.length == 1 ? 'wallet' : 'wallets'}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_drop_down,
              color: AppTheme.primaryPurple,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  void _showWalletPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.85,
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: AppTheme.cardGradient,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Select Wallet',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      /// Wallet List (Scrollable)
                      Expanded(
                        child: ListView.builder(
                          itemCount: wallets.length,
                          itemBuilder: (context, index) {
                            final wallet = wallets[index];
                            final isSelected =
                                wallet.id == selectedWallet?.id;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? AppTheme.primaryGradient
                                    : AppTheme.cardGradient,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: AppTheme.cardShadow,
                                border: isSelected
                                    ? null
                                    : Border.all(
                                        color: AppTheme.textSecondary
                                            .withValues(alpha: 0.1),
                                      ),
                              ),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white
                                            .withValues(alpha: 0.3)
                                        : AppTheme.primaryPurple
                                            .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.account_balance_wallet,
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.primaryPurple,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  wallet.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  NumberFormat.currency(
                                    symbol: '${wallet.currency} ',
                                    decimalDigits: 2,
                                  ).format(wallet.balance),
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                            .withValues(alpha: 0.9)
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle,
                                        color: Colors.white)
                                    : null,
                                onTap: () {
                                  onWalletSelected(wallet);
                                  Navigator.pop(context);
                                },
                              ),
                            );
                          },
                        ),
                      ),

                      if (onAddWallet != null) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            onAddWallet!();
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Create New Wallet'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
