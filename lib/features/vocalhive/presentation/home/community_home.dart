// 05 · Community Home — Figma frame 2:243 (reference screenshot: .cloud-attachments/334a...webp).
// Header 2:258, Community Heading 2:276, Search Bar 2:287, Stories 2:291,
// Featured Groups 2:326, Feed Filters 2:355, posts 2:387 and 2:426, FAB 2:443,
// Bottom Navigation 2:446.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_logo.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/home_seed.dart';
import '../../domain/models.dart';
import '../providers/feed_controller.dart';

class CommunityHomeScreen extends ConsumerWidget {
  const CommunityHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final feed = ref.watch(feedControllerProvider);
    final stories = ref.watch(storiesProvider);
    final groups = ref.watch(featuredGroupsProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final posts = feed.visiblePosts;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 220,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: vh.headerGradient,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Header(unread: unread),
                          const SizedBox(height: 8),
                          const _CommunityHeading(),
                          const SizedBox(height: 12),
                          _CommunitySearch(initialQuery: feed.query),
                          const SizedBox(height: 14),
                          _StoryRow(stories: stories),
                          const SizedBox(height: 12),
                          VhSectionHeader(
                            title: 'Featured Groups',
                            onAction: () => context.push('/vocalhive/screen/G1'),
                          ),
                          const SizedBox(height: 4),
                          _FeaturedGroups(groups: groups, joined: feed.joinedGroupIds),
                          const SizedBox(height: 14),
                          _FilterRow(active: feed.filter),
                          const SizedBox(height: 12),
                          if (posts.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 32, bottom: 24),
                              child: VhEmptyState(
                                title: 'No posts here yet',
                                message: feed.query.isNotEmpty
                                    ? 'No posts match "${feed.query}". Try another search.'
                                    : 'Try another filter or write the first post.',
                                icon: Icons.dynamic_feed_outlined,
                                actionLabel: 'Create Post',
                                onAction: () => context.push(Routes.createPost),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    sliver: SliverList.separated(
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => PostCard(
                        post: posts[index],
                        liked: feed.likedIds.contains(posts[index].id),
                        saved: feed.savedIds.contains(posts[index].id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: _ComposeFab(onTap: () => context.push(Routes.createPost)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Image.asset('assets/images/logow.png', width: 30, height: 30,),
          // const VhLogo(
          //   size: 34,
          //   showTagline: true,
          //   tile: false,
          //   wordmarkSize: 21,
          // ),
          const Spacer(),
          VhIconButton(
            icon: Icons.notifications_none_rounded,
            filled: false,
            badge: unread > 0 ? unread : null,
            semanticLabel: 'Notifications',
            onPressed: () => context.push(Routes.notifications),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => context.push(Routes.profile),
            child: VhAvatar(
              image: HomeSeed.userAvatar,
              size: 38,
              ring: true,
              ringColors: [vh.brandOrange, vh.brandGold],
              semanticLabel: 'Your profile',
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityHeading extends StatelessWidget {
  const _CommunityHeading();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      children: [
        Icon(Icons.diversity_3, color: vh.brandBlue, size: 22),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Community',
                style: VhTypography.h2(vh.textPrimary).copyWith(fontSize: 20, height: 1.1),
              ),
              Text(
                'Connect • Engage • Belong',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VhTypography.caption(vh.textSecondary).copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
        _CreatePostPill(onTap: () => context.push(Routes.createPost)),
      ],
    );
  }
}

class _CreatePostPill extends StatelessWidget {
  const _CreatePostPill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: 'Create Post',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          height: 38,
          padding: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: vh.brandOrange.withValues(alpha: 0.65), width: 1.5),
            color: vh.brandBlue,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: vh.composeGradient),
                ),
                child: Icon(Icons.add, size: 18, color: vh.white),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'Create Post',
                  style: VhTypography.caption(vh.white).copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommunitySearch extends ConsumerStatefulWidget {
  const _CommunitySearch({required this.initialQuery});
  final String initialQuery;

  @override
  ConsumerState<_CommunitySearch> createState() => _CommunitySearchState();
}

class _CommunitySearchState extends ConsumerState<_CommunitySearch> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VhSearchBar(
      controller: _controller,
      hint: 'Search the Community...',
      onChanged: (value) =>
          ref.read(feedControllerProvider.notifier).setQuery(value),
      onSubmitted: (value) {
        ref.read(feedControllerProvider.notifier).setQuery(value);
        context.push(Routes.search);
      },
      trailing: IconButton(
        tooltip: 'Open Discover search',
        onPressed: () => context.push(Routes.search),
        icon: Icon(Icons.tune, size: 18, color: context.vh.textSecondary),
      ),
    );
  }
}

class _StoryRow extends StatelessWidget {
  const _StoryRow({required this.stories});
  final List<StoryItem> stories;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: stories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == stories.length) {
            return Center(
              child: Semantics(
                button: true,
                label: 'More stories',
                child: InkWell(
                  onTap: () => context.push(Routes.story),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: vh.brandBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.chevron_right, size: 18, color: vh.white),
                  ),
                ),
              ),
            );
          }
          return _StoryTile(story: stories[index]);
        },
      ),
    );
  }
}

