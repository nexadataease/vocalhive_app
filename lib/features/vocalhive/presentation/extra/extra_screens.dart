// Social extra screens: Following (24:1788), Music (25:2060), Media (29:2648),
// Media Delete (29:3367), Media Empty (29:3452), Creator Analytics (30:3965),
// Search, Group (Featured group).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

class FollowingScreen extends ConsumerWidget {
  const FollowingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final filter = ref.watch(followingFilterProvider);
    final feed = ref.watch(feedControllerProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Following'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhPillTabs(
            tabs: const ['Following', 'Followers', 'Suggested'],
            currentIndex: ['Following', 'Followers', 'Suggested'].indexOf(filter),
            onChanged: (i) =>
                ref.read(followingFilterProvider.notifier).set(['Following', 'Followers', 'Suggested'][i]),
          ),
          const SizedBox(height: 14),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final creator in HomeSeed.following)
                  VhListTile(
                    leading: VhAvatar(image: creator.$2, initials: creator.$1, size: 44),
                    title: creator.$1,
                    subtitle: '${VhFormat.compact(creator.$3)} followers',
                    trailing: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(44, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: () {},
                      child: const Text('Following'),
                    ),
                    showChevron: false,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const VhSectionHeader(title: 'Latest from Following'),
          const SizedBox(height: 4),
          for (final post in feed.posts.where((p) => p.isFollowing))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: VhCard(
                radius: 16,
                onTap: () => context.push(Routes.home),
                child: Text(post.text, style: VhTypography.body(vh.textPrimary)),
              ),
            ),
        ],
      ),
    );
  }
}

