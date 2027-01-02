// 21 · Vocalhive Coin Wallet — Figma frame 49:4654 (screen 49:4658, 390 x 844).
// Coin balances, buckets and transactions come from coinWalletProvider.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../domain/wallet_models.dart';
import '../providers/wallet_controller.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _yellow = Color(0xFFFFD76B);
const _green = Color(0xFF16A34A);
const _purple = Color(0xFF6D28D9);
const _navy = Color(0xFF0B1F4B);
const _red = Color(0xFFF0293A);
const _chip = Color(0xFF3B4BB0);
const _blue = Color(0xFF1558E8);

TextStyle _inter(Color color, double size, FontWeight weight) =>
    coinInter(color, size, weight);

Color _bucketDot(CoinBucketKind kind) {
  switch (kind) {
    case CoinBucketKind.earned:
      return _green;
    case CoinBucketKind.promotional:
      return _purple;
    case CoinBucketKind.pending:
      return const Color(0xFF94A3B8);
    case CoinBucketKind.purchased:
      return _amber;
  }
}

Color _bucketValue(CoinBucketKind kind, Color primary) {
  switch (kind) {
    case CoinBucketKind.earned:
      return _green;
    case CoinBucketKind.promotional:
      return _purple;
    case CoinBucketKind.pending:
      return _amber;
    case CoinBucketKind.purchased:
      return primary;
  }
}

/// Icon and accent colour for a transaction row.
(IconData, Color) _txLook(CoinTransactionKind kind) {
  switch (kind) {
    case CoinTransactionKind.earned:
      return (Icons.emoji_events_rounded, _green);
    case CoinTransactionKind.sent:
      return (Icons.send_rounded, _purple);
    case CoinTransactionKind.purchase:
      return (Icons.payments_rounded, _amber);
    case CoinTransactionKind.converted:
      return (Icons.swap_horiz_rounded, _blue);
  }
}

class CoinWalletScreen extends ConsumerWidget {
  const CoinWalletScreen({super.key});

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
          child: _CoinWalletBody(),
        ),
      ),
    );
  }
}

