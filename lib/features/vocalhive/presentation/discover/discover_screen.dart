// 09 · Discover — Figma frame 17:6 (Vocalhive page).
// Search field, category chips, trending creators, groups and live cards.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

final discoverCategoryProvider = NotifierProvider<DiscoverCategory, String>(
  DiscoverCategory.new,
);

class DiscoverCategory extends Notifier<String> {
  @override
  String build() => 'All';
  void set(String value) => state = value;
}

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  static const _categories = ['All', 'Creators', 'Groups', 'Live', 'Music', 'Reels'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final category = ref.watch(discoverCategoryProvider);
    final groups = ref.watch(featuredGroupsProvider);
    final live = ref.watch(liveStreamsProvider);
    final reels = ref.watch(reelsProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          children: [
            Text('Discover', style: VhTypography.h1(vh.textPrimary)),
            const SizedBox(height: 4),
            Text(
              'Find creators, groups, live shows and music.',
              style: VhTypography.caption(vh.textSecondary),
            ),
            const SizedBox(height: 14),
            VhSearchBar(
              hint: 'Search creators, groups, live...',
              onSubmitted: (_) => context.push(Routes.search),
              trailing: Icon(Icons.tune, size: 18, color: vh.textSecondary),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => VhChip(
                  label: _categories[i],
                  selected: category == _categories[i],
                  onTap: () => ref.read(discoverCategoryProvider.notifier).set(_categories[i]),
                ),
              ),
            ),
            if (category == 'All' || category == 'Creators') ...[
              const SizedBox(height: 18),
              VhSectionHeader(
                title: 'Trending Creators',
                onAction: () => context.push(Routes.following),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 128,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: HomeSeed.following.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final creator = HomeSeed.following[i];
                    return VhCard(
                      width: 112,
                      padding: const EdgeInsets.all(10),
                      radius: VhRadii.lg,
                      onTap: () => context.push(Routes.profile),
                      child: Column(
                        children: [
                          VhAvatar(
                            image: creator.$2,
                            initials: creator.$1,
                            size: 46,
                            ring: true,
                            verified: true,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            creator.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VhTypography.caption(vh.textPrimary)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${VhFormat.compact(creator.$3)} followers',
                            style: VhTypography.caption(vh.textMuted).copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
            if (category == 'All' || category == 'Groups') ...[
              const SizedBox(height: 18),
              const VhSectionHeader(title: 'Popular Groups'),
              const SizedBox(height: 4),
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    padding: const EdgeInsets.all(10),
                    radius: VhRadii.lg,
                    onTap: () => context.push('/groups/${g.id}'),
                    child: Row(
                      children: [
                        VhGradientBox(
                          width: 44,
                          height: 44,
                          radius: 12,
                          colors: switch (g.gradientKey) {
                            'navy' => vh.groupNavy,
                            'orange' => vh.groupOrange,
                            'green' => vh.groupGreen,
                            _ => vh.groupBlue,
                          },
                          child: Icon(g.icon, color: vh.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.name, style: VhTypography.bodyStrong(vh.textPrimary)),
                              Text(g.membersLabel, style: VhTypography.caption(vh.textSecondary)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: vh.textMuted),
                      ],
                    ),
                  ),
                ),
            ],
            if (category == 'All' || category == 'Live') ...[
              const SizedBox(height: 18),
              VhSectionHeader(
                title: 'Live Now',
                onAction: () => context.push(Routes.live),
              ),
              const SizedBox(height: 8),
              for (final l in live.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: VhCard(
                    padding: const EdgeInsets.all(10),
                    radius: VhRadii.lg,
                    onTap: () => context.push('/live/${l.id}'),
                    child: Row(
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 72,
                                height: 54,
                                child: Image.asset(
                                  l.imageAsset ?? HomeSeed.djHero,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(color: vh.bgSurfaceBlue),
                                ),
                              ),
                            ),
                            const Positioned(left: 6, top: 6, child: VhBadge(live: true, compact: true)),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                              Text(
                                '${l.host} · ${VhFormat.compact(l.viewers)} watching',
                                style: VhTypography.caption(vh.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            if (category == 'All' || category == 'Reels' || category == 'Music') ...[
              const SizedBox(height: 18),
              VhSectionHeader(
                title: 'Reels',
                onAction: () => context.push(Routes.reels),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 176,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: reels.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final r = reels[i];
                    return GestureDetector(
                      onTap: () => context.push(Routes.reels),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: 120,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                r.imageAsset ?? HomeSeed.djHero,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    Container(decoration: BoxDecoration(gradient: LinearGradient(colors: vh.groupNavy))),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [vh.brandNavyDeep.withValues(alpha: 0), vh.brandNavyDeep.withValues(alpha: 0.8)],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 8,
                                right: 8,
                                bottom: 8,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: VhTypography.caption(vh.white).copyWith(fontWeight: FontWeight.w700)),
                                    Text(r.author, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.caption(vh.white.withValues(alpha: 0.8)).copyWith(fontSize: 10)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