class MusicScreen extends ConsumerWidget {
  const MusicScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final reels = ref.watch(reelsProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Music', subtitle: 'Tracks and reels from the community'),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: reels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final r = reels[i];
          return VhCard(
            padding: const EdgeInsets.all(10),
            radius: 16,
            onTap: () => context.push(Routes.reels),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: Image.asset(
                      r.imageAsset ?? HomeSeed.djHero,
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
                      Text(r.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                      Text(r.music, style: VhTypography.caption(vh.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.play_circle_outline, color: vh.brandBlue, size: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MediaScreen extends ConsumerStatefulWidget {
  const MediaScreen({super.key});

  @override
  ConsumerState<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends ConsumerState<MediaScreen> {
  final List<int> _items = List<int>.generate(HomeSeed.media.length, (i) => i);
  bool _selectMode = false;
  final Set<int> _selected = {};

  void _deleteSelected() {
    setState(() {
      _items.removeWhere(_selected.contains);
      _selected.clear();
      _selectMode = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Media removed from this list (local demo state).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Scaffold(
      appBar: VhTopBar(
        title: 'Media',
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: () => setState(() {
                _selectMode = !_selectMode;
                _selected.clear();
              }),
              child: Text(_selectMode ? 'Cancel' : 'Edit'),
            ),
        ],
      ),
      body: _items.isEmpty
          // 29:3452 · Media Empty
          ? const VhEmptyState(
              title: 'No media yet',
              message: 'Photos and videos you post appear here.',
              icon: Icons.photo_library_outlined,
            )
          : Column(
              children: [
                if (_selectMode)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_selected.length} selected',
                            style: VhTypography.label(vh.textSecondary),
                          ),
                        ),
                        VhPrimaryButton(
                          label: 'Delete',
                          height: 40,
                          fullWidth: false,
                          onPressed: _selected.isEmpty ? null : _deleteSelected,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = HomeSeed.media[_items[index]];
                      final selected = _selected.contains(_items[index]);
                      return GestureDetector(
                        onTap: _selectMode
                            ? () => setState(() {
                                  if (!_selected.remove(_items[index])) {
                                    _selected.add(_items[index]);
                                  }
                                })
                            : null,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                item.$1,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(color: vh.bgSurfaceBlue),
                              ),
                            ),
                            if (_selectMode)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: selected ? vh.brandBlue : vh.bgBase.withValues(alpha: 0.8),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: vh.brandBlue),
                                  ),
                                  child: selected ? Icon(Icons.check, size: 14, color: vh.white) : null,
                                ),
                              ),
                            Positioned(
                              left: 6,
                              right: 6,
                              bottom: 4,
                              child: Text(
                                item.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VhTypography.badge(vh.white),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    const weeks = [0.35, 0.5, 0.42, 0.68, 0.8, 0.6, 0.9];
    return Scaffold(
      appBar: const VhTopBar(title: 'Creator Analytics', subtitle: 'Last 7 days'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Row(
            children: [
              Expanded(child: VhStatTile(label: 'Total followers', value: '42.1K', icon: Icons.people_alt_outlined)),
              SizedBox(width: 10),
              Expanded(child: VhStatTile(label: 'Post views', value: '128K', icon: Icons.visibility_outlined, color: Color(0xFF12B76A))),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(child: VhStatTile(label: 'Gifts received', value: '54', icon: Icons.card_giftcard_outlined, color: Color(0xFFFF7A00))),
              SizedBox(width: 10),
              Expanded(child: VhStatTile(label: 'V-Coins earned', value: '3,240', icon: Icons.toll_outlined, color: Color(0xFFF7B231))),
            ],
          ),
          const SizedBox(height: 18),
          Text('Engagement this week', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 10),
          VhCard(
            child: SizedBox(
              height: 140,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final w in weeks)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Container(
                          height: 110 * w,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              colors: vh.groupBlue,
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          VhCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                VhListTile(
                  title: 'Top post',
                  subtitle: 'DJ King Zino post · 3.2K likes',
                  icon: Icons.trending_up,
                  onTap: () => context.push(Routes.home),
                ),
                VhListTile(
                  title: 'Wallet earnings',
                  subtitle: 'See gift and coin earnings',
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: () => context.push(Routes.wallet),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final query = _controller.text;
    final feed = ref.watch(feedControllerProvider);
    final feedController = ref.read(feedControllerProvider.notifier);
    final groups = ref.watch(featuredGroupsProvider);
    final reels = ref.watch(reelsProvider);
    final live = ref.watch(liveStreamsProvider);
    final q = query.trim().toLowerCase();
    final matchedGroups = groups.where((g) => g.name.toLowerCase().contains(q)).toList();
    final matchedReels = reels.where((r) => r.title.toLowerCase().contains(q) || r.author.toLowerCase().contains(q)).toList();
    final matchedLive = live.where((l) => l.title.toLowerCase().contains(q) || l.host.toLowerCase().contains(q)).toList();
    final matchedPosts = feed.posts.where((p) => p.text.toLowerCase().contains(q) || p.authorName.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: const VhTopBar(title: 'Search'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhSearchBar(
            controller: _controller,
            hint: 'Search the Community...',
            onChanged: (v) {
              feedController.setQuery(v);
              setState(() {});
            },
          ),
          const SizedBox(height: 14),
          if (q.isEmpty)
            Text(
              'Search for creators, groups, posts, live shows and reels.',
              style: VhTypography.body(vh.textSecondary),
            )
          else ...[
            if (matchedPosts.isNotEmpty) ...[
              const VhSectionHeader(title: 'Posts'),
              for (final p in matchedPosts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    radius: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.authorName, style: VhTypography.bodyStrong(vh.textPrimary)),
                        const SizedBox(height: 4),
                        Text(p.text, style: VhTypography.body(vh.textSecondary)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
            if (matchedGroups.isNotEmpty) ...[
              const VhSectionHeader(title: 'Groups'),
              for (final g in matchedGroups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    radius: 14,
                    onTap: () => context.push('/groups/${g.id}'),
                    child: Row(
                      children: [
                        Expanded(child: Text(g.name, style: VhTypography.bodyStrong(vh.textPrimary))),
                        Text(g.membersLabel, style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
            if (matchedLive.isNotEmpty) ...[
              const VhSectionHeader(title: 'Live'),
              for (final l in matchedLive)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    radius: 14,
                    onTap: () => context.push('/live/${l.id}'),
                    child: Row(
                      children: [
                        const VhBadge(live: true, compact: true),
                        const SizedBox(width: 8),
                        Expanded(child: Text(l.title, style: VhTypography.bodyStrong(vh.textPrimary))),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
            if (matchedReels.isNotEmpty) ...[
              const VhSectionHeader(title: 'Reels'),
              for (final r in matchedReels)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VhCard(
                    radius: 14,
                    onTap: () => context.push(Routes.reels),
                    child: Row(
                      children: [
                        Expanded(child: Text(r.title, style: VhTypography.bodyStrong(vh.textPrimary))),
                        Text(r.author, style: VhTypography.caption(vh.textSecondary)),
                      ],
                    ),
                  ),
                ),
            ],
            if (matchedPosts.isEmpty && matchedGroups.isEmpty && matchedLive.isEmpty && matchedReels.isEmpty)
              const VhEmptyState(
                title: 'No results',
                message: 'Try a different name, group or hashtag.',
                icon: Icons.search_off,
              ),
          ],
        ],
      ),
    );
  }
}

class GroupScreen extends ConsumerWidget {
  const GroupScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final groups = ref.watch(featuredGroupsProvider);
    final group = groups.firstWhere((g) => g.id == id, orElse: () => groups.first);
    final joined = ref.watch(feedControllerProvider).joinedGroupIds.contains(group.id);
    final feed = ref.watch(feedControllerProvider);
    final posts = feed.posts.where((p) => p.groupName == group.name).toList();
    return Scaffold(
      appBar: VhTopBar(title: group.name, subtitle: group.membersLabel),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          VhCard(
            gradient: switch (group.gradientKey) {
              'navy' => vh.groupNavy,
              'orange' => vh.groupOrange,
              'green' => vh.groupGreen,
              _ => vh.groupBlue,
            },
            border: false,
            radius: 20,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(group.icon, color: vh.white, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group.name, style: VhTypography.title(vh.white)),
                      Text(group.membersLabel, style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: joined ? vh.white.withValues(alpha: 0.25) : vh.white,
                    foregroundColor: joined ? vh.white : vh.brandBlue,
                    minimumSize: const Size(44, 36),
                  ),
                  onPressed: () => ref.read(feedControllerProvider.notifier).toggleJoin(group.id),
                  child: Text(joined ? 'Joined' : 'Join'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const VhSectionHeader(title: 'Group posts'),
          const SizedBox(height: 6),
          if (posts.isEmpty)
            const VhEmptyState(
              title: 'No posts in this group yet',
              message: 'Be the first to start the conversation.',
              icon: Icons.forum_outlined,
            )
          else
            for (final p in posts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: VhCard(
                  radius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.authorName, style: VhTypography.bodyStrong(vh.textPrimary)),
                      const SizedBox(height: 4),
                      Text(p.text, style: VhTypography.body(vh.textSecondary)),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