/// The 21 page content, inside the screen Scaffold.
class _CoinWalletBody extends ConsumerWidget {
  const _CoinWalletBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(coinWalletProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void comingSoon(String feature) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));

    // Navy is the Figma tile colour in light mode; use a token in dark mode.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tiles = [
      _CoinTile('Buy Coins', Icons.payments_rounded, _amber,
          () => context.push(Routes.buyCoins)),
      _CoinTile('Send Coins', Icons.send_rounded, _purple,
          () => context.push(Routes.sendCoins)),
      _CoinTile('Receive Coins', Icons.arrow_downward_rounded, _green,
          () => comingSoon('Receive Coins')),
      _CoinTile('Convert to Cash', Icons.swap_horiz_rounded, vh.brandBlue,
          () => comingSoon('Convert to Cash')),
      _CoinTile('Gift Coins', CupertinoIcons.gift_fill, _red,
          () => context.push(Routes.gifting)),
      _CoinTile('Coin History', Icons.access_time_filled,
          dark ? vh.bgSurfaceBlue : vh.brandNavy,
          () => context.push(Routes.walletHistory)),
    ];

    return ListView(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 4),
            children: [
              CoinHeader(unread: unread),
              const SizedBox(height: 5),
              Text(
                'Vocalhive Coins',
                style: _inter(vh.textPrimary, 20, FontWeight.w700),
              ),
              Text(
                'Your coins, your creativity, your rewards.',
                style: _inter(vh.textSecondary, 9, FontWeight.w400),
              ),
              const SizedBox(height: 9),
              _CoinBanner(wallet: wallet),
              const SizedBox(height: 14),
              for (var row = 0; row < tiles.length; row += 3) ...[
                if (row > 0) const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = row; i < row + 3; i++) ...[
                      if (i > row) const SizedBox(width: 20),
                      Expanded(child: tiles[i]),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 14),
              _SectionTitle(
                title: 'Coin Information',
                trailing: InkWell(
                  onTap: () => context.push(Routes.coinCategories),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'Restrictions apply by coin type',
                      style: _inter(vh.textSecondary, 8, FontWeight.w400),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _InfoCard(wallet: wallet),
              const SizedBox(height: 16),
              _SectionTitle(
                title: 'Coin Transactions',
                trailing: InkWell(
                  onTap: () => context.push(Routes.walletHistory),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'See All',
                      style: _inter(vh.brandBlue, 9, FontWeight.w600),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              for (final t in wallet.transactions)
                _CoinTxRow(
                  transaction: t,
                  onTap: () => context.push('/wallet/screen/W57'),
                ),
            ],
          );
  }
}

// ------------------------------------------------------------------- Banner

class _CoinBanner extends StatelessWidget {
  const _CoinBanner({required this.wallet});
  final CoinWalletState wallet;

  @override
  Widget build(BuildContext context) {
    final equivalent = wallet.total * wallet.nairaPerCoin;
    return Container(
      height: 146,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_navy, Color(0xFF2A3A9E)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            left: 14,
            top: 16,
            child: CoinDisc(size: 54, inset: 6, label: 'VH'),
          ),
          const Positioned(
            left: 266,
            top: 42,
            child: CoinDisc(size: 28, inset: 5),
          ),
          const Positioned(
            left: 300,
            top: 4,
            child: CoinDisc(size: 20, inset: 4),
          ),
          Positioned(
            left: 80,
            top: 18,
            child: Text(
              'Total Coin Balance',
              style: _inter(const Color(0xFFCFE0FF), 9, FontWeight.w500),
            ),
          ),
          Positioned(
            left: 80,
            top: 34,
            child: Text(
              coinCoins(wallet.total),
              style: _inter(_white, 26, FontWeight.w700),
            ),
          ),
          Positioned(
            left: 80,
            top: 72,
            child: Text(
              '≈ ${coinNaira(equivalent)} monetary equivalent',
              style: _inter(_yellow, 8.5, FontWeight.w600),
            ),
          ),
          Positioned(
            left: 80,
            top: 94,
            child: _BannerChip(
              label: 'Available ${VhFormat.thousands(wallet.available)}',
            ),
          ),
          Positioned(
            left: 192,
            top: 94,
            child: _BannerChip(
              label: 'Pending ${VhFormat.thousands(wallet.pending)}',
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerChip extends StatelessWidget {
  const _BannerChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 22,
      padding: const EdgeInsets.only(left: 10),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: _chip,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _inter(_white, 8, FontWeight.w600),
      ),
    );
  }
}

// -------------------------------------------------------------------- Tiles

class _CoinTile extends StatelessWidget {
  const _CoinTile(this.label, this.icon, this.color, this.onTap);
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 64,
            padding: const EdgeInsets.fromLTRB(12, 12, 6, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: _white),
                const SizedBox(height: 10),
                SizedBox(
                  height: 11,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      style: _inter(_white, 9, FontWeight.w600),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.trailing});
  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: _inter(vh.textPrimary, 13, FontWeight.w700),
          ),
        ),
        trailing,
      ],
    );
  }
}

// -------------------------------------------------------------- Info card

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.wallet});
  final CoinWalletState wallet;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final buckets = wallet.buckets;
    return Container(
      padding: const EdgeInsets.only(top: 7),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < buckets.length; i++) ...[
            if (i > 0) Container(height: 1, color: vh.border),
            SizedBox(
              height: i == 0
                  ? 36
                  : (i == buckets.length - 1 ? 34 : 35),
              child: _InfoRow(bucket: buckets[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.bucket});
  final CoinBucket bucket;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 14),
        Padding(
          padding: const EdgeInsets.only(top: 15),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: _bucketDot(bucket.kind),
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bucket.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(vh.textPrimary, 9.5, FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  bucket.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(vh.textSecondary, 7.5, FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SizedBox(
            width: 110,
            child: Text(
              VhFormat.thousands(bucket.amount),
              textAlign: TextAlign.right,
              style: _inter(
                _bucketValue(bucket.kind, vh.textPrimary),
                10,
                FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
      ],
    );
  }
}

// --------------------------------------------------------- Transactions

class _CoinTxRow extends StatelessWidget {
  const _CoinTxRow({required this.transaction, required this.onTap});
  final CoinTransaction transaction;
  final VoidCallback onTap;

  Color get _amountColor => transaction.isCredit ? _green : _red;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final (icon, accent) = _txLook(transaction.kind);
    final amount =
        '${transaction.isCredit ? '+' : '-'}${coinCoins(transaction.amount)}';
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 36,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                // Soft tint of the accent; works on light and dark surfaces.
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(vh.textPrimary, 9.5, FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      transaction.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(vh.textSecondary, 7.5, FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 1, right: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: _inter(_amountColor, 9.5, FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    transaction.status,
                    style: _inter(_green, 7.5, FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

