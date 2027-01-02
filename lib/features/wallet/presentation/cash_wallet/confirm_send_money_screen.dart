// 25a · Send Money – Confirmation — Figma frame 49:6169 (screen 390 x 844).
// Source wallet, recipient, amount and fee come from cashSendProvider.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../vocalhive/presentation/shell/create_sheet.dart';
import '../../data/wallet_seed.dart';
import '../../domain/wallet_models.dart';
import '../coin_wallet/coin_wallet_chrome.dart';
import '../providers/wallet_controller.dart';

const _white = Colors.white;
const _linkBlue = Color(0xFF1558E8);
const _heroLabel = Color(0xFFCFE0FF);
const _green = Color(0xFF16A34A);
const _ctaGradient = [Color(0xFF0A3BD0), Color(0xFF1F6FFF)];

class ConfirmSendMoneyScreen extends ConsumerStatefulWidget {
  const ConfirmSendMoneyScreen({super.key});

  @override
  ConsumerState<ConfirmSendMoneyScreen> createState() =>
      _ConfirmSendMoneyScreenState();
}

class _ConfirmSendMoneyScreenState
    extends ConsumerState<ConfirmSendMoneyScreen> {
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final send = ref.watch(cashSendProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    // 28's hide-balance toggle also hides the balance here.
    final visible = ref.watch(walletControllerProvider).balanceVisible;

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    void back() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.sendMoney);
      }
    }

    void confirm() {
      if (_sent) return;
      final messenger = ScaffoldMessenger.of(context);
      final outcome = ref.read(cashSendProvider.notifier).confirmSend();
      if (outcome == CashSendOutcome.notEnoughCash) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Not enough cash to send.')),
          );
        return;
      }
      _sent = true;
      messenger.hideCurrentSnackBar();
      context.pushReplacement(
        outcome == CashSendOutcome.sent
            ? Routes.sendMoneySuccess
            : Routes.sendMoneyFailed,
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
                    final height = constraints.maxHeight < 564
                        ? constraints.maxHeight
                        : 564.0;
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: double.infinity,
                        height: height,
                        child: _ConfirmSheet(
                          send: send,
                          visible: visible,
                          onClose: back,
                          onConfirm: confirm,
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
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.send,
    required this.visible,
    required this.onClose,
    required this.onConfirm,
    required this.onBack,
  });

  final CashSendState send;
  final bool visible;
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
                            'Confirm Transfer',
                            style: coinInter(
                                vh.textPrimary, 16, FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Check the details before you send money.',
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
              const SizedBox(height: 11),
              _HeroCard(send: send),
              const SizedBox(height: 14),
              _DetailsCard(send: send, visible: visible),
              const SizedBox(height: 14),
              _SecureBox(send: send),
              const SizedBox(height: 16),
              _ConfirmButton(onTap: onConfirm),
              const SizedBox(height: 10),
              _BackLink(onTap: onBack),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Hero card

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.send});
  final CashSendState send;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: _ctaGradient),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'You are sending',
              style: coinInter(_heroLabel, 8, FontWeight.w500),
            ),
          ),
          const SizedBox(height: 4.3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              coinNaira(send.amount),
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
  const _DetailsCard({required this.send, required this.visible});
  final CashSendState send;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final description = send.description.trim();
    return Container(
      height: 174,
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
          const SizedBox(height: 13),
          _DetailRow(
            label: 'From',
            value: 'NGN Wallet · '
                '${visible ? coinNaira(send.available) : coinHidden(WalletSeed.currencies.first)}',
          ),
          _DetailRow(label: 'To', value: send.recipient.confirmLabel),
          _DetailRow(
            label: 'Description',
            value: description.isEmpty ? 'No description' : description,
          ),
          _DetailRow(
            label: 'Transaction Fee',
            value: coinNaira(send.fee),
          ),
          _DetailRow(
            label: 'Total Deduction',
            value: coinNaira(send.total),
            valueStyle: coinInter(vh.textPrimary, 10.5, FontWeight.w700),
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
    this.valueStyle,
  });
  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 28,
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
            width: 202,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: valueStyle ??
                    coinInter(vh.textPrimary, 8.5, FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Secure box

class _SecureBox extends StatelessWidget {
  const _SecureBox({required this.send});
  final CashSendState send;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = send.target == CashSendTarget.vocalhiveUser
        ? 'Recipient is verified on Vocalhive.'
        : 'Bank account details are verified.';
    return Container(
      height: 46,
      padding: const EdgeInsets.only(left: 6, right: 12),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Icon(
              Icons.gpp_good_rounded,
              size: 18,
              color: dark ? const Color(0xFF4ADE80) : _green,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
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
                    subtitle,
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

// ------------------------------------------------------------ Confirm button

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
          height: 48,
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
                      const SizedBox(width: 10),
                      Text(
                        'Confirm Transfer',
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
      button: true,
      label: 'Back to edit',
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
                padding: const EdgeInsets.only(top: 6),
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
