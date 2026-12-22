import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/app_media_cover.dart';
import '../../../../shared/widgets/app_pill_chip.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../onboarding/presentation/widgets/sound_wave.dart';
import '../../data/repositories/community_repository_impl.dart';
import '../../domain/entities/community_models.dart';
import '../../domain/repositories/community_repository.dart';

/// Figma frame "Music" (node 25:2112).
class MusicPage extends StatefulWidget {
  const MusicPage({super.key});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {
  String _tab = 'Posts';

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final CommunityRepository repo = sl<CommunityRepository>();
    final creator = repo.featuredCreator;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _MusicHeader(
                    creator: creator,
                    onBack: _close,
                    onSearch: () => _showInfo('Search is not connected yet.'),
                    onBell: () => context.push(AppRoutes.messages),
                    onAvatar: () => _showInfo('You are on the Music page.'),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -24),
                    child: _ProfileCard(
                      creator: creator,
                      onFollowing: () => context.push(AppRoutes.following),
                      onMessage: () => context.push(AppRoutes.messages),
                      onMore: () => _showInfo('Profile options are not built yet.'),
                      onShare: () => _showInfo('Share is not built yet.'),
                      onGift: () => _showInfo('Gifting is not built yet.'),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final tab in const [
                              ('Posts', Icons.grid_view_rounded),
                              ('Reels', Icons.movie_rounded),
                              ('Music', Icons.music_note_rounded),
                              ('Media', Icons.photo_library_rounded),
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 7),
                                child: AppPillChip(
                                  label: tab.$1,
                                  icon: tab.$2,
                                  selected: _tab == tab.$1,
                                  height: 32,
                                  onTap: () => setState(() => _tab = tab.$1),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                _PostCard(
                                  asset:
                                      CommunityRepositoryImpl.storyAsset,
                                  badgeIcon: Icons.play_arrow_rounded,
                                  badgeLabel: '245K',
                                  trailingLabel: '03:45',
                                  title: 'Reset Naija to Greatness',
                                  hashtags:
                                      '#MakeDaura2027 #MusicForChange',
                                  likes: '12.8K',
                                  comments: '842',
                                  shares: '1.2K',
                                ),
                                const SizedBox(height: 14),
                                _LivePostCard(
                                  onJoin: () =>
                                      context.push(AppRoutes.viewStory),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              children: [
                                _MusicTrackCard(
                                  onPlay: () => _showInfo(
                                    'Music player is not built yet.',
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _PostCard(
                                  asset:
                                      CommunityRepositoryImpl.storyAsset,
                                  badgeIcon: Icons.photo_library_rounded,
                                  badgeLabel: '8',
                                  title:
                                      'Thank you all for the amazing support! 🙏💙',
                                  hashtags:
                                      '#VocalhiveFamily #Gratitude',
                                  likes: '15.2K',
                                  comments: '721',
                                  shares: '1.1K',
                                  imageHeight: 112,
                                ),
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
            AppBottomNav(
              activeIndex: 0,
              onHome: () => context.go(AppRoutes.home),
              onDiscover: () => context.go(AppRoutes.home),
              onCreate: () => context.push(AppRoutes.createPost),
              onContests: () => _showInfo('Contests are not built yet.'),
              onMore: () => context.push(AppRoutes.messages),
            ),
          ],
        ),
      ),
    );
  }
}

class _MusicHeader extends StatelessWidget {
  const _MusicHeader({
    required this.creator,
    required this.onBack,
    required this.onSearch,
    required this.onBell,
    required this.onAvatar,
  });

  final CommunityCreator creator;
  final VoidCallback onBack;
  final VoidCallback onSearch;
  final VoidCallback onBell;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 196,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1B45), Color(0xFF123C92)],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -18,
            top: 30,
            child: Icon(
              Icons.mic_rounded,
              size: 150,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -70,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.blue.withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppCircleIconButton(
                      icon: Icons.chevron_left_rounded,
                      size: 36,
                      translucent: true,
                      iconColor: Colors.white,
                      onTap: onBack,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const AppLogo(size: 26),
                    ),
                    const SizedBox(width: 8),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Vocalhive',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          '…unmute the future',
                          style: TextStyle(
                            fontSize: 7,
                            color: Colors.white60,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    AppCircleIconButton(
                      icon: Icons.search_rounded,
                      size: 32,
                      translucent: true,
                      iconColor: Colors.white,
                      onTap: onSearch,
                    ),
                    const SizedBox(width: 6),
                    AppCircleIconButton(
                      icon: Icons.notifications_rounded,
                      size: 32,
                      translucent: true,
                      iconColor: Colors.white,
                      badgeCount: '4',
                      onTap: onBell,
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onAvatar,
                      child: AppAvatar(
                        size: 32,
                        initials: creator.initials,
                        ringColor: AppColors.warmRing,
                        ringWidth: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Music',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.08,
                  ),
                ),
                const Text(
                  'Connects Us',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    color: AppColors.orange,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  width: 32,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(2),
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.creator,
    required this.onFollowing,
    required this.onMessage,
    required this.onMore,
    required this.onShare,
    required this.onGift,
  });

  final CommunityCreator creator;
  final VoidCallback onFollowing;
  final VoidCallback onMessage;
  final VoidCallback onMore;
  final VoidCallback onShare;
  final VoidCallback onGift;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 46, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        creator.name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (creator.verified) const VerifiedBadge(size: 17),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  creator.handle,
                  style: const TextStyle(fontSize: 11, color: AppColors.hint),
                ),
                const SizedBox(height: 3),
                Text(
                  creator.role,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  creator.bio,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.blue,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 11,
                      color: AppColors.body,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      creator.location,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.body,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Stat(value: creator.postsCount, label: 'Posts'),
                    const _StatDivider(),
                    _Stat(value: creator.followersCount, label: 'Followers'),
                    const _StatDivider(),
                    _Stat(value: creator.followingCount, label: 'Following'),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.blueSoft,
                          borderRadius: BorderRadius.circular(21),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onFollowing,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.people_rounded,
                                      size: 14,
                                      color: AppColors.blue,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Following',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 20,
                              color: AppColors.blue.withValues(alpha: 0.25),
                            ),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onMessage,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_rounded,
                                      size: 13,
                                      color: AppColors.blue,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Message',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppCircleIconButton(
                      icon: Icons.share_rounded,
                      size: 40,
                      background: AppColors.blueSoft,
                      iconColor: AppColors.blue,
                      onTap: onShare,
                    ),
                    const SizedBox(width: 8),
                    AppCircleIconButton(
                      icon: Icons.card_giftcard_rounded,
                      size: 40,
                      background: AppColors.blueSoft,
                      iconColor: AppColors.blue,
                      onTap: onGift,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: -42,
            left: 20,
            child: AppAvatar(
              size: 82,
              initials: creator.initials,
              ringColor: AppColors.warmRing,
              ringWidth: 3,
              verified: true,
            ),
          ),
          Positioned(
            top: 6,
            right: 20,
            child: AppCircleIconButton(
              icon: Icons.more_horiz_rounded,
              size: 34,
              background: AppColors.mist,
              onTap: onMore,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: AppColors.body),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 26, color: AppColors.border);
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.asset,
    required this.badgeIcon,
    required this.badgeLabel,
    required this.title,
    required this.hashtags,
    required this.likes,
    required this.comments,
    required this.shares,
    this.trailingLabel,
    this.imageHeight = 146,
  });

  final String asset;
  final IconData badgeIcon;
  final String badgeLabel;
  final String? trailingLabel;
  final String title;
  final String hashtags;
  final String likes;
  final String comments;
  final String shares;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppMediaCover(
          asset: asset,
          height: imageHeight,
          radius: 14,
          child: Stack(
            children: [
              Positioned(
                left: 7,
                top: 7,
                child: _MediaBadge(icon: badgeIcon, label: badgeLabel),
              ),
              if (trailingLabel != null)
                Positioned(
                  right: 7,
                  bottom: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      trailingLabel!,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hashtags,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            color: AppColors.blue,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        _ActionsRow(likes: likes, comments: comments, shares: shares),
      ],
    );
  }
}

