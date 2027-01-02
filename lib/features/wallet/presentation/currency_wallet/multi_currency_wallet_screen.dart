// 27 · Multi-Currency Wallet — Figma frame 49:6683 (screen 390 x 844).
// Balances come from walletControllerProvider; the total value is converted
// to the display currency with the demo USD rates in WalletSeed.currencies.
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
const _bannerStart = Color(0xFF0A3BD0);
const _bannerEnd = Color(0xFF1F6FFF);
const _bannerLabel = Color(0xFFCFE0FF);
const _bannerGold = Color(0xFFFFD76A);
const _pill = Color(0xFF3B4BB0);

/// One availability row in the Service Availability card.
class _Availability {
  const _Availability(this.code, this.services, this.available);
  final String code;
  final String services;
  final bool available;
}

const _availability = <_Availability>[
  _Availability('NGN', 'Funding · Withdrawal · Transfer · Convert', true),
  _Availability('USD', 'Funding · Transfer · Convert', true),
  _Availability('GBP', 'Transfer · Convert only', false),
  _Availability('EUR', 'Convert only', false),
];

class MultiCurrencyWalletScreen extends ConsumerStatefulWidget {
  const MultiCurrencyWalletScreen({super.key});

  @override
  ConsumerState<MultiCurrencyWalletScreen> createState() =>
      _MultiCurrencyWalletScreenState();
}

