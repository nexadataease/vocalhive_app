import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_back_button.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/app_pill_chip.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/community_models.dart';
import '../../domain/repositories/community_repository.dart';

/// Figma frame "Following" (node 24:1590).
class FollowingPage extends StatefulWidget {
  const FollowingPage({super.key});

  @override
  State<FollowingPage> createState() => _FollowingPageState();
}

class _FollowingPageState extends State<FollowingPage> {
  late List<CommunityCreator> _creators;
  final _query = TextEditingController();
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _creators = List.of(sl<CommunityRepository>().followingCreators);
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleFollow(int index) {
    final creator = _creators[index];
    final following =
        creator.isFollowing && creator.followLabel != FollowButtonStyle.filledFollow;
    setState(() {
      _creators[index] = creator.copyWith(
        isFollowing: !following,
        followLabel:
            following ? FollowButtonStyle.filledFollow : FollowButtonStyle.softFollow,
      );
    });
  }

  List<CommunityCreator> get _visible {
    final q = _query.text.trim().toLowerCase();
    return _creators.where((creator) {
      final matchesFilter = switch (_filter) {
        'DJs' => creator.role.toLowerCase().contains('dj'),
        'Musicians' => creator.role.toLowerCase().contains('music'),
        'Friends' => creator.online,
        _ => true,
      };
      final matchesQuery = q.isEmpty ||
          creator.name.toLowerCase().contains(q) ||
          creator.handle.toLowerCase().contains(q) ||
          creator.role.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  Row(
                    children: [
                      AppBackButton(
                        key: const Key('following_back_button'),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.home);
                          }
                        },
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Following',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      AppCircleIconButton(
                        icon: Icons.search_rounded,
                        size: 34,
                        background: Colors.white,
                        onTap: () => _showInfo('Use the search bar below.'),
                      ),
                      const SizedBox(width: 6),
                      AppCircleIconButton(
                        icon: Icons.notifications_rounded,
                        size: 34,
                        background: Colors.white,
                        badgeCount: '4',
                        onTap: () => context.push(AppRoutes.messages),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.people_rounded,
                          iconColor: AppColors.blue,
                          value: '412',
                          label: 'Total Following',
                          background: AppColors.blueSoft,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.person_rounded,
                          iconColor: AppColors.warmRing,
                          value: '86',
                          label: 'Mutual Connections',
                          background: AppColors.mist,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.mist,
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 17,
                          color: AppColors.hint,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _query,
                            cursorColor: AppColors.blue,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.ink,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Search people you follow...',
                              hintStyle: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.hint,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _Chip(
                          label: 'All',
                          icon: Icons.group_rounded,
                          selected: _filter == 'All',
                          onTap: () => setState(() => _filter = 'All'),
                        ),
                        _Chip(
                          label: 'Creators',
                          icon: Icons.star_rounded,
                          selected: _filter == 'Creators',
                          onTap: () => setState(() => _filter = 'Creators'),
                        ),
                        _Chip(
                          label: 'DJs',
                          icon: Icons.headphones_rounded,
                          selected: _filter == 'DJs',
                          onTap: () => setState(() => _filter = 'DJs'),
                        ),
                        _Chip(
                          label: 'Musicians',
                          icon: Icons.music_note_rounded,
                          selected: _filter == 'Musicians',
                          onTap: () => setState(() => _filter = 'Musicians'),
                        ),
                        _Chip(
                          label: 'Friends',
                          icon: Icons.mood_rounded,
                          selected: _filter == 'Friends',
                          onTap: () => setState(() => _filter = 'Friends'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'People You Follow',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        '${visible.length == _creators.length ? 412 : visible.length} accounts',
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: AppColors.hint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (visible.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'No accounts match your search.',
                          style: TextStyle(fontSize: 12, color: AppColors.body),
                        ),
                      ),
                    ),
                  for (var i = 0; i < visible.length; i++) ...[
                    _CreatorRow(
                      creator: visible[i],
                      onFollowTap: () => _toggleFollow(_creators.indexOf(visible[i])),
                    ),
                    if (i < visible.length - 1)
                      const Divider(height: 1, color: AppColors.border),
                  ],
                  const SizedBox(height: 14),
                  Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _showInfo('Full following list is not built yet.'),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'See all 412 following',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.blue,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.blue,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppBottomNav(
              activeIndex: 4,
              onHome: () => context.go(AppRoutes.home),
              onDiscover: () => context.go(AppRoutes.home),
              onCreate: () => context.push(AppRoutes.createPost),
              onContests: () => _showInfo('Contests are not built yet.'),
              onMore: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.background,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(fontSize: 9, color: AppColors.body),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: AppPillChip(
        label: label,
        icon: icon,
        selected: selected,
        height: 32,
        onTap: onTap,
      ),
    );
  }
}

class _CreatorRow extends StatelessWidget {
  const _CreatorRow({required this.creator, required this.onFollowTap});

  final CommunityCreator creator;
  final VoidCallback onFollowTap;

  @override
  Widget build(BuildContext context) {
    final isUnfollow = creator.followLabel == FollowButtonStyle.softUnfollow;
    final isFilled = creator.followLabel == FollowButtonStyle.filledFollow;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          AppAvatar(
            size: 48,
            initials: creator.initials,
            ringColor: creator.online
                ? AppColors.warmRing
                : AppColors.border,
            ringWidth: 2,
            online: creator.online,
            verified: creator.verified,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        creator.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (creator.verified) ...[
                      const SizedBox(width: 4),
                      const VerifiedBadge(size: 13),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${creator.handle}  ${creator.role}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.people_alt_rounded,
                      size: 10,
                      color: AppColors.hint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${creator.mutualFollowers ?? 0} mutual followers',
                      style: const TextStyle(
                        fontSize: 8.5,
                        color: AppColors.hint,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onFollowTap,
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isFilled
                    ? AppColors.blue
                    : isUnfollow
                        ? AppColors.redSoft
                        : AppColors.blueSoft,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFilled ? Icons.person_add_alt_1_rounded : Icons.check_rounded,
                    size: 12,
                    color: isFilled
                        ? Colors.white
                        : isUnfollow
                            ? AppColors.danger
                            : AppColors.blue,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    isFilled
                        ? 'Follow'
                        : isUnfollow
                            ? 'Unfollow'
                            : 'Following',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: isFilled
                          ? Colors.white
                          : isUnfollow
                              ? AppColors.danger
                              : AppColors.blue,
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
}
