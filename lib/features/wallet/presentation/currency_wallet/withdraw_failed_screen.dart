// 30d · Withdraw – Failed — Figma frame 49:7680 (screen 390 x 844).
// The declined payout comes from withdrawResultProvider. No money is debited.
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
const _failBg = Color(0xFFFFE9EC);
const _reasonText = Color(0xFFB4232F);
const _handle = Color(0xFFD5DCEC);
const _backBg = Color(0xFFF4F7FD);

class WithdrawFailedScreen extends ConsumerWidget {
  const WithdrawFailedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final result = ref.watch(withdrawResultProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    // "Try Again" and "Choose Another Account" both go back to 30 to edit.
    void withdrawMoney() => context.go(Routes.withdrawMoney);

    if (result == null || result.status != WithdrawStatus.failed) {
      // No declined payout in this session: go back to the wallet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.wallet);
      });
      return Scaffold(
        backgroundColor: vh.bgBase,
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
                        child: _FailedSheet(
                          result: result,
                          onTryAgain: withdrawMoney,
                          onOtherAccount: withdrawMoney,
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

class _FailedSheet extends StatelessWidget {
  const _FailedSheet({
    required this.result,
    required this.onTryAgain,
    required this.onOtherAccount,
  });

  final WithdrawResult result;
  final VoidCallback onTryAgain;
  final VoidCallback onOtherAccount;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ngn = WalletSeed.currencies.first;
    final red = vh.liveRed;
    final failBg = dark ? red.withValues(alpha: 0.16) : _failBg;
    final reasonText = dark ? const Color(0xFFFCA5A5) : _reasonText;
    final backBg = dark ? vh.bgSurface : _backBg;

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
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dark ? vh.border : _handle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration:
                      BoxDecoration(color: failBg, shape: BoxShape.circle),
                  child: Icon(Icons.close_rounded, size: 24, color: red),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 19,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Withdrawal Failed',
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
                    'We could not send ${coinMoney(ngn, result.net)} to your '
                    '${result.bank.bankName} account.',
                    style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Reason card.
              Container(
                height: 62,
                width: double.infinity,
                padding: const EdgeInsets.only(left: 16, right: 12, top: 12),
                decoration: BoxDecoration(
                  color: failBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Bank declined the payout',
                        style: coinInter(reasonText, 9.5, FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'No money left your wallet. Your balance is unchanged.',
                        style: coinInter(reasonText, 8, FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _DetailCard(result: result, red: red),
              const SizedBox(height: 16),
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: 'Try Again',
                onTap: onTryAgain,
                child: Material(
                  color: vh.brandBlue,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTryAgain,
                    child: SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Try Again',
                            style: coinInter(_white, 10.5, FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: 'Choose Another Account',
                onTap: onOtherAccount,
                child: Material(
                  color: backBg,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onOtherAccount,
                    child: SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Choose Another Account',
                            style: coinInter(
                              vh.textPrimary,
                              10,
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 44),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Detail card

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.result, required this.red});

  final WithdrawResult result;
  final Color red;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final ngn = WalletSeed.currencies.first;
    final label = coinInter(vh.textSecondary, 8.5, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 9.5, FontWeight.w600);
    return Container(
      height: 112,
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
          const SizedBox(height: 13),
          _DetailRow(
            label: 'Amount',
            value: coinMoney(ngn, result.amount),
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'Destination',
            value: '${result.bank.bankName} · ${result.bank.maskedNumber}',
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'Status',
            value: 'Failed',
            labelStyle: label,
            valueStyle: coinInter(red, 9.5, FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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
      height: 28,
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
