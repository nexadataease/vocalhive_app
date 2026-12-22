import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_media_cover.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../data/repositories/community_repository_impl.dart';
import '../../domain/entities/community_models.dart';
import '../../domain/repositories/community_repository.dart';

/// Figma frame "Community Home" (node 17:2).
class CommunityHomePage extends StatelessWidget {
  const CommunityHomePage({super.key});

  void _showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openCreateSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.edit_square, color: AppColors.blue),
                title: const Text('Create Post'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.createPost);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.blue,
                ),
                title: const Text('Add Story'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.addStory);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMoreSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.mail_outline_rounded,
                    color: AppColors.blue),
                title: const Text('Messages'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.messages);
                },
              ),
              ListTile(
                leading: const Icon(Icons.people_outline_rounded,
                    color: AppColors.blue),
                title: const Text('Following'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.following);
                },
              ),
              ListTile(
                leading: const Icon(Icons.music_note_rounded,
                    color: AppColors.blue),
                title: const Text('Music'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.music);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.blue,
                ),
                title: const Text('Wallet'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.wallet);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.blue,
                ),
                title: const Text('Add Story'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.addStory);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CommunityRepository repo = sl<CommunityRepository>();
    final trending = repo.trendingCreators;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                children: [
                  _Header(
                    onSearch: () => _showInfo(
                      context,
                      'Search is not connected yet.',
                    ),
                    onBell: () => context.push(AppRoutes.messages),
                    onAvatar: () => context.push(AppRoutes.music),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: _SearchBar(
                      onTap: () => _showInfo(
                        context,
                        'Search is not connected yet.',
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          _FilterChipItem(label: 'Reels', icon: Icons.movie_rounded),
                          _FilterChipItem(label: 'Music', icon: Icons.music_note_rounded),
                          _FilterChipItem(label: 'Creators', icon: Icons.group_rounded),
                          _FilterChipItem(label: 'Live', icon: Icons.sensors_rounded),
                          _FilterChipItem(label: 'Events', icon: Icons.calendar_month_rounded),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _DiscoverBanner(
                      onExplore: () => context.push(AppRoutes.music),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: AppSectionHeader(
                      title: 'Trending Now 🔥',
                      actionLabel: 'See All',
                      onAction: () => context.push(AppRoutes.following),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 143,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: trending.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, index) =>
                          _TrendingCard(creator: trending[index]),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: AppSectionHeader(
                      title: 'Live Now 🔴',
                      actionLabel: 'See All',
                      onAction: () => context.push(AppRoutes.viewStory),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: _LiveCard(
                      onJoin: () => context.push(AppRoutes.viewStory),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: AppSectionHeader(title: 'Explore More'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ExploreCard(
                            icon: Icons.emoji_events_rounded,
                            title: 'VR Music\nContest',
                            action: 'Compete Now',
                            color: AppColors.purple,
                            onTap: () => _showInfo(
                              context,
                              'VR Music Contest is not built yet.',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ExploreCard(
                            icon: Icons.calendar_month_rounded,
                            title: 'Events &\nChallenges',
                            action: 'Join Now',
                            color: AppColors.orange,
                            onTap: () => _showInfo(
                              context,
                              'Events & Challenges are not built yet.',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ExploreCard(
                            icon: Icons.groups_rounded,
                            title: 'Vocalhive\nCommunity',
                            action: 'Be Part',
                            color: AppColors.violet,
                            onTap: () => context.push(AppRoutes.following),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ExploreCard(
                            icon: Icons.shopping_cart_rounded,
                            title: 'Market\nplace',
                            action: 'Shop Now',
                            color: AppColors.green,
                            onTap: () => _showInfo(
                              context,
                              'Marketplace is not built yet.',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppBottomNav(
              activeIndex: 0,
              onHome: () {},
              onDiscover: () => _showInfo(
                context,
                'Discover is this page.',
              ),
              onCreate: () => _openCreateSheet(context),
              onContests: () => _showInfo(
                context,
                'Contests are not built yet.',
              ),
              onMore: () => _openMoreSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onSearch,
    required this.onBell,
    required this.onAvatar,
  });

  final VoidCallback onSearch;
  final VoidCallback onBell;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const AppLogo(size: 32),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vocalhive',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blue,
                    height: 1.1,
                  ),
                ),
                Text(
                  '…unmute the future',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.hint,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          AppCircleIconButton(
            icon: Icons.search_rounded,
            background: Colors.white,
            size: 34,
            onTap: onSearch,
          ),
          const SizedBox(width: 8),
          AppCircleIconButton(
            icon: Icons.notifications_rounded,
            background: Colors.white,
            size: 34,
            badgeCount: '4',
            onTap: onBell,
          ),
          const SizedBox(width: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAvatar,
            child: const AppAvatar(
              size: 36,
              initials: 'AV',
              ringColor: AppColors.warmRing,
              ringWidth: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.mist,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          children: [
            Icon(Icons.search_rounded, size: 18, color: AppColors.hint),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Search for creators, songs, DJs, or events...',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.hint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final selected = label == 'Reels';
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.blue : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? Colors.white : AppColors.ink,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverBanner extends StatelessWidget {
  const _DiscoverBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return AppMediaCover(
      asset: CommunityRepositoryImpl.heroAsset,
      height: 146,
      radius: 20,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppColors.navy.withValues(alpha: 0.92),
              AppColors.navy.withValues(alpha: 0.55),
              AppColors.navy.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Discover\nAmazing Talent',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'on',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              Text(
                'Vocalhive',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.amber,
                  height: 1.15,
                  shadows: const [
                    Shadow(color: AppColors.orange, blurRadius: 12),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Watch · Listen · Engage',
                style: TextStyle(
                  fontSize: 9.5,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onExplore,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Explore Now',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ],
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

class _TrendingCard extends StatelessWidget {
  const _TrendingCard({required this.creator});

  final CommunityCreator creator;

  @override
  Widget build(BuildContext context) {
    final color = Color(creator.backgroundValue ?? 0xFF1558E8);
    return SizedBox(
      width: 86,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            height: 86,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, Color.lerp(color, AppColors.navy, 0.4)!],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      creator.initials,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.play_arrow_rounded,
                          size: 10,
                          color: Colors.white,
                        ),
                        Text(
                          creator.views ?? '',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Flexible(
                child: Text(
                  creator.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.2,
                  ),
                ),
              ),
              if (creator.verified) ...[
                const SizedBox(width: 3),
                const VerifiedBadge(size: 11),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            creator.role,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9, color: AppColors.hint),
          ),
        ],
      ),
    );
  }
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.onJoin});

  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return AppMediaCover(
      asset: CommunityRepositoryImpl.storyAsset,
      height: 136,
      radius: 18,
      alignment: const Alignment(0, -0.4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.navy.withValues(alpha: 0.55),
              AppColors.navy.withValues(alpha: 0.85),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Text(
                'MIXHIVE Live DJ Session',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Good Music. Great Vibes.',
                style: TextStyle(fontSize: 10, color: Colors.white70),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  const Icon(
                    Icons.visibility_rounded,
                    size: 14,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '12.5K Watching',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onJoin,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amber,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Join Live',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          SizedBox(width: 3),
                          Icon(
                            Icons.play_arrow_rounded,
                            size: 13,
                            color: AppColors.ink,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.icon,
    required this.title,
    required this.action,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String action;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 102,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, AppColors.navy, 0.25)!],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 5),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                action,
                style: const TextStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
