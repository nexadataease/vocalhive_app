// W24 · Updated Vocalhive Wallet Page (frame 230:25272) — main wallet dashboard.
// Balance card with eye toggle, cash / V-Coin balances, quick actions, wallet submenu.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../providers/wallet_controller.dart';

class WalletHomeScreen extends ConsumerWidget {
  const WalletHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    final controller = ref.read(walletControllerProvider.notifier);
    // Never show ₦0 for a balance that has not loaded.
    final unknown = !wallet.loaded;
    return Scaffold(
      appBar: VhTopBar(
        title: 'Wallet',
        subtitle: 'Cash, V-Coins, bills and KYC',
        actions: [
          VhIconButton(
            icon: Icons.history,
            filled: false,
            semanticLabel: 'Wallet history',
            onPressed: () => context.push(Routes.walletHistory),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (wallet.error != null) ...[
            VhBanner(message: wallet.error!, actionLabel: 'Retry', onAction: controller.refresh),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(colors: vh.groupNavy),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Total cash balance', style: VhTypography.caption(vh.white.withValues(alpha: 0.8))),
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: wallet.balanceVisible ? 'Hide balance' : 'Show balance',
                      child: InkWell(
                        onTap: controller.toggleBalanceVisibility,
                        child: Icon(
                          wallet.balanceVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: vh.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  !wallet.balanceVisible ? '₦ ••••••' : unknown ? '₦ –' : VhFormat.naira(wallet.cash),
                  style: VhTypography.h1(vh.white).copyWith(fontSize: 30),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: vh.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.toll_rounded, color: vh.brandGold, size: 20),
                      const SizedBox(width: 8),
                      Text('V-Coin balance', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                      const Spacer(),
                      Text(
                        !wallet.balanceVisible ? '••••' : unknown ? '–' : VhFormat.thousands(wallet.coins),
                        style: VhTypography.cardTitle(vh.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _QuickAction(label: 'Add Money', icon: Icons.add_card, onTap: () => _amountSheet(context, ref, 'Add Money', 'Top up from bank account', (v) => controller.addMoney(v)))),
              const SizedBox(width: 8),
              Expanded(child: _QuickAction(label: 'Withdraw', icon: Icons.account_balance, onTap: () => _amountSheet(context, ref, 'Withdraw', 'Send to linked bank', (v) => controller.withdraw(v)))),
              const SizedBox(width: 8),
              Expanded(child: _QuickAction(label: 'Transfer', icon: Icons.swap_horiz, onTap: () => _transferSheet(context, ref))),
              const SizedBox(width: 8),
              Expanded(child: _QuickAction(label: 'Convert', icon: Icons.currency_exchange, onTap: () => _convertSheet(context, ref))),
            ],
          ),
          const SizedBox(height: 8),
          VhPrimaryButton(
            label: 'Pay Bills & Buy VTU',
            icon: Icons.receipt_long_outlined,
            height: 48,
            onPressed: () => context.push(Routes.bills),
          ),
          const SizedBox(height: 20),
          Text('Wallet menu', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Main wallet', subtitle: 'W24 · Updated Vocalhive Wallet Page', icon: Icons.account_balance_wallet_outlined, onTap: () => context.push('/wallet/screen/W24')),
                VhListTile(title: 'V-Coin wallet', subtitle: 'Buy coins and view coin history', icon: Icons.toll_outlined, onTap: () => context.push('/wallet/screen/W16')),
                VhListTile(title: 'Transfers', subtitle: 'Send cash to another user', icon: Icons.send_outlined, onTap: () => _transferSheet(context, ref)),
                VhListTile(title: 'Convert cash to V-Coins', subtitle: '1 V-Coin = ₦100 (demo rate)', icon: Icons.currency_exchange, onTap: () => _convertSheet(context, ref)),
                VhListTile(title: 'Currencies & rates', subtitle: 'Multi-currency wallet (W24)', icon: Icons.language, onTap: () => context.push('/wallet/screen/W24')),
                VhListTile(title: 'Bill payments', subtitle: 'W25 · Bill Payments Dashboard', icon: Icons.receipt_long_outlined, onTap: () => context.push(Routes.bills)),
                VhListTile(title: 'Transaction history', subtitle: 'W56 · Payment Transaction History', icon: Icons.history, onTap: () => context.push(Routes.walletHistory)),
                VhListTile(title: 'Wallet PIN', subtitle: 'W14 · Create Your Wallet PIN', icon: Icons.pin_outlined, onTap: () => context.push(Routes.pin)),
                VhListTile(
                  title: 'KYC verification',
                  subtitle: 'W01 · First-Time Wallet Welcome',
                  icon: Icons.verified_user_outlined,
                  onTap: () => context.push(Routes.kyc),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          VhSectionHeader(
            title: 'Recent transactions',
            actionLabel: 'See All',
            onAction: () => context.push(Routes.walletHistory),
          ),
          const SizedBox(height: 8),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                if (wallet.transactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      wallet.loading ? 'Loading…' : unknown ? 'Not loaded' : 'No transactions yet',
                      style: VhTypography.caption(vh.textSecondary),
                    ),
                  ),
                for (final t in wallet.transactions.take(4))
                  VhListTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: (t.isCredit ? vh.successGreen : vh.brandOrange).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        t.isCredit ? Icons.south_west : Icons.north_east,
                        size: 18,
                        color: t.isCredit ? vh.successGreen : vh.brandOrange,
                      ),
                    ),
                    title: t.title,
                    subtitle: '${t.subtitle} · ${t.time}',
                    trailing: Text(
                      t.signedAmount,
                      style: VhTypography.label(t.isCredit ? vh.successGreen : vh.textPrimary)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    showChevron: false,
                  ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return VhCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
      radius: 14,
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: vh.bgSurfaceBlue, shape: BoxShape.circle),
            child: Icon(icon, color: vh.brandBlue, size: 19),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: VhTypography.caption(vh.textPrimary).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

Future<void> _amountSheet(
  BuildContext context,
  WidgetRef ref,
  String title,
  String subtitle,
  bool Function(num) action,
) async {
  if (ref.read(walletControllerProvider.notifier).refuseWhenLive()) return;
  final controller = TextEditingController();
  final ok = await showVhSheet<bool>(
    context: context,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        final vh = sheetContext.vh;
        String? error;
        return VhSheet(
          title: title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(subtitle, style: VhTypography.caption(vh.textSecondary)),
              const SizedBox(height: 12),
              VhTextField(
                controller: controller,
                label: 'Amount (₦)',
                hint: '0.00',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              VhBanner(
                message: error ?? '',
                isError: true,
              ),
              const SizedBox(height: 12),
              VhPrimaryButton(
                label: title,
                onPressed: () {
                  final amount = num.tryParse(controller.text.replaceAll(',', ''));
                  if (amount == null || !action(amount)) {
                    setSheetState(() => error = 'Enter a valid amount within your balance.');
                    return;
                  }
                  Navigator.of(sheetContext).pop(true);
                },
              ),
            ],
          ),
        );
      },
    ),
  );
  if (ok == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title completed.')));
  }
  controller.dispose();
}

Future<void> _transferSheet(BuildContext context, WidgetRef ref) async {
  if (ref.read(walletControllerProvider.notifier).refuseWhenLive()) return;
  final recipient = TextEditingController();
  final amount = TextEditingController();
  final controller = ref.read(walletControllerProvider.notifier);
  final result = await showVhSheet<bool>(
    context: context,
    builder: (sheetContext) {
      return VhSheet(
        title: 'Transfer',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VhTextField(controller: recipient, label: 'Recipient', hint: 'DJ King Zino'),
            const SizedBox(height: 12),
            VhTextField(controller: amount, label: 'Amount (₦)', hint: '0.00', keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            VhPrimaryButton(
              label: 'Send transfer',
              onPressed: () {
                final value = num.tryParse(amount.text.replaceAll(',', ''));
                final ok = value != null && controller.transfer(value, recipient.text);
                if (!ok) {
                  ScaffoldMessenger.of(sheetContext).showSnackBar(
                    const SnackBar(content: Text('Enter a recipient and an amount within your balance.')),
                  );
                  return;
                }
                Navigator.of(sheetContext).pop(true);
              },
            ),
          ],
        ),
      );
    },
  );
  if (result == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transfer sent.')));
  }
  recipient.dispose();
  amount.dispose();
}

Future<void> _convertSheet(BuildContext context, WidgetRef ref) async {
  if (ref.read(walletControllerProvider.notifier).refuseWhenLive()) return;
  final coins = TextEditingController();
  final controller = ref.read(walletControllerProvider.notifier);
  final result = await showVhSheet<bool>(
    context: context,
    builder: (sheetContext) {
      final vh = sheetContext.vh;
      return VhSheet(
        title: 'Convert to V-Coins',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('1 V-Coin = ₦100 (demo rate). Cash is debited at once.', style: VhTypography.caption(vh.textSecondary)),
            const SizedBox(height: 12),
            VhTextField(controller: coins, label: 'V-Coins', hint: '100', keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            VhPrimaryButton(
              label: 'Convert',
              onPressed: () {
                final value = num.tryParse(coins.text.replaceAll(',', ''));
                if (value == null || !controller.convertToCoins(value)) {
                  ScaffoldMessenger.of(sheetContext).showSnackBar(
                    const SnackBar(content: Text('Enter a coin amount within your cash balance.')),
                  );
                  return;
                }
                Navigator.of(sheetContext).pop(true);
              },
            ),
          ],
        ),
      );
    },
  );
  if (result == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('V-Coins added.')));
  }
  coins.dispose();
}

/// W56 · Payment Transaction History (frame 230:29011).
class WalletHistoryScreen extends ConsumerWidget {
  const WalletHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    final tx = wallet.transactions;
    return Scaffold(
      appBar: const VhTopBar(title: 'Transaction History', subtitle: 'W56 · Payment Transaction History'),
      body: tx.isEmpty
          ? wallet.loading
              ? const Center(child: CircularProgressIndicator())
              : VhEmptyState(
                  title: wallet.error == null ? 'No transactions yet' : 'Could not load your history',
                  message: wallet.error ?? 'Your wallet activity appears here.',
                  icon: Icons.receipt_long_outlined,
                  actionLabel: wallet.error == null ? null : 'Retry',
                  onAction: wallet.error == null
                      ? null
                      : ref.read(walletControllerProvider.notifier).refresh,
                )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: tx.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final t = tx[i];
                return VhCard(
                  radius: 14,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push('/wallet/screen/W57'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                            Text('${t.subtitle} · ${t.time}', style: VhTypography.caption(vh.textSecondary)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            t.signedAmount,
                            style: VhTypography.label(t.isCredit ? vh.successGreen : vh.textPrimary)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(t.category, style: VhTypography.caption(vh.textMuted).copyWith(fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
