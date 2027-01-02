// 21a · Buy Coins – Coin Packages — Figma frame 49:4802 (screen 49:4806, 390 x 844).
// Selected package and payment method come from coinPurchaseProvider.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../data/wallet_seed.dart';
import '../../domain/wallet_models.dart';
import '../providers/wallet_controller.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _yellow = Color(0xFFFFD76B);
const _lightBlue = Color(0xFFCFE0FF);
const _bannerGradient = [Color(0xFF0A3BD0), Color(0xFF1F6FFF)];
const _secureGradient = [Color(0xFF0B1F4B), Color(0xFF1558E8)];
const _ctaGradient = [Color(0xFFF5A623), Color(0xFFFF7A00)];

Color _payDot(CoinPaymentMethod method, bool dark) {
  switch (method) {
    case CoinPaymentMethod.visa:
      return const Color(0xFF1558E8);
    case CoinPaymentMethod.mastercard:
      return const Color(0xFFEB001B);
    case CoinPaymentMethod.verve:
      return const Color(0xFF16A34A);
    case CoinPaymentMethod.bankTransfer:
      return dark ? const Color(0xFF6FA0FF) : const Color(0xFF0B1F4B);
    case CoinPaymentMethod.ussd:
      return const Color(0xFF6D28D9);
    case CoinPaymentMethod.mobileMoney:
      return _amber;
    case CoinPaymentMethod.applePay:
      return dark ? _white : const Color(0xFF111827);
    case CoinPaymentMethod.googlePay:
      return const Color(0xFF4285F4);
  }
}

class BuyCoinsScreen extends ConsumerWidget {
  const BuyCoinsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(coinWalletProvider);
    final purchase = ref.watch(coinPurchaseProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final controller = ref.read(coinPurchaseProvider.notifier);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void pay() {
      final coins = purchase.package.totalCoins;
      if (!controller.confirmPurchase()) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${coinCoins(coins)} added to your wallet.')),
        );
      if (context.canPop()) context.pop();
    }

