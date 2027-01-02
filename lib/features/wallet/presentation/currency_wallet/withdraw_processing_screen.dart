// 30b · Withdraw – Processing — Figma frame 49:7520 (screen 390 x 844).
// A bottom sheet over the dimmed wallet. The receipt comes from
// withdrawResultProvider. No money is debited while the payout is processing.
// DEMO: after a short wait the payout settles. 30c · Withdraw – Successful
// (done) or 30d · Withdraw – Failed (declined) opens in this screen's place.
import 'dart:async';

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
const _linkBlue = Color(0xFF1558E8);
const _amber = Color(0xFFF5A623);
const _amberDark = Color(0xFFFBBF24);
const _amberBg = Color(0xFFFFF4E0);
const _amberText = Color(0xFF8A5A00);
const _amberTextDark = Color(0xFFFCD34D);
const _hourglass = Color(0xFFB45309);

class WithdrawProcessingScreen extends ConsumerStatefulWidget {
  const WithdrawProcessingScreen({super.key});

  @override
  ConsumerState<WithdrawProcessingScreen> createState() =>
      _WithdrawProcessingScreenState();
}

class _WithdrawProcessingScreenState
    extends ConsumerState<WithdrawProcessingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (ref.read(withdrawResultProvider)?.status == WithdrawStatus.processing) {
      _timer = Timer(WalletSeed.withdrawProcessDelay, _settle);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Finishes the payout. 30c or 30d opens from build() when the result is
  /// done and this screen is on top. If the user is on another screen (for
  /// example 31 · Wallet History), 30c or 30d opens when they come back.
  void _settle() {
    if (!mounted) return;
    ref.read(withdrawProvider.notifier).settle();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final result = ref.watch(withdrawResultProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    // Depend on the route so a return from a screen on top rebuilds 30b.
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void wallet() => context.go(Routes.wallet);

    void history() => context.push(Routes.walletHistory);

    if (result == null) {
      // No withdrawal started in this session: go back to the wallet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.wallet);
      });
      return Scaffold(
        backgroundColor: vh.bgBase,
        body: const SizedBox.expand(),
      );
    }

    if (result.status != WithdrawStatus.processing && isCurrent) {
      // The payout is settled: open 30c (done) or 30d (declined) in place of 30b.
      final target = result.status == WithdrawStatus.successful
          ? Routes.withdrawSuccess
          : Routes.withdrawFailed;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
        context.pushReplacement(target);
      });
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
                        child: _ProcessingSheet(
                          result: result,
                          onBack: wallet,
                          onHistory: history,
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


class _ProcessingSheet extends StatelessWidget {
  const _ProcessingSheet({
    required this.result,
    required this.onBack,
    required this.onHistory,
  });

  final WithdrawResult result;
  final VoidCallback onBack;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ngn = WalletSeed.currencies.first;
    final amber = dark ? _amberDark : _amber;
    final amberBg = dark ? _amber.withValues(alpha: 0.16) : _amberBg;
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
                  decoration: BoxDecoration(
                    color: amberBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.hourglass_full_rounded,
                    size: 28,
                    color: dark ? _amberDark : _hourglass,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 19,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Withdrawal Processing',
                    style: coinInter(vh.textPrimary, 16, FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 10,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${coinMoney(ngn, result.amount)} payout to '
                    '${result.bank.bankName} is being processed.',
                    style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ReceiptCard(result: result, amber: amber),
              const SizedBox(height: 12),
              // Note box.
              Container(
                height: 34,
                width: double.infinity,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: amberBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Most payouts arrive within 10 minutes.',
                    style: coinInter(
                      dark ? _amberTextDark : _amberText,
                      8.5,
                      FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: 'Back to Wallet',
                onTap: onBack,
                child: Material(
                  color: vh.brandBlue,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onBack,
                    child: SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Back to Wallet',
                            style: coinInter(_white, 10.5, FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: 'View Transaction',
                onTap: onHistory,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onHistory,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'View Transaction',
                              style: coinInter(link, 9, FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Receipt card

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.result, required this.amber});

  final WithdrawResult result;
  final Color amber;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final ngn = WalletSeed.currencies.first;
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
            label: 'Amount',
            value: coinMoney(ngn, result.amount),
            labelStyle: label,
            valueStyle: coinInter(vh.textPrimary, 10, FontWeight.w700),
          ),
          _ReceiptRow(
            label: 'Net Payout',
            value: coinMoney(ngn, result.net),
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Destination',
            value: '${result.bank.bankName} · ${result.bank.maskedNumber}',
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Status',
            value: 'Processing',
            labelStyle: label,
            valueStyle: coinInter(amber, 8.5, FontWeight.w700),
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
            width: 182,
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
