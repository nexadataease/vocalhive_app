// 23a · Coins to Cash Confirmation — Figma frame 49:5522 (screen 390 x 844).
// The amount, rate, fee and net cash come from coinConvertProvider.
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
const _ctaGradient = [Color(0xFF0A3BD0), Color(0xFF1F6FFF)];

class ConfirmConvertScreen extends ConsumerWidget {
  const ConfirmConvertScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final convert = ref.watch(coinConvertProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void back() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.convertCoins);
      }
    }

    void confirm() {
      if (!ref.read(coinConvertProvider.notifier).confirmConversion()) return;
      context.pushReplacement(Routes.convertSuccess);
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
                    label: 'Close Confirm Conversion',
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
                    final height = constraints.maxHeight < 534
                        ? constraints.maxHeight
                        : 534.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _ConfirmSheet(
                          convert: convert,
                          onClose: back,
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

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.convert,
    required this.onClose,
    required this.onConfirm,
  });

  final CoinConvertState convert;
  final VoidCallback onClose;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? const Color(0xFF4ADE80) : _green;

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
                            'Confirm Conversion',
                            style: coinInter(
                                vh.textPrimary, 16, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Review your coin-to-cash conversion.',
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
              _DetailsCard(convert: convert, green: green),
              const SizedBox(height: 16),
              _SecureBox(green: green),
              const SizedBox(height: 18),
              _ConfirmButton(enabled: convert.canConvert, onTap: onConfirm),
              const SizedBox(height: 6),
              Semantics(
                button: true,
                label: 'Back to edit',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onClose,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: double.infinity,
                      height: 34,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Back to edit',
                            style: coinInter(
                              dark ? vh.brandElectric : const Color(0xFF1558E8),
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
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Details card

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.convert, required this.green});

  final CoinConvertState convert;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8.5, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 9.5, FontWeight.w600);
    return Container(
      height: 252,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vh.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          _DetailRow(
            label: 'Coins to Deduct',
            value: coinCoins(convert.amount),
            labelStyle: label,
            valueStyle: coinInter(_amber, 10.5, FontWeight.w700),
            height: 13,
          ),
          const SizedBox(height: 19),
          _DetailRow(
            label: 'Destination',
            value: 'NGN Cash Wallet',
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 21),
          _DetailRow(
            label: 'Conversion Rate',
            value: '1 Coin = ₦${coinRate(convert.rate)}',
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 21),
          _DetailRow(
            label: 'Fee (${coinFeePercent(convert.feePercent)}%)',
            value: coinNaira(convert.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 23),
          Container(
            height: 1,
            color: vh.border,
          ),
          const SizedBox(height: 11),
          SizedBox(
            height: 15,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Cash to Receive',
                        style: coinInter(
                            vh.textPrimary, 10, FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 152,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      coinNaira(convert.netCash),
                      style: coinInter(green, 12, FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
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
          const SizedBox(width: 12),
          SizedBox(
            width: 152,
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

// ------------------------------------------------------------- Secure box

class _SecureBox extends StatelessWidget {
  const _SecureBox({required this.green});

  final Color green;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      height: 46,
      padding: const EdgeInsets.fromLTRB(6, 9, 12, 0),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_rounded, size: 18, color: green),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Secured with your transaction PIN',
                    style: coinInter(vh.textPrimary, 8.5, FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Only eligible coins are deducted.',
                    style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Confirm button

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Confirm Conversion',
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(colors: _ctaGradient),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: enabled ? onTap : null,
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
                        const SizedBox(width: 6),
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
      ),
    );
  }
}
