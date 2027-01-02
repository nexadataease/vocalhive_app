// 24 · Send Coins — Figma frame 49:5770 (screen 390 x 844).
// Recipient, amount, fee and message come from coinSendProvider.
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
import '../providers/wallet_controller.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _lightBlue = Color(0xFFE7EFFF);
const _fieldBorder = Color(0xFF1558E8);

class SendCoinsScreen extends ConsumerWidget {
  const SendCoinsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final send = ref.watch(coinSendProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void close() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.coinWallet);
      }
    }

    void next() {
      if (!send.canSend) return;
      context.push(Routes.confirmSendCoins);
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
                    label: 'Close Send Coins',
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
                    final height = constraints.maxHeight < 644
                        ? constraints.maxHeight
                        : 644.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _SendSheet(
                          send: send,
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

class _SendSheet extends StatelessWidget {
  const _SendSheet({
    required this.send,
    required this.onClose,
    required this.onContinue,
  });

  final CoinSendState send;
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
                            'Send Coins',
                            style: coinInter(
                                vh.textPrimary, 16, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Share your coins with the Vocalhive community.',
                            style: coinInter(
                                vh.textSecondary, 8.5, FontWeight.w400),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: Semantics(
                      button: true,
                      label: 'Close',
                      child: InkWell(
                        onTap: onClose,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 24,
                          height: 24,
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
              const SizedBox(height: 11),
              _SearchBox(send: send),
              const SizedBox(height: 12),
              Text(
                'Recent Recipients',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _RecipientsRow(send: send),
              if (send.selected != null) ...[
                const SizedBox(height: 12),
                _SelectedCard(recipient: send.selected!),
              ],
              const SizedBox(height: 14),
              Text(
                'Amount of Coins',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _AmountField(send: send),
              const SizedBox(height: 10),
              _QuickAmounts(send: send),
              const SizedBox(height: 14),
              Text(
                'Optional message',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _MessageBox(send: send),
              const SizedBox(height: 14),
              _SummaryCard(send: send),
              const SizedBox(height: 16),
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

// --------------------------------------------------------------- Search box

class _SearchBox extends ConsumerStatefulWidget {
  const _SearchBox({required this.send});
  final CoinSendState send;

  @override
  ConsumerState<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends ConsumerState<_SearchBox> {
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.send.query);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final controller = ref.read(coinSendProvider.notifier);
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: vh.border),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 16, color: vh.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _text,
              textInputAction: TextInputAction.search,
              onChanged: controller.setQuery,
              style: coinInter(vh.textPrimary, 8.5, FontWeight.w400),
              decoration: coinPlainField(
                hintText: 'Search username or Vocalhive ID',
                hintStyle: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Recipients

class _RecipientsRow extends ConsumerWidget {
  const _RecipientsRow({required this.send});
  final CoinSendState send;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final controller = ref.read(coinSendProvider.notifier);
    final list = send.matching;
    if (list.isEmpty) {
      return SizedBox(
        height: 56,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'No recipients found.',
              style: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
            ),
          ),
        ),
      );
    }
    final shown = list.length > 3 ? list.sublist(0, 3) : list;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: _RecipientCard(
                recipient: shown[i],
                selected: send.selected?.handle == shown[i].handle,
                onTap: () => controller.selectRecipient(shown[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.recipient, required this.size});
  final CoinRecipient recipient;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color(recipient.colorValue),
        shape: BoxShape.circle,
      ),
      child: Text(
        recipient.initial,
        style: coinInter(_white, 10, FontWeight.w700),
      ),
    );
  }
}

class _RecipientCard extends StatelessWidget {
  const _RecipientCard({
    required this.recipient,
    required this.selected,
    required this.onTap,
  });
  final CoinRecipient recipient;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Send to ${recipient.name}',
      child: Material(
        color: vh.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: vh.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(left: 8, right: 6),
            child: Row(
              children: [
                _Avatar(recipient: recipient, size: 32),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          recipient.name,
                          style: coinInter(vh.textPrimary, 8, FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '@${recipient.handle}',
                          style: coinInter(
                              vh.textSecondary, 6.5, FontWeight.w400),
                        ),
                      ),
                    ],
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

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.recipient});
  final CoinRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 54,
      padding: const EdgeInsets.only(left: 10, right: 12),
      decoration: BoxDecoration(
        color: dark ? vh.bgSurfaceBlue : _lightBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _Avatar(recipient: recipient, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    recipient.name,
                    style: coinInter(vh.textPrimary, 10, FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '@${recipient.handle} · ID ${recipient.id}',
                    style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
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

// --------------------------------------------------------------- Coin amount


class _AmountField extends ConsumerStatefulWidget {
  const _AmountField({required this.send});
  final CoinSendState send;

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
    final controller = ref.read(coinSendProvider.notifier);
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: dark ? vh.bgSurface : vh.bgBase,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? vh.brandBlue : _fieldBorder),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _amber,
              shape: BoxShape.circle,
            ),
            child: Text(
              'VH',
              style: coinInter(_white, 8, FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Use maximum coins',
            child: InkWell(
              onTap: controller.max,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Text(
                  'MAX',
                  style: coinInter(
                    dark ? vh.brandElectric : _fieldBorder,
                    8.5,
                    FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _QuickAmounts extends ConsumerWidget {
  const _QuickAmounts({required this.send});
  final CoinSendState send;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = WalletSeed.coinSendPresets;
    final controller = ref.read(coinSendProvider.notifier);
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
      label: '${VhFormat.thousands(preset)} Coins',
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

// ------------------------------------------------------------------ Message

class _MessageBox extends ConsumerStatefulWidget {
  const _MessageBox({required this.send});
  final CoinSendState send;

  @override
  ConsumerState<_MessageBox> createState() => _MessageBoxState();
}

class _MessageBoxState extends ConsumerState<_MessageBox> {
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.send.message);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final controller = ref.read(coinSendProvider.notifier);
    return Container(
      height: 40,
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
        onChanged: controller.setMessage,
        style: coinInter(vh.textPrimary, 8.5, FontWeight.w400),
        decoration: coinPlainField(
          counterText: '',
          hintText: 'Thanks for the great stream!',
          hintStyle: coinInter(vh.textSecondary, 8.5, FontWeight.w400),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Summary

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.send});
  final CoinSendState send;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    return Container(
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          _SummaryRow(
            label: 'Recipient',
            value: send.selected?.label ?? '-',
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 11),
          _SummaryRow(
            label: 'Transfer Fee',
            value: coinCoins(send.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 11),
          _SummaryRow(
            label: 'Total Coins to Deduct',
            value: coinCoins(send.totalToDeduct),
            labelStyle: label,
            valueStyle: coinInter(_amber, 9.5, FontWeight.w700),
            height: 12,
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

// ------------------------------------------------------------------ Actions

class _Actions extends StatelessWidget {
  const _Actions({
    required this.send,
    required this.onCancel,
    required this.onContinue,
  });
  final CoinSendState send;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final enabled = send.canSend;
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