class _MediaBadge extends StatelessWidget {
  const _MediaBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.white),
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsRow extends StatelessWidget {
  const _ActionsRow({
    required this.likes,
    required this.comments,
    required this.shares,
  });

  final String likes;
  final String comments;
  final String shares;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.favorite_rounded, size: 12, color: AppColors.danger),
        const SizedBox(width: 3),
        Text(likes, style: _style),
        const SizedBox(width: 8),
        const Icon(
          Icons.chat_bubble_rounded,
          size: 11,
          color: AppColors.body,
        ),
        const SizedBox(width: 3),
        Text(comments, style: _style),
        const SizedBox(width: 8),
        const Icon(Icons.share_rounded, size: 11, color: AppColors.body),
        const SizedBox(width: 3),
        Text(shares, style: _style),
        const Spacer(),
        const Icon(
          Icons.bookmark_rounded,
          size: 13,
          color: AppColors.ink,
        ),
      ],
    );
  }

  static const TextStyle _style = TextStyle(
    fontSize: 8.5,
    fontWeight: FontWeight.w600,
    color: AppColors.body,
  );
}

class _MusicTrackCard extends StatelessWidget {
  const _MusicTrackCard({required this.onPlay});

  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2F6BFF), AppColors.blue],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.music_note_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feel Alright',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'DJ King Zino',
                      style: TextStyle(fontSize: 8.5, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPlay,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 18,
                    color: AppColors.blue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const SoundWave(
            barCount: 24,
            height: 30,
            color: Colors.white,
            accentColor: Colors.white,
            barWidth: 2,
          ),
          const SizedBox(height: 8),
          const _ActionsRow(likes: '8.7K', comments: '421', shares: '980'),
        ],
      ),
    );
  }
}

class _LivePostCard extends StatelessWidget {
  const _LivePostCard({required this.onJoin});

  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navyDeep, Color(0xFF16347A)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 5, color: Colors.white),
                    SizedBox(width: 3),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.visibility_rounded,
                size: 11,
                color: Colors.white70,
              ),
              const SizedBox(width: 3),
              const Text(
                '4.3K',
                style: TextStyle(fontSize: 8.5, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'MIXHIVE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          const Text(
            'Live Session',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Good Music. Great Vibes.',
            style: TextStyle(fontSize: 8, color: Colors.white70),
          ),
          const SizedBox(height: 9),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onJoin,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Join Live',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(width: 3),
                  Icon(
                    Icons.play_arrow_rounded,
                    size: 12,
                    color: AppColors.ink,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
