// 29b · Add Money – Payment Successful — Figma frame 49:7247 (screen 390 x
// 844). The receipt comes from addMoneyPaymentProvider; the new balance comes
// from the cash wallet. The money is added when 29a completes the payment.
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
const _greenDark = Color(0xFF4ADE80);
const _mint = Color(0xFFE7F7EE);
const _linkBlue = Color(0xFF1558E8);
const _linkGrey = Color(0xFF5B6B8C);
const _card = Color(0xFFF4F7FD);
const _cardBorder = Color(0xFFE3E9F5);

class AddMoneySuccessScreen extends ConsumerWidget {
  const AddMoneySuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final payment = ref.watch(addMoneyPaymentProvider);
    final cash = ref.watch(walletControllerProvider).cash;
    // 28's hide-balance toggle also hides the new balance here.
    final visible = ref.watch(walletControllerProvider).balanceVisible;
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    // Done goes to 19 · Main Wallet Dashboard. Screen 20 · Cash Wallet is not
    // built yet, so "View Cash Wallet" goes there too (same as 25b and 30c).
    void wallet() => context.go(Routes.wallet);

    void shareReceipt() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Receipt sharing is coming soon.')),
        );
    }

    if (payment == null || payment.status != AddMoneyStatus.completed) {
      // No completed top-up in this session: go back to the wallet.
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
                        child: _SuccessSheet(
                          payment: payment,
                          cashLeft: cash,
                          visible: visible,
                          onDone: wallet,
                          onViewWallet: wallet,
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
    required this.payment,
    required this.cashLeft,
    required this.visible,
    required this.onDone,
    required this.onViewWallet,
    required this.onShare,
  });

  final AddMoneyPayment payment;
  final num cashLeft;
  final bool visible;
  final VoidCallback onDone;
  final VoidCallback onViewWallet;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ngn = WalletSeed.currencies.first;
    final green = dark ? _greenDark : _green;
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
              SizedBox(
                height: 19,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Payment Successful!',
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
                    '${coinMoney(ngn, payment.amount)} added to your NGN Wallet.',
                    style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _ReceiptCard(payment: payment, green: green),
              const SizedBox(height: 12),
              // New balance box.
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
                    'New NGN balance: '
                    '${visible ? coinMoney(ngn, cashLeft) : coinHidden(ngn)}',
                    style: coinInter(green, 8.5, FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: 'Done',
                onTap: onDone,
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
              _LinkButton(
                label: 'View Cash Wallet',
                color: link,
                topPadding: 16,
                height: 40,
                onTap: onViewWallet,
              ),
              _LinkButton(
                label: 'Share Receipt',
                color: dark ? vh.textSecondary : _linkGrey,
                topPadding: 4,
                height: 34,
                onTap: onShare,
              ),
              const SizedBox(height: 34),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Receipt card

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.payment, required this.green});

  final AddMoneyPayment payment;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final ngn = WalletSeed.currencies.first;
    final label = coinInter(vh.textSecondary, 8, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    final mutedCard = Theme.of(context).brightness == Brightness.dark
        ? vh.bgSurface
        : _card;
    final mutedBorder = Theme.of(context).brightness == Brightness.dark
        ? vh.border
        : _cardBorder;
    return Container(
      height: 138,
      // The 1 px border sits inside: 136 px of content, 5 rows of 25 px and an
      // 11 px top gap, as in the Figma rows.
      padding: const EdgeInsets.only(left: 15, right: 13),
      decoration: BoxDecoration(
        color: mutedCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: mutedBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 11),
          _ReceiptRow(
            label: 'Amount Funded',
            value: coinMoney(ngn, payment.amount),
            labelStyle: label,
            valueStyle: coinInter(green, 10.5, FontWeight.w700),
          ),
          _ReceiptRow(
            label: 'Fee',
            value: coinMoney(ngn, payment.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Funding Method',
            value: payment.method.label,
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Date & Time',
            value: coinReceiptDate(payment.dateTime),
            labelStyle: label,
            valueStyle: value,
          ),
          _ReceiptRow(
            label: 'Reference',
            value: payment.reference,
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

// ------------------------------------------------------------------- Links

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.label,
    required this.color,
    required this.topPadding,
    required this.height,
    required this.onTap,
  });

  final String label;
  final Color color;
  final double topPadding;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: topPadding),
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
