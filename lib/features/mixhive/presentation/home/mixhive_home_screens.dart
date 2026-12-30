// S01 · MIXHIVE Home — Figma frame 157:40943 (page Mixhive 155:40914).
// Hero, search, offers, quick actions (Hire a DJ, Go Live, Events, Battles, Academy,
// Marketplace), featured DJs, live now, contests, academy and marketplace cards.
// Also S02-S06: Discover (mixhive discover), More, Search, Notifications, Profile Settings.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_logo.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../vocalhive/data/home_seed.dart';
import '../../../vocalhive/presentation/providers/feed_controller.dart';
import '../../data/mixhive_seed.dart';

class MixhiveHomeScreen extends ConsumerWidget {
  const MixhiveHomeScreen({super.key});

  static const _routeForAction = <String>[
    Routes.mixhiveHireDj,
    Routes.mixhiveLiveShows,
    Routes.mixhiveEvents,
    Routes.mixhiveBattles,
    Routes.mixhiveAcademy,
    Routes.mixhiveMarketplace,
  ];

  static const _iconForAction = <IconData>[
    Icons.event_available,
    Icons.sensors,
    Icons.theater_comedy_outlined,
    Icons.sports_kabaddi,
    Icons.school_outlined,
    Icons.storefront_outlined,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final unread = ref.watch(unreadNotificationsProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const VhLogo(size: 34, showTagline: true, tile: false, wordmarkSize: 21),
                        const Spacer(),
                        VhIconButton(
                          icon: Icons.notifications_none_rounded,
                          filled: false,
                          badge: unread > 0 ? unread : null,
                          semanticLabel: 'Mixhive notifications',
                          onPressed: () => context.push(Routes.mixhiveNotifications),
                        ),
                        const SizedBox(width: 4),
                        VhAvatar(
                          image: HomeSeed.userAvatar,
                          size: 38,
                          ring: true,
                          ringColors: [vh.brandOrange, vh.brandGold],
                          onTap: () => context.push(Routes.mixhiveSettings),
                          semanticLabel: 'Profile settings',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _Hero(vh: vh),
                    const SizedBox(height: 14),
                    VhSearchBar(
                      hint: 'Search DJs, events and music',
                      onTap: () => context.push(Routes.mixhiveSearch),
                      trailing: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        onPressed: () => context.push(Routes.mixhiveSearch),
                        child: const Text('Explore'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 104,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _OfferCard(
                            vh: vh,
                            tag: 'Offer',
                            title: 'Early bird wedding offer',
                            body: 'Save 15% on February 2027 bookings.',
                            onTap: () => context.push(Routes.mixhiveHireDj),
                          ),
                          const SizedBox(width: 10),
                          _OfferCard(
                            vh: vh,
                            tag: 'Live battle',
                            title: 'Season 3 Grand Battle',
                            body: 'Afrobeats vs Amapiano this Friday.',
                            colors: vh.groupOrange,
                            onTap: () => context.push(Routes.mixhiveBattles),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Quick actions', style: VhTypography.cardTitle(vh.textPrimary)),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.1,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final action = MixhiveSeed.quickActions[i];
                    final colors = switch (action.$4) {
                      'orange' => vh.groupOrange,
                      'navy' => vh.groupNavy,
                      'green' => vh.groupGreen,
                      _ => vh.groupBlue,
                    };
                    return VhCard(
                      radius: 16,
                      padding: const EdgeInsets.all(10),
                      onTap: () => context.push(_routeForAction[i]),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: LinearGradient(colors: colors),
                            ),
                            child: Icon(_iconForAction[i], color: vh.white, size: 18),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  action.$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w700),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    action.$2,
                                    maxLines: 1,
                                    style: VhTypography.caption(vh.textSecondary).copyWith(fontSize: 10.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: MixhiveSeed.quickActions.length,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VhSectionHeader(
                      title: 'Featured DJs',
                      onAction: () => context.push(Routes.mixhiveHireDj),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 158,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: MixhiveSeed.djs.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, i) {
                          final dj = MixhiveSeed.djs[i];
                          return VhCard(
                            width: 136,
                            radius: 16,
                            padding: const EdgeInsets.all(12),
                            onTap: () => context.push(Routes.mixhiveHireDj),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                VhAvatar(image: dj.avatarAsset, initials: dj.name, size: 46, ring: dj.available),
                                const SizedBox(height: 6),
                                Text(dj.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w700)),
                                Text(dj.genres, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.caption(vh.textSecondary).copyWith(fontSize: 11)),
                                const Spacer(),
                                Row(
                                  children: [
                                    Icon(Icons.star_rounded, size: 13, color: vh.brandGold),
                                    const SizedBox(width: 2),
                                    Text('${dj.rating}', style: VhTypography.badge(vh.textPrimary)),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        VhFormat.naira(dj.startingPrice),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: VhTypography.badge(vh.brandBlue),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    VhSectionHeader(
                      title: 'Live now',
                      onAction: () => context.push(Routes.mixhiveLiveShows),
                    ),
                    const SizedBox(height: 8),
                    VhCard(
                      radius: 18,
                      padding: const EdgeInsets.all(10),
                      onTap: () => context.push(Routes.mixhiveLiveShows),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox(
                              width: 96,
                              height: 68,
                              child: Image.asset(
                                HomeSeed.djHero,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(color: vh.bgSurfaceBlue),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const VhBadge(live: true, compact: true),
                                const SizedBox(height: 4),
                                Text('Friday Night Mix Session', style: VhTypography.bodyStrong(vh.textPrimary)),
                                Text('DJ King Zino · 12.4K watching', style: VhTypography.caption(vh.textSecondary)),
                              ],
                            ),
                          ),
                          Icon(Icons.play_circle_fill, color: vh.brandBlue, size: 30),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _MiniCard(
                            vh: vh,
                            icon: Icons.emoji_events_outlined,
                            title: 'Contests',
                            subtitle: 'Mixhive battles',
                            colors: vh.groupOrange,
                            onTap: () => context.push(Routes.mixhiveContests),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MiniCard(
                            vh: vh,
                            icon: Icons.school_outlined,
                            title: 'DJ Academy',
                            subtitle: '3 courses',
                            colors: vh.groupBlue,
                            onTap: () => context.push(Routes.mixhiveAcademy),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MiniCard(
                            vh: vh,
                            icon: Icons.storefront_outlined,
                            title: 'Marketplace',
                            subtitle: 'Gear deals',
                            colors: vh.groupGreen,
                            onTap: () => context.push(Routes.mixhiveMarketplace),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.vh});
  final VhColors vh;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 250,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: vh.groupNavy))),
            Image.asset(
              HomeSeed.djHero,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [vh.brandNavyDeep.withValues(alpha: 0.85), vh.brandNavyDeep.withValues(alpha: 0.35)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MIXHIVE BY VOCALHIVE', style: VhTypography.badge(vh.brandGold).copyWith(letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Text(
                    'Find Your Perfect DJ. Create an Unforgettable Experience.',
                    style: VhTypography.h2(vh.white).copyWith(fontSize: 19),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Book verified DJs for weddings, clubs, corporate events and virtual parties. Create, host and go live.',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: VhTypography.caption(vh.white.withValues(alpha: 0.85)),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: VhPrimaryButton(
                          label: 'Hire a DJ',
                          icon: Icons.event_available,
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          onPressed: () => context.push(Routes.mixhiveHireDj),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 6,
                        child: VhSecondaryButton(
                          label: 'Start a Live Show',
                          icon: Icons.sensors,
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          onPressed: () => context.push(Routes.mixhiveLiveShows),
                        ),
                      ),
                    ],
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

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.vh,
    required this.tag,
    required this.title,
    required this.body,
    required this.onTap,
    this.colors,
  });

  final VhColors vh;
  final String tag;
  final String title;
  final String body;
  final VoidCallback onTap;
  final List<Color>? colors;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 230,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(colors: colors ?? vh.groupBlue),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: vh.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(999)),
              child: Text(tag, style: VhTypography.badge(vh.white)),
            ),
            const SizedBox(height: 8),
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.cardTitle(vh.white)),
            Text(body, maxLines: 2, overflow: TextOverflow.ellipsis, style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.vh,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
  });

  final VhColors vh;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VhCard(
      radius: 16,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: LinearGradient(colors: colors)),
            child: Icon(icon, color: vh.white, size: 18),
          ),
          const SizedBox(height: 8),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w700)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(subtitle, maxLines: 1, style: VhTypography.caption(vh.textSecondary).copyWith(fontSize: 10.5)),
          ),
        ],
      ),
    );
  }
}

