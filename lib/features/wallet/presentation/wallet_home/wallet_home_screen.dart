// 19 · Main Wallet Dashboard — Figma frame 49:4402 (390 x 844).
// Balances and transactions come from walletControllerProvider.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../../vocalhive/data/home_seed.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../domain/wallet_models.dart';
import '../providers/wallet_controller.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _yellow = Color(0xFFFFD76B);
const _brown = Color(0xFF4A2E00);
const _green = Color(0xFF16A34A);
const _purple = Color(0xFF6E29D9);

// DEMO DATA — replace when the wallet endpoint is available.
const _nairaPerDollar = 1481.5;
const _pending = 12500;
const _currencies = 4;

/// Inter at an exact Figma size, with the variable font's weight axis set.
TextStyle _inter(Color color, double size, FontWeight weight) => TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.21,
      letterSpacing: 0,
    );

/// 125750 -> "125,750.00"
String _decimals(num value) {
  final cents = (value * 100).round();
  final rest = (cents % 100).toString().padLeft(2, '0');
  return '${VhFormat.thousands(cents ~/ 100)}.$rest';
}

String _naira(num value) => '₦${_decimals(value)}';

String _coins(num value) => '${VhFormat.thousands(value)} Coins';

bool _isCoins(WalletTransaction t) => t.category == 'V-Coin';

String _signed(WalletTransaction t) =>
    '${t.isCredit ? '+' : '-'}${_isCoins(t) ? _coins(t.amount) : _naira(t.amount)}';

/// Coins are amber, money in is green and money out is red.
Color _amountColor(BuildContext context, WalletTransaction t) => !t.isCredit
    ? context.vh.liveRed
    : _isCoins(t)
        ? _amber
        : _green;

