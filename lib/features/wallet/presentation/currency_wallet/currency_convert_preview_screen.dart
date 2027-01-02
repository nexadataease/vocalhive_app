// 26a · Converter – Preview & Confirm — Figma frame 49:6516
// (screen 390 x 844). The quote comes from currencyConverterProvider.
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
const _green = Color(0xFF16A34A);
const _handle = Color(0xFFD5DCEC);
const _gold = Color(0xFFFFD76A);
const _heroLabel = Color(0xFFCFE0FF);
const _noteBg = Color(0xFFFFF4E0);
const _noteText = Color(0xFF8A5A00);
const _linkBlue = Color(0xFF1558E8);
const _ctaGradient = [Color(0xFF0A3BD0), Color(0xFF1F6FFF)];

class CurrencyConvertPreviewScreen extends ConsumerStatefulWidget {
  const CurrencyConvertPreviewScreen({super.key});

  @override
  ConsumerState<CurrencyConvertPreviewScreen> createState() =>
      _CurrencyConvertPreviewScreenState();
}

class _CurrencyConvertPreviewScreenState
    extends ConsumerState<CurrencyConvertPreviewScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(currencyConverterProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void wallet() => context.go(Routes.wallet);

    void backToEdit() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.currencyConverter);
      }
    }

    void confirm() {
      if (_busy) return;
      final messenger = ScaffoldMessenger.of(context);
      final error =
          ref.read(currencyConverterProvider.notifier).confirmConversion();
      if (error != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
        return;
      }
      _busy = true;
      messenger.hideCurrentSnackBar();
      context.pushReplacement(Routes.currencyConvertSuccess);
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
                    final height = constraints.maxHeight < 574
                        ? constraints.maxHeight
                        : 574.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _PreviewSheet(
                          state: state,
                          onClose: wallet,
                          onBack: backToEdit,
                          onConfirm: confirm,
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

class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({
    required this.state,
    required this.onClose,
    required this.onBack,
    required this.onConfirm,
  });

  final CurrencyConverterState state;
  final VoidCallback onClose;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? const Color(0xFF4ADE80) : _green;
    final noteText = dark ? _gold : _noteText;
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
                          'Preview Conversion',
                          coinInter(vh.textPrimary, 16, FontWeight.w700),
                        ),
                        const SizedBox(height: 5),
                        _fitText(
                          'Confirm the rate before you convert.',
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
                      onTap: onClose,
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
              const SizedBox(height: 11.5),
              _PairCard(state: state),
              const SizedBox(height: 12),
              _DetailsCard(state: state, green: green),
              const SizedBox(height: 12),
              Container(
                height: 40,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: dark ? _gold.withValues(alpha: 0.16) : _noteBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 14,
                      top: 11,
                      width: 166,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Rate is indicative until you confirm.',
                          style: coinInter(noteText, 8, FontWeight.w600),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      top: 12,
                      width: 138,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Locked for 30 seconds',
                          style: coinInter(noteText, 7.5, FontWeight.w400),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                button: true,
                label: 'Confirm Conversion',
                child: Container(
                  height: 48,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(colors: _ctaGradient),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onConfirm,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_rounded,
                                size: 16,
                                color: _white,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Confirm Conversion',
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
              const SizedBox(height: 10),
              Semantics(
                button: true,
                label: 'Back to edit',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: double.infinity,
                      height: 34,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Back to edit',
                              style: coinInter(link, 9, FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 94),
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

// ------------------------------------------------------------------ Pair card

class _PairCard extends StatelessWidget {
  const _PairCard({required this.state});

  final CurrencyConverterState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: _ctaGradient),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 14,
            top: 12,
            child: Text(
              'You convert',
              style: coinInter(_heroLabel, 8, FontWeight.w500),
            ),
          ),
          Positioned(
            left: 14,
            top: 25,
            width: 136,
            height: 22,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                coinMoney(state.from, state.amount),
                style: coinInter(_white, 17, FontWeight.w700),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 12,
            width: 146,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                'You receive',
                style: coinInter(_heroLabel, 8, FontWeight.w500),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 27,
            width: 146,
            height: 22,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                coinMoney(state.to, state.received),
                style: coinInter(_gold, 17, FontWeight.w700),
              ),
            ),
          ),
          const Positioned(
            left: 152,
            top: 40,
            child: Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: _white,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Details card

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.state, required this.green});

  final CurrencyConverterState state;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8.5, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    return Container(
      height: 142,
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
          const SizedBox(height: 10),
          _DetailRow(
            label: 'From',
            value: '${state.from.code} · ${state.from.name}',
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'To',
            value: '${state.to.code} · ${state.to.name}',
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'Exchange Rate',
            value:
                '1 ${state.from.code} = ${coinCurrencyRate(state.rate)} ${state.to.code}',
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'Conversion Fee',
            value: coinMoney(state.from, state.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          _DetailRow(
            label: 'Final Amount',
            value: coinMoney(state.to, state.received),
            labelStyle: label,
            valueStyle: coinInter(green, 10.5, FontWeight.w700),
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
            width: 192,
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
