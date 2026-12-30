// Bill payments & VTU — frames W24-W66.
// W25 · Bill Payments Dashboard (230:25514), W26 · All Services Page (230:25705),
// shared ServicePurchaseFlow for airtime (W27-W30), data (W31-W34, W64), electricity
// (W35-W39), cable TV (W40-W44), airtime2cash (W45-W49), internet (W50-W51), education
// (W52-W53, W66), betting (W54), gift cards (W55), PIN (W59), processing (W61), receipt (W57).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../data/wallet_seed.dart';
import '../../domain/wallet_models.dart';
import '../providers/wallet_controller.dart';

class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    return Scaffold(
      appBar: VhTopBar(
        title: 'Bill Payments',
        subtitle: 'W25 · Bill Payments Dashboard',
        actions: [
          IconButton(
            tooltip: 'Payment history',
            onPressed: () => context.push(Routes.walletHistory),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: vh.groupBlue),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Wallet balance', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                      const SizedBox(height: 4),
                      Text(VhFormat.naira(wallet.cash), style: VhTypography.h2(vh.white)),
                    ],
                  ),
                ),
                Icon(Icons.receipt_long_outlined, color: vh.white, size: 34),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('W26 · All Services', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: WalletSeed.billServices.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, i) {
              final s = WalletSeed.billServices[i];
              final colors = switch (s.gradientKey) {
                'navy' => vh.groupNavy,
                'orange' => vh.groupOrange,
                'green' => vh.groupGreen,
                _ => vh.groupBlue,
              };
              return Material(
                color: vh.bgBase,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: vh.border),
                ),
                child: InkWell(
                  onTap: () => context.push('/wallet/bills/${s.id}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(colors: colors),
                          ),
                          child: Icon(s.icon, color: vh.white, size: 20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VhTypography.caption(vh.textPrimary).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(
                  title: 'Saved beneficiaries',
                  subtitle: 'W58 · Saved Beneficiaries',
                  icon: Icons.people_outline,
                  onTap: () => context.push('/wallet/screen/W58'),
                ),
                VhListTile(
                  title: 'Transaction PIN',
                  subtitle: 'W59 · Transaction PIN / Payment Authentication',
                  icon: Icons.password_outlined,
                  onTap: () => context.push(Routes.pin),
                ),
                VhListTile(
                  title: 'Transaction history',
                  subtitle: 'W56 · Payment Transaction History',
                  icon: Icons.history,
                  onTap: () => context.push(Routes.walletHistory),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared purchase flow driven by a [BillServiceConfig]:
/// provider list -> identifier input -> plan/bundle -> amount -> confirm with PIN -> receipt.
class ServicePurchaseFlow extends ConsumerStatefulWidget {
  const ServicePurchaseFlow({super.key, required this.serviceId});
  final String serviceId;

  @override
  ConsumerState<ServicePurchaseFlow> createState() => _ServicePurchaseFlowState();
}

class _ServicePurchaseFlowState extends ConsumerState<ServicePurchaseFlow> {
  final _identifier = TextEditingController();
  final _amount = TextEditingController();
  final _pin = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final flow = ref.read(billsFlowProvider);
      if (flow.serviceId != widget.serviceId || flow.step == 5) {
        ref.read(billsFlowProvider.notifier).start(widget.serviceId);
      }
    });
  }

  @override
  void dispose() {
    _identifier.dispose();
    _amount.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final service = WalletSeed.serviceById(widget.serviceId);
    final flow = ref.watch(billsFlowProvider);
    final controller = ref.read(billsFlowProvider.notifier);
    final wallet = ref.watch(walletControllerProvider);
    final colors = switch (service.gradientKey) {
      'navy' => vh.groupNavy,
      'orange' => vh.groupOrange,
      'green' => vh.groupGreen,
      _ => vh.groupBlue,
    };

    return Scaffold(
      appBar: VhTopBar(
        title: service.name,
        subtitle: 'Step ${(flow.step + 1).clamp(1, 6)} of 6',
        onBack: () {
          if (flow.step == 0 || flow.step == 5) {
            Navigator.of(context).maybePop();
          } else {
            controller.back();
          }
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(colors: colors),
            ),
            child: Row(
              children: [
                Icon(service.icon, color: vh.white, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service.name, style: VhTypography.title(vh.white)),
                      Text(service.tagline, style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhProgress(value: (flow.step + 1) / 6),
          const SizedBox(height: 16),
          if (flow.error != null) ...[
            VhBanner(message: flow.error!),
            const SizedBox(height: 12),
          ],
          ..._stepBody(context, service, flow, controller, wallet, vh),
        ],
      ),
    );
  }

  List<Widget> _stepBody(
    BuildContext context,
    BillServiceConfig service,
    BillsFlowState flow,
    BillsFlowController controller,
    WalletState wallet,
    VhColors vh,
  ) {
    switch (flow.step) {
      case 0:
        return [
          Text('Select provider', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          for (final p in service.providers)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                onTap: () => controller.selectProvider(p),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: vh.bgSurfaceBlue, borderRadius: BorderRadius.circular(10)),
                      child: Center(
                        child: Text(p.substring(0, 1), style: VhTypography.cardTitle(vh.brandBlue)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(p, style: VhTypography.bodyStrong(vh.textPrimary))),
                    Icon(Icons.chevron_right, color: vh.textMuted),
                  ],
                ),
              ),
            ),
        ];
      case 1:
        return [
          Text(service.identifierLabel, style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          VhTextField(
            controller: _identifier,
            hint: service.identifierHint,
            keyboardType: service.id == 'giftcards' ? TextInputType.emailAddress : TextInputType.text,
          ),
          const SizedBox(height: 16),
          VhPrimaryButton(
            label: 'Continue',
            onPressed: () => controller.submitIdentifier(_identifier.text),
          ),
        ];
      case 2:
        return [
          Text(service.plansLabel, style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          for (var i = 0; i < service.plans.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                onTap: () => controller.selectPlan(i, service.plans[i].amount),
                child: Row(
                  children: [
                    Expanded(child: Text(service.plans[i].label, style: VhTypography.bodyStrong(vh.textPrimary))),
                    Text(VhFormat.naira(service.plans[i].amount), style: VhTypography.label(vh.brandBlue).copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          const Divider(height: 24),
          Text('Or enter a custom amount', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: VhTextField(
                  controller: _amount,
                  hint: 'Amount (₦)',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              VhPrimaryButton(
                label: 'Use amount',
                height: 48,
                fullWidth: false,
                onPressed: () {
                  final v = num.tryParse(_amount.text.replaceAll(',', ''));
                  if (v == null) {
                    controller.setAmount(0);
                  } else {
                    controller.setAmount(v);
                  }
                },
              ),
            ],
          ),
        ];
      case 3:
        return [
          Text('Confirm payment', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          VhCard(
            child: Column(
              children: [
                _Row(label: 'Service', value: service.name),
                _Row(label: 'Provider', value: flow.provider ?? '-'),
                _Row(label: service.identifierLabel, value: flow.identifier),
                _Row(
                  label: service.plansLabel,
                  value: flow.planIndex != null && flow.planIndex! >= 0
                      ? service.plans[flow.planIndex!].label
                      : VhFormat.naira(flow.amount ?? 0),
                ),
                _Row(label: 'Amount', value: VhFormat.naira(flow.amount ?? 0)),
                _Row(label: 'Wallet balance', value: VhFormat.naira(wallet.cash)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text('W59 · Transaction PIN', style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 8),
          VhTextField(
            controller: _pin,
            hint: 'Enter 4-digit transaction PIN',
            obscure: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            errorText: wallet.hasPin ? null : 'No PIN set yet. Any 4 digits work in this demo, or create a PIN in Wallet → Wallet PIN.',
          ),
          const SizedBox(height: 16),
          VhPrimaryButton(
            label: 'Pay ${VhFormat.naira(flow.amount ?? 0)}',
            onPressed: () => controller.confirmWithPin(_pin.text),
          ),
        ];
      case 4:
        return const [
          SizedBox(height: 40),
          Center(child: CircularProgressIndicator()),
          SizedBox(height: 14),
          Center(child: Text('Processing payment...')),
        ];
      default:
        // W57 · Transaction Details and Receipt
        final service_ = service.name;
        return [
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: vh.successGreen.withValues(alpha: 0.14), shape: BoxShape.circle),
              child: Icon(Icons.check_rounded, color: vh.successGreen, size: 42),
            ),
          ),
          const SizedBox(height: 14),
          Center(child: Text('$service_ successful', style: VhTypography.h2(vh.textPrimary))),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'Receipt ${flow.receiptRef ?? ''}',
              style: VhTypography.caption(vh.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          VhCard(
            child: Column(
              children: [
                _Row(label: 'Service', value: service.name),
                _Row(label: 'Provider', value: flow.provider ?? '-'),
                _Row(label: service.identifierLabel, value: flow.identifier),
                _Row(label: 'Amount', value: VhFormat.naira(flow.amount ?? 0)),
                _Row(label: 'Reference', value: flow.receiptRef ?? '-'),
                const _Row(label: 'Status', value: 'Successful'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          VhPrimaryButton(
            label: 'Done',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: 10),
          VhSecondaryButton(
            label: 'View transaction history',
            onPressed: () => context.push(Routes.walletHistory),
          ),
        ];
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: VhTypography.caption(vh.textSecondary))),
          Expanded(
            child: Text(
              value,
              style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
