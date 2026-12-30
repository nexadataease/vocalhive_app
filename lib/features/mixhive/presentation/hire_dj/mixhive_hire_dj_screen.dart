// Hire a DJ & booking — frames S22-S40 (page Mixhive 155:40914).
// S22 Hire landing, S23 performance type, S24 event category, S25 event requirements,
// S26 discover DJs, S27 DJ profile, S29 check availability, S30 booking request,
// S33 payment/checkout, S36 confirmation, S37 receipt.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../../core/widgets/vh_text_field.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../../wallet/domain/wallet_models.dart';
import '../../data/mixhive_seed.dart';
import '../providers/mixhive_controllers.dart';

class MixhiveHireDjScreen extends ConsumerStatefulWidget {
  const MixhiveHireDjScreen({super.key});

  @override
  ConsumerState<MixhiveHireDjScreen> createState() => _MixhiveHireDjScreenState();
}

class _MixhiveHireDjScreenState extends ConsumerState<MixhiveHireDjScreen> {
  final _date = TextEditingController();
  final _guests = TextEditingController();
  final _venue = TextEditingController();
  final _notes = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    for (final c in [_date, _guests, _venue, _notes, _name, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  BookingController get _controller => ref.read(bookingControllerProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(bookingControllerProvider);
    final d = state.draft;
    final wallet = ref.watch(walletControllerProvider);

    if (state.confirmed) {
      final dj = MixhiveSeed.djById(d.djId ?? 'dj1');
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(color: vh.successGreen.withValues(alpha: 0.14), shape: BoxShape.circle),
                  child: Icon(Icons.event_available, color: vh.successGreen, size: 42),
                ),
                const SizedBox(height: 14),
                Text('S36 · Booking Confirmation', style: VhTypography.badge(vh.brandBlue)),
                const SizedBox(height: 6),
                Text('Booking confirmed!', style: VhTypography.h1(vh.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  '${dj.name} for ${d.eventCategory} · ${d.performanceType}\n${d.eventDate} · ${d.venue}\nReference ${state.bookingRef}\nDeposit ${VhFormat.naira(BookingController.depositFor(dj.startingPrice))} paid (demo).',
                  textAlign: TextAlign.center,
                  style: VhTypography.body(vh.textSecondary),
                ),
                const SizedBox(height: 22),
                VhPrimaryButton(
                  label: 'S38 · My Bookings',
                  onPressed: () {
                    _controller.reset();
                    context.go(Routes.mixhiveBookings);
                  },
                ),
                const SizedBox(height: 10),
                VhSecondaryButton(
                  label: 'Back to Mixhive',
                  onPressed: () {
                    _controller.reset();
                    context.go(Routes.mixhiveHome);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    final step = d.step;
    final errors = state.errors;

    if (step == 0) {
      // S22-S24 landing: performance type and event category preview.
      return Scaffold(
        appBar: const VhTopBar(title: 'Hire a DJ', subtitle: 'S22-S40 · Booking flow'),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: vh.groupNavy)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('S22 · Hire a DJ', style: VhTypography.badge(vh.brandGold)),
                        const SizedBox(height: 6),
                        Text('Book a verified DJ for your event', style: VhTypography.h2(vh.white)),
                        const SizedBox(height: 4),
                        Text('S23 · Performance type', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in MixhiveSeed.performanceTypes)
                        VhChip(label: p, selected: d.performanceType == p, onTap: () => _controller.update(d.copyWith(performanceType: p))),
                    ],
                  ),
                  if (errors['performanceType'] != null) ...[
                    const SizedBox(height: 8),
                    VhBanner(message: errors['performanceType']!),
                  ],
                  const SizedBox(height: 16),
                  VhCard(
                    radius: 16,
                    onTap: () => context.push(Routes.mixhiveBookings),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_month_outlined, color: vh.brandBlue),
                        const SizedBox(width: 10),
                        const Expanded(child: Text('S38 · My existing bookings')),
                        Icon(Icons.chevron_right, color: vh.textMuted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: VhPrimaryButton(
                  label: 'Continue',
                  height: 48,
                  onPressed: () => _controller.next(),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: VhTopBar(
        title: 'Hire a DJ',
        subtitle: 'Step ${step + 1} of ${BookingController.stepTitles.length} · ${BookingController.stepTitles[step]}',
        onBack: () {
          if (step == 0) {
            Navigator.of(context).maybePop();
          } else {
            _controller.back();
          }
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: VhProgress(value: (step + 1) / BookingController.stepTitles.length),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: _stepBody(step, d, errors, wallet, vh),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (step > 0) ...[
                    Expanded(child: VhSecondaryButton(label: 'Back', height: 48, onPressed: _controller.back)),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: VhPrimaryButton(
                      label: step == 6 ? 'Pay deposit & confirm' : (step == 5 ? 'Review & checkout' : 'Continue'),
                      height: 48,
                      onPressed: () {
                        if (step == 2) {
                          _controller.update(d.copyWith(eventDate: _date.text, guestCount: _guests.text, venue: _venue.text, notes: _notes.text));
                        } else if (step == 5) {
                          _controller.update(d.copyWith(contactName: _name.text, contactPhone: _phone.text));
                        }
                        _controller.next();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _stepBody(int step, BookingDraft d, Map<String, String> errors, WalletState wallet, VhColors vh) {
    switch (step) {
      case 1: // S24 event category
        return [
          Text('S24 · Event category', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in MixhiveSeed.eventCategories)
                VhChip(label: c, selected: d.eventCategory == c, onTap: () => _controller.update(d.copyWith(eventCategory: c))),
            ],
          ),
          if (errors['eventCategory'] != null) ...[
            const SizedBox(height: 8),
            VhBanner(message: errors['eventCategory']!),
          ],
        ];
      case 2: // S25 event requirements
        return [
          Text('S25 · Event requirements', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhTextField(controller: _date, label: 'Event date', hint: 'YYYY-MM-DD', errorText: errors['eventDate']),
          const SizedBox(height: 12),
          VhTextField(controller: _guests, label: 'Expected guests', hint: '250', keyboardType: TextInputType.number, errorText: errors['guestCount']),
          const SizedBox(height: 12),
          VhTextField(controller: _venue, label: 'Venue / city', hint: 'Eko Hotel, Lagos', errorText: errors['venue']),
          const SizedBox(height: 12),
          VhTextField(controller: _notes, label: 'Notes for the DJ (optional)', hint: 'Set length, must-play songs, equipment', maxLines: 3),
        ];
      case 3: // S26 discover DJs
        return [
          Text('S26 · Discover DJs', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final dj in MixhiveSeed.djs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 16,
                padding: const EdgeInsets.all(12),
                onTap: () => _controller.update(d.copyWith(djId: dj.id, available: false)),
                child: Row(
                  children: [
                    Icon(
                      d.djId == dj.id ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: d.djId == dj.id ? vh.brandBlue : vh.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    VhAvatar(image: dj.avatarAsset, initials: dj.name, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('S27 · ${dj.name}', style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text('${dj.city} · ${dj.genres}', style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(VhFormat.naira(dj.startingPrice), style: VhTypography.label(vh.brandBlue).copyWith(fontWeight: FontWeight.w700)),
                        Text('★ ${dj.rating}', style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (errors['djId'] != null) VhBanner(message: errors['djId']!),
        ];
      case 4: // S29 availability
        final dj = d.djId == null ? MixhiveSeed.djs.first : MixhiveSeed.djById(d.djId!);
        return [
          Text('S29 · Check availability', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            radius: 18,
            child: Column(
              children: [
                VhAvatar(image: dj.avatarAsset, initials: dj.name, size: 64, ring: true),
                const SizedBox(height: 8),
                Text(dj.name, style: VhTypography.cardTitle(vh.textPrimary)),
                Text('${dj.city} · ${dj.genres} · ★ ${dj.rating}', style: VhTypography.caption(vh.textSecondary)),
                const SizedBox(height: 6),
                Text(
                  !d.available
                      ? 'Availability not checked yet'
                      : dj.available
                          ? 'Free on ${d.eventDate.isEmpty ? 'your date' : d.eventDate}'
                          : 'Not free on this date in the demo calendar',
                  style: VhTypography.caption(
                    !d.available ? vh.textSecondary : dj.available ? vh.successGreen : vh.liveRed,
                  ),
                ),
                const SizedBox(height: 12),
                VhPrimaryButton(
                  label: d.available ? 'Available · checked' : 'Check availability',
                  height: 44,
                  onPressed: () => _controller.update(d.copyWith(available: true)),
                ),
              ],
            ),
          ),
          if (errors['available'] != null) ...[
            const SizedBox(height: 8),
            VhBanner(message: errors['available']!),
          ],
        ];
      case 5: // S30-S32 booking request
        return [
          Text('S30 · Booking request', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhTextField(controller: _name, label: 'Contact name', hint: 'Your name', errorText: errors['contactName']),
          const SizedBox(height: 12),
          VhTextField(controller: _phone, label: 'Contact phone', hint: '0801 234 5678', keyboardType: TextInputType.phone, errorText: errors['contactPhone']),
          const SizedBox(height: 12),
          const VhBanner(
            isError: false,
            message: 'S31 · Quote & negotiation: the DJ deposit is 20% of the starting price. S32 · Booking agreement is confirmed at checkout.',
          ),
        ];
      case 6: // S33-S37 checkout
        final dj = d.djId == null ? MixhiveSeed.djs.first : MixhiveSeed.djById(d.djId!);
        final deposit = BookingController.depositFor(dj.startingPrice);
        return [
          Text('S33 · Payment & Checkout', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          VhCard(
            radius: 18,
            child: Column(
              children: [
                _row(vh, 'DJ', dj.name),
                _row(vh, 'Type', d.performanceType ?? '-'),
                _row(vh, 'Event', '${d.eventCategory ?? '-'} · ${d.eventDate}'),
                _row(vh, 'Venue', d.venue),
                _row(vh, 'Starting price', VhFormat.naira(dj.startingPrice)),
                _row(vh, 'Deposit (20%)', VhFormat.naira(deposit)),
                _row(vh, 'Wallet balance', VhFormat.naira(wallet.cash)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const VhBanner(
            isError: false,
            message: 'Demo checkout: the deposit is charged to your demo wallet. No real payment is taken (S34 processing, S35 failed states are shown when the balance is too low).',
          ),
          if (errors['checkout'] != null) ...[
            const SizedBox(height: 8),
            VhBanner(message: errors['checkout']!),
          ],
        ];
      default:
        return const [VhLoading()];
    }
  }
}

Widget _row(VhColors vh, String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 120, child: Text(label, style: VhTypography.caption(vh.textSecondary))),
        Expanded(
          child: Text(
            value.isEmpty ? '-' : value,
            style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
