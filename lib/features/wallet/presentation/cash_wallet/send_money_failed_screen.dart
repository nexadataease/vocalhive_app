// 25c · Send Money – Failed — Figma frame 49:6338 (screen 390 x 844).
// The failed transfer comes from cashSendFailureProvider. No money is debited.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../coin_wallet/coin_wallet_chrome.dart';
import '../providers/wallet_controller.dart';

const _white = Colors.white;
const _failBg = Color(0xFFFFE9EC);
const _reasonText = Color(0xFFB4232F);
const _navy = Color(0xFF0B1F4B);
const _backBg = Color(0xFFF4F7FD);

class SendMoneyFailedScreen extends ConsumerWidget {
  const SendMoneyFailedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final failure = ref.watch(cashSendFailureProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void tryAgain() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.sendMoney);
      }
    }

    void wallet() => context.go(Routes.wallet);

    if (failure == null) {
      // No failed transfer in this session: go back to the wallet.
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
                          failure: failure,
                          onTryAgain: tryAgain,
                          onBack: wallet,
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
    required this.failure,
    required this.onTryAgain,
    required this.onBack,
  });

  final CashSendFailure failure;
  final VoidCallback onTryAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final red = vh.liveRed;
    final failBg = dark ? red.withValues(alpha: 0.16) : _failBg;
    final reasonText = dark ? const Color(0xFFFCA5A5) : _reasonText;
    final backBg = dark ? vh.bgSurface : _backBg;
    final backText = dark ? vh.textPrimary : _navy;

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
                    color: dark ? vh.border : const Color(0xFFD5DCEC),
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
                  decoration: BoxDecoration(color: failBg, shape: BoxShape.circle),
                  child: Icon(Icons.close_rounded, size: 24, color: red),
                ),
              ),
              const SizedBox(height: 14),
              _centered(
                'Transfer Failed',
                coinInter(vh.textPrimary, 16, FontWeight.w700),
              ),
              const SizedBox(height: 5),
              _centered(
                'Your ${coinNaira(failure.amount)} transfer to ${failure.recipient.name} was declined.',
                coinInter(vh.textSecondary, 8.5, FontWeight.w400),
              ),
              const SizedBox(height: 15),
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
                        failure.reason,
                        style: coinInter(reasonText, 9.5, FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 4.5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'No money was deducted from your wallet.',
                        style: coinInter(reasonText, 8, FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _DetailCard(failure: failure),
              const SizedBox(height: 16),
              Semantics(
                button: true,
                label: 'Try Again',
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
                button: true,
                label: 'Back to Wallet',
                child: Material(
                  color: backBg,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onBack,
                    child: SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Back to Wallet',
                            style: coinInter(backText, 10, FontWeight.w600),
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

// --------------------------------------------------------------- Detail card

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.failure});

  final CashSendFailure failure;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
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
            value: coinNaira(failure.amount),
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'Recipient',
            value: failure.recipient.name,
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'Status',
            value: 'Failed',
            labelStyle: label,
            valueStyle: coinInter(vh.liveRed, 9.5, FontWeight.w700),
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
            width: 152,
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
