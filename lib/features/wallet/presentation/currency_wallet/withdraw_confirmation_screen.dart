// 30a · Withdraw – Confirmation — Figma frame 49:7434 (screen 390 x 844).
// A bottom sheet over 30 · Withdraw Money. The amount, bank account and fee
// come from withdrawProvider. Confirm starts 30b · Withdraw – Processing.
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
const _handle = Color(0xFFD5DCEC);
const _softBlue = Color(0xFFE7EFFF);
const _card = Color(0xFFF4F7FD);
const _cardBorder = Color(0xFFE3E9F5);
const _heroLabel = Color(0xFFCFE0FF);
const _green = Color(0xFF16A34A);
const _greenDark = Color(0xFF4ADE80);
const _ctaStart = Color(0xFF0A3BD0);
const _ctaEnd = Color(0xFF1F6FFF);

class WithdrawConfirmationScreen extends ConsumerWidget {
  const WithdrawConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void back() {
      // A fast double tap must not pop 30a twice.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.withdrawMoney);
      }
    }

    void confirm(double sheetHeight, double bodyHeight) {
      final messenger = ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar();
      // Lift the snackbar above the sheet only when there is room.
      final bottom = bodyHeight - sheetHeight >= 64 ? sheetHeight + 8 : 16.0;
      // A fast double tap must not push 30b twice.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      final result = ref.read(withdrawProvider.notifier).confirm();
      if (result == null) {
        messenger.showSnackBar(
          _snackBar('Enter an amount to withdraw.', bottom),
        );
        return;
      }
      context.push(Routes.withdrawProcessing);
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
                Positioned.fill(
                  child: Semantics(
                    button: true,
                    label: 'Close Confirm Withdrawal',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: back,
                      child: const ColoredBox(
                        color: Color.fromRGBO(11, 31, 75, 0.82),
                      ),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final height = constraints.maxHeight < 564
                        ? constraints.maxHeight
                        : 564.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _ConfirmSheet(
                          state: ref.watch(withdrawProvider),
                          onClose: back,
                          onConfirm: () =>
                              confirm(height, constraints.maxHeight),
                          onBack: back,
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

  static SnackBar _snackBar(String text, double bottom) => SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottom),
        content: Text(text),
      );
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.state,
    required this.onClose,
    required this.onConfirm,
    required this.onBack,
  });

  final WithdrawState state;
  final VoidCallback onClose;
  final VoidCallback onConfirm;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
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
              const SizedBox(height: 14),
              // Title, subtitle and close button.
              SizedBox(
                height: 34,
                width: double.infinity,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 19,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Confirm Withdrawal',
                              style: coinInter(
                                vh.textPrimary,
                                16,
                                FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        SizedBox(
                          height: 10,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Review the payout details before you continue.',
                              style: coinInter(
                                vh.textSecondary,
                                8.5,
                                FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      right: -8,
                      top: -2,
                      child: Semantics(
                        container: true,
                        button: true,
                        excludeSemantics: true,
                        label: 'Close',
                        onTap: onClose,
                        child: InkWell(
                          onTap: onClose,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: vh.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _HeroCard(state: state),
              const SizedBox(height: 14),
              _DetailsCard(state: state),
              const SizedBox(height: 14),
              _TotalBox(state: state),
              const SizedBox(height: 18),
              _ConfirmButton(onTap: onConfirm),
              const SizedBox(height: 10),
              _BackLink(onTap: onBack),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Hero card

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.state});
  final WithdrawState state;

  @override
  Widget build(BuildContext context) {
    final ngn = WalletSeed.currencies.first;
    return Container(
      height: 76,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_ctaStart, _ctaEnd],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'You are withdrawing',
              style: coinInter(_heroLabel, 8, FontWeight.w500),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              coinMoney(ngn, state.amount),
              style: coinInter(_white, 24, FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Details card

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.state});
  final WithdrawState state;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ngn = WalletSeed.currencies.first;
    final bank = state.bank;
    return Container(
      height: 142,
      width: double.infinity,
      // The 1 px border adds 1 px inside; trim the padding to keep Figma rows.
      padding: const EdgeInsets.only(left: 15, right: 13),
      decoration: BoxDecoration(
        color: dark ? vh.bgSurface : _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? vh.border : _cardBorder),
      ),
      child: Column(
        children: [
          // 1 px border on each side; trim 2 px to fit the 142 px card.
          const SizedBox(height: 10),
          _DetailRow(
            label: 'Withdrawal Amount',
            value: coinMoney(ngn, state.amount),
          ),
          _DetailRow(label: 'Destination Bank', value: bank.bankName),
          _DetailRow(label: 'Account Name', value: bank.accountName),
          _DetailRow(label: 'Account Number', value: bank.maskedNumber),
          _DetailRow(
            label: 'Transaction Fee',
            value: coinMoney(ngn, state.fee),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 26,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 182,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: coinInter(vh.textPrimary, 8.5, FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Total box

class _TotalBox extends StatelessWidget {
  const _TotalBox({required this.state});
  final WithdrawState state;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ngn = WalletSeed.currencies.first;
    return Container(
      height: 64,
      width: double.infinity,
      decoration: BoxDecoration(
        color: dark ? vh.bgSurfaceBlue : _softBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          _TotalRow(
            top: 6,
            label: 'Total Deduction',
            value: coinMoney(ngn, state.totalDeduction),
            labelStyle: coinInter(vh.textPrimary, 8.5, FontWeight.w600),
            valueColor: vh.textPrimary,
          ),
          _TotalRow(
            top: 29,
            label: 'Net Amount to Receive',
            value: coinMoney(ngn, state.net),
            labelStyle: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
            valueColor: dark ? _greenDark : _green,
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.top,
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueColor,
  });

  final double top;
  final String label;
  final String value;
  final TextStyle labelStyle;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: 16,
      right: 14,
      height: 13,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(label, style: labelStyle),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: coinInter(valueColor, 10.5, FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Confirm button

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: 'Confirm Withdrawal',
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          height: 48,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [_ctaStart, _ctaEnd],
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_rounded,
                          size: 16, color: _white),
                      const SizedBox(width: 10),
                      Text(
                        'Confirm Withdrawal',
                        style: coinInter(_white, 11, FontWeight.w700),
                      ),
                    ],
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

// ---------------------------------------------------------------- Back link

class _BackLink extends StatelessWidget {
  const _BackLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: 'Back to edit',
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 34,
            width: double.infinity,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Back to edit',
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
    );
  }
}
