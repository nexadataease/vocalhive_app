// 26 · Currency Converter — Figma frame 49:6415 (screen 390 x 844).
// Rates, currencies and the amount come from currencyConverterProvider.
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
const _green = Color(0xFF16A34A);
const _handle = Color(0xFFD5DCEC);
const _fieldBorder = Color(0xFFE3E9F5);
const _fromCard = Color(0xFFE7EFFF);

class CurrencyConverterScreen extends ConsumerWidget {
  const CurrencyConverterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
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
                    final height = constraints.maxHeight < 584
                        ? constraints.maxHeight
                        : 584.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: const _ConverterSheet(),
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

class _ConverterSheet extends ConsumerWidget {
  const _ConverterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(currencyConverterProvider);
    final controller = ref.read(currencyConverterProvider.notifier);
    // 28's hide-balance toggle also hides the wallet balance here.
    final visible = ref.watch(walletControllerProvider).balanceVisible;
    final green = dark ? const Color(0xFF4ADE80) : _green;

    void cancel() {
      FocusScope.of(context).unfocus();
      context.go(Routes.wallet);
    }

    void preview() {
      FocusScope.of(context).unfocus();
      final current = ref.read(currencyConverterProvider);
      if (current.amount <= 0) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Enter an amount to convert.')),
          );
        return;
      }
      if (!current.canContinue) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Not enough ${current.from.code} balance.')),
          );
        return;
      }
      if (current.received <= 0) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('This amount is too small to convert.'),
            ),
          );
        return;
      }
      context.push(Routes.currencyConvertPreview);
    }

    Future<void> pickFrom() => _pickCurrency(
          context,
          title: 'Convert from',
          selected: state.from,
          onPick: controller.selectFrom,
        );

    Future<void> pickTo() => _pickCurrency(
          context,
          title: 'Convert to',
          selected: state.to,
          onPick: controller.selectTo,
        );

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fitText(
                          'Currency Converter',
                          coinInter(vh.textPrimary, 16, FontWeight.w700),
                        ),
                        const SizedBox(height: 5),
                        _fitText(
                          'Convert between supported currencies.',
                          coinInter(vh.textSecondary, 8.5, FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'Close',
                    child: InkWell(
                      onTap: cancel,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8, top: 2, bottom: 10),
                        child: Transform.translate(
                          offset: const Offset(-2, -4),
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
              const SizedBox(height: 9.5),
              _FromCard(
                state: state,
                dark: dark,
                visible: visible,
                onPick: pickFrom,
              ),
              SizedBox(
                height: 56,
                child: Center(
                  child: Semantics(
                    button: true,
                    label: 'Swap currencies',
                    child: Material(
                      color: vh.brandBlue,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: controller.swap,
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.swap_vert_rounded,
                            size: 16,
                            color: _white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _ToCard(
                state: state,
                dark: dark,
                green: green,
                onPick: pickTo,
              ),
              const SizedBox(height: 10),
              _RateCard(state: state, green: green),
              const SizedBox(height: 8),
              _FinalBox(
                label: 'Final Amount to Receive',
                value: coinMoney(state.to, state.received),
                green: green,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: _SheetButton(
                      label: 'Cancel',
                      background: dark ? vh.bgSurface : const Color(0xFFF4F7FD),
                      foreground: dark ? vh.textPrimary : const Color(0xFF0B1F4B),
                      onTap: cancel,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SheetButton(
                      label: 'Preview Conversion',
                      background: vh.brandBlue,
                      foreground: _white,
                      onTap: preview,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _fitText(String text, TextStyle style) {
  return FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(text, style: style),
  );
}

// ------------------------------------------------------------------ From card

class _FromCard extends StatelessWidget {
  const _FromCard({
    required this.state,
    required this.dark,
    required this.visible,
    required this.onPick,
  });

  final CurrencyConverterState state;
  final bool dark;
  final bool visible;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final from = state.from;
    return Container(
      height: 96,
      width: double.infinity,
      decoration: BoxDecoration(
        color: dark ? vh.bgSurfaceBlue : _fromCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 10,
            child: Text(
              'FROM',
              style: coinInter(vh.textSecondary, 7.5, FontWeight.w700),
            ),
          ),
          Positioned(
            left: 14,
            top: 26,
            child: _CurrencySelector(
              currency: from,
              dark: dark,
              label: 'From currency',
              onTap: onPick,
            ),
          ),
          Positioned(
            left: 146,
            top: 38,
            child: Text(
              from.name,
              style: coinInter(vh.textSecondary, 8, FontWeight.w400),
            ),
          ),
          const Positioned(left: 14, top: 65, child: _FromAmountField()),
          Positioned(
            right: 14,
            top: 76,
            width: 172,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                'Balance '
                '${visible ? coinMoney(from, state.balanceOf(from)) : coinHidden(from)}',
                style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows "₦50,000.00" at rest; tap to edit the whole source amount.
class _FromAmountField extends ConsumerStatefulWidget {
  const _FromAmountField();

  @override
  ConsumerState<_FromAmountField> createState() => _FromAmountFieldState();
}

class _FromAmountFieldState extends ConsumerState<_FromAmountField> {
  late final TextEditingController _text;
  late final FocusNode _focus;
  bool _editing = false;

  static String _format(int value) =>
      value <= 0 ? '' : VhFormat.thousands(value);

  @override
  void initState() {
    super.initState();
    final amount = ref.read(currencyConverterProvider).amount;
    _text = TextEditingController(text: _format(amount));
    _focus = FocusNode()..addListener(_onFocus);
  }

  void _onFocus() {
    if (_focus.hasFocus == _editing) return;
    setState(() => _editing = _focus.hasFocus);
    if (_focus.hasFocus) {
      final amount = ref.read(currencyConverterProvider).amount;
      final next = _format(amount);
      _text.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(currencyConverterProvider);
    final from = state.from;
    final style = coinInter(vh.textPrimary, 20, FontWeight.w700);
    if (!_editing) {
      return Semantics(
        button: true,
        label: 'Source amount',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _editing = true),
          child: SizedBox(
            width: 150,
            height: 28,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(coinMoney(from, state.amount), style: style),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: 150,
      height: 28,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(from.symbol, style: style),
          Expanded(
            child: TextField(
              controller: _text,
              focusNode: _focus,
              autofocus: true,
              onSubmitted: (_) => _focus.unfocus(),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: const [CoinAmountFormatter()],
              onChanged: (value) {
                final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                ref
                    .read(currencyConverterProvider.notifier)
                    .setAmount(digits.isEmpty ? 0 : int.parse(digits));
              },
              style: style,
              decoration: coinPlainField(
                hintText: '0',
                hintStyle: coinInter(vh.textMuted, 20, FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- To card

class _ToCard extends StatelessWidget {
  const _ToCard({
    required this.state,
    required this.dark,
    required this.green,
    required this.onPick,
  });

  final CurrencyConverterState state;
  final bool dark;
  final Color green;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final to = state.to;
    return Container(
      height: 96,
      width: double.infinity,
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 10,
            child: Text(
              'TO',
              style: coinInter(vh.textSecondary, 7.5, FontWeight.w700),
            ),
          ),
          Positioned(
            left: 14,
            top: 26,
            child: _CurrencySelector(
              currency: to,
              dark: dark,
              label: 'To currency',
              onTap: onPick,
            ),
          ),
          Positioned(
            left: 146,
            top: 38,
            child: Text(
              to.name,
              style: coinInter(vh.textSecondary, 8, FontWeight.w400),
            ),
          ),
          Positioned(
            left: 14,
            top: 66,
            width: 160,
            height: 26,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                coinMoney(to, state.received),
                style: coinInter(green, 20, FontWeight.w700),
              ),
            ),
          ),
          Positioned(
            left: 176,
            top: 76,
            width: 152,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                'Converted Amount',
                style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencySelector extends StatelessWidget {
  const _CurrencySelector({
    required this.currency,
    required this.dark,
    required this.label,
    required this.onTap,
  });

  final CurrencyInfo currency;
  final bool dark;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: '$label ${currency.code}',
      child: Material(
        color: dark ? vh.bgBase : _white,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: 120,
            height: 34,
            padding: const EdgeInsets.only(left: 6, right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: dark ? vh.border : _fieldBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Color(currency.colorValue),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      currency.code,
                      style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 12,
                  color: vh.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Rate card

class _RateCard extends StatelessWidget {
  const _RateCard({required this.state, required this.green});

  final CurrencyConverterState state;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8.5, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    return Container(
      height: 124,
      width: double.infinity,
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
          const SizedBox(height: 11),
          _RateRow(
            label: 'Exchange Rate',
            value: '1 ${state.from.code} = ${coinCurrencyRate(state.rate)} ${state.to.code}',
            labelStyle: label,
            valueStyle: value,
          ),
          _RateRow(
            label: 'Rate Source',
            value: WalletSeed.currencyRateSource,
            labelStyle: label,
            valueStyle: value,
          ),
          _RateRow(
            label: 'Last Updated',
            value: coinReceiptDate(state.updatedAt),
            labelStyle: label,
            valueStyle: value,
          ),
          _RateRow(
            label: 'Conversion Fee (${WalletSeed.currencyFeePercent.toInt()}%)',
            value: coinMoney(state.from, state.fee),
            labelStyle: label,
            valueStyle: value,
          ),
        ],
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  const _RateRow({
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
      height: 26,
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

// ----------------------------------------------------------------- Final box

class _FinalBox extends StatelessWidget {
  const _FinalBox({
    required this.label,
    required this.value,
    required this.green,
  });

  final String label;
  final String value;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 42,
      width: double.infinity,
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: vh.border),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 15,
            top: 12,
            width: 142,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: coinInter(vh.textPrimary, 8.5, FontWeight.w600),
              ),
            ),
          ),
          Positioned(
            right: 13,
            top: 8,
            width: 162,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: coinInter(green, 12, FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- Buttons

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: coinInter(foreground, 10, FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Currency picker

Future<void> _pickCurrency(
  BuildContext context, {
  required String title,
  required CurrencyInfo selected,
  required ValueChanged<CurrencyInfo> onPick,
}) async {
  final picked = await showModalBottomSheet<CurrencyInfo>(
    context: context,
    backgroundColor: context.vh.bgBase,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final vh = sheetContext.vh;
      final currencies = WalletSeed.currencies;
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: vh.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(title, style: coinInter(vh.textPrimary, 16, FontWeight.w700)),
              const SizedBox(height: 12),
              for (var i = 0; i < currencies.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _CurrencyRow(
                  currency: currencies[i],
                  selected: currencies[i].code == selected.code,
                  onTap: () => Navigator.of(sheetContext).pop(currencies[i]),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
  if (picked != null) onPick(picked);
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.currency,
    required this.selected,
    required this.onTap,
  });

  final CurrencyInfo currency;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      selected: selected,
      label: '${currency.code} ${currency.name}',
      child: Material(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 56,
            padding: const EdgeInsets.only(left: 10, right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: vh.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color(currency.colorValue),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    currency.symbol,
                    style: coinInter(_white, 12, FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currency.code,
                        style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currency.name,
                        style:
                            coinInter(vh.textSecondary, 8, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: dark ? vh.brandElectric : vh.brandBlue,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
