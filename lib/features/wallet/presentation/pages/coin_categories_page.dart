import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/wallet_models.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../widgets/wallet_widgets.dart';

/// Figma frame "Coin Categories" (node 49:4948).
class CoinCategoriesPage extends StatelessWidget {
  const CoinCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return WalletLoader<
        ({WalletSummary summary, List<CoinCategory> categories})>(
      load: () async {
        final repo = sl<WalletRepository>();
        final summary = await repo.getSummary();
        final categories = await repo.getCoinCategories();
        return (summary: summary, categories: categories);
      },
      builder: (context, data, reload) {
        final summary = data.summary;
        final categories = data.categories;

        return WalletShell(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WalletPageTitle(
                    title: 'Coin Categories',
                    subtitle: 'Know what each coin balance can do.',
                  ),
                  const SizedBox(height: 12),
                  _TotalBalanceCard(summary: summary),
                  const SizedBox(height: 12),
                  for (final category in categories) ...[
                    _CategoryCard(category: category),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 2),
                  const _WarningCard(),
                  const SizedBox(height: 14),
                  AppButton(
                    label: 'Convert Eligible Coins to Cash',
                    trailingIcon: Icons.swap_horiz_rounded,
                    onPressed: () =>
                        showWalletInfo(context, 'Conversion is not built yet.'),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Rates follow the configured Coin-to-Cash rate at conversion time.',
                    style: TextStyle(fontSize: 8.5, color: AppColors.hint),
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

class _TotalBalanceCard extends StatelessWidget {
  const _TotalBalanceCard({required this.summary});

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
            right: -26,
            top: -40,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.amber.withValues(alpha: 0.12),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Coin Balance',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${summary.coinBalanceText} Coins',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '≈ ${summary.coinNgnEquivalentText}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final CoinCategory category;

  IconData get _icon => switch (category.kind) {
        CoinCategoryKind.purchased => Icons.paid_rounded,
        CoinCategoryKind.earned => Icons.emoji_events_rounded,
        CoinCategoryKind.promotional => Icons.card_giftcard_rounded,
        CoinCategoryKind.pending => Icons.hourglass_bottom_rounded,
      };

  Color get _color => switch (category.kind) {
        CoinCategoryKind.purchased => AppColors.orange,
        CoinCategoryKind.earned => AppColors.green,
        CoinCategoryKind.promotional => AppColors.purple,
        CoinCategoryKind.pending => AppColors.body,
      };

  Color get _softColor => switch (category.kind) {
        CoinCategoryKind.purchased => AppColors.goldSoft,
        CoinCategoryKind.earned => AppColors.greenSoft,
        CoinCategoryKind.promotional => AppColors.blueSoft,
        CoinCategoryKind.pending => AppColors.border,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: category.kind == CoinCategoryKind.purchased
            ? const Color(0xFFFFFBF4)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _softColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_icon, size: 19, color: _color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                category.amount,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: category.kind == CoinCategoryKind.pending
                      ? AppColors.body
                      : _color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Tag(label: 'Spend', enabled: category.canSpend),
              const SizedBox(width: 6),
              _Tag(label: 'Convert', enabled: category.canConvert),
              const SizedBox(width: 6),
              _Tag(label: 'Withdraw', enabled: category.canWithdraw),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            category.note,
            style: const TextStyle(fontSize: 8.5, color: AppColors.hint),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.enabled});

  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: enabled ? AppColors.greenSoft : AppColors.mist,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        '$label ${enabled ? '✓' : '×'}',
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
          color: enabled ? AppColors.green : AppColors.hint,
          height: 1.2,
        ),
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_rounded, size: 18, color: AppColors.orange),
          SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Some coins cannot be converted',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Promotional and Pending coins cannot be converted to cash.',
                  style: TextStyle(
                    fontSize: 8.5,
                    color: AppColors.body,
                    height: 1.35,
                  ),
                ),
                Text(
                  'Use Purchased or Earned coins for Coin-to-Cash.',
                  style: TextStyle(
                    fontSize: 8.5,
                    color: AppColors.body,
                    height: 1.35,
                  ),
                ),
                Text(
                  'Purchased coins: up to 80% convertible. Earned: fully convertible.',
                  style: TextStyle(
                    fontSize: 8.5,
                    color: AppColors.body,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
