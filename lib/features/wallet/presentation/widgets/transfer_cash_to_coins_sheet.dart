import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_format.dart';
import '../../domain/entities/wallet_models.dart';
import '../../domain/repositories/wallet_repository.dart';
import 'wallet_widgets.dart';

/// Opens the "Transfer Cash to Coins" bottom sheet (Figma node 49:5077).
Future<void> showTransferCashToCoinsSheet(
  BuildContext context,
  WalletSummary summary,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => TransferCashToCoinsSheet(summary: summary),
  );
}

/// Bottom sheet that converts a cash amount into Vocalhive Coins.
class TransferCashToCoinsSheet extends StatefulWidget {
  const TransferCashToCoinsSheet({super.key, required this.summary});

  final WalletSummary summary;

  @override
  State<TransferCashToCoinsSheet> createState() =>
      _TransferCashToCoinsSheetState();
}

class _TransferCashToCoinsSheetState extends State<TransferCashToCoinsSheet> {
  static const List<int> _quickAmounts = [1000, 2000, 5000, 10000];

  late final TextEditingController _amountController;
  bool _isSubmitting = false;

  double get _rate =>
      widget.summary.coinRate > 0 ? widget.summary.coinRate : 0.95;

  @override
  void initState() {
    super.initState();
    final cash = widget.summary.cashBalance;
    final initial = cash >= 5000
        ? 5000
        : (cash >= 1 ? cash.floor() : 0);
    _amountController = TextEditingController(
      text: initial > 0 ? formatGrouped(initial) : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double get _amount {
    final digits = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(digits) ?? 0;
  }

  int get _coins => _amount <= 0 ? 0 : (_amount / _rate).floor();

  void _setAmount(int value) {
    final grouped = formatGrouped(value);
    _amountController.value = TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: grouped.length),
    );
    setState(() {});
  }

  void _onAmountChanged(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    final grouped = digits.isEmpty
        ? ''
        : formatGrouped(int.tryParse(digits) ?? 0);
    if (grouped != value) {
      _amountController.value = TextEditingValue(
        text: grouped,
        selection: TextSelection.collapsed(offset: grouped.length),
      );
    }
    setState(() {});
  }

  Future<void> _continue() async {
    if (_isSubmitting) return;
    final amount = _amount;
    if (amount <= 0) {
      showWalletInfo(context, 'Enter an amount to transfer.');
      return;
    }
    if (amount > widget.summary.cashBalance) {
      showWalletInfo(context, 'Amount is more than your available balance.');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isSubmitting = true);

    try {
      final result = await sl<WalletRepository>().transferCashToCoins(
        amount: amount,
      );
      if (!mounted) return;
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Transfer successful. '
              '${formatGrouped(result.coinsReceived)} coins added.',
            ),
          ),
        );
    } on ApiException catch (error) {
      if (!mounted) return;
      showWalletInfo(context, error.message);
    } catch (_) {
      if (!mounted) return;
      showWalletInfo(context, 'Could not complete the transfer. Try again.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = _amount;
    final cashText = formatNaira(amount);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Transfer Cash to Coins',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            height: 1.2,
                          ),
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.body,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Convert your cash balance into Vocalhive Coins.',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: AppColors.body,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F6FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Available Cash Balance',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  color: AppColors.body,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.summary.availableBalanceText,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'NGN Wallet',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Amount to Transfer',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.blue,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.blueSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _NgnFlag(),
                              SizedBox(width: 5),
                              Text(
                                'NGN',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.blue,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 14,
                                color: AppColors.blue,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: _onAmountChanged,
                            cursorColor: AppColors.blue,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              height: 1.1,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              _setAmount(widget.summary.cashBalance.floor()),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            child: Text(
                              'MAX',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.blue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final quick in _quickAmounts) ...[
                        Expanded(
                          child: _QuickAmountChip(
                            label: '₦${formatGrouped(quick)}',
                            selected: amount == quick,
                            onTap: () => _setAmount(quick),
                          ),
                        ),
                        if (quick != _quickAmounts.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mist,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(label: 'Cash Amount', value: cashText),
                        const Divider(height: 1, color: AppColors.border),
                        _SummaryRow(
                          label: 'Conversion Rate',
                          value: widget.summary.coinRateText,
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        _SummaryRow(
                          label: 'Coins to Receive',
                          value: '${formatGrouped(_coins)} Coins',
                          color: AppColors.orange,
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        const _SummaryRow(
                          label: 'Applicable Fees',
                          value: '₦0.00',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Rate is indicative and locked when you continue.',
                    style: TextStyle(fontSize: 8.5, color: AppColors.hint),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: _SheetButton(
                          label: 'Cancel',
                          background: AppColors.mist,
                          foreground: AppColors.ink,
                          onTap: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 6,
                        child: _SheetButton(
                          label: _isSubmitting ? 'Processing...' : 'Continue',
                          background: AppColors.blue,
                          foreground: Colors.white,
                          isLoading: _isSubmitting,
                          onTap: _continue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NgnFlag extends StatelessWidget {
  const _NgnFlag();

  @override
  Widget build(BuildContext context) {
    Widget stripe(Color color) => Expanded(
          child: Container(color: color),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        width: 16,
        height: 11,
        child: Row(
          children: [
            stripe(const Color(0xFF008751)),
            stripe(Colors.white),
            stripe(const Color(0xFF008751)),
          ],
        ),
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.blue : AppColors.blueSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.blue,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.color = AppColors.ink,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 9.5, color: AppColors.body),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading) ...[
              const SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
