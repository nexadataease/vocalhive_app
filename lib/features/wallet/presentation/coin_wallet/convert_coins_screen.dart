// 23 · Convert Coins to Cash — Figma frame 49:5416 (screen 390 x 844).
// The amount, rate and fee come from coinConvertProvider.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../data/wallet_seed.dart';
import '../providers/wallet_controller.dart';
import 'coin_categories_screen.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _lightBlue = Color(0xFFE7EFFF);
const _green = Color(0xFF16A34A);
const _infoBrown = Color(0xFF8A5A00);
const _infoIcon = Color(0xFFB45309);
const _infoBg = Color(0xFFFFF4E0);
const _fieldBorder = Color(0xFF1558E8);

class ConvertCoinsScreen extends ConsumerWidget {
  const ConvertCoinsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final convert = ref.watch(coinConvertProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void close() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.coinCategories);
      }
    }

    void next() {
      if (!convert.canConvert) return;
      context.push(Routes.confirmConvertCoins);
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
                // 21b screen, dimmed behind the sheet.
                const Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(child: CoinCategoriesBody()),
                  ),
                ),
                Positioned.fill(
                  child: Semantics(
                    button: true,
                    label: 'Close Convert Coins to Cash',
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
                    final height = constraints.maxHeight < 614
                        ? constraints.maxHeight
                        : 614.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _ConvertSheet(
                          convert: convert,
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

class _ConvertSheet extends ConsumerWidget {
  const _ConvertSheet({
    required this.convert,
    required this.onClose,
    required this.onContinue,
  });

  final CoinConvertState convert;
  final VoidCallback onClose;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final controller = ref.read(coinConvertProvider.notifier);
    final noteStyle = coinInter(vh.textSecondary, 7.5, FontWeight.w400);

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
                            'Convert Coins to Cash',
                            style: coinInter(
                                vh.textPrimary, 16, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Transfer eligible Vocalhive Coins into your cash balance.',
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
              const SizedBox(height: 10),
              _AvailBox(available: convert.available),
              const SizedBox(height: 16),
              Text(
                'Coin Amount',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _AmountField(convert: convert, controller: controller),
              const SizedBox(height: 10),
              _QuickAmounts(convert: convert, onSelect: controller.selectPreset),
              const SizedBox(height: 16),
              Text(
                'Destination Cash Wallet',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              const _DestinationBox(),
              const SizedBox(height: 10),
              _QuoteCard(convert: convert),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Eligible coins: Purchased + Earned only.',
                  style: noteStyle,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Promotional and Pending coins cannot be converted.',
                  style: noteStyle,
                ),
              ),
              const SizedBox(height: 9),
              _Actions(
                convert: convert,
                onCancel: onClose,
                onContinue: onContinue,
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------- Available to convert

class _AvailBox extends StatelessWidget {
  const _AvailBox({required this.available});
  final num available;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 54,
      padding: const EdgeInsets.fromLTRB(12, 0, 14, 0),
      decoration: BoxDecoration(
        color: dark ? _amber.withValues(alpha: 0.12) : _infoBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const CoinDisc(size: 30, inset: 6),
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
                    'Available to Convert',
                    style: coinInter(vh.textSecondary, 8, FontWeight.w400),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    coinCoins(available),
                    style: coinInter(vh.textPrimary, 14, FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              'Purchased + Earned',
              style: coinInter(
                dark ? const Color(0xFFFFD76A) : _infoIcon,
                8.5,
                FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Coin amount


class _AmountField extends ConsumerStatefulWidget {
  const _AmountField({required this.convert, required this.controller});
  final CoinConvertState convert;
  final CoinConvertController controller;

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
    _text = TextEditingController(text: _format(widget.convert.amount));
  }

  @override
  void didUpdateWidget(covariant _AmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _format(widget.convert.amount);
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
    return Container(
      height: 62,
      decoration: BoxDecoration(
        color: dark ? vh.bgSurface : vh.bgBase,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? vh.brandBlue : _fieldBorder),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Container(
            width: 76,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dark ? _amber.withValues(alpha: 0.12) : _infoBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: _amber,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Coins',
                  style: coinInter(
                    dark ? const Color(0xFFFFD76A) : _infoBrown,
                    9,
                    FontWeight.w700,
                  ),
                ),
              ],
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
                widget.controller
                    .setAmount(digits.isEmpty ? 0 : int.parse(digits));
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
            label: 'Use maximum eligible coins',
            child: InkWell(
              onTap: () => widget.controller.max(),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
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
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _QuickAmounts extends StatelessWidget {
  const _QuickAmounts({required this.convert, required this.onSelect});
  final CoinConvertState convert;
  final ValueChanged<num> onSelect;

  @override
  Widget build(BuildContext context) {
    final presets = WalletSeed.coinCashPresets;
    return SizedBox(
      height: 26,
      child: Row(
        children: [
          for (var i = 0; i < presets.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _QuickChip(
                preset: presets[i],
                selected: convert.amount == presets[i],
                onTap: () => onSelect(presets[i]),
              ),
            ),
          ],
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

// ------------------------------------------------------------- Destination

class _DestinationBox extends StatelessWidget {
  const _DestinationBox();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 16, right: 14),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: vh.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '₦  NGN Wallet',
                    style: coinInter(vh.textPrimary, 10.5, FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Nigerian Naira',
                    style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: vh.textSecondary,
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Quote card

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.convert});
  final CoinConvertState convert;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final label = coinInter(vh.textSecondary, 8.5, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 9.5, FontWeight.w600);
    return Container(
      height: 150,
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 1),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Column(
        children: [
          _QuoteRow(
            label: 'Coins to Deduct',
            value: coinCoins(convert.amount),
            labelStyle: label,
            valueStyle: value,
          ),
          _QuoteRow(
            label: 'Conversion Rate',
            value: '1 Coin = ₦${coinRate(convert.rate)}',
            labelStyle: label,
            valueStyle: value,
          ),
          _QuoteRow(
            label: 'Cash to Receive',
            value: coinNaira(convert.cashToReceive),
            labelStyle: label,
            valueStyle: coinInter(
              dark ? const Color(0xFF4ADE80) : _green,
              11.5,
              FontWeight.w700,
            ),
          ),
          _QuoteRow(
            label: 'Conversion Fee (${coinFeePercent(convert.feePercent)}%)',
            value: coinNaira(convert.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          _QuoteRow(
            label: 'Net Cash Amount',
            value: coinNaira(convert.netCash),
            labelStyle: label,
            valueStyle: coinInter(vh.textPrimary, 10, FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _QuoteRow extends StatelessWidget {
  const _QuoteRow({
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
      height: 27,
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
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 152),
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

// ------------------------------------------------------------- Actions

class _Actions extends StatelessWidget {
  const _Actions({
    required this.convert,
    required this.onCancel,
    required this.onContinue,
  });
  final CoinConvertState convert;
  final VoidCallback onCancel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final enabled = convert.canConvert;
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
                    child: Text(
                      'Cancel',
                      style: coinInter(vh.textPrimary, 10, FontWeight.w600),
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
        ],
      ),
    );
  }
}
