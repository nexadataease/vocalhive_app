// Mixhive extra screens — frames S01-S102 (page Mixhive 155:40914).
// S03 Notifications, S05 Profile Settings, S06 Interaction States, S07-S21 DJ onboarding &
// dashboard, S38-S40 My bookings, S41-S44 Stage/events, S45-S49 Live shows, S60-S67 Wallet
// coins & gifts, S82-S84 Mix library & player, S85-S88 Business, S89-S94 Support & reviews,
// S95-S102 Administration portal (Preview).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_preferences.dart';
import '../../../../core/storage/prefs_store.dart';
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
import '../../../vocalhive/data/home_seed.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/mixhive_seed.dart';
import '../providers/mixhive_controllers.dart';

class MixhiveNotificationsScreen extends ConsumerWidget {
  const MixhiveNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Notifications', subtitle: 'S03 · Notification centre'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final n in items)
                  VhListTile(
                    icon: n.icon,
                    title: n.title,
                    subtitle: '${n.body} · ${n.time}',
                    showChevron: false,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MixhiveSearchScreen extends ConsumerStatefulWidget {
  const MixhiveSearchScreen({super.key});

  @override
  ConsumerState<MixhiveSearchScreen> createState() => _MixhiveSearchScreenState();
}

class _MixhiveSearchScreenState extends ConsumerState<MixhiveSearchScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final q = _query.text.trim().toLowerCase();
    final djs = MixhiveSeed.djs.where((d) => d.name.toLowerCase().contains(q) || d.genres.toLowerCase().contains(q)).toList();
    final mixes = MixhiveSeed.mixes.where((m) => m.title.toLowerCase().contains(q) || m.dj.toLowerCase().contains(q)).toList();
    final products = MixhiveSeed.products.where((p) => p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q)).toList();
    return Scaffold(
      appBar: const VhTopBar(title: 'Search', subtitle: 'S02 · Mixhive search'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhSearchBar(
            controller: _query,
            hint: 'Search DJs, mixes, events and gear',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          if (q.isEmpty)
            Text('Search for DJs, mixes, events and equipment.', style: VhTypography.body(vh.textSecondary))
          else ...[
            if (djs.isNotEmpty) ...[
              const VhSectionHeader(title: 'DJs'),
              for (final d in djs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    radius: 14,
                    padding: const EdgeInsets.all(12),
                    onTap: () => context.push(Routes.mixhiveHireDj),
                    child: Row(
                      children: [
                        VhAvatar(image: d.avatarAsset, initials: d.name, size: 36),
                        const SizedBox(width: 10),
                        Expanded(child: Text('${d.name} · ${d.city}', style: VhTypography.bodyStrong(vh.textPrimary))),
                      ],
                    ),
                  ),
                ),
            ],
            if (mixes.isNotEmpty) ...[
              const VhSectionHeader(title: 'Mixes'),
              for (final m in mixes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    radius: 14,
                    padding: const EdgeInsets.all(12),
                    onTap: () => context.push(Routes.mixhiveLibrary),
                    child: Text('${m.title} · ${m.dj}', style: VhTypography.bodyStrong(vh.textPrimary)),
                  ),
                ),
            ],
            if (products.isNotEmpty) ...[
              const VhSectionHeader(title: 'Equipment'),
              for (final p in products)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    radius: 14,
                    padding: const EdgeInsets.all(12),
                    onTap: () => context.push(Routes.mixhiveMarketplace),
                    child: Text('${p.name} · ${VhFormat.naira(p.price)}', style: VhTypography.bodyStrong(vh.textPrimary)),
                  ),
                ),
            ],
            if (djs.isEmpty && mixes.isEmpty && products.isEmpty)
              const VhEmptyState(title: 'No results', message: 'Try another DJ, genre or product name.', icon: Icons.search_off),
          ],
        ],
      ),
    );
  }
}

