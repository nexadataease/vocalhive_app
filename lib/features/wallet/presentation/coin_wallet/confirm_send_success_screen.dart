// 24b · Coins Sent Successfully — Figma frame 49:5981 (screen 390 x 844).
// The receipt comes from coinSendResultProvider; the new balance comes from
// the coin wallet.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../providers/wallet_controller.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _green = Color(0xFF16A34A);
const _mint = Color(0xFFE7F7EE);
const _linkBlue = Color(0xFF1558E8);

class ConfirmSendSuccessScreen extends ConsumerWidget {
  const ConfirmSendSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final result = ref.watch(coinSendResultProvider);
    final coins = ref.watch(coinWalletProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void done() => context.go(Routes.wallet);

    void viewTransactions() => context.go(Routes.coinWallet);

    void shareReceipt() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Receipt sharing is coming soon.')),
        );
    }

    if (result == null) {
      // No send in this session: go back to the coin wallet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.coinWallet);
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
                        child: _SuccessSheet(
                          result: result,
                          coinsLeft: coins.available,
                          onDone: done,
                          onViewTransactions: viewTransactions,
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
    required this.coinsLeft,
    required this.onDone,
    required this.onViewTransactions,
    required this.onShare,
  });

  final CoinSendResult result;
  final num coinsLeft;
  final VoidCallback onDone;
  final VoidCallback onViewTransactions;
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
                'Coins Sent Successfully!',
                coinInter(vh.textPrimary, 16, FontWeight.w700),
              ),
              const SizedBox(height: 5),
              _centered(
                '${coinCoins(result.amount)} sent to ${result.recipient.name}.',
                coinInter(vh.textSecondary, 8.5, FontWeight.w400),
              ),
              const SizedBox(height: 14),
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
                    'New coin balance: ${coinCoins(coinsLeft)}',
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
                label: 'View Coin Transactions',
                color: link,
                onTap: onViewTransactions,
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

  final CoinSendResult result;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    return Container(
      height: 138,
      padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          _ReceiptRow(
            label: 'Recipient',
            value: '${result.recipient.name} (@${result.recipient.handle})',
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 13),
          _ReceiptRow(
            label: 'Amount Sent',
            value: coinCoins(result.amount),
            labelStyle: label,
            valueStyle: coinInter(_amber, 10.5, FontWeight.w700),
            height: 13,
          ),
          const SizedBox(height: 12),
          _ReceiptRow(
            label: 'Transfer Fee',
            value: coinCoins(result.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 13),
          _ReceiptRow(
            label: 'Date & Time',
            value: coinReceiptDate(result.dateTime),
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 13),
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
    this.height = 12,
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
