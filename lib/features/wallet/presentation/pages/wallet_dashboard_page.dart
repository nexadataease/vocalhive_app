import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/wallet_models.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../widgets/transfer_cash_to_coins_sheet.dart';
import '../widgets/wallet_widgets.dart';

/// Figma frame "My Wallet" (node 49:4398).
class WalletDashboardPage extends StatelessWidget {
  const WalletDashboardPage({super.key});

  Future<void> _openAction(
    BuildContext context,
    String id,
    WalletSummary summary,
    VoidCallback reload,
  ) async {
    switch (id) {
      case 'add_money':
      case 'withdraw':
        context.push(AppRoutes.cashWallet);
      case 'buy_coins':
        context.push(AppRoutes.buyCoins);
      case 'transfer_coins':
      case 'transfer_cash':
        await showTransferCashToCoinsSheet(context, summary);
        reload();
      default:
        showWalletInfo(context, 'This wallet feature is not built yet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WalletLoader<
        ({WalletSummary summary, List<WalletTransaction> transactions})>(
      load: () async {
        final repo = sl<WalletRepository>();
        final summary = await repo.getSummary();
        final transactions =
            await repo.getTransactions(WalletTransactionScope.recent);
        return (summary: summary, transactions: transactions);
      },
      builder: (context, data, reload) {
        final summary = data.summary;
        final transactions = data.transactions;

        return WalletShell(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WalletPageTitle(
                    title: 'My Wallet',
                    subtitle:
                        'Manage your balance, make transactions and earn more.',
                  ),
                  const SizedBox(height: 12),
                  _BalanceCard(
                    summary: summary,
                    onWithdraw: () => context.push(AppRoutes.cashWallet),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.98,
                    children: [
                      for (final action in _actions)
                        WalletActionTile(
                          label: action.label,
                          icon: action.icon,
                          colors: action.colors,
                          onTap: () =>
                              _openAction(context, action.id, summary, reload),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AppSectionHeader(
                    title: 'Wallet Breakdown',
                    actionLabel: 'See Details',
                    titleSize: 15,
                    onAction: () => context.push(AppRoutes.coinCategories),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mist,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        WalletBalanceStat(
                          value: summary.cashBalanceText,
                          label: 'Available Cash',
                          color: AppColors.green,
                        ),
                        WalletBalanceStat(
                          value: '${summary.coinBalanceText} Coins',
                          label: 'Coin Balance',
                          color: AppColors.orange,
                        ),
                        WalletBalanceStat(
                          value: summary.cashPendingText,
                          label: 'Pending',
                          color: AppColors.amber,
                        ),
                        WalletBalanceStat(
                          value: summary.withdrawableBalanceText,
                          label: 'Withdrawable',
                          color: AppColors.blue,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _EarnBanner(
                    onJoin: () =>
                        showWalletInfo(context, 'Contests are not built yet.'),
                  ),
                  const SizedBox(height: 16),
                  AppSectionHeader(
                    title: 'Recent Transactions',
                    actionLabel: 'See All',
                    titleSize: 15,
                    onAction: () => showWalletInfo(
                      context,
                      'Full history is not built yet.',
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (transactions.isEmpty)
                    const _EmptyTransactions()
                  else
                    for (final transaction in transactions)
                      WalletTransactionRow(transaction: transaction),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          'No transactions yet.',
          style: TextStyle(fontSize: 11, color: AppColors.hint),
        ),
      ),
    );
  }
}

class _WalletAction {
  const _WalletAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.colors,
  });

  final String id;
  final String label;
  final IconData icon;
  final List<Color> colors;
}

const List<_WalletAction> _actions = [
  _WalletAction(
    id: 'add_money',
    label: 'Add Money',
    icon: Icons.add_rounded,
    colors: [Color(0xFF2F6BFF), Color(0xFF0B3BB5)],
  ),
  _WalletAction(
    id: 'buy_coins',
    label: 'Buy Coins',
    icon: Icons.paid_rounded,
    colors: [Color(0xFFFFB020), Color(0xFFF58A1C)],
  ),
  _WalletAction(
    id: 'send_money',
    label: 'Send Money',
    icon: Icons.send_rounded,
    colors: [Color(0xFF7B4DFF), Color(0xFF5F35E8)],
  ),
  _WalletAction(
    id: 'withdraw',
    label: 'Withdraw',
    icon: Icons.arrow_upward_rounded,
    colors: [Color(0xFF16347A), Color(0xFF0B1F4B)],
  ),
  _WalletAction(
    id: 'transfer_coins',
    label: 'Transfer to Coins',
    icon: Icons.swap_horiz_rounded,
    colors: [Color(0xFF12B5C0), Color(0xFF0A8F9C)],
  ),
  _WalletAction(
    id: 'transfer_cash',
    label: 'Transfer to Cash',
    icon: Icons.swap_vert_rounded,
    colors: [Color(0xFF12B76A), Color(0xFF0A9E5C)],
  ),
  _WalletAction(
    id: 'converter',
    label: 'Converter',
    icon: Icons.currency_exchange_rounded,
    colors: [Color(0xFFF43F5E), Color(0xFFDE2A4A)],
  ),
  _WalletAction(
    id: 'history',
    label: 'History',
    icon: Icons.access_time_filled_rounded,
    colors: [Color(0xFF8A5A2B), Color(0xFF6E4520)],
  ),
];

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary, required this.onWithdraw});

  final WalletSummary summary;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
            right: -34,
            top: -46,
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
              const Row(
                children: [
                  Text(
                    'Available Balance',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.visibility_outlined,
                    size: 12,
                    color: Colors.white70,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                summary.availableBalanceText,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '≈ ${summary.usdEquivalentText} USD',
                style: const TextStyle(
                  fontSize: 9.5,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _BalanceChip(
                    label: '${summary.coinBalanceText} Coins',
                    coin: true,
                  ),
                  const SizedBox(width: 8),
                  _BalanceChip(label: '${summary.currencyCount} Currencies'),
                ],
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: -8,
            child: Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7C244),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                const WalletCoinBadge(size: 34, label: '₦'),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: 44,
            child: WalletAmberButton(
              label: 'Withdraw',
              onTap: onWithdraw,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceChip extends StatelessWidget {
  const _BalanceChip({required this.label, this.coin = false});

  final String label;
  final bool coin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (coin) ...[
            const Icon(
              Icons.paid_rounded,
              size: 11,
              color: AppColors.amber,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _EarnBanner extends StatelessWidget {
  const _EarnBanner({required this.onJoin});

  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0B1F4B), Color(0xFF1558E8)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.amber,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 20,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Earn More with Vocalhive!',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Create. Perform. Get Rewarded.',
                  style: TextStyle(fontSize: 8.5, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onJoin,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Join Contests',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