class WalletHomeScreen extends ConsumerWidget {
  const WalletHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    final controller = ref.read(walletControllerProvider.notifier);
    final visible = wallet.balanceVisible;

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void comingSoon(String feature) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));

    void addMoney() => _openSheet(
          context,
          _MoneySheet(
            title: 'Add Money',
            subtitle: 'Top up from your bank account.',
            error: 'Enter an amount above zero.',
            onSubmit: (amount, _) => controller.addMoney(amount),
          ),
          'Money added.',
        );

    void withdraw() => _openSheet(
          context,
          _MoneySheet(
            title: 'Withdraw',
            subtitle: 'Send to your linked bank account.',
            error: 'Enter an amount within your balance.',
            onSubmit: (amount, _) => controller.withdraw(amount),
          ),
          'Withdrawal completed.',
        );

    void send() => _openSheet(
          context,
          _MoneySheet(
            title: 'Send Money',
            subtitle: 'Send cash to another Vocalhive user.',
            error: 'Enter a recipient and an amount within your balance.',
            askRecipient: true,
            onSubmit: controller.transfer,
          ),
          'Transfer sent.',
        );

    void buyCoins(String title) => _openSheet(
          context,
          _MoneySheet(
            title: title,
            subtitle: '1 V-Coin = ₦100 (demo rate). Cash is debited at once.',
            amountLabel: 'V-Coins',
            hint: '100',
            error: 'Enter a coin amount within your cash balance.',
            onSubmit: (amount, _) => controller.convertToCoins(amount),
          ),
          'V-Coins added.',
        );

    void history() => context.push(Routes.walletHistory);

    final actions = [
      _Tile('Add Money', Icons.add_rounded, const Color(0xFF1659E8), addMoney),
      _Tile('Buy Coins', Icons.payments, _amber, () => buyCoins('Buy Coins')),
      _Tile('Send Money', Icons.send_rounded, _purple, send),
      _Tile('Withdraw', Icons.arrow_upward_rounded, const Color(0xFF0C204C),
          withdraw),
      _Tile('Transfer to Coins', CupertinoIcons.arrow_right_arrow_left,
          const Color(0xFF0991B2), () => buyCoins('Transfer to Coins')),
      _Tile('Transfer to Cash', CupertinoIcons.arrow_up_arrow_down,
          const Color(0xFF17A34B), () => comingSoon('Transfer to Cash')),
      _Tile('Converter', CupertinoIcons.repeat, const Color(0xFFF02A3B),
          () => context.push('/wallet/screen/W24')),
      _Tile('History', Icons.watch_later, const Color(0xFFB4540A), history),
    ];

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Scaffold(
        backgroundColor: vh.bgBase,
        bottomNavigationBar: VhBottomNav(
          currentIndex: 3,
          onTap: openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 16),
            children: [
              _Header(unread: ref.watch(unreadNotificationsProvider)),
              const SizedBox(height: 5),
              Text(
                'My Wallet',
                style: _inter(vh.textPrimary, 19.8, FontWeight.w700),
              ),
              Text(
                'Manage your balance, make transactions and earn more.',
                style: _inter(vh.textSecondary, 8.9, FontWeight.w400),
              ),
              const SizedBox(height: 9),
              _BalanceCard(
                wallet: wallet,
                onToggle: controller.toggleBalanceVisibility,
                onCoins: () => context.push('/wallet/screen/W16'),
                onCurrencies: () => context.push('/wallet/screen/W24'),
                onWithdraw: withdraw,
              ),
              const SizedBox(height: 12),
              for (var row = 0; row < actions.length; row += 4) ...[
                if (row > 0) const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = row; i < row + 4; i++) ...[
                      if (i > row) const SizedBox(width: 10),
                      Expanded(child: actions[i]),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _SectionTitle(
                title: 'Wallet Breakdown',
                action: 'See Details',
                onAction: () => _openWalletMenu(context),
              ),
              const SizedBox(height: 6),
              _Breakdown(
                items: [
                  (_hide(visible, _naira(wallet.cash)), 'Available Cash', _green),
                  (_hide(visible, _coins(wallet.coins)), 'Coin Balance', _amber),
                  (_hide(visible, _naira(_pending)), 'Pending', _amber),
                  (
                    _hide(visible, _naira(wallet.cash)),
                    'Withdrawable',
                    vh.brandBlue,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Promo(onJoin: () => context.go(Routes.contests)),
              const SizedBox(height: 10),
              _SectionTitle(
                title: 'Recent Transactions',
                action: 'See All',
                onAction: history,
              ),
              const SizedBox(height: 2),
              if (wallet.transactions.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Your wallet activity appears here.',
                    textAlign: TextAlign.center,
                    style: _inter(vh.textSecondary, 11, FontWeight.w500),
                  ),
                ),
              for (final t in wallet.transactions.take(3))
                _TransactionRow(
                  transaction: t,
                  onTap: () => context.push('/wallet/screen/W57'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _hide(bool visible, String text) => visible ? text : '••••••';

// ------------------------------------------------------------------- Header

class _Header extends StatelessWidget {
  const _Header({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              'assets/images/vocalhive-logo-official.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vocalhive',
                    style: _inter(vh.brandBlue, 19.6, FontWeight.w700),
                  ),
                  Text(
                    '...unmute the future',
                    style: _inter(vh.textSecondary, 8.4, FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push(Routes.search),
            constraints: const BoxConstraints.tightFor(width: 34, height: 40),
            padding: EdgeInsets.zero,
            icon: Icon(Icons.search_rounded, size: 25, color: vh.textPrimary),
          ),
          Semantics(
            button: true,
            label: 'Notifications, $unread unread',
            excludeSemantics: true,
            onTap: () => context.push(Routes.notifications),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push(Routes.notifications),
              child: SizedBox(
                width: 38,
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.notifications, size: 25, color: vh.textPrimary),
                    if (unread > 0)
                      Positioned(
                        top: 3,
                        right: 2,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 14),
                          height: 14,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: vh.liveRed,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            unread > 9 ? '9+' : '$unread',
                            textScaler: TextScaler.noScaling,
                            style: _inter(_white, 7.8, FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: 'My profile',
            child: GestureDetector(
              onTap: () => context.push(Routes.profile),
              child: Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: _amber,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/profile-ada.jpg',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => Image.asset(
                      HomeSeed.userAvatar,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          ColoredBox(color: vh.bgSurfaceBlue),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Balance card

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.wallet,
    required this.onToggle,
    required this.onCoins,
    required this.onCurrencies,
    required this.onWithdraw,
  });

  final WalletState wallet;
  final VoidCallback onToggle;
  final VoidCallback onCoins;
  final VoidCallback onCurrencies;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final visible = wallet.balanceVisible;
    final soft = _white.withValues(alpha: 0.85);
    final dollars = _decimals(wallet.cash / _nairaPerDollar);

    return Container(
      height: 148,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment(-0.45, 1),
          end: Alignment(0.45, -1),
          colors: [Color(0xFF1F6FFF), Color(0xFF0A3BD0)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(right: 30, top: 6, child: _CoinArt()),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 9, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  label: visible ? 'Hide balance' : 'Show balance',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onToggle,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Available Balance',
                            style: _inter(soft, 9, FontWeight.w400),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            visible ? Icons.visibility : Icons.visibility_off,
                            size: 14,
                            color: _white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Keeps clear of the coins on the right.
                Padding(
                  padding: const EdgeInsets.only(right: 74),
                  child: SizedBox(
                    height: 35,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        visible ? _naira(wallet.cash) : '₦••••••',
                        style: _inter(_white, 28.3, FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  visible ? '≈ \$$dollars USD' : '≈ \$•••• USD',
                  style: _inter(soft, 8.8, FontWeight.w400),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    _Chip(
                      width: 116,
                      label: _hide(visible, _coins(wallet.coins)),
                      dot: true,
                      onTap: onCoins,
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      width: 100,
                      label: '$_currencies Currencies',
                      onTap: onCurrencies,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
          Positioned(
            right: 14,
            top: 68,
            child: _PillButton(
              label: 'Withdraw',
              width: 70,
              height: 26,
              textSize: 8.5,
              colors: const [_yellow, _yellow],
              onTap: onWithdraw,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoinArt extends StatelessWidget {
  const _CoinArt();

  @override
  Widget build(BuildContext context) {
    Widget coin(double size, double border) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _amber,
            shape: BoxShape.circle,
            border: Border.all(color: _yellow, width: border),
          ),
        );
    return SizedBox(
      width: 48,
      height: 42,
      child: Stack(
        children: [
          coin(38, 7),
          Positioned(left: 30, top: 24, child: coin(18, 4)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.width,
    required this.label,
    required this.onTap,
    this.dot = false,
  });

  final double width;
  final String label;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: width,
            height: 26,
            padding: EdgeInsets.only(left: dot ? 8 : 10, right: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF34469F),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                if (dot) ...[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: _yellow,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(_white, 8.5, FontWeight.w600),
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

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.width,
    required this.height,
    required this.textSize,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final double width;
  final double height;
  final double textSize;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height / 2),
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: colors,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(height / 2),
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: _inter(_brown, textSize, FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Quick actions

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.icon, this.color, this.onTap);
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
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 64,
            padding: const EdgeInsets.fromLTRB(8, 12, 6, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 2),
                  child: Icon(icon, size: 20, color: _white),
                ),
                const SizedBox(height: 9),
                SizedBox(
                  height: 11,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      style: _inter(_white, 7.5, FontWeight.w600),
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
  const _SectionTitle({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: _inter(vh.textPrimary, 13, FontWeight.w700),
          ),
        ),
        InkWell(
          onTap: onAction,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 5, 0, 5),
            child: Text(
              action,
              style: _inter(vh.brandBlue, 8.5, FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.items});
  final List<(String, String, Color)> items;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: vh.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Container(width: 1, height: 56, color: vh.border),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        items[i].$1,
                        style: _inter(items[i].$3, 10.1, FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        items[i].$2,
                        style: _inter(vh.textSecondary, 6.9, FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Promo extends StatelessWidget {
  const _Promo({required this.onJoin});
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment(-0.3, 1),
          end: Alignment(0.3, -1),
          colors: [Color(0xFF1558E8), Color(0xFF0B1F4B)],
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, size: 32, color: _yellow),
          const SizedBox(width: 14),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Earn More with Vocalhive!',
                    style: _inter(_white, 12, FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create. Perform. Get Rewarded.',
                    style: _inter(
                      _white.withValues(alpha: 0.85),
                      8,
                      FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _PillButton(
            label: 'Join Contests',
            width: 90,
            height: 28,
            textSize: 8.1,
            colors: const [Color(0xFFFF9F1C), Color(0xFFFFC84A)],
            onTap: onJoin,
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction, required this.onTap});
  final WalletTransaction transaction;
  final VoidCallback onTap;

  (IconData, Color) get _look {
    final title = transaction.title.toLowerCase();
    if (title.contains('gift')) return (CupertinoIcons.gift_fill, _green);
    if (title.contains('contest')) return (Icons.emoji_events, _purple);
    if (title.contains('coins')) return (Icons.payments, _amber);
    return transaction.isCredit
        ? (Icons.south_west_rounded, _green)
        : (Icons.north_east_rounded, _amber);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final (icon, color) = _look;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 2, 16, 2),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(vh.textPrimary, 9, FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    transaction.time,
                    style: _inter(vh.textSecondary, 7.5, FontWeight.w400),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _signed(transaction),
                  style: _inter(
                    _amountColor(context, transaction),
                    9.1,
                    FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  transaction.isCredit ? 'Completed' : 'Successful',
                  style: _inter(
                    transaction.isCredit ? _green : vh.brandBlue,
                    7.1,
                    FontWeight.w600,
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

// ------------------------------------------------------------------- Sheets

Future<void> _openSheet(
  BuildContext context,
  Widget sheet,
  String success,
) async {
  final done = await showVhSheet<bool>(
    context: context,
    builder: (_) => sheet,
  );
  if (done == true && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(success)));
  }
}

/// Wallet pages that have no place of their own on the dashboard.
void _openWalletMenu(BuildContext context) {
  const items = <(String, String, IconData, String)>[
    ('Bill payments', 'Airtime, data, power, TV and more',
        Icons.receipt_long_outlined, Routes.bills),
    ('V-Coin wallet', 'Buy coins and view coin history', Icons.toll_outlined,
        '/wallet/screen/W16'),
    ('Transaction history', 'All your wallet activity', Icons.history,
        Routes.walletHistory),
    ('Wallet PIN', 'Create or change your PIN', Icons.pin_outlined,
        Routes.pin),
    ('KYC verification', 'Raise your wallet limits',
        Icons.verified_user_outlined, Routes.kyc),
  ];
  showVhSheet<void>(
    context: context,
    builder: (sheet) => VhSheet(
      title: 'Wallet menu',
      child: Column(
        children: [
          for (final (title, subtitle, icon, route) in items)
            VhListTile(
              title: title,
              subtitle: subtitle,
              icon: icon,
              onTap: () {
                Navigator.of(sheet).pop();
                context.push(route);
              },
            ),
        ],
      ),
    ),
  );
}

/// Asks for an amount and, when sending, a recipient. Closes with `true`
/// once [onSubmit] accepts the values.
class _MoneySheet extends StatefulWidget {
  const _MoneySheet({
    required this.title,
    required this.subtitle,
    required this.error,
    required this.onSubmit,
    this.amountLabel = 'Amount (₦)',
    this.hint = '0.00',
    this.askRecipient = false,
  });

  final String title;
  final String subtitle;
  final String error;
  final bool Function(num amount, String recipient) onSubmit;
  final String amountLabel;
  final String hint;
  final bool askRecipient;

  @override
  State<_MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends State<_MoneySheet> {
  final _amount = TextEditingController();
  final _recipient = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _recipient.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = num.tryParse(_amount.text.replaceAll(',', '').trim());
    final ok = amount != null &&
        amount.isFinite &&
        widget.onSubmit(amount, _recipient.text);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = widget.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final error = _error;
    return Padding(
      // Keeps the fields above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: VhSheet(
        title: widget.title,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.subtitle,
              style: VhTypography.caption(vh.textSecondary),
            ),
            const SizedBox(height: 12),
            if (widget.askRecipient) ...[
              VhTextField(
                controller: _recipient,
                label: 'Recipient',
                hint: 'DJ King Zino',
              ),
              const SizedBox(height: 12),
            ],
            VhTextField(
              controller: _amount,
              label: widget.amountLabel,
              hint: widget.hint,
              keyboardType: TextInputType.number,
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              VhBanner(message: error),
            ],
            const SizedBox(height: 16),
            VhPrimaryButton(label: widget.title, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

/// W56 · Payment Transaction History (frame 230:29011).
class WalletHistoryScreen extends ConsumerWidget {
  const WalletHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final tx = ref.watch(walletControllerProvider).transactions;
    return Scaffold(
      appBar: const VhTopBar(title: 'Transaction History', subtitle: 'W56 · Payment Transaction History'),
      body: tx.isEmpty
          ? const VhEmptyState(
              title: 'No transactions yet',
              message: 'Your wallet activity appears here.',
              icon: Icons.receipt_long_outlined,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: tx.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final t = tx[i];
                return VhCard(
                  radius: 14,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push('/wallet/screen/W57'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                            Text('${t.subtitle} · ${t.time}', style: VhTypography.caption(vh.textSecondary)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _signed(t),
                            style: VhTypography.label(_amountColor(context, t))
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(t.category, style: VhTypography.caption(vh.textMuted).copyWith(fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}