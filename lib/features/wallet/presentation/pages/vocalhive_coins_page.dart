import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/wallet_models.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../widgets/wallet_widgets.dart';

/// Figma frame "Vocalhive Coins" (node 49:4654).
class VocalhiveCoinsPage extends StatelessWidget {
  const VocalhiveCoinsPage({super.key});

  void _openAction(BuildContext context, String id) {
    switch (id) {
      case 'buy':
        context.push(AppRoutes.buyCoins);
      case 'convert':
        context.push(AppRoutes.coinCategories);
      case 'gift':
        context.push(AppRoutes.following);
      default:
        showWalletInfo(context, 'This coin feature is not built yet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WalletLoader<
        ({
          WalletSummary summary,
          List<CoinInfoRow> info,
          List<WalletTransaction> transactions,
        })>(
      load: () async {
        final repo = sl<WalletRepository>();
        final summary = await repo.getSummary();
        final info = await repo.getCoinInformation();
        final transactions =
            await repo.getTransactions(WalletTransactionScope.coin);
        return (summary: summary, info: info, transactions: transactions);
      },
      builder: (context, data, reload) {
        final summary = data.summary;
        final info = data.info;
        final transactions = data.transactions;

        return WalletShell(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WalletPageTitle(
                    title: 'Vocalhive Coins',
                    subtitle: 'Your coins, your creativity, your rewards.',
                  ),
                  const SizedBox(height: 12),
                  _CoinBalanceCard(summary: summary),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.5,
                    children: [
                      for (final action in _coinActions)
                        WalletActionTile(
                          label: action.label,
                          icon: action.icon,
                          colors: action.colors,
                          onTap: () => _openAction(context, action.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          'Coin Information',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        'Restrictions apply by coin type',
                        style: TextStyle(
                          fontSize: 8.5,
                          color: AppColors.hint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mist,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < info.length; i++) ...[
                          _CoinInfoTile(row: info[i]),
                          if (i < info.length - 1)
                            const Divider(height: 1, color: AppColors.border),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppSectionHeader(
                    title: 'Coin Transactions',
                    actionLabel: 'See All',
                    titleSize: 15,
                    onAction: () => showWalletInfo(
                      context,
                      'Full history is not built yet.',
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (transactions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No coin transactions yet.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.hint,
                          ),
                        ),
                      ),
                    )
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

class _CoinAction {
  const _CoinAction({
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

const List<_CoinAction> _coinActions = [
  _CoinAction(
    id: 'buy',
    label: 'Buy Coins',
    icon: Icons.paid_rounded,
    colors: [Color(0xFFFFB020), Color(0xFFF58A1C)],
  ),
  _CoinAction(
    id: 'send',
    label: 'Send Coins',
    icon: Icons.send_rounded,
    colors: [Color(0xFF7B4DFF), Color(0xFF5F35E8)],
  ),
  _CoinAction(
    id: 'receive',
    label: 'Receive Coins',
    icon: Icons.arrow_downward_rounded,
    colors: [Color(0xFF12B76A), Color(0xFF0A9E5C)],
  ),
  _CoinAction(
    id: 'convert',
    label: 'Convert to Cash',
    icon: Icons.swap_horiz_rounded,
    colors: [Color(0xFF2F6BFF), Color(0xFF0B3BB5)],
  ),
  _CoinAction(
    id: 'gift',
    label: 'Gift Coins',
    icon: Icons.card_giftcard_rounded,
    colors: [Color(0xFFF43F5E), Color(0xFFDE2A4A)],
  ),
  _CoinAction(
    id: 'history',
    label: 'Coin History',
    icon: Icons.access_time_filled_rounded,
    colors: [Color(0xFF16347A), Color(0xFF0B1F4B)],
  ),
];

class _CoinBalanceCard extends StatelessWidget {
  const _CoinBalanceCard({required this.summary});

  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1F4B), Color(0xFF162F78)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -30,
            top: -44,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.amber.withValues(alpha: 0.12),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const WalletCoinBadge(size: 54, label: 'VH'),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Coin Balance',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${summary.coinBalanceText} Coins',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '≈ ${summary.coinNgnEquivalentText} monetary equivalent',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.amber,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Column(
                    children: [
                      WalletCoinBadge(size: 18, label: ''),
                      SizedBox(height: 4),
                      WalletCoinBadge(size: 26, label: ''),
                      SizedBox(height: 10),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFFF7C244),
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 14, height: 14),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _CoinChip(label: 'Available ${summary.coinAvailableText}'),
                  const SizedBox(width: 8),
                  _CoinChip(label: 'Pending ${summary.coinPendingText}'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoinChip extends StatelessWidget {
  const _CoinChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.1,
        ),
      ),
    );
  }
}

class _CoinInfoTile extends StatelessWidget {
  const _CoinInfoTile({required this.row});

  final CoinInfoRow row;

  Color get _color => switch (row.kind) {
        CoinCategoryKind.purchased => AppColors.orange,
        CoinCategoryKind.earned => AppColors.green,
        CoinCategoryKind.promotional => AppColors.purple,
        CoinCategoryKind.pending => AppColors.hint,
      };

  Color get _amountColor => switch (row.kind) {
        CoinCategoryKind.purchased => AppColors.ink,
        CoinCategoryKind.earned => AppColors.green,
        CoinCategoryKind.promotional => AppColors.purple,
        CoinCategoryKind.pending => AppColors.amber,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  row.subtitle,
                  style: const TextStyle(fontSize: 8.5, color: AppColors.hint),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            row.amount,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: _amountColor,
            ),
          ),
        ],
      ),
    );
  }
}