class _MultiCurrencyWalletScreenState
    extends ConsumerState<MultiCurrencyWalletScreen> {
  /// Currency used to show the total wallet value. Starts at USD.
  CurrencyInfo _display = WalletSeed.currencies[1];

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final link = dark ? vh.brandElectric : vh.brandBlue;
    final wallet = ref.watch(walletControllerProvider);
    final controller = ref.read(walletControllerProvider.notifier);
    final unread = ref.watch(unreadNotificationsProvider);
    final visible = wallet.balanceVisible;

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void comingSoon(String message) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    num balanceOf(CurrencyInfo c) => controller.currencyBalance(c.code);

    final totalUsd = controller.totalUsd;
    final total = totalUsd / _display.rateToUsd;
    final totalText =
        visible ? coinMoney(_display, total) : '${_display.symbol}••••••';
    final active = WalletSeed.currencies.where((c) => balanceOf(c) > 0).length;
    final activeLabel = active == 1 ? '1 Active Wallet' : '$active Active Wallets';

    Future<void> pickDisplay() async {
      final picked = await showModalBottomSheet<CurrencyInfo>(
        context: context,
        backgroundColor: vh.bgBase,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => _DisplayCurrencySheet(selected: _display),
      );
      if (picked != null && mounted) setState(() => _display = picked);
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
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 37),
            children: [
              CoinHeader(unread: unread),
              const SizedBox(height: 5),
              Text(
                'Multi-Currency Wallet',
                style: coinInter(vh.textPrimary, 20, FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'Hold, manage and convert multiple currencies.',
                style: coinInter(vh.textSecondary, 9, FontWeight.w400),
              ),
              const SizedBox(height: 10),
              _TotalBanner(
                totalText: totalText,
                displayCode: _display.code,
                activeLabel: activeLabel,
                visible: visible,
                onToggle: controller.toggleBalanceVisibility,
                onSwitch: pickDisplay,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your Currency Wallets',
                      style: coinInter(vh.textPrimary, 13, FontWeight.w700),
                    ),
                  ),
                  Semantics(
                    container: true,
                    button: true,
                    excludeSemantics: true,
                    label: 'Manage currency wallets',
                    onTap: () =>
                        comingSoon('Wallet management is coming soon.'),
                    child: InkWell(
                      onTap: () =>
                          comingSoon('Wallet management is coming soon.'),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Text(
                          'Manage',
                          style: coinInter(link, 9, FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (var row = 0; row < WalletSeed.currencies.length; row += 2) ...[
                if (row > 0) const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = row; i < row + 2; i++) ...[
                      if (i > row) const SizedBox(width: 12),
                      Expanded(
                        child: _CurrencyCard(
                          currency: WalletSeed.currencies[i],
                          balance: balanceOf(WalletSeed.currencies[i]),
                          visible: visible,
                          link: link,
                          onTap: WalletSeed.currencies[i].code == 'NGN'
                              ? () => context.push(Routes.ngnWallet)
                              : () => comingSoon(
                                  'Currency wallet details are coming soon.'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 18),
              Semantics(
                button: true,
                excludeSemantics: true,
                label: 'Add Currency Wallet',
                onTap: () => context.push(Routes.addCurrency),
                child: Material(
                  color: vh.bgSurfaceBlue,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(Routes.addCurrency),
                    child: SizedBox(
                      height: 44,
                      width: double.infinity,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, size: 16, color: link),
                              const SizedBox(width: 8),
                              Text(
                                'Add Currency Wallet',
                                style: coinInter(link, 10, FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _AvailabilityCard(available: vh.textPrimary,
                  unavailable: vh.textSecondary),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Supported services depend on the currency and '
                  'payment provider.',
                  style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Total banner

class _TotalBanner extends StatelessWidget {
  const _TotalBanner({
    required this.totalText,
    required this.displayCode,
    required this.activeLabel,
    required this.visible,
    required this.onToggle,
    required this.onSwitch,
  });

  final String totalText;
  final String displayCode;
  final String activeLabel;
  final bool visible;
  final VoidCallback onToggle;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 114,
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
              'Total Wallet Value',
              style: coinInter(_bannerLabel, 8.5, FontWeight.w500),
            ),
          ),
          Positioned(
            left: 16,
            top: 28,
            right: 70,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                totalText,
                style: coinInter(_white, 26, FontWeight.w700),
              ),
            ),
          ),
          Positioned(
            left: 190,
            top: 36,
            child: Semantics(
              button: true,
              label: visible ? 'Hide balance' : 'Show balance',
              child: InkWell(
                onTap: onToggle,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 16,
                  height: 16,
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
            right: 14,
            top: 14,
            child: Container(
              width: 104,
              height: 22,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: _pill,
                borderRadius: BorderRadius.circular(11),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  activeLabel,
                  style: coinInter(_white, 8, FontWeight.w600),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 70,
            child: Text(
              'Display currency: $displayCode',
              style: coinInter(_bannerLabel, 7.5, FontWeight.w400),
            ),
          ),
          Positioned(
            right: 14,
            top: 64,
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: 'Switch display currency',
              onTap: onSwitch,
              child: InkWell(
                onTap: onSwitch,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Text(
                    'Switch',
                    style: coinInter(_bannerGold, 8.5, FontWeight.w700),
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

// ------------------------------------------------------------- Currency card

class _CurrencyCard extends StatelessWidget {
  const _CurrencyCard({
    required this.currency,
    required this.balance,
    required this.visible,
    required this.link,
    required this.onTap,
  });

  final CurrencyInfo currency;
  final num balance;
  final bool visible;
  final Color link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final balanceText =
        visible ? coinMoney(currency, balance) : '${currency.symbol}••••••';
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${currency.name} wallet, $balanceText',
      onTap: onTap,
      child: Material(
        color: vh.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: vh.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 94,
            child: Stack(
              children: [
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color(currency.colorValue),
                      shape: BoxShape.circle,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        currency.code.substring(0, 2),
                        style: coinInter(_white, 8, FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 46,
                  top: 13,
                  right: 8,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      currency.name,
                      style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
                    ),
                  ),
                ),
                Positioned(
                  left: 46,
                  top: 27,
                  child: Text(
                    'Fiat Wallet',
                    style: coinInter(vh.textSecondary, 7, FontWeight.w400),
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 46,
                  right: 12,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      balanceText,
                      style: coinInter(vh.textPrimary, 15, FontWeight.w700),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Text(
                    'View Details',
                    style: coinInter(link, 8, FontWeight.w600),
                  ),
                ),
                Positioned(
                  right: 17,
                  bottom: 11,
                  child: Icon(
                    Icons.chevron_right,
                    size: 10,
                    color: link,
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

// ------------------------------------------------------- Service availability

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.available,
    required this.unavailable,
  });

  final Color available;
  final Color unavailable;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 152,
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
                'Service Availability',
                style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
              ),
            ),
            const SizedBox(height: 10),
            for (final row in _availability)
              SizedBox(
                height: 27,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 49,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          row.code,
                          style: coinInter(
                            row.available ? available : unavailable,
                            8.5,
                            FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          row.services,
                          style: coinInter(
                            row.available ? available : unavailable,
                            7.5,
                            FontWeight.w400,
                          ),
                        ),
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

// ---------------------------------------------------------- Display currency

class _DisplayCurrencySheet extends StatelessWidget {
  const _DisplayCurrencySheet({required this.selected});

  final CurrencyInfo selected;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final link = dark ? vh.brandElectric : vh.brandBlue;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: vh.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Display Currency',
              style: coinInter(vh.textPrimary, 13, FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'The total wallet value is shown in this currency.',
              style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
            ),
            const SizedBox(height: 10),
            for (final c in WalletSeed.currencies)
              Semantics(
                button: true,
                selected: c.code == selected.code,
                label: '${c.name} (${c.code})',
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(c),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Color(c.colorValue),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            c.code.substring(0, 2),
                            style: coinInter(_white, 8, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.code,
                                style: coinInter(
                                  vh.textPrimary,
                                  10,
                                  FontWeight.w600,
                                ),
                              ),
                              Text(
                                c.name,
                                style: coinInter(
                                  vh.textSecondary,
                                  8,
                                  FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (c.code == selected.code)
                          Icon(Icons.check_circle, size: 18, color: link),
                      ],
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