    final bonus = purchase.package.bonusPercent;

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
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 34),
            children: [
              CoinHeader(unread: unread),
              const SizedBox(height: 5),
              Text(
                'Buy Coins',
                style: coinInter(vh.textPrimary, 20, FontWeight.w700),
              ),
              Text(
                'Top up your coin balance instantly.',
                style: coinInter(vh.textSecondary, 9, FontWeight.w400),
              ),
              const SizedBox(height: 9),
              const _Banner(),
              const SizedBox(height: 10),
              _BalanceStrip(wallet: wallet, bonusPercent: bonus),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      'Coin Packages',
                      style: coinInter(vh.textPrimary, 13, FontWeight.w700),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'Bonus +$bonus% today',
                      style: coinInter(_amber, 8, FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < WalletSeed.coinPackages.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _PackageCard(
                        package: WalletSeed.coinPackages[i],
                        selected:
                            purchase.package == WalletSeed.coinPackages[i],
                        onTap: () => controller
                            .selectPackage(WalletSeed.coinPackages[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              const _SecureBar(),
              const SizedBox(height: 12),
              Text(
                'Select Payment Method',
                style: coinInter(vh.textPrimary, 11, FontWeight.w700),
              ),
              const SizedBox(height: 7),
              for (var row = 0;
                  row < CoinPaymentMethod.values.length;
                  row += 4) ...[
                if (row > 0) const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = row; i < row + 4; i++) ...[
                      if (i > row) const SizedBox(width: 10),
                      Expanded(
                        child: _PayTile(
                          method: CoinPaymentMethod.values[i],
                          selected:
                              purchase.method == CoinPaymentMethod.values[i],
                          onTap: () => controller
                              .selectMethod(CoinPaymentMethod.values[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 10),
              const _InfoStrip(),
              const SizedBox(height: 12),
              _Cta(price: purchase.package.price, onTap: pay),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------- Banner

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: _bannerGradient),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 16,
            child: Text(
              'Buy Vocalhive Coins',
              style: coinInter(_white, 17, FontWeight.w700),
            ),
          ),
          Positioned(
            left: 14,
            top: 44,
            child: Text(
              'Power your creativity. Unlock more features!',
              style: coinInter(_lightBlue, 8.5, FontWeight.w400),
            ),
          ),
          const Positioned(
            right: 10,
            top: 18,
            child: CoinDisc(size: 46, inset: 7, label: 'VH', labelSize: 9),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- Balance strip

class _BalanceStrip extends StatelessWidget {
  const _BalanceStrip({required this.wallet, required this.bonusPercent});
  final CoinWalletState wallet;
  final int bonusPercent;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8, FontWeight.w400);
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const CoinDisc(size: 28, inset: 5),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('Your Current Balance', style: label),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    coinCoins(wallet.total),
                    style: coinInter(vh.textPrimary, 14, FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 32, color: vh.border),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('Special Bonus', style: label),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      '+$bonusPercent%',
                      style: coinInter(_amber, 13, FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'on all packages',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: coinInter(
                            vh.textSecondary, 7.5, FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Package card

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.selected,
    required this.onTap,
  });
  final CoinPackage package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final primary = dark ? vh.brandBlueDark : vh.brandBlue;
    final fill = selected
        ? Color.alphaBlend(
            _amber.withValues(alpha: dark ? 0.16 : 0.10), vh.bgBase)
        : vh.bgSurface;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${coinCoins(package.coins)} package, ${VhFormat.naira(package.price)}',
      child: SizedBox(
        height: 138,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Material(
                color: fill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: selected ? _amber : vh.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 9,
                        top: 11,
                        child: Text(
                          coinCoins(package.coins),
                          style:
                              coinInter(vh.textPrimary, 8.5, FontWeight.w700),
                        ),
                      ),
                      const Positioned(left: 22, top: 36, child: _CoinPile()),
                      Positioned(
                        left: 9,
                        top: 71,
                        child: Text(
                          VhFormat.naira(package.price),
                          style:
                              coinInter(vh.textPrimary, 10, FontWeight.w700),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        top: 104,
                        width: 66,
                        height: 24,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? primary
                                : primary.withValues(
                                    alpha: dark ? 0.22 : 0.10),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Buy Now',
                            style: coinInter(
                              selected
                                  ? _white
                                  : (dark ? vh.brandElectric : primary),
                              8,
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
            if (package.popular)
              Positioned(
                top: -8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 54,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _amber,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Popular',
                      style: coinInter(_white, 7, FontWeight.w700),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Three stacked coins, as in the Figma package cards.
class _CoinPile extends StatelessWidget {
  const _CoinPile();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 38,
      height: 26,
      child: Stack(
        children: [
          Positioned(
              left: 0,
              top: 14,
              child: _Oval(width: 38, height: 12, color: Color(0xFFE08E00))),
          Positioned(
              left: 2, top: 7, child: _Oval(width: 34, height: 12, color: _amber)),
          Positioned(
              left: 4, top: 0, child: _Oval(width: 30, height: 12, color: _yellow)),
        ],
      ),
    );
  }
}

class _Oval extends StatelessWidget {
  const _Oval({required this.width, required this.height, required this.color});
  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius:
            BorderRadius.all(Radius.elliptical(width / 2, height / 2)),
      ),
    );
  }
}

// -------------------------------------------------------------- Secure bar

class _SecureBar extends StatelessWidget {
  const _SecureBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(colors: _secureGradient),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_rounded, size: 20, color: _white),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure Payment Gateway',
                  style: coinInter(_white, 9.5, FontWeight.w700),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Your transactions are safe and secure with us.',
                    style: coinInter(_lightBlue, 7, FontWeight.w400),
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

// ------------------------------------------------------------ Payment tiles

class _PayTile extends StatelessWidget {
  const _PayTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });
  final CoinPaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final primary = dark ? vh.brandBlueDark : vh.brandBlue;
    final fill = selected
        ? Color.alphaBlend(
            primary.withValues(alpha: dark ? 0.22 : 0.10), vh.bgBase)
        : vh.bgBase;
    return Semantics(
      button: true,
      selected: selected,
      label: method.label,
      child: SizedBox(
        height: 46,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: selected ? primary : vh.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 2, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: _payDot(method, dark),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      method.label,
                      style:
                          coinInter(vh.textPrimary, 7.5, FontWeight.w600),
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

// ------------------------------------------------------------ Info strip

class _InfoStrip extends StatelessWidget {
  const _InfoStrip();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 24,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'Instant Top-Up  ·  100% Secure  ·  24/7 Support',
          style: coinInter(vh.textSecondary, 8, FontWeight.w600),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------- CTA

class _Cta extends StatelessWidget {
  const _Cta({required this.price, required this.onTap});
  final num price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = 'Proceed to Pay  ${VhFormat.naira(price)}';
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(colors: _ctaGradient),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Stack(
              children: [
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_rounded, size: 16, color: _white),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: coinInter(_white, 11, FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  right: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Icon(Icons.chevron_right_rounded,
                        size: 20, color: _white),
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