class _StoryTile extends StatelessWidget {
  const _StoryTile({required this.story});
  final StoryItem story;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return GestureDetector(
      onTap: () => context.push(story.isAdd ? Routes.addStory : Routes.story),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        child: Column(
          children: [
            if (story.isAdd)
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: vh.storyRing),
                ),
                padding: const EdgeInsets.all(2.5),
                child: Container(
                  decoration: BoxDecoration(
                    color: vh.bgBase,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: vh.brandBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.add, color: vh.white, size: 24),
                  ),
                ),
              )
            else
              VhAvatar(
                image: story.avatarAsset,
                initials: story.name,
                size: 54,
                ring: true,
                ringColors: story.isOwn ? [vh.brandOrange, vh.brandGold] : null,
                badge: story.isLive ? const VhBadge(live: true, compact: true) : null,
              ),
            const SizedBox(height: 4),
            Text(
              story.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: VhTypography.badge(vh.textPrimary).copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedGroups extends ConsumerWidget {
  const _FeaturedGroups({required this.groups, required this.joined});
  final List<FeaturedGroup> groups;
  final Set<String> joined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: groups.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final group = groups[index];
          final isJoined = joined.contains(group.id);
          return _GroupCard(
            group: group,
            joined: isJoined,
            onJoin: () =>
                ref.read(feedControllerProvider.notifier).toggleJoin(group.id),
            onTap: () => context.push('/groups/${group.id}'),
          );
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.joined,
    required this.onJoin,
    required this.onTap,
  });

  final FeaturedGroup group;
  final bool joined;
  final VoidCallback onJoin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final colors = switch (group.gradientKey) {
      'navy' => vh.groupNavy,
      'orange' => vh.groupOrange,
      'green' => vh.groupGreen,
      _ => vh.groupBlue,
    };
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 92,
        height: 120,
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Icon(group.icon, color: vh.white, size: 20),
            const SizedBox(height: 4),
            Text(
              group.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: VhTypography.badge(vh.white).copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            const Spacer(),
            Text(
              group.membersLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VhTypography.caption(vh.white.withValues(alpha: 0.85))
                  .copyWith(fontSize: 9.5),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 20,
              width: double.infinity,
              child: Material(
                color: joined ? vh.white.withValues(alpha: 0.25) : vh.white,
                shape: const StadiumBorder(),
                child: InkWell(
                  onTap: onJoin,
                  customBorder: const StadiumBorder(),
                  child: Center(
                    child: Text(
                      joined ? 'Joined' : 'Join',
                      style: VhTypography.badge(
                        joined ? vh.white : colors.first,
                      ).copyWith(fontSize: 9.5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends ConsumerWidget {
  const _FilterRow({required this.active});
  final String active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: HomeSeed.filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = HomeSeed.filters[index];
          final selected = label == active;
          final icon = switch (label) {
            'Trending' => Icons.local_fire_department,
            'Latest' => Icons.schedule,
            'Following' => Icons.people_alt_outlined,
            _ => Icons.event_outlined,
          };
          return Semantics(
            selected: selected,
            button: true,
            label: label,
            child: Material(
              color: selected ? vh.brandBlue : vh.bgSurfaceBlue,
              shape: const StadiumBorder(),
              child: InkWell(
                onTap: () => ref.read(feedControllerProvider.notifier).setFilter(label),
                customBorder: const StadiumBorder(),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: selected ? vh.white : vh.brandBlue),
                      const SizedBox(width: 5),
                      Text(
                        label,
                        style: VhTypography.caption(selected ? vh.white : vh.textPrimary)
                            .copyWith(
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post, required this.liked, required this.saved});

  final FeedPost post;
  final bool liked;
  final bool saved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final likeCount = post.likes + (liked ? 1 : 0);
    final controller = ref.read(feedControllerProvider.notifier);
    return VhCard(
      padding: const EdgeInsets.all(11),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VhAvatar(
                image: post.avatarAsset,
                initials: post.authorName,
                size: 40,
                verified: post.verified,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VhTypography.label(vh.textPrimary)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post.meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VhTypography.caption(vh.textSecondary).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Post options',
                onPressed: () => _showPostOptions(context, ref, post),
                icon: Icon(Icons.more_horiz, color: vh.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(post.text, style: VhTypography.body(vh.textPrimary).copyWith(fontSize: 13.5)),
          if (post.imageAsset != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 150,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: vh.groupBlue),
                      ),
                    ),
                    Image.asset(
                      post.imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            vh.brandNavyDeep.withValues(alpha: 0),
                            vh.brandNavyDeep.withValues(alpha: 0.55),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                    if (post.imageOverlay != null)
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              post.imageOverlay!,
                              textAlign: TextAlign.right,
                              style: VhTypography.script(vh.white).copyWith(fontSize: 22),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 96,
                              height: 3,
                              decoration: BoxDecoration(
                                color: vh.brandOrange,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _PostAction(
                icon: liked ? Icons.favorite : Icons.favorite_border,
                label: VhFormat.compact(likeCount),
                color: liked ? vh.liveRed : vh.textPrimary,
                semanticLabel: 'Like',
                onTap: () => controller.toggleLike(post.id),
              ),
              const SizedBox(width: 6),
              _PostAction(
                icon: Icons.chat_bubble_outline,
                label: '${post.comments}',
                semanticLabel: 'Comment',
                onTap: () => context.push(Routes.messages),
              ),
              const SizedBox(width: 6),
              _PostAction(
                icon: Icons.share_outlined,
                label: '${post.shares}',
                semanticLabel: 'Share',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Post link copied.')),
                ),
              ),
              const Spacer(),
              _PostAction(
                icon: saved ? Icons.bookmark : Icons.bookmark_border,
                label: 'Save',
                color: saved ? vh.brandBlue : vh.textPrimary,
                semanticLabel: 'Save',
                onTap: () => controller.toggleSave(post.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PostAction extends StatelessWidget {
  const _PostAction({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.semanticLabel,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String semanticLabel;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final fg = color ?? vh.textSecondary;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 19, color: fg),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: VhTypography.caption(fg).copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showPostOptions(BuildContext context, WidgetRef ref, FeedPost post) {
  showVhSheet<void>(
    context: context,
    builder: (sheetContext) => VhSheet(
      title: 'Post options',
      child: Column(
        children: [
          VhListTile(
            title: 'Report',
            icon: Icons.flag_outlined,
            showChevron: false,
            onTap: () {
              Navigator.of(sheetContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report received. Our team will review this post.')),
              );
            },
          ),
          VhListTile(
            title: 'Hide',
            icon: Icons.visibility_off_outlined,
            showChevron: false,
            onTap: () {
              Navigator.of(sheetContext).pop();
              ref.read(feedControllerProvider.notifier).hidePost(post.id);
            },
          ),
          VhListTile(
            title: 'Copy link',
            icon: Icons.link,
            showChevron: false,
            onTap: () {
              Navigator.of(sheetContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Link copied.')),
              );
            },
          ),
          VhListTile(
            title: 'Cancel',
            icon: Icons.close,
            showChevron: false,
            onTap: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      ),
    ),
  );
}

class _ComposeFab extends StatelessWidget {
  const _ComposeFab({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: 'Create Post',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: vh.composeGradient),
            boxShadow: [
              BoxShadow(
                color: vh.brandBlue.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(Icons.edit_outlined, color: vh.white, size: 24),
        ),
      ),
    );
  }
}
