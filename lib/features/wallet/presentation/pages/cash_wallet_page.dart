import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/wallet_models.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../widgets/transfer_cash_to_coins_sheet.dart';
import '../widgets/wallet_widgets.dart';

/// Figma frame "Cash Wallet" (node 49:4558).
class CashWalletPage extends StatelessWidget {
  const CashWalletPage({super.key});

  Future<void> _openTransfer(
    BuildContext context,
    WalletSummary summary,
    VoidCallback reload,
  ) async {
    await showTransferCashToCoinsSheet(context, summary);
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return WalletLoader<
        ({WalletSummary summary, List<WalletTransaction> activity})>(
      load: () async {
        final repo = sl<WalletRepository>();
        final summary = await repo.getSummary();
        final activity =
            await repo.getTransactions(WalletTransactionScope.cash);
        return (summary: summary, activity: activity);
      },
      builder: (context, data, reload) {
        final summary = data.summary;
        final activity = data.activity;

        return WalletShell(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WalletPageTitle(
                    title: 'Cash Wallet',
                    subtitle: 'Available balance · NGN',
                  ),
                  const SizedBox(height: 12),
                  _CashBalanceCard(summary: summary),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Add Money',
                          onPressed: () => showWalletInfo(
                            context,
                            'Adding money is not built yet.',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: WalletSoftButton(
                          label: 'Withdraw',
                          height: 56,
                          onTap: () => showWalletInfo(
                            context,
                            'Withdraw is not built yet.',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _BalanceBreakdown(summary: summary),
                  const SizedBox(height: 16),
                  AppSectionHeader(
                    title: 'Recent Cash Activity',
                    actionLabel: 'See All',
                    titleSize: 15,
                    onAction: () => showWalletInfo(
                      context,
                      'Full history is not built yet.',
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (activity.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No cash activity yet.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.hint,
                          ),
                        ),
                      ),
                    )
                  else
                    for (final item in activity)
                      _ActivityRow(
                        transaction: item,
                        onTap: () {
                          showWalletInfo(
                            context,
                            'Receipt is not built yet.',
                          );
                        },
                      ),
                  const SizedBox(height: 6),
                  WalletSoftButton(
                    label: 'Transfer Cash to Coins',
                    height: 44,
                    onTap: () => _openTransfer(context, summary, reload),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CashBalanceCard extends StatelessWidget {
  const _CashBalanceCard({required this.summary});

  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B72FF), AppColors.blue, Color(0xFF0B3BB5)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -36,
            top: -50,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Available Balance',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                summary.cashBalanceText,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Withdrawable now',
                style: TextStyle(fontSize: 8.5, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceBreakdown extends StatelessWidget {
  const _BalanceBreakdown({required this.summary});

  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Balance Breakdown',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          _BreakdownRow(
            label: 'Available',
            value: summary.cashBalanceText,
            color: AppColors.green,
          ),
          const Divider(height: 1, color: AppColors.border),
          _BreakdownRow(
            label: 'Pending',
            value: summary.cashPendingText,
            color: AppColors.amber,
          ),
          const Divider(height: 1, color: AppColors.border),
          _BreakdownRow(
            label: 'Withdrawable',
            value: summary.withdrawableBalanceText,
            color: AppColors.ink,
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 9.5, color: AppColors.body),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.transaction, required this.onTap});

  final WalletTransaction transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final added = transaction.kind == WalletTransactionKind.cashAdded ||
        transaction.tone == WalletAmountTone.positive;
    final icon = transaction.kind == WalletTransactionKind.cashAdded
        ? Icons.arrow_downward_rounded
        : Icons.arrow_upward_rounded;
    final iconColor = added ? AppColors.green : AppColors.danger;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: added ? AppColors.greenSoft : AppColors.redSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    transaction.subtitle,
                    style: const TextStyle(
                      fontSize: 8.5,
                      color: AppColors.hint,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  transaction.amountText,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: added ? AppColors.green : AppColors.ink,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  transaction.status,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: AppColors.hint,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