class MixhiveProfileSettingsScreen extends ConsumerWidget {
  const MixhiveProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return Scaffold(
      appBar: const VhTopBar(title: 'Profile Settings', subtitle: 'S05 · Role switch and account'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            radius: 18,
            child: Row(
              children: [
                const VhAvatar(image: HomeSeed.userAvatar, size: 56, ring: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mixhive Member', style: VhTypography.cardTitle(vh.textPrimary)),
                      Text('@you · Lagos, Nigeria', style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'Switch role', subtitle: 'Fan · DJ · Event host · Business', icon: Icons.swap_horiz, onTap: () => context.push(Routes.mixhiveDjOnboarding)),
                VhListTile(title: 'Become a DJ', subtitle: 'S07 · DJ onboarding', icon: Icons.badge_outlined, onTap: () => context.push(Routes.mixhiveDjOnboarding)),
                VhListTile(title: 'My DJ Dashboard', icon: Icons.dashboard_outlined, onTap: () => context.push(Routes.mixhiveDjDashboard)),
                VhListTile(title: 'Wallet & earnings', icon: Icons.account_balance_wallet_outlined, onTap: () => context.push(Routes.mixhiveWallet)),
                VhListTile(title: 'General Settings', icon: Icons.settings_outlined, onTap: () => context.push(Routes.settings)),
                VhListTile(
                  title: 'Switch to Vocalhive',
                  icon: Icons.diversity_3,
                  onTap: () {
                    ref.read(appPreferencesProvider.notifier).setExperience(VhExperience.vocalhive);
                    context.go(Routes.home);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'S06 · Interaction states', subtitle: 'Loading, empty, error and success states', icon: Icons.tune, onTap: () => context.push('/mixhive/screen/S06')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// DJ onboarding and dashboard (S07-S21). Multi-step controller state is local to this screen.
class MixhiveDjScreen extends ConsumerStatefulWidget {
  const MixhiveDjScreen({super.key, this.onboarding = true});
  final bool onboarding;

  @override
  ConsumerState<MixhiveDjScreen> createState() => _MixhiveDjScreenState();
}

class _MixhiveDjScreenState extends ConsumerState<MixhiveDjScreen> {
  int _step = 0;
  String _stageName = '';
  final Set<String> _genres = {};
  String _equipment = '';
  final _docs = <String, bool>{'ID document': false, 'Proof of address': false, 'Selfie': false};
  bool _submitted = false;

  static const _genresList = ['Afrobeat', 'Amapiano', 'House', 'Hip-Hop', 'R&B', 'Highlife'];
  static const _steps = [
    'S07 Become a DJ',
    'S08 Identity verification',
    'S09 Documents & selfie',
    'S10 Review submission',
    'S11 Application submitted',
    'S15 My DJ Dashboard',
  ];

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final onboarding = widget.onboarding && !_submitted;
    final title = onboarding ? 'Become a DJ' : 'My DJ Dashboard';
    return Scaffold(
      appBar: VhTopBar(
        title: title,
        subtitle: onboarding ? 'S07-S14 · Onboarding' : 'S15-S21 · Dashboard',
        onBack: () {
          if (onboarding && _step > 0) {
            setState(() => _step--);
          } else {
            Navigator.of(context).maybePop();
          }
        },
      ),
      body: onboarding ? _onboardingBody(vh) : _dashboardBody(vh),
    );
  }

  Widget _onboardingBody(VhColors vh) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: VhProgress(value: (_step + 1) / _steps.length),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(_steps[_step], style: VhTypography.h2(vh.textPrimary)),
              const SizedBox(height: 10),
              if (_step == 0) ...[
                Text('Join the Mixhive DJ roster. Get booked for weddings, clubs and virtual shows.', style: VhTypography.body(vh.textSecondary)),
                const SizedBox(height: 12),
                Text('Stage name', style: VhTypography.label(vh.textSecondary)),
                const SizedBox(height: 6),
                VhTextField(hint: 'e.g. DJ Nova', onChanged: (v) => _stageName = v),
                const SizedBox(height: 12),
                Text('Genres', style: VhTypography.label(vh.textSecondary)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in _genresList)
                      VhChip(
                        label: g,
                        selected: _genres.contains(g),
                        onTap: () => setState(() {
                          if (!_genres.remove(g)) _genres.add(g);
                        }),
                      ),
                  ],
                ),
              ] else if (_step == 1) ...[
                Text('S08 · Verify your identity. You need a government ID and a bank account for payouts.', style: VhTypography.body(vh.textSecondary)),
                const SizedBox(height: 10),
                const VhBanner(isError: false, message: 'Demo verification states: pending, success and failed are shown on S11-S14 in the captured inventory.'),
              ] else if (_step == 2) ...[
                Text('S09 · Documents & selfie', style: VhTypography.body(vh.textSecondary)),
                const SizedBox(height: 10),
                for (final doc in _docs.keys)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: VhCard(
                      radius: 14,
                      padding: const EdgeInsets.all(12),
                      onTap: () => setState(() => _docs[doc] = !(_docs[doc] ?? false)),
                      child: Row(
                        children: [
                          Icon(_docs[doc] == true ? Icons.check_circle : Icons.upload_file_outlined, color: _docs[doc] == true ? vh.successGreen : vh.brandBlue),
                          const SizedBox(width: 10),
                          Expanded(child: Text(doc, style: VhTypography.bodyStrong(vh.textPrimary))),
                          Text(_docs[doc] == true ? 'Added' : 'Add (demo)', style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text('Main equipment', style: VhTypography.label(vh.textSecondary)),
                const SizedBox(height: 6),
                VhTextField(hint: 'e.g. Pioneer DDJ-FLX6, Shure SM58', onChanged: (v) => _equipment = v),
              ] else if (_step == 3) ...[
                Text('S10 · Review submission', style: VhTypography.body(vh.textSecondary)),
                const SizedBox(height: 10),
                VhCard(
                  radius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Stage name: ${_stageName.isEmpty ? '-' : _stageName}', style: VhTypography.body(vh.textPrimary)),
                      Text('Genres: ${_genres.isEmpty ? '-' : _genres.join(', ')}', style: VhTypography.body(vh.textPrimary)),
                      Text('Equipment: ${_equipment.isEmpty ? '-' : _equipment}', style: VhTypography.body(vh.textPrimary)),
                      Text('Documents: ${_docs.values.where((v) => v).length} of ${_docs.length}', style: VhTypography.body(vh.textPrimary)),
                    ],
                  ),
                ),
              ] else ...[
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(color: vh.successGreen.withValues(alpha: 0.14), shape: BoxShape.circle),
                    child: Icon(Icons.hourglass_top, color: vh.successGreen, size: 38),
                  ),
                ),
                const SizedBox(height: 12),
                Center(child: Text('S11 · Application submitted', style: VhTypography.h2(vh.textPrimary))),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Status: pending review (S12). You will get a notification when the Mixhive team approves your DJ profile (S13), then set up your professional profile (S14).',
                    textAlign: TextAlign.center,
                    style: VhTypography.body(vh.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: VhPrimaryButton(
              label: _step < 3 ? 'Continue' : (_step == 3 ? 'Submit application' : 'Open DJ Dashboard'),
              height: 48,
              onPressed: () {
                if (_step == 0 && (_stageName.trim().length < 2 || _genres.isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a stage name and pick at least one genre.')),
                  );
                  return;
                }
                if (_step == 2 && (_docs.values.where((v) => v).length < _docs.length)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add all documents to continue (demo).')),
                  );
                  return;
                }
                if (_step >= 4) {
                  setState(() => _submitted = true);
                  return;
                }
                setState(() => _step++);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _dashboardBody(VhColors vh) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          children: [
            const Expanded(child: VhStatTile(label: 'Upcoming bookings', value: '3', icon: Icons.event_available_outlined)),
            const SizedBox(width: 10),
            Expanded(child: VhStatTile(label: 'This month earnings', value: '₦420K', icon: Icons.trending_up, color: vh.successGreen)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: VhStatTile(label: 'Avg. rating', value: '4.9', icon: Icons.star_outline, color: vh.brandGold)),
            const SizedBox(width: 10),
            Expanded(child: VhStatTile(label: 'Profile views', value: '1,280', icon: Icons.visibility_outlined, color: vh.brandOrange)),
          ],
        ),
        const SizedBox(height: 14),
        VhCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              VhListTile(title: 'Availability & calendar', subtitle: 'S16', icon: Icons.calendar_today_outlined, onTap: () => context.push('/mixhive/screen/S16')),
              VhListTile(title: 'Manage bookings', subtitle: 'S17', icon: Icons.event_note_outlined, onTap: () => context.push(Routes.mixhiveBookings)),
              VhListTile(title: 'Reviews', subtitle: 'S18', icon: Icons.reviews_outlined, onTap: () => context.push('/mixhive/screen/S18')),
              VhListTile(title: 'Analytics', subtitle: 'S19-S21', icon: Icons.insights_outlined, onTap: () => context.push('/mixhive/screen/S19')),
              VhListTile(title: 'Professional profile setup', subtitle: 'S14', icon: Icons.badge_outlined, onTap: () => context.push('/mixhive/screen/S14')),
            ],
          ),
        ),
      ],
    );
  }
}

/// S38-S40 · My bookings.
class MixhiveBookingsScreen extends ConsumerWidget {
  const MixhiveBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(bookingControllerProvider);
    final ref_ = state.bookingRef;
    return Scaffold(
      appBar: const VhTopBar(title: 'My Bookings', subtitle: 'S38-S40 · Bookings, reschedule, cancel'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (ref_ != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VhCard(
                radius: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('${state.draft.eventCategory} · ${state.draft.performanceType}', style: VhTypography.bodyStrong(vh.textPrimary))),
                        const VhBadge(text: 'Confirmed'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${MixhiveSeed.djById(state.draft.djId ?? 'dj1').name} · ${state.draft.eventDate} · ${state.draft.venue}', style: VhTypography.caption(vh.textSecondary)),
                    Text('Booking ref $ref_ · deposit paid (demo)', style: VhTypography.caption(vh.textSecondary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: VhSecondaryButton(label: 'S40 · Reschedule', height: 40, onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reschedule request sent to the DJ.'))))),
                        const SizedBox(width: 8),
                        Expanded(child: VhSecondaryButton(label: 'S40 · Cancel', height: 40, onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cancellation policy: free up to 7 days before the event.'))))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          VhEmptyState(
            title: ref_ == null ? 'No bookings yet' : 'Need another DJ?',
            message: 'Book a verified DJ for your next event.',
            icon: Icons.event_available_outlined,
            actionLabel: 'Hire a DJ',
            onAction: () => context.push(Routes.mixhiveHireDj),
          ),
        ],
      ),
    );
  }
}

/// S41-S44 Stage, rehearsal & events; S45-S49 live shows; S82-S84 library; S85-S88 business;
/// S89-S94 support; S95-S102 admin portal preview. One compact hub screen per route.
class MixhiveHubScreen extends ConsumerWidget {
  const MixhiveHubScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.items,
  });

  final String title;
  final String subtitle;
  final String code;
  final List<(String, String, IconData, String)> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return Scaffold(
      appBar: VhTopBar(title: title, subtitle: '$code · $subtitle'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: vh.groupNavy)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: VhTypography.badge(vh.brandGold)),
                const SizedBox(height: 6),
                Text(title, style: VhTypography.h2(vh.white)),
                const SizedBox(height: 4),
                Text(subtitle, style: VhTypography.body(vh.white.withValues(alpha: 0.85))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final item in items)
                  VhListTile(
                    title: item.$1,
                    subtitle: item.$2,
                    icon: item.$3,
                    onTap: () => context.push(item.$4),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MixhiveWalletScreen extends ConsumerWidget {
  const MixhiveWalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final wallet = ref.watch(walletControllerProvider);
    final controller = ref.read(walletControllerProvider.notifier);
    return Scaffold(
      appBar: const VhTopBar(title: 'Wallet & Earnings', subtitle: 'S60-S67 · Earnings, withdrawals, coins'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: LinearGradient(colors: vh.groupNavy)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('S60 · Wallet & Earnings', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                const SizedBox(height: 6),
                Text(VhFormat.naira(wallet.cash), style: VhTypography.h1(vh.white)),
                const SizedBox(height: 4),
                Text('${VhFormat.thousands(wallet.coins)} V-Coins · cash balance', style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: VhSecondaryButton(label: 'S61 · Withdraw', height: 44, onPressed: () {
                final ok = controller.withdraw(50000);
                if (!ok && wallet.isLive) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Withdrawal of ₦50,000 to your bank account (S63 · Withdrawal Status: processing, demo).' : 'Balance too low for this withdrawal.')));
              })),
              const SizedBox(width: 10),
              Expanded(child: VhSecondaryButton(label: 'S62 · Add bank', height: 44, onPressed: () => context.push('/mixhive/screen/S62'))),
            ],
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final t in wallet.transactions.take(5))
                  VhListTile(
                    title: t.title,
                    subtitle: '${t.subtitle} · ${t.time}',
                    trailing: Text(t.signedAmount, style: VhTypography.label(t.isCredit ? vh.successGreen : vh.textPrimary).copyWith(fontWeight: FontWeight.w700)),
                    showChevron: false,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(title: 'S64 · Transaction History', icon: Icons.history, onTap: () => context.push('/mixhive/screen/S64')),
                VhListTile(title: 'S65-S66 · Buy Coins', icon: Icons.toll_outlined, onTap: () => context.push('/mixhive/screen/S65')),
                VhListTile(title: 'S67 · Gift History', icon: Icons.card_giftcard_outlined, onTap: () => context.push('/mixhive/screen/S67')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// S95-S102 · Administration portal preview with demo data.
class MixhiveAdminScreen extends ConsumerStatefulWidget {
  const MixhiveAdminScreen({super.key});

  @override
  ConsumerState<MixhiveAdminScreen> createState() => _MixhiveAdminScreenState();
}

class _MixhiveAdminScreenState extends ConsumerState<MixhiveAdminScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final tabs = MixhiveSeed.adminTabs;
    return Scaffold(
      appBar: const VhTopBar(title: 'Admin Portal', subtitle: 'S95-S102 · Preview with demo data'),
      body: Column(
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => VhChip(label: tabs[i], selected: _tab == i, onTap: () => setState(() => _tab = i)),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                const VhBanner(isError: false, message: 'Preview only — real admin actions live in the Super Admin console (S95-S102).'),
                const SizedBox(height: 12),
                Text(tabs[_tab], style: VhTypography.h2(vh.textPrimary)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: VhStatTile(label: 'DJs', value: '${MixhiveSeed.djs.length}', icon: Icons.headphones_outlined)),
                    const SizedBox(width: 10),
                    Expanded(child: VhStatTile(label: 'Bookings', value: '18', icon: Icons.event_available_outlined, color: vh.successGreen)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: VhStatTile(label: 'Payouts pending', value: '₦1.2M', icon: Icons.payments_outlined, color: vh.brandOrange)),
                    const SizedBox(width: 10),
                    Expanded(child: VhStatTile(label: 'Open disputes', value: '2', icon: Icons.gavel_outlined, color: vh.liveRed)),
                  ],
                ),
                const SizedBox(height: 14),
                Text('${tabs[_tab]} records', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 8),
                for (final dj in MixhiveSeed.djs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: VhCard(
                      radius: 14,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          VhAvatar(image: dj.avatarAsset, initials: dj.name, size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(dj.name, style: VhTypography.bodyStrong(vh.textPrimary)),
                                Text('${dj.city} · ${dj.sessions} sessions · ${dj.available ? 'active' : 'paused'}', style: VhTypography.caption(vh.textSecondary)),
                              ],
                            ),
                          ),
                        ],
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
