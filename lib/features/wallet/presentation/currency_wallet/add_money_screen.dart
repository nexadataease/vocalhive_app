// 29 · Add Money — Figma frame 49:7046 (screen 390 x 844).
// A bottom sheet over 19 · Main Wallet Dashboard. The NGN balance comes
// from walletControllerProvider. Continue starts 29a · Add Money –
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
const _dotBlue = Color(0xFF1558E8);
const _dotAmber = Color(0xFFF5A623);
const _dotGreen = Color(0xFF16A34A);
const _dotPurple = Color(0xFF6D28D9);

/// Icon and dot colour for each funding method.
const _methodIcons = <AddMoneyMethod, IconData>{
  AddMoneyMethod.bankTransfer: Icons.business_rounded,
  AddMoneyMethod.debitCard: Icons.credit_card_rounded,
  AddMoneyMethod.bankAccount: Icons.account_balance_wallet_rounded,
  AddMoneyMethod.ussd: Icons.repeat_rounded,
};

const _methodDots = <AddMoneyMethod, Color>{
  AddMoneyMethod.bankTransfer: _dotBlue,
  AddMoneyMethod.debitCard: _dotAmber,
  AddMoneyMethod.bankAccount: _dotGreen,
  AddMoneyMethod.ussd: _dotPurple,
};

class AddMoneyScreen extends ConsumerWidget {
  const AddMoneyScreen({super.key});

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
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _AddMoneySheet(height: height, onClose: close),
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

class _AddMoneySheet extends ConsumerStatefulWidget {
  const _AddMoneySheet({required this.height, required this.onClose});

  /// Visible sheet height. Keeps the snackbar above the sheet.
  final double height;
  final VoidCallback onClose;

  @override
  ConsumerState<_AddMoneySheet> createState() => _AddMoneySheetState();
}

class _AddMoneySheetState extends ConsumerState<_AddMoneySheet> {
  late final TextEditingController _amount;

