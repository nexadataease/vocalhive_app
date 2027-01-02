// 26b · Currency Conversion – Success — Figma frame 49:6604
// (screen 390 x 844). The receipt comes from currencyConversionResultProvider;
// the new balances come from the wallet.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../data/wallet_seed.dart';
import '../coin_wallet/coin_wallet_chrome.dart';
import '../providers/wallet_controller.dart';

const _white = Colors.white;
const _green = Color(0xFF16A34A);
const _mint = Color(0xFFE7F7EE);
const _linkBlue = Color(0xFF1558E8);

class CurrencyConvertSuccessScreen extends ConsumerWidget {
  const CurrencyConvertSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final result = ref.watch(currencyConversionResultProvider);
    final wallet = ref.watch(walletControllerProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void walletDashboard() => context.go(Routes.wallet);

    void multiCurrencyWallet() => context.push(Routes.multiCurrencyWallet);

    void shareReceipt() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Receipt sharing is coming soon.')),
        );
    }

    if (result == null) {
      // No conversion in this session: go back to the wallet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.wallet);
      });
      return Scaffold(
        backgroundColor: vh.bgBase,
        body: const SizedBox.expand(),
      );
    }

    final ngn = WalletSeed.currencies.first;
    final other = result.to.code == 'NGN' ? result.from : result.to;
    final otherLeft = other.code == 'NGN'
        ? wallet.cash
        : (wallet.currencyBalances[other.code] ?? 0);
    final balances = 'NGN ${coinMoney(ngn, wallet.cash)}  \u00b7  '
        '${other.code} ${coinMoney(other, otherLeft)}';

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
          child: SizedBox.expand(
            child: Stack(
              children: [
                // Header of the screen behind, dimmed under the backdrop.
                Positioned(
                  top: 7,
                  left: 16,
                  right: 16,
                  child: IgnorePointer(
                    child: ExcludeSemantics(child: CoinHeader(unread: unread)),
                  ),
                ),
                const Positioned.fill(
                  child: ColoredBox(color: Color.fromRGBO(11, 31, 75, 0.82)),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final height = constraints.maxHeight < 514
                        ? constraints.maxHeight
                        : 514.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _SuccessSheet(
                          result: result,
                          balances: balances,
                          onDone: walletDashboard,
                          onViewWallet: multiCurrencyWallet,
                          onShare: shareReceipt,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessSheet extends StatelessWidget {
  const _SuccessSheet({
    required this.result,
    required this.balances,
    required this.onDone,
    required this.onViewWallet,
    required this.onShare,
  });

  final CurrencyConversionResult result;
  final String balances;
  final VoidCallback onDone;
  final VoidCallback onViewWallet;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? const Color(0xFF4ADE80) : _green;
    final mint = dark ? green.withValues(alpha: 0.16) : _mint;
    final link = dark ? vh.brandElectric : _linkBlue;

    return Material(
      color: vh.bgBase,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 26),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: mint, shape: BoxShape.circle),
                  child: Icon(Icons.check_rounded, size: 28, color: green),
                ),
              ),
              const SizedBox(height: 14),
              _centered(
                'Conversion Complete!',
                coinInter(vh.textPrimary, 16, FontWeight.w700),
              ),
              const SizedBox(height: 5),
              _centered(
                '${coinMoney(result.from, result.amount)} converted to '
                '${coinMoney(result.to, result.converted)}.',
                coinInter(vh.textSecondary, 8.5, FontWeight.w400),
              ),
              const SizedBox(height: 13),
              _ReceiptCard(result: result),
              const SizedBox(height: 12),
              Container(
                height: 34,
                width: double.infinity,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: mint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    balances,
                    style: coinInter(green, 8.5, FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                button: true,
                label: 'Done',
                child: Material(
                  color: vh.brandBlue,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onDone,
                    child: SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Done',
                            style: coinInter(_white, 10.5, FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _LinkButton(
                label: 'View Multi-Currency Wallet',
                color: link,
                onTap: onViewWallet,
              ),
              const SizedBox(height: 5),
              _LinkButton(
                label: 'Share Receipt',
                color: vh.textSecondary,
                onTap: onShare,
              ),
              const SizedBox(height: 47),
            ],
          ),
        ),
      ),
    );
  }

  Widget _centered(String text, TextStyle style) {
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: style),
      ),
    );
  }
}

// -------------------------------------------------------------- Receipt card

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.result});

  final CurrencyConversionResult result;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? const Color(0xFF4ADE80) : _green;
    final label = coinInter(vh.textSecondary, 8, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    return Container(
      height: 138,
      // The 1 px border adds 1 px inside; trim the padding to keep Figma rows.
      padding: const EdgeInsets.only(left: 15, right: 13),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 11),
          _ReceiptRow(
            label: 'Converted From',
            value: '${coinMoney(result.from, result.amount)} '
                '(${result.from.code})',
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Converted To',
            value: '${coinMoney(result.to, result.converted)} '
                '(${result.to.code})',
            labelStyle: label,
            valueStyle: coinInter(green, 10.5, FontWeight.w700),
          ),
          _ReceiptRow(
            label: 'Exchange Rate',
            value: '1 ${result.from.code} = ${coinCurrencyRate(result.rate)} '
                '${result.to.code}',
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Fee',
            value: coinMoney(result.from, result.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Reference',
            value: result.reference,
            labelStyle: label,
            valueStyle: value,
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 25,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(label, style: labelStyle),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 192,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(value, style: valueStyle),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- Links

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: coinInter(color, 9, FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