/// S02 · Mixhive Discover tab.
class MixhiveDiscoverScreen extends ConsumerWidget {
  const MixhiveDiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          children: [
            Text('Discover', style: VhTypography.h1(vh.textPrimary)),
            const SizedBox(height: 10),
            VhSearchBar(
              hint: 'Search DJs, mixes, events and gear',
              onTap: () => context.push(Routes.mixhiveSearch),
            ),
            const SizedBox(height: 16),
            const VhSectionHeader(title: 'Top DJs near you'),
            const SizedBox(height: 8),
            for (final dj in MixhiveSeed.djs)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VhCard(
                  radius: 16,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push(Routes.mixhiveHireDj),
                  child: Row(
                    children: [
                      VhAvatar(image: dj.avatarAsset, initials: dj.name, size: 44, ring: dj.available),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(dj.name, style: VhTypography.bodyStrong(vh.textPrimary)),
                            Text('${dj.city} · ${dj.genres}', style: VhTypography.caption(vh.textSecondary)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('★ ${dj.rating}', style: VhTypography.label(vh.brandOrange).copyWith(fontWeight: FontWeight.w700)),
                          Text(dj.available ? 'Available' : 'Busy', style: VhTypography.caption(dj.available ? vh.successGreen : vh.textMuted)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const VhSectionHeader(title: 'Mix library'),
            const SizedBox(height: 8),
            for (final m in MixhiveSeed.mixes)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: VhCard(
                  radius: 14,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push(Routes.mixhiveLibrary),
                  child: Row(
                    children: [
                      Icon(Icons.graphic_eq, color: vh.brandBlue, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                            Text('${m.dj} · ${m.duration} · ${VhFormat.compact(m.plays)} plays', style: VhTypography.caption(vh.textSecondary)),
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
    );
  }
}

/// S04 · Mixhive More tab: screens, notification centre, role switch, settings.
class MixhiveMoreScreen extends ConsumerWidget {
  const MixhiveMoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final items = <(String, String, IconData, String)>[
      ('DJ onboarding', 'S07-S14 · Become a DJ', Icons.badge_outlined, Routes.mixhiveDjOnboarding),
      ('My DJ Dashboard', 'S15-S21 · Bookings, calendar, analytics', Icons.dashboard_outlined, Routes.mixhiveDjDashboard),
      ('My bookings', 'S38-S40 · Booking details', Icons.calendar_month_outlined, Routes.mixhiveBookings),
      ('Stage & events', 'S41-S44', Icons.theater_comedy_outlined, Routes.mixhiveEvents),
      ('Live shows', 'S45-S49', Icons.sensors, Routes.mixhiveLiveShows),
      ('Battles & contests', 'S50-S59', Icons.sports_kabaddi, Routes.mixhiveBattles),
      ('Wallet & earnings', 'S60-S67', Icons.account_balance_wallet_outlined, Routes.mixhiveWallet),
      ('DJ Academy', 'S68-S74', Icons.school_outlined, Routes.mixhiveAcademy),
      ('Equipment marketplace', 'S75-S81', Icons.storefront_outlined, Routes.mixhiveMarketplace),
      ('Mix library', 'S82-S84', Icons.library_music_outlined, Routes.mixhiveLibrary),
      ('Mixhive for Business', 'S85-S88', Icons.business_center_outlined, Routes.mixhiveBusiness),
      ('Rescue, support & reviews', 'S89-S94', Icons.support_agent, Routes.mixhiveSupport),
      ('Admin portal (preview)', 'S95-S102', Icons.admin_panel_settings_outlined, Routes.mixhiveAdmin),
      ('Settings', 'S05 · Profile Settings', Icons.settings_outlined, Routes.mixhiveSettings),
      ('Back to Vocalhive', 'Switch experience', Icons.diversity_3, Routes.home),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          children: [
            Text('More', style: VhTypography.h1(vh.textPrimary)),
            const SizedBox(height: 12),
            VhCard(
              radius: 18,
              child: Row(
                children: [
                  const VhAvatar(image: HomeSeed.userAvatar, size: 52, ring: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mixhive Member', style: VhTypography.cardTitle(vh.textPrimary)),
                        Text('Role: Fan · Switch role in Profile Settings', style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
      ),
    );
  }
}