  // True while 29a is being opened, so a fast double tap pushes it once.
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    final amount = ref.read(addMoneyProvider).amount;
    _amount = TextEditingController(text: _format(amount));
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
  /// This also corrects text that the controller capped at the top-up limit.
  void _syncField(AddMoneyState state) {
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
          margin: EdgeInsets.fromLTRB(16, 0, 16, widget.height + 8),
          content: Text(text),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    // When 29 is on top of the stack again (first build, or back from 29a),
    // the push is done: let Continue start a new payment.
    if (ModalRoute.of(context)?.isCurrent ?? false) _opening = false;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wallet = ref.watch(walletControllerProvider);
    // 28's hide-balance toggle also hides the wallet balance here.
    final visible = wallet.balanceVisible;
    final state = ref.watch(addMoneyProvider);
    final controller = ref.read(addMoneyProvider.notifier);
    final ngn = WalletSeed.currencies.first;
    final link = dark ? vh.brandElectric : _linkBlue;
    final mutedCard = dark ? vh.bgSurface : _card;
    final mutedBorder = dark ? vh.border : _cardBorder;

    ref.listen<AddMoneyState>(addMoneyProvider, (_, next) {
      _syncField(next);
    });

    void continueTap() {
      if (!state.canContinue) {
        _message('Enter an amount to add.');
        return;
      }
      // A fast double tap must not push 29a twice.
      if (_opening) return;
      final payment = ref.read(addMoneyProvider.notifier).confirm();
      if (payment == null) return;
      _opening = true;
      context.push(Routes.addMoneyConfirm);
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
                                'Add Money',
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
                                'Fund your wallet with your preferred method.',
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
                SizedBox(
                  height: 11,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Currency Wallet',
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
                  label: 'NGN Wallet, balance '
                      '${visible ? coinMoney(ngn, wallet.cash) : coinHidden(ngn)}',
                  onTap: () => _message(
                    'Currency wallet selection is coming soon.',
                  ),
                  child: Material(
                    color: mutedCard,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _message(
                        'Currency wallet selection is coming soon.',
                      ),
                      child: SizedBox(
                        height: 48,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 16,
                              top: 0,
                              bottom: 0,
                              right: 150,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${ngn.symbol}  NGN Wallet',
                                    style: coinInter(
                                      vh.textPrimary,
                                      10.5,
                                      FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 156,
                              right: 44,
                              top: 0,
                              bottom: 0,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    visible
                                        ? coinMoney(ngn, wallet.cash)
                                        : coinHidden(ngn),
                                    style: coinInter(
                                      link,
                                      8.5,
                                      FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 14,
                              top: 17,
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
                const SizedBox(height: 14),
                SizedBox(
                  height: 11,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Amount',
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
                // Quick amounts.
                SizedBox(
                  height: 26,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final preset in WalletSeed.addMoneyPresets)
                        _QuickChip(
                          value: preset,
                          selected: state.amount == preset,
                          background: dark ? vh.bgSurfaceBlue : _softBlue,
                          // Fixed brand blue keeps white text readable in dark
                          // mode, where vh.brandBlue is the lighter #2F8BFF.
                          selectedBackground: _linkBlue,
                          link: link,
                          onTap: () => controller.selectPreset(preset),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 11,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Funding Method',
                      style: coinInter(vh.textPrimary, 9, FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                for (var row = 0; row < 2; row++) ...[
                  if (row > 0) const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: Row(
                      children: [
                        for (var col = 0; col < 2; col++) ...[
                          if (col > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _MethodBox(
                              method: AddMoneyMethod
                                  .values[row * 2 + col],
                              selected: state.method ==
                                  AddMoneyMethod.values[row * 2 + col],
                              icon: _methodIcons[AddMoneyMethod
                                  .values[row * 2 + col]]!,
                              dot: _methodDots[AddMoneyMethod
                                  .values[row * 2 + col]]!,
                              background: mutedCard,
                              border: mutedBorder,
                              selectedBackground:
                                  dark ? vh.bgSurfaceBlue : _softBlue,
                              link: link,
                              onTap: () => controller.selectMethod(
                                AddMoneyMethod.values[row * 2 + col],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                // Summary.
                Container(
                  height: 94,
                  decoration: BoxDecoration(
                    color: mutedCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: mutedBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 7),
                        _SummaryRow(
                          label: 'Amount',
                          value: coinMoney(ngn, state.amount),
                        ),
                        _SummaryRow(
                          label: 'Applicable Fees',
                          value: coinMoney(ngn, state.fee),
                        ),
                        _SummaryRow(
                          label: 'Total Payable',
                          value: coinMoney(ngn, state.total),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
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
                      height: 48,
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
                              style: coinInter(_white, 11, FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 10,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Secured by Vocalhive Pay · PCI-DSS compliant',
                        style: coinInter(
                          vh.textSecondary,
                          8,
                          FontWeight.w600,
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
            width: 80,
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

// ----------------------------------------------------------- Funding method

class _MethodBox extends StatelessWidget {
  const _MethodBox({
    required this.method,
    required this.selected,
    required this.icon,
    required this.dot,
    required this.background,
    required this.border,
    required this.selectedBackground,
    required this.link,
    required this.onTap,
  });

  final AddMoneyMethod method;
  final bool selected;
  final IconData icon;
  final Color dot;
  final Color background;
  final Color border;
  final Color selectedBackground;
  final Color link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: method.label,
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
            height: 42,
            child: Stack(
              children: [
                Positioned(
                  left: 12,
                  top: 13,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                  ),
                ),
                Positioned(
                  left: 36,
                  right: 34,
                  top: 0,
                  bottom: 0,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        method.label,
                        style: coinInter(
                          vh.textPrimary,
                          8.5,
                          FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 14,
                  top: 13,
                  child: Icon(icon, size: 16, color: vh.textSecondary),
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
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 25,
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
                  bold ? 10.5 : 8.5,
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
