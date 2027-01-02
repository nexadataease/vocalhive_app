// 23b · Coins to Cash Success — Figma frame 49:5606 (screen 390 x 844).
// The receipt comes from coinConvertResultProvider; balances come from the wallet.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../providers/wallet_controller.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _green = Color(0xFF16A34A);
const _mint = Color(0xFFE7F7EE);
const _linkBlue = Color(0xFF1558E8);

class ConvertSuccessScreen extends ConsumerWidget {
  const ConvertSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final result = ref.watch(coinConvertResultProvider);
    final wallet = ref.watch(walletControllerProvider);
    final coins = ref.watch(coinWalletProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void done() => context.go(Routes.wallet);

    void viewCashWallet() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Cash Wallet is coming soon.')),
        );
    }

    if (result == null) {
      // No conversion in this session: go back to the coin wallet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.coinWallet);
      });
      return Scaffold(
        backgroundColor: vh.bgBase,
        bottomNavigationBar: CoinBottomNav(
          currentIndex: 3,
          onTap: openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: const SizedBox.expand(),
      );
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
                          ngnBalance: wallet.cash,
                          coinsLeft: coins.available,
                          onDone: done,
                          onViewCashWallet: viewCashWallet,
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
    required this.ngnBalance,
    required this.coinsLeft,
    required this.onDone,
    required this.onViewCashWallet,
  });

  final CoinConversionResult result;
  final num ngnBalance;
  final num coinsLeft;
  final VoidCallback onDone;
  final VoidCallback onViewCashWallet;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? const Color(0xFF4ADE80) : _green;
    final mint = dark ? green.withValues(alpha: 0.16) : _mint;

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
              const SizedBox(height: 30),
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
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Conversion Successful!',
                    style: coinInter(vh.textPrimary, 16, FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${coinCoins(result.coins)} converted to ${coinNaira(result.cash)}.',
                    style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              _ReceiptCard(result: result, green: green),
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
                    'NGN balance: ${coinNaira(ngnBalance)} · '
                    '${VhFormat.thousands(coinsLeft)} Coins left',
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
              const SizedBox(height: 2),
              Semantics(
                button: true,
                label: 'View Cash Wallet',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onViewCashWallet,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'View Cash Wallet',
                            style: coinInter(
                              dark ? vh.brandElectric : _linkBlue,
                              9,
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 54),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Receipt card

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.result, required this.green});

  final CoinConversionResult result;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8.5, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 9, FontWeight.w600);
    return Container(
      height: 148,
      padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          _ReceiptRow(
            label: 'Coins Deducted',
            value: coinCoins(result.coins),
            labelStyle: label,
            valueStyle: coinInter(_amber, 10.5, FontWeight.w700),
            height: 13,
          ),
          const SizedBox(height: 16),
          _ReceiptRow(
            label: 'Cash Credited',
            value: coinNaira(result.cash),
            labelStyle: label,
            valueStyle: coinInter(green, 10.5, FontWeight.w700),
            height: 13,
          ),
          const SizedBox(height: 16),
          _ReceiptRow(
            label: 'Rate · Fee',
            value: '₦${coinRate(result.rate)} · ${coinNaira(result.fee)}',
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 18),
          _ReceiptRow(
            label: 'Reference',
            value: result.reference,
            labelStyle: label,
            valueStyle: coinInter(vh.textPrimary, 9.5, FontWeight.w600),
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
    this.height = 11,
  });

  final String label;
  final String value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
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
            width: 162,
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
