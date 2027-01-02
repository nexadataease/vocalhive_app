// 24a · Send Coins – Confirm & Authenticate — Figma frame 49:5887
// (screen 390 x 844). Recipient, amount and fee come from coinSendProvider.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../domain/wallet_models.dart';
import '../providers/wallet_controller.dart';
import 'coin_wallet_chrome.dart';

const _white = Colors.white;
const _amber = Color(0xFFF5A623);
const _green = Color(0xFF16A34A);
const _lightBlue = Color(0xFFE7EFFF);
const _linkBlue = Color(0xFF1558E8);
const _ctaGradient = [Color(0xFF0A3BD0), Color(0xFF1F6FFF)];

class ConfirmSendScreen extends ConsumerStatefulWidget {
  const ConfirmSendScreen({super.key});

  @override
  ConsumerState<ConfirmSendScreen> createState() => _ConfirmSendScreenState();
}

class _ConfirmSendScreenState extends ConsumerState<ConfirmSendScreen> {
  final _pin = TextEditingController();
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    _pin.addListener(_onPinChanged);
  }

  void _onPinChanged() => setState(() {});

  @override
  void dispose() {
    _pin.removeListener(_onPinChanged);
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final send = ref.watch(coinSendProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void back() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.sendCoins);
      }
    }

    void confirm() {
      if (_sent) return;
      final messenger = ScaffoldMessenger.of(context);
      final error =
          ref.read(coinSendProvider.notifier).confirmSendWithPin(_pin.text);
      if (error != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
        _pin.clear();
        return;
      }
      _sent = true;
      messenger.hideCurrentSnackBar();
      context.pushReplacement(Routes.sendSuccess);
    }

    void biometric() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Fingerprint or Face ID is coming soon.'),
          ),
        );
    }

    if (send.selected == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.coinWallet);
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
                Positioned.fill(
                  child: Semantics(
                    button: true,
                    label: 'Close Confirm Transfer',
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
                    final height = constraints.maxHeight < 514
                        ? constraints.maxHeight
                        : 514.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _ConfirmSheet(
                          send: send,
                          pin: _pin,
                          onClose: back,
                          onConfirm: confirm,
                          onBiometric: biometric,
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
    required this.send,
    required this.pin,
    required this.onClose,
    required this.onConfirm,
    required this.onBiometric,
  });

  final CoinSendState send;
  final TextEditingController pin;
  final VoidCallback onClose;
  final VoidCallback onConfirm;
  final VoidCallback onBiometric;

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
                            'Confirm & Authenticate',
                            style: coinInter(
                                vh.textPrimary, 16, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Review the transfer, then enter your transaction PIN.',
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
              _RecipientCard(recipient: send.selected!),
              const SizedBox(height: 12),
              _SummaryCard(send: send),
              const SizedBox(height: 16),
              Text(
                'Enter Transaction PIN',
                style: coinInter(vh.textPrimary, 9, FontWeight.w600),
              ),
              const SizedBox(height: 7),
              _PinBoxes(pin: pin),
              const SizedBox(height: 14),
              _BioBox(onTap: onBiometric),
              const SizedBox(height: 16),
              _ConfirmButton(onTap: onConfirm),
              const SizedBox(height: 8),
              Semantics(
                button: true,
                label: 'Cancel',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onClose,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Cancel',
                              style: coinInter(
                                  vh.textSecondary, 9, FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- Recipient card

class _RecipientCard extends StatelessWidget {
  const _RecipientCard({required this.recipient});
  final CoinRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? const Color(0xFF4ADE80) : _green;
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 10, right: 14),
      decoration: BoxDecoration(
        color: dark ? vh.bgSurfaceBlue : _lightBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color(recipient.colorValue),
              shape: BoxShape.circle,
            ),
            child: Text(
              recipient.initial,
              style: coinInter(_white, 10, FontWeight.w700),
            ),
          ),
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
                    '@${recipient.handle} · ${recipient.id}',
                    style: coinInter(vh.textSecondary, 7.5, FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Verified',
            style: coinInter(green, 8.5, FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- Summary card

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.send});
  final CoinSendState send;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final label = coinInter(vh.textSecondary, 8.5, FontWeight.w400);
    final value = coinInter(vh.textPrimary, 8.5, FontWeight.w600);
    return Container(
      height: 118,
      padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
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
            value: send.selected?.name ?? '-',
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Amount',
            value: coinCoins(send.amount),
            labelStyle: label,
            valueStyle: coinInter(_amber, 10, FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Transfer Fee',
            value: coinCoins(send.fee),
            labelStyle: label,
            valueStyle: value,
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Total to Deduct',
            value: coinCoins(send.totalToDeduct),
            labelStyle: label,
            valueStyle: coinInter(vh.textPrimary, 9, FontWeight.w700),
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
  });

  final String label;
  final String value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: Row(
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

// ------------------------------------------------------------------ PIN input

class _PinBoxes extends StatelessWidget {
  const _PinBoxes({required this.pin});

  final TextEditingController pin;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final digits = pin.text;
    final active = digits.length < 4 ? digits.length : -1;
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: vh.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: i == active ? vh.brandBlue : vh.border,
                    ),
                  ),
                  child: i < digits.length
                      ? Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: vh.textPrimary,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: Semantics(
              label: 'Transaction PIN',
              child: TextField(
                controller: pin,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 4,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                showCursor: false,
                enableInteractiveSelection: false,
                style: const TextStyle(color: Colors.transparent, fontSize: 1),
                cursorColor: Colors.transparent,
                decoration: coinPlainField(counterText: ''),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- Biometric box

class _BioBox extends StatelessWidget {
  const _BioBox({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final blue = dark ? vh.brandElectric : _linkBlue;
    return Semantics(
      button: true,
      label: 'Use fingerprint or Face ID instead',
      child: Material(
        color: dark ? vh.bgSurfaceBlue : _lightBlue,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 42,
            child: Row(
              children: [
                const SizedBox(width: 14),
                Icon(Icons.lock_rounded, size: 16, color: blue),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Use fingerprint or Face ID instead',
                      style: coinInter(blue, 8.5, FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Confirm button

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Confirm Transfer',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(colors: _ctaGradient),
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
                      const SizedBox(width: 6),
                      Text(
                        'Confirm Transfer',
                        style: coinInter(_white, 10.5, FontWeight.w700),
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
