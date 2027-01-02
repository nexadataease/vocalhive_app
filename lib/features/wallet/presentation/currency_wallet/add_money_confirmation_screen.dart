// 29a · Add Money – Confirmation — Figma frame 49:7163 (screen 390 x 844).
// A bottom sheet over 19 · Main Wallet Dashboard. The payment comes from
// addMoneyPaymentProvider and is made by Continue on 29 · Add Money. No
// money is added yet: "I Have Made the Transfer" adds it once and opens
// 29b · Add Money – Payment Successful.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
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
const _heroLabel = Color(0xFFCFE0FF);
const _ctaStart = Color(0xFF0A3BD0);
const _ctaEnd = Color(0xFF1F6FFF);

class AddMoneyConfirmationScreen extends ConsumerStatefulWidget {
  const AddMoneyConfirmationScreen({super.key});

  @override
  ConsumerState<AddMoneyConfirmationScreen> createState() =>
      _AddMoneyConfirmationScreenState();
}

class _AddMoneyConfirmationScreenState
    extends ConsumerState<AddMoneyConfirmationScreen> {
  // True after the button ran, so a fast double tap opens 29b once. This
  // screen is replaced by 29b, so the flag never needs a reset.
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final payment = ref.watch(addMoneyPaymentProvider);
    final unread = ref.watch(unreadNotificationsProvider);

    void openTab(int index) {
      const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
      context.go(tabs[index]);
    }

    // Close and "Cancel Payment" both go back to 29 · Add Money.
    void edit() => context.go(Routes.addMoney);

    void madeTransfer() {
      if (_sending) return;
      final done = ref.read(addMoneyProvider.notifier).complete();
      if (done == null) return;
      _sending = true;
      context.pushReplacement(Routes.addMoneySuccess);
    }

    if (payment == null) {
      // No top-up started in this session: go back to 29 · Add Money.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.addMoney);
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
                const Positioned.fill(
                  child: ColoredBox(color: Color.fromRGBO(11, 31, 75, 0.82)),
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
                          payment: payment,
                          onClose: edit,
                          onMadeTransfer: madeTransfer,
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
    required this.payment,
    required this.onClose,
    required this.onMadeTransfer,
  });

  final AddMoneyPayment payment;
  final VoidCallback onClose;
  final VoidCallback onMadeTransfer;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ngn = WalletSeed.currencies.first;
    final link = dark ? vh.brandElectric : _linkBlue;
    final mutedCard = dark ? vh.bgSurface : _card;
    final mutedBorder = dark ? vh.border : _cardBorder;
    final bankBg = dark ? vh.bgSurfaceBlue : _softBlue;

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
                              'Confirm Payment',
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
                              'Review your funding details before you pay.',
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
                      right: -6,
                      top: -12,
                      child: Semantics(
                        container: true,
                        button: true,
                        excludeSemantics: true,
                        label: 'Close',
                        onTap: onClose,
                        child: InkWell(
                          onTap: onClose,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: vh.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Total payable hero card.
              Container(
                height: 76,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [_ctaStart, _ctaEnd],
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Total Payable',
                        style: coinInter(_heroLabel, 8, FontWeight.w500),
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        coinMoney(ngn, payment.total),
                        style: coinInter(_white, 24, FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Funding details card.
              Container(
                height: 142,
                width: double.infinity,
                // The 1 px border adds 1 px inside; trim the padding to keep
                // the rows inside the 142 px card.
                padding: const EdgeInsets.only(left: 15, right: 13),
                decoration: BoxDecoration(
                  color: mutedCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: mutedBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    _DetailRow(
                      label: 'Wallet',
                      value: 'NGN Wallet',
                      labelStyle: coinInter(
                        vh.textSecondary,
                        8.5,
                        FontWeight.w400,
                      ),
                      valueStyle: coinInter(
                        vh.textPrimary,
                        8.5,
                        FontWeight.w600,
                      ),
                    ),
                    _DetailRow(
                      label: 'Amount',
                      value: coinMoney(ngn, payment.amount),
                      labelStyle: coinInter(
                        vh.textSecondary,
                        8.5,
                        FontWeight.w400,
                      ),
                      valueStyle: coinInter(
                        vh.textPrimary,
                        8.5,
                        FontWeight.w600,
                      ),
                    ),
                    _DetailRow(
                      label: 'Fee',
                      value: coinMoney(ngn, payment.fee),
                      labelStyle: coinInter(
                        vh.textSecondary,
                        8.5,
                        FontWeight.w400,
                      ),
                      valueStyle: coinInter(
                        vh.textPrimary,
                        8.5,
                        FontWeight.w600,
                      ),
                    ),
                    _DetailRow(
                      label: 'Funding Method',
                      value: payment.method.label,
                      labelStyle: coinInter(
                        vh.textSecondary,
                        8.5,
                        FontWeight.w400,
                      ),
                      valueStyle: coinInter(
                        vh.textPrimary,
                        8.5,
                        FontWeight.w600,
                      ),
                    ),
                    _DetailRow(
                      label: 'Reference',
                      value: payment.reference,
                      labelStyle: coinInter(
                        vh.textSecondary,
                        8.5,
                        FontWeight.w400,
                      ),
                      valueStyle: coinInter(
                        vh.textPrimary,
                        8.5,
                        FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Receiving account.
              Container(
                height: 78,
                width: double.infinity,
                padding: const EdgeInsets.only(left: 14, right: 14, top: 10),
                decoration: BoxDecoration(
                  color: bankBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Transfer to this account',
                        style: coinInter(link, 8.5, FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        WalletSeed.addMoneyBankName,
                        style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Account: ${WalletSeed.addMoneyAccountNumber}',
                        style: coinInter(vh.textPrimary, 9.5, FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Use reference ${payment.reference} as narration.',
                        style: coinInter(
                          vh.textSecondary,
                          7,
                          FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // "I Have Made the Transfer" button.
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: 'I Have Made the Transfer',
                onTap: onMadeTransfer,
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
                      borderRadius: BorderRadius.circular(14),
                      onTap: onMadeTransfer,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'I Have Made the Transfer',
                            style: coinInter(_white, 10.5, FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Semantics(
                container: true,
                button: true,
                excludeSemantics: true,
                label: 'Cancel Payment',
                onTap: onClose,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onClose,
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Cancel Payment',
                              style: coinInter(
                                vh.textSecondary,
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
              ),
              const SizedBox(height: 56),
            ],
          ),
        ),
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
