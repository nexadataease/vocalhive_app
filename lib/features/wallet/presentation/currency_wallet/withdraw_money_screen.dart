// 30 · Withdraw Money — Figma frame 49:7326 (screen 390 x 844).
// A bottom sheet over 19 · Main Wallet Dashboard. The available balance
// comes from walletControllerProvider. Continue opens 30a · Withdraw –
// Confirmation.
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
import '../coin_wallet/coin_wallet_chrome.dart';
import '../providers/wallet_controller.dart';

const _white = Colors.white;
const _linkBlue = Color(0xFF1558E8);
const _handle = Color(0xFFD5DCEC);
const _softBlue = Color(0xFFE7EFFF);
const _card = Color(0xFFF4F7FD);
const _cardBorder = Color(0xFFE3E9F5);
const _ctaStart = Color(0xFF0A3BD0);
const _ctaEnd = Color(0xFF1F6FFF);

class WithdrawMoneyScreen extends ConsumerWidget {
  const WithdrawMoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void close() => context.go(Routes.wallet);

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
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: close,
                    child: const ColoredBox(
                      color: Color.fromRGBO(11, 31, 75, 0.82),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final height = constraints.maxHeight < 624
                        ? constraints.maxHeight
                        : 624.0;
                    // Lift the snackbar above the sheet only when there is
                    // room; on short screens keep it at the bottom.
                    final snackBottom = constraints.maxHeight - height >= 64
                        ? height + 8
                        : 16.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _WithdrawSheet(
                          height: height,
                          snackBottom: snackBottom,
                          onClose: close,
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

class _WithdrawSheet extends ConsumerStatefulWidget {
  const _WithdrawSheet({
    required this.height,
    required this.snackBottom,
    required this.onClose,
  });

  /// Visible sheet height.
  final double height;

  /// Bottom margin that keeps the snackbar on screen.
  final double snackBottom;
  final VoidCallback onClose;

  @override
  ConsumerState<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends ConsumerState<_WithdrawSheet> {
  late final TextEditingController _amount;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: _format(ref.read(withdrawProvider).amount),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  static String _format(int amount) =>
      amount == 0 ? '' : VhFormat.thousands(amount);

  int _parse(String text) =>
      int.tryParse(text.replaceAll(',', '').trim()) ?? 0;

  /// Rewrites the field when the state amount differs from the typed text.
  /// This also corrects text that the controller capped at the balance.
  void _syncField(WithdrawState state) {
    if (_parse(_amount.text) == state.amount) return;
    final text = _format(state.amount);
    _amount.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, widget.snackBottom),
          content: Text(text),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wallet = ref.watch(walletControllerProvider);
    final state = ref.watch(withdrawProvider);
    final controller = ref.read(withdrawProvider.notifier);
    final ngn = WalletSeed.currencies.first;
    // Screen 28's hide-balance toggle also hides the balance here.
    final available = wallet.balanceVisible
        ? coinMoney(ngn, wallet.cash)
        : '${ngn.symbol}••••••';
    final link = dark ? vh.brandElectric : _linkBlue;
    final mutedCard = dark ? vh.bgSurface : _card;
    final mutedBorder = dark ? vh.border : _cardBorder;

    ref.listen<WithdrawState>(withdrawProvider, (_, next) {
      _syncField(next);
    });

    void continueTap() {
      if (!state.canContinue) {
        _message('Enter an amount to withdraw.');
        return;
      }
      // A fast double tap must not push 30a twice.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      context.push(Routes.withdrawConfirm);
    }

    return Material(
      color: vh.bgBase,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: SizedBox(
          height: 624,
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
                                'Withdraw Money',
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
                                'Move eligible cash to your bank account.',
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
                          onTap: widget.onClose,
                          child: InkWell(
                            onTap: widget.onClose,
                            customBorder: const CircleBorder(),
                            child: SizedBox(
                              width: 32,
                              height: 32,
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: vh.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Available balance box.
                Container(
                  height: 54,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: dark ? vh.bgSurfaceBlue : _softBlue,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 14,
                        top: 10,
                        right: 130,
                        child: SizedBox(
                          height: 10,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Available Balance',
                              style: coinInter(
                                vh.textSecondary,
                                8,
                                FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 14,
                        top: 23,
                        right: 130,
                        child: SizedBox(
                          height: 19,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              available,
                              style: coinInter(
                                vh.textPrimary,
                                16,
                                FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 14,
                        top: 0,
                        bottom: 0,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'NGN Wallet',
                            style: coinInter(link, 8.5, FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 11,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Currency',
                      style: coinInter(vh.textPrimary, 9, FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                // Currency wallet box.
                Semantics(
                  container: true,
                  button: true,
                  excludeSemantics: true,
                  label: 'NGN Wallet, available balance $available',
                  onTap: () => _message(
                    'Currency wallet selection is coming soon.',
                  ),
                  child: Material(
                    color: mutedCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: mutedBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _message(
                        'Currency wallet selection is coming soon.',
                      ),
                      child: SizedBox(
                        height: 46,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 16,
                              right: 40,
                              top: 0,
                              bottom: 0,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${ngn.symbol}  NGN Wallet',
                                    style: coinInter(
                                      vh.textPrimary,
                                      10,
                                      FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 14,
                              top: 16,
                              child: Icon(
                                Icons.expand_more_rounded,
                                size: 14,
                                color: vh.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 11,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Withdrawal Amount',
                      style: coinInter(vh.textPrimary, 9, FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                // Amount input with currency chip and MAX.
                Container(
                  height: 58,
                  decoration: BoxDecoration(
                    color: dark ? vh.bgSurface : _white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: link),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 10,
                        top: 10,
                        child: Container(
                          width: 50,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dark ? vh.bgSurfaceBlue : _softBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            ngn.symbol,
                            style: coinInter(link, 13, FontWeight.w700),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 74,
                        right: 66,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Semantics(
                            label: 'Amount in naira',
                            child: TextField(
                              controller: _amount,
                              keyboardType: TextInputType.number,
                              inputFormatters: const [CoinAmountFormatter()],
                              cursorColor: link,
                              style: coinInter(
                                vh.textPrimary,
                                22,
                                FontWeight.w700,
                              ),
                              decoration: coinPlainField(
                                hintText: '0',
                                hintStyle: coinInter(
                                  vh.textSecondary,
                                  22,
                                  FontWeight.w700,
                                ),
                              ),
                              onChanged: (text) =>
                                  controller.setAmount(_parse(text)),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        top: 13,
                        child: Semantics(
                          container: true,
                          button: true,
                          excludeSemantics: true,
                          label: 'Max',
                          onTap: controller.max,
                          child: InkWell(
                            onTap: controller.max,
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 54,
                              height: 32,
                              child: Center(
                                child: Text(
                                  'MAX',
                                  style: coinInter(link, 8.5, FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Quick amounts. Each chip shares the width, so the row fits
                // at 360 px and narrower (Figma: 4 x 80 px at 390).
                SizedBox(
                  height: 26,
                  child: Row(
                    children: [
                      for (var i = 0;
                          i < WalletSeed.withdrawPresets.length;
                          i++) ...[
                        if (i > 0) const SizedBox(width: 7),
                        Expanded(
                          child: _QuickChip(
                            value: WalletSeed.withdrawPresets[i],
                            selected:
                                state.amount == WalletSeed.withdrawPresets[i],
                            background: dark ? vh.bgSurfaceBlue : _softBlue,
                            selectedBackground: _linkBlue,
                            link: link,
                            onTap: () => controller.selectPreset(
                              WalletSeed.withdrawPresets[i],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Saved bank accounts heading and add link.
                SizedBox(
                  height: 14,
                  child: Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Saved Bank Accounts',
                            style: coinInter(
                              vh.textPrimary,
                              9,
                              FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        container: true,
                        button: true,
                        excludeSemantics: true,
                        label: 'Add bank account',
                        onTap: () => _message(
                          'Adding a bank account is coming soon.',
                        ),
                        child: InkWell(
                          onTap: () => _message(
                            'Adding a bank account is coming soon.',
                          ),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            child: Text(
                              'Add Bank Account',
                              style: coinInter(link, 8.5, FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                // Saved bank accounts.
                for (var i = 0; i < state.banks.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  _BankRow(
                    bank: state.banks[i],
                    selected: state.selectedBank == i,
                    background: mutedCard,
                    border: mutedBorder,
                    selectedBackground: dark ? vh.bgSurfaceBlue : _softBlue,
                    link: link,
                    onTap: () => controller.selectBank(i),
                  ),
                ],
                const SizedBox(height: 10),
                // Summary.
                Container(
                  height: 76,
                  decoration: BoxDecoration(
                    color: mutedCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: mutedBorder),
                  ),
                  child: Stack(
                    children: [
                      _SummaryRow(
                        top: 10,
                        label: 'Withdrawal Amount',
                        value: coinMoney(ngn, state.amount),
                      ),
                      _SummaryRow(
                        top: 31,
                        label: 'Transaction Fee',
                        value: coinMoney(ngn, state.fee),
                      ),
                      _SummaryRow(
                        top: 52,
                        label: 'Net Amount to Receive',
                        value: coinMoney(ngn, state.net),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Continue.
                Semantics(
                  container: true,
                  button: true,
                  excludeSemantics: true,
                  label: 'Continue',
                  onTap: continueTap,
                  child: Material(
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: Ink(
                      height: 46,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [_ctaStart, _ctaEnd],
                        ),
                      ),
                      child: InkWell(
                        onTap: continueTap,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Continue',
                              style: coinInter(_white, 10.5, FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ),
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

// ------------------------------------------------------------- Quick chips

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.value,
    required this.selected,
    required this.background,
    required this.selectedBackground,
    required this.link,
    required this.onTap,
  });

  final int value;
  final bool selected;
  final Color background;
  final Color selectedBackground;
  final Color link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = VhFormat.thousands(value);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: '$label naira',
      onTap: onTap,
      child: Material(
        color: selected ? selectedBackground : background,
        borderRadius: BorderRadius.circular(9),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 26,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: coinInter(
                    selected ? _white : link,
                    8.5,
                    FontWeight.w600,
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

// ------------------------------------------------------------- Bank rows

class _BankRow extends StatelessWidget {
  const _BankRow({
    required this.bank,
    required this.selected,
    required this.background,
    required this.border,
    required this.selectedBackground,
    required this.link,
    required this.onTap,
  });

  final WithdrawBank bank;
  final bool selected;
  final Color background;
  final Color border;
  final Color selectedBackground;
  final Color link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final height = selected ? 54.0 : 50.0;
    final avatar = selected ? 32.0 : 30.0;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: '${bank.name}, ${bank.maskedNumber}',
      onTap: onTap,
      child: Material(
        color: selected ? selectedBackground : background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? link : border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned(
                  left: 10,
                  top: (height - avatar) / 2,
                  child: Container(
                    width: avatar,
                    height: avatar,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color(bank.colorValue),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      bank.initial,
                      style: coinInter(_white, 10, FontWeight.w700),
                    ),
                  ),
                ),
                Positioned(
                  left: 52,
                  right: selected ? 40 : 12,
                  top: 8,
                  child: SizedBox(
                    height: 11,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        bank.name,
                        style: coinInter(
                          vh.textPrimary,
                          9.5,
                          FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 52,
                  right: selected ? 40 : 12,
                  top: selected ? 24 : 23,
                  child: SizedBox(
                    height: 10,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        bank.maskedNumber,
                        style: coinInter(
                          vh.textSecondary,
                          8,
                          FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
                if (selected)
                  Positioned(
                    right: 12,
                    top: 20,
                    child: Icon(
                      Icons.check_rounded,
                      size: 14,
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

// ----------------------------------------------------------------- Summary

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.top,
    required this.label,
    required this.value,
    this.bold = false,
  });

  final double top;
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Positioned(
      top: top,
      left: 16,
      right: 14,
      height: bold ? 12 : 10,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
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
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: coinInter(
                  vh.textPrimary,
                  bold ? 10 : 8.5,
                  bold ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
