// 28 · Currency Wallet Details – NGN — Figma frame 49:6911 (screen 390 x 844).
// Balance and transactions come from walletControllerProvider. Pending is
// demo data, like on 19 · Main Wallet Dashboard.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../data/wallet_seed.dart';
import '../../domain/wallet_models.dart';
import '../coin_wallet/coin_wallet_chrome.dart';
import '../providers/wallet_controller.dart';

const _white = Colors.white;
const _linkBlue = Color(0xFF1558E8);
const _bannerStart = Color(0xFF0A3BD0);
const _bannerEnd = Color(0xFF1F6FFF);
const _bannerLabel = Color(0xFFCFE0FF);
const _bannerGold = Color(0xFFFFD76A);
const _green = Color(0xFF16A34A);
const _greenBg = Color(0xFFE7F7EE);
const _red = Color(0xFFB4232F);
const _redBg = Color(0xFFFFE9EC);
const _purple = Color(0xFF6D28D9);
const _purpleBg = Color(0xFFF3ECFF);
const _amber = Color(0xFFB45309);
const _amberBg = Color(0xFFFFF4E0);
const _softBlue = Color(0xFFE7EFFF);

class NgnWalletDetailsScreen extends ConsumerWidget {
  const NgnWalletDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wallet = ref.watch(walletControllerProvider);
    final controller = ref.read(walletControllerProvider.notifier);
    final unread = ref.watch(unreadNotificationsProvider);
    final visible = wallet.balanceVisible;
    final ngn = WalletSeed.currencies.first;
    final link = dark ? vh.brandElectric : _linkBlue;
    final green = dark ? const Color(0xFF4ADE80) : _green;

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void back() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.multiCurrencyWallet);
      }
    }

    void comingSoon(String feature) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));

    final actions = [
      _Action('Add', Icons.add, _softBlue, link, () => context.push(Routes.addMoney)),
      _Action(
        'Send',
        Icons.send_rounded,
        dark ? _green.withValues(alpha: 0.16) : _greenBg,
        green,
        () => context.push(Routes.sendMoney),
      ),
      _Action(
        'Withdraw',
        Icons.arrow_upward_rounded,
        dark ? vh.liveRed.withValues(alpha: 0.16) : _redBg,
        dark ? vh.liveRed : _red,
        () => context.push(Routes.withdrawMoney),
      ),
      _Action(
        'Convert',
        Icons.swap_horiz_rounded,
        dark ? _purple.withValues(alpha: 0.22) : _purpleBg,
        dark ? const Color(0xFFB794F6) : _purple,
        () => context.push(Routes.currencyConverter),
      ),
      _Action(
        'Receive',
        Icons.arrow_downward_rounded,
        dark ? _bannerGold.withValues(alpha: 0.16) : _amberBg,
        dark ? _bannerGold : _amber,
        () => comingSoon('Receive'),
      ),
    ];

    final rows = wallet.transactions.take(4).toList();

    String hide(String text) => visible ? text : '${ngn.symbol}••••••';
    final balance = hide(coinMoney(ngn, wallet.cash));
    final pendingText = hide(coinMoney(ngn, WalletSeed.pendingCash));
    final withdrawable = hide(coinMoney(ngn, wallet.cash));

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Scaffold(
        backgroundColor: vh.bgBase,
        bottomNavigationBar: CoinBottomNav(
          currentIndex: 3,
          onTap: openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 36),
            children: [
              CoinHeader(unread: unread),
              const SizedBox(height: 5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    container: true,
                    button: true,
                    excludeSemantics: true,
                    label: 'Back',
                    onTap: back,
                    child: Material(
                      color: vh.bgSurface,
                      borderRadius: BorderRadius.circular(10),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: back,
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 14,
                            color: vh.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'NGN Wallet',
                            style: coinInter(
                              vh.textPrimary,
                              18,
                              FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Nigerian Naira · Cash Wallet',
                            style: coinInter(
                              vh.textSecondary,
                              8,
                              FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _BalanceBanner(
                balance: balance,
                pending: pendingText,
                withdrawable: withdrawable,
                visible: visible,
                onToggle: controller.toggleBalanceVisibility,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 7),
                    Expanded(child: _ActionTile(action: actions[i])),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Recent Transactions',
                      style: coinInter(vh.textPrimary, 12, FontWeight.w700),
                    ),
                  ),
                  Semantics(
                    container: true,
                    button: true,
                    excludeSemantics: true,
                    label: 'See all transactions',
                    onTap: () => context.push(Routes.walletHistory),
                    child: InkWell(
                      onTap: () => context.push(Routes.walletHistory),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Text(
                          'See All',
                          style: coinInter(link, 9, FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              _TransactionsCard(
                rows: rows,
                dark: dark,
                ngn: ngn,
                green: green,
              ),
              const SizedBox(height: 12),
              const _DetailsCard(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _BottomButton(
                      label: 'Add Money',
                      background: vh.brandBlue,
                      foreground: _white,
                      onTap: () => context.push(Routes.addMoney),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BottomButton(
                      label: 'Withdraw',
                      semanticsLabel: 'Withdraw money',
                      background: dark ? vh.bgSurfaceBlue : _softBlue,
                      foreground: link,
                      onTap: () => context.push(Routes.withdrawMoney),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Balance banner

class _BalanceBanner extends StatelessWidget {
  const _BalanceBanner({
    required this.balance,
    required this.pending,
    required this.withdrawable,
    required this.visible,
    required this.onToggle,
  });

  final String balance;
  final String pending;
  final String withdrawable;
  final bool visible;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_bannerStart, _bannerEnd],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 16,
            top: 14,
            child: Text(
              'Available Balance',
              style: coinInter(_bannerLabel, 8.5, FontWeight.w500),
            ),
          ),
          Positioned(
            left: 16,
            top: 28,
            right: 154,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                balance,
                style: coinInter(_white, 26, FontWeight.w700),
              ),
            ),
          ),
          // 32 px tap area around the 16 px eye icon.
          Positioned(
            left: 190,
            top: 28,
            child: Semantics(
              container: true,
              button: true,
              excludeSemantics: true,
              label: visible ? 'Hide balance' : 'Show balance',
              onTap: onToggle,
              child: InkWell(
                onTap: onToggle,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    visible ? Icons.visibility : Icons.visibility_off,
                    size: 16,
                    color: _bannerLabel,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 66,
            child: Text(
              'Pending',
              style: coinInter(_bannerLabel, 7.5, FontWeight.w400),
            ),
          ),
          Positioned(
            left: 48,
            top: 64,
            child: Text(
              pending,
              style: coinInter(_bannerGold, 9, FontWeight.w700),
            ),
          ),
          Positioned(
            left: 134,
            top: 66,
            child: Text(
              'Withdrawable',
              style: coinInter(_bannerLabel, 7.5, FontWeight.w400),
            ),
          ),
          Positioned(
            left: 188,
            top: 64,
            right: 8,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                withdrawable,
                style: coinInter(_white, 9, FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Actions

class _Action {
  const _Action(this.label, this.icon, this.background, this.color, this.onTap);

  final String label;
  final IconData icon;
  final Color background;
  final Color color;
  final VoidCallback onTap;
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.action});

  final _Action action;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: action.label,
      onTap: action.onTap,
      child: Material(
        color: action.background,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: action.onTap,
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Icon(action.icon, size: 18, color: action.color),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        action.label,
                        style: coinInter(
                          action.color,
                          7.5,
                          FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Transactions

class _TransactionsCard extends StatelessWidget {
  const _TransactionsCard({
    required this.rows,
    required this.dark,
    required this.ngn,
    required this.green,
  });

  final List<WalletTransaction> rows;
  final bool dark;
  final CurrencyInfo ngn;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    // 10 top pad + 46 per row + 2 bottom pad keeps four rows at 196 (Figma).
    final height = rows.isEmpty ? 196.0 : 12 + rows.length * 46.0;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: rows.isEmpty
          ? Center(
              child: Text(
                'Your transactions appear here.',
                style: coinInter(vh.textSecondary, 9, FontWeight.w500),
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Column(
                children: [
                  for (final t in rows)
                    _TransactionRow(
                      transaction: t,
                      ngn: ngn,
                      dark: dark,
                      green: green,
                    ),
                ],
              ),
            ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.ngn,
    required this.dark,
    required this.green,
  });

  final WalletTransaction transaction;
  final CurrencyInfo ngn;
  final bool dark;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final t = transaction;
    final isConvert = t.category == 'Convert' || t.category == 'V-Coin';
    final IconData icon;
    final Color bg;
    final Color fg;
    if (t.isCredit) {
      icon = Icons.arrow_downward_rounded;
      bg = dark ? _green.withValues(alpha: 0.16) : _greenBg;
      fg = green;
    } else if (isConvert) {
      icon = Icons.swap_horiz_rounded;
      bg = dark ? _purple.withValues(alpha: 0.22) : _purpleBg;
      fg = dark ? const Color(0xFFB794F6) : _purple;
    } else {
      icon = Icons.arrow_upward_rounded;
      bg = dark ? vh.liveRed.withValues(alpha: 0.16) : _redBg;
      fg = dark ? vh.liveRed : _red;
    }
    final amount = '${t.isCredit ? '+' : '-'}${coinMoney(ngn, t.amount)}';
    return SizedBox(
      height: 46,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: fg),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    t.title,
                    style: coinInter(vh.textPrimary, 9, FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${t.subtitle} · ${t.time}',
                    style: coinInter(
                      vh.textSecondary,
                      7.5,
                      FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                amount,
                style: coinInter(
                  t.isCredit ? green : vh.textPrimary,
                  9.5,
                  FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Completed',
                style: coinInter(green, 7.5, FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------- Currency details

class _DetailsCard extends StatelessWidget {
  const _DetailsCard();

  static const _rows = <(String, String)>[
    ('Currency', 'Nigerian Naira (NGN)'),
    ('Funding', 'Bank Transfer · Card · USSD'),
    ('Withdrawal', 'Bank accounts only'),
    ('Conversion', 'NGN ↔ USD · GBP · EUR'),
  ];

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8, FontWeight.w600);
    return Container(
      height: 116,
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 13, right: 13, top: 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 12,
              child: Text(
                'Currency Details',
                style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
              ),
            ),
            const SizedBox(height: 10),
            for (final row in _rows)
              SizedBox(
                height: 20,
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(row.$1, style: label),
                      ),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(row.$2, style: value),
                      ),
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

// ------------------------------------------------------------------ Buttons

class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.semanticsLabel,
  });

  final String label;
  final String? semanticsLabel;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: semanticsLabel ?? label,
      onTap: onTap,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 44,
            width: double.infinity,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: coinInter(foreground, 10, FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
