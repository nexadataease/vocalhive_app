// More menu (Vocalhive branch 4) and experience switcher.
// Figma: 05 · Community Home (2:243) bottom nav "More"; Vocalhive More menu (flutter.md 9.4).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/app_preferences.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/storage/prefs_store.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';
import 'create_sheet.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final prefs = ref.watch(appPreferencesProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final items = <(String, IconData, String)>[
      ('Wallet', Icons.account_balance_wallet_outlined, Routes.wallet),
      ('Gifting', Icons.card_giftcard_outlined, Routes.gifting),
      ('Gift History', Icons.receipt_long_outlined, Routes.giftHistory),
      ('Gift Statistics', Icons.bar_chart_outlined, Routes.giftStatistics),
      ('Event Gifts', Icons.event_outlined, Routes.giftEvent),
      ('VR Contest', Icons.emoji_events_outlined, Routes.contestHome),
      ("Judges' Portal", Icons.gavel_outlined, Routes.judges),
      ('Music Video Generator', Icons.movie_creation_outlined, Routes.musicVideo),
      ('Creator Analytics', Icons.insights_outlined, Routes.analytics),
      ('Messages', Icons.chat_bubble_outline, Routes.messages),
      ('Settings', Icons.settings_outlined, Routes.settings),
    ];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        children: [
          Text('More', style: VhTypography.h1(vh.textPrimary)),
          const SizedBox(height: 16),
          VhCard(
            child: Row(
              children: [
                const VhAvatar(
                  image: HomeSeed.userAvatar,
                  size: 56,
                  ring: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vocalhive Member', style: VhTypography.cardTitle(vh.textPrimary)),
                      const SizedBox(height: 2),
                      Text('@you · Connect • Engage • Belong', style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
                VhIconButton(
                  icon: Icons.notifications_none_rounded,
                  badge: unread > 0 ? unread : null,
                  onPressed: () => context.push(Routes.notifications),
                  semanticLabel: 'Notifications',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Experiences', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ExperienceCard(
                  title: 'Vocalhive',
                  subtitle: 'Social & wallet',
                  icon: Icons.diversity_3,
                  active: prefs.experience == VhExperience.vocalhive,
                  onTap: () => ref
                      .read(appPreferencesProvider.notifier)
                      .setExperience(VhExperience.vocalhive),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ExperienceCard(
                  title: 'Vocal Studio',
                  subtitle: 'AI music studio',
                  icon: Icons.auto_awesome,
                  active: prefs.experience == VhExperience.studio,
                  onTap: () {
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setExperience(VhExperience.studio);
                    context.push(Routes.studio);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ExperienceCard(
                  title: 'Mixhive',
                  subtitle: 'DJ shows & bookings',
                  icon: Icons.headphones,
                  active: prefs.experience == VhExperience.mixhive,
                  onTap: () {
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setExperience(VhExperience.mixhive);
                    context.push(Routes.mixhiveHome);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              children: [
                for (final item in items)
                  VhListTile(
                    title: item.$1,
                    icon: item.$2,
                    onTap: () => context.push(item.$3),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Create', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(
              children: [
                for (final action in vocalhiveCreateActions)
                  VhListTile(
                    title: action.label,
                    subtitle: action.subtitle,
                    icon: action.icon,
                    onTap: () => context.push(action.route),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: active ? vh.brandBlue : vh.bgBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: active ? vh.brandBlue : vh.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: active ? vh.white : vh.brandBlue, size: 22),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VhTypography.label(active ? vh.white : vh.textPrimary)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VhTypography.caption(active ? vh.white : vh.textSecondary)
                    .copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}