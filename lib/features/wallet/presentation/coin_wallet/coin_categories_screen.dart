// 21b · Coin Categories & Eligibility — Figma frame 49:4948 (screen 390 x 844).
// Rules and live amounts come from coinCategoriesProvider.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../domain/wallet_models.dart';
import '../providers/wallet_controller.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _lightBlue = Color(0xFFCFE0FF);
const _yellow = Color(0xFFFFD76A);
const _green = Color(0xFF16A34A);
const _purple = Color(0xFF6D28D9);
const _slate = Color(0xFF64748B);
const _infoBrown = Color(0xFF8A5A00);
const _infoIcon = Color(0xFFB45309);
const _infoBg = Color(0xFFFFF4E0);
const _chipOnBg = Color(0xFFE7F7EE);
const _chipOffBg = Color(0xFFF1F5F9);
const _summaryGradient = [Color(0xFF0B1F4B), Color(0xFF2A3A9E)];

Color _categoryValue(CoinBucketKind kind) {
  switch (kind) {
    case CoinBucketKind.purchased:
      return _amber;
    case CoinBucketKind.earned:
      return _green;
    case CoinBucketKind.promotional:
      return _purple;
    case CoinBucketKind.pending:
      return _slate;
  }
}

(IconData, Color) _categoryIcon(CoinBucketKind kind, bool dark) {
  switch (kind) {
    case CoinBucketKind.purchased:
      return (Icons.payments_rounded, dark ? _amber : _infoBrown);
    case CoinBucketKind.earned:
      return (Icons.emoji_events_rounded, _green);
    case CoinBucketKind.promotional:
      return (Icons.card_giftcard_rounded,
          dark ? const Color(0xFFA78BFA) : _purple);
    case CoinBucketKind.pending:
      return (Icons.hourglass_bottom_rounded,
          dark ? const Color(0xFF94A3B8) : _slate);
  }
}

Color _categoryTile(CoinCategory category, bool dark) {
  if (dark) {
    return _categoryIcon(category.kind, dark).$2.withValues(alpha: 0.16);
  }
  switch (category.kind) {
    case CoinBucketKind.purchased:
      return const Color(0xFFFFF4E0);
    case CoinBucketKind.earned:
      return _chipOnBg;
    case CoinBucketKind.promotional:
      return const Color(0xFFF3ECFF);
    case CoinBucketKind.pending:
      return _chipOffBg;
  }
}

class CoinCategoriesScreen extends ConsumerWidget {
  const CoinCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Scaffold(
        backgroundColor: vh.bgBase,
        bottomNavigationBar: CoinBottomNav(
          currentIndex: 3,
          onTap: openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: const SafeArea(
          bottom: false,
          child: CoinCategoriesBody(),
        ),
      ),
    );
  }
}

/// The 21b page content. Also shown dimmed behind the 23 sheet.
class CoinCategoriesBody extends ConsumerWidget {
  const CoinCategoriesBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final categories = ref.watch(coinCategoriesProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 7, 16, 34),
      children: [
        CoinHeader(unread: unread),
        const SizedBox(height: 5),
        Text(
          'Coin Categories',
          style: coinInter(vh.textPrimary, 20, FontWeight.w700),
        ),
        Text(
          'Know what each coin balance can do.',
          style: coinInter(vh.textSecondary, 9, FontWeight.w400),
        ),
        const SizedBox(height: 9),
        _Summary(
          total: categories.total,
          equivalent: categories.total * categories.nairaPerCoin,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < categories.categories.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _CategoryCard(category: categories.categories[i]),
        ],
        const SizedBox(height: 16),
        const _InfoCard(),
        const SizedBox(height: 12),
        _ConvertCta(onTap: () => context.push(Routes.convertCoins)),
        const SizedBox(height: 14),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'Rates follow the configured Coin-to-Cash rate at conversion time.',
            style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Summary

class _Summary extends StatelessWidget {
  const _Summary({required this.total, required this.equivalent});
  final num total;
  final num equivalent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: _summaryGradient,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Coin Balance',
            style: coinInter(_lightBlue, 8, FontWeight.w500),
          ),
          const SizedBox(height: 3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    coinCoins(total),
                    style: coinInter(_white, 18, FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '≈ ${coinNaira(equivalent)}',
                      style: coinInter(_yellow, 12, FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Category card

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});
  final CoinCategory category;

  static String _name(CoinBucketKind kind) {
    switch (kind) {
      case CoinBucketKind.purchased:
        return 'Purchased Coins';
      case CoinBucketKind.earned:
        return 'Earned Coins';
      case CoinBucketKind.promotional:
        return 'Promotional Coins';
      case CoinBucketKind.pending:
        return 'Pending Coins';
    }
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (icon, iconColor) = _categoryIcon(category.kind, dark);
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 14),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _categoryTile(category, dark),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 13,
                    child: Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _name(category.kind),
                              style: coinInter(
                                  vh.textPrimary, 11, FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            coinCoins(category.amount),
                            style: coinInter(_categoryValue(category.kind), 11,
                                FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      _RuleChip(label: 'Spend', allowed: category.spend),
                      const SizedBox(width: 6),
                      _RuleChip(label: 'Convert', allowed: category.convert),
                      const SizedBox(width: 6),
                      _RuleChip(label: 'Withdraw', allowed: category.withdraw),
                    ],
                  ),
                  const SizedBox(height: 7),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      category.note,
                      style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.allowed});
  final String label;
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = allowed
        ? (dark ? _green.withValues(alpha: 0.18) : _chipOnBg)
        : (dark ? vh.bgSurfaceBlue : _chipOffBg);
    final fg = allowed
        ? (dark ? const Color(0xFF4ADE80) : _green)
        : vh.textSecondary;
    return Container(
      width: 66,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$label ${allowed ? '✓' : '✗'}',
          style: coinInter(fg, 7.5, FontWeight.w600),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Info card

class _InfoCard extends StatelessWidget {
  const _InfoCard();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? _yellow : _infoBrown;
    final lines = [
      'Promotional and Pending coins cannot be converted to cash.',
      'Use Purchased or Earned coins for Coin-to-Cash.',
      'Purchased coins: up to 80% convertible. Earned: fully convertible.',
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 25),
      decoration: BoxDecoration(
        color: dark ? _amber.withValues(alpha: 0.12) : _infoBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(
              Icons.error_outline_rounded,
              size: 20,
              color: dark ? _amber : _infoIcon,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Some coins cannot be converted',
                    style: coinInter(fg, 9.5, FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < lines.length; i++) ...[
                  if (i > 0) const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      lines[i],
                      style: coinInter(fg, 7.5, FontWeight.w400),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------- CTA

class _ConvertCta extends StatelessWidget {
  const _ConvertCta({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: 'Convert Eligible Coins to Cash',
      child: Material(
        color: vh.brandBlue,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 46,
            child: Row(
              children: [
                const SizedBox(width: 56),
                const Icon(Icons.swap_horiz_rounded,
                    size: 16, color: _white),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Convert Eligible Coins to Cash',
                        style: coinInter(_white, 10, FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
