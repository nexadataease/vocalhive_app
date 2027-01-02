// 25 · Send Money – Cash Transfer — Figma frame 49:6056 (screen 390 x 844).
// Source wallet, recipient, amount and fee come from cashSendProvider.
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
const _lightBlue = Color(0xFFE7EFFF);
const _fieldBorder = Color(0xFF1558E8);
const _divider = Color(0xFFE0E7F3);

class SendMoneyScreen extends ConsumerWidget {
  const SendMoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final send = ref.watch(cashSendProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    // 28's hide-balance toggle also hides the balance here.
    final visible = ref.watch(walletControllerProvider).balanceVisible;

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void close() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.wallet);
      }
    }

    void next() {
      if (!send.canContinue) return;
      // A fast double tap must not push 25a twice.
      if (ModalRoute.of(context)?.isCurrent != true) return;
      context.push(Routes.confirmSendMoney);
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
                    label: 'Close Send Money',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: close,
                      child: const ColoredBox(
                        color: Color.fromRGBO(11, 31, 75, 0.82),
                      ),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final height = constraints.maxHeight < 654
                        ? constraints.maxHeight
                        : 654.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _SendMoneySheet(
                          send: send,
                          visible: visible,
                          onClose: close,
                          onContinue: next,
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

class _SendMoneySheet extends StatelessWidget {
  const _SendMoneySheet({
    required this.send,
    required this.visible,
    required this.onClose,
    required this.onContinue,
  });

  final CashSendState send;
  final bool visible;
  final VoidCallback onClose;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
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
                    color: Theme.of(context).brightness == Brightness.dark
                        ? vh.border
                        : const Color(0xFFD5DCEC),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Send Money',
                            style: coinInter(
                                vh.textPrimary, 16, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Transfer cash to a Vocalhive user or a bank account.',
                            style: coinInter(
                                vh.textSecondary, 8.5, FontWeight.w400),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Transform.translate(
                    offset: const Offset(4, -10),
                    child: Semantics(
                      button: true,
                      label: 'Close',
                      child: InkWell(
                        onTap: onClose,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: vh.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Source Currency Wallet',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _SourceBox(send: send, visible: visible),
              const SizedBox(height: 12),
              _TargetTabs(send: send),
              const SizedBox(height: 12),
              Text(
                'Recipient',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _RecipientBox(recipient: send.recipient),
              const SizedBox(height: 11),
              Text(
                'Amount',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _AmountField(send: send),
              const SizedBox(height: 10),
              _QuickAmounts(send: send),
              const SizedBox(height: 12),
              Text(
                'Description',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 5),
              _DescriptionBox(send: send),
              const SizedBox(height: 10),
              _SummaryCard(send: send),
              const SizedBox(height: 10),
              _Actions(
                send: send,
                onCancel: onClose,
                onContinue: onContinue,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Source wallet

class _SourceBox extends StatelessWidget {
  const _SourceBox({required this.send, required this.visible});
  final CashSendState send;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final blue = dark ? vh.brandElectric : _fieldBorder;
    void chooseWallet() => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Only the NGN Wallet is available.')),
      );
    return Semantics(
      button: true,
      label: 'Source currency wallet, NGN Wallet',
      child: Material(
        color: dark ? vh.bgSurfaceBlue : _lightBlue,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: chooseWallet,
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16),
              child: Row(
                children: [
                  Expanded(
                    // Figma: the wallet name sits high in the box, 8 px from the top.
                    child: Transform.translate(
                      offset: const Offset(0, -9.5),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '₦  NGN Wallet',
                          style:
                              coinInter(vh.textPrimary, 10.5, FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      visible
                          ? coinNaira(send.available)
                          : coinHidden(WalletSeed.currencies.first),
                      style: coinInter(blue, 9, FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: blue),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- Recipient tabs

class _TargetTabs extends ConsumerWidget {
  const _TargetTabs({required this.send});
  final CashSendState send;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cashSendProvider.notifier);
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Expanded(
            child: _TargetTab(
              label: 'Vocalhive User',
              selected: send.target == CashSendTarget.vocalhiveUser,
              onTap: () => controller.setTarget(CashSendTarget.vocalhiveUser),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _TargetTab(
              label: 'Bank Account',
              selected: send.target == CashSendTarget.bankAccount,
              onTap: () => controller.setTarget(CashSendTarget.bankAccount),
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetTab extends StatelessWidget {
  const _TargetTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? vh.brandBlue : vh.bgSurface,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: coinInter(
                  selected ? _white : vh.textPrimary,
                  8.5,
                  FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Recipient

class _RecipientBox extends StatelessWidget {
  const _RecipientBox({required this.recipient});
  final CashRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 10, right: 14),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: vh.border),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color(recipient.colorValue),
              shape: BoxShape.circle,
            ),
            child: Text(
              recipient.initial,
              style: coinInter(_white, 9, FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    recipient.name,
                    style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    recipient.detail,
                    style:
                        coinInter(vh.textSecondary, 7.5, FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.check_rounded,
            size: 16,
            color: dark ? vh.brandElectric : _fieldBorder,
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- Cash amount

class _AmountField extends ConsumerStatefulWidget {
  const _AmountField({required this.send});
  final CashSendState send;

  @override
  ConsumerState<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends ConsumerState<_AmountField> {
  late final TextEditingController _text;

  static String _format(num value) =>
      value <= 0 ? '' : VhFormat.thousands(value);

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: _format(widget.send.amount));
  }

  @override
  void didUpdateWidget(covariant _AmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _format(widget.send.amount);
    if (_text.text != next) {
      _text.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final blue = dark ? vh.brandElectric : _fieldBorder;
    final controller = ref.read(cashSendProvider.notifier);
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 10, right: 2),
      decoration: BoxDecoration(
        color: dark ? vh.bgSurface : vh.bgBase,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? vh.brandBlue : _fieldBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dark ? vh.bgSurfaceBlue : _lightBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('₦', style: coinInter(blue, 13, FontWeight.w700)),
          ),
          const SizedBox(width: 14),
          Expanded(
            // Figma: the amount text sits 8 px from the top of the box.
            child: Transform.translate(
              offset: const Offset(0, -6.5),
              child: TextField(
                controller: _text,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: const [CoinAmountFormatter()],
                onChanged: (value) {
                  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                  controller.setAmount(digits.isEmpty ? 0 : int.parse(digits));
                },
                style: coinInter(vh.textPrimary, 22, FontWeight.w700),
                decoration: coinPlainField(
                  hintText: '0',
                  hintStyle: coinInter(vh.textMuted, 22, FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Semantics(
            button: true,
            label: 'Use maximum cash',
            child: InkWell(
              onTap: controller.max,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Text(
                  'MAX',
                  style: coinInter(blue, 8.5, FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}

class _QuickAmounts extends ConsumerWidget {
  const _QuickAmounts({required this.send});
  final CashSendState send;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = WalletSeed.cashSendPresets;
    final controller = ref.read(cashSendProvider.notifier);
    return SizedBox(
      height: 26,
      child: Row(
        children: [
          for (var i = 0; i < presets.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _QuickChip(
                preset: presets[i],
                selected: send.amount == presets[i],
                onTap: () => controller.selectPreset(presets[i]),
              ),
            ),
          ],
          // Figma: four 80 px chips with 6 px gaps and 4 px slack at the end.
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.preset,
    required this.selected,
    required this.onTap,
  });
  final num preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = selected ? _white : (dark ? vh.brandElectric : _fieldBorder);
    return Semantics(
      button: true,
      selected: selected,
      label: '${VhFormat.thousands(preset)} Naira',
      child: Material(
        color: selected
            ? vh.brandBlue
            : (dark ? vh.bgSurfaceBlue : _lightBlue),
        borderRadius: BorderRadius.circular(9),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                VhFormat.thousands(preset),
                style: coinInter(fg, 8.5, FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Description

class _DescriptionBox extends ConsumerStatefulWidget {
  const _DescriptionBox({required this.send});
  final CashSendState send;

  @override
  ConsumerState<_DescriptionBox> createState() => _DescriptionBoxState();
}

class _DescriptionBoxState extends ConsumerState<_DescriptionBox> {
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.send.description);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final controller = ref.read(cashSendProvider.notifier);
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: vh.border),
      ),
      child: TextField(
        controller: _text,
        textInputAction: TextInputAction.done,
        maxLength: 80,
        onChanged: controller.setDescription,
        style: coinInter(vh.textPrimary, 8.5, FontWeight.w400),
        decoration: coinPlainField(
          counterText: '',
          hintText: 'For the studio session',
          hintStyle: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Summary

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.send});
  final CashSendState send;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final label = coinInter(vh.textSecondary, 8, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    return Container(
      height: 124,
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
          const SizedBox(height: 9),
          _SummaryRow(
            label: 'Source Currency',
            value: 'NGN Wallet',
            labelStyle: label,
            valueStyle: value,
          ),
          _SummaryRow(
            label: 'Transfer Amount',
            value: coinNaira(send.amount),
            labelStyle: label,
            valueStyle: value,
          ),
          _SummaryRow(
            label: 'Recipient',
            value: send.recipient.name,
            labelStyle: label,
            valueStyle: value,
          ),
          _SummaryRow(
            label: 'Transaction Fee',
            value: coinNaira(send.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Container(height: 1, color: dark ? vh.border : _divider),
          ),
          const SizedBox(height: 7),
          _SummaryRow(
            label: 'Total Deduction',
            value: coinNaira(send.total),
            labelStyle: coinInter(vh.textPrimary, 9, FontWeight.w700),
            valueStyle: coinInter(vh.textPrimary, 10.5, FontWeight.w700),
            height: 13,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueStyle,
    this.height = 23,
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
            width: 172,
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

// ------------------------------------------------------------------ Actions

class _Actions extends StatelessWidget {
  const _Actions({
    required this.send,
    required this.onCancel,
    required this.onContinue,
  });
  final CashSendState send;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final enabled = send.canContinue;
    return SizedBox(
      height: 46,
      child: Row(
        children: [
          Expanded(
            flex: 120,
            child: Semantics(
              button: true,
              label: 'Cancel',
              child: Material(
                color: vh.bgSurface,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onCancel,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Cancel',
                        style: coinInter(vh.textPrimary, 10, FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 210,
            child: Semantics(
              button: true,
              enabled: enabled,
              label: 'Continue',
              child: Opacity(
                opacity: enabled ? 1 : 0.5,
                child: Material(
                  color: vh.brandBlue,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: enabled ? onContinue : null,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Continue',
                          style: coinInter(_white, 10, FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
