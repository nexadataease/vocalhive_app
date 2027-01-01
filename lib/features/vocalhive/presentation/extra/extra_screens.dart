// Social extra screens: Following (24:1594), Music (25:2060), Media (29:2648),
// Media Delete (29:3367), Media Empty (29:3452), Creator Analytics (30:3965),
// Search, Group (Featured group).
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';
import '../shell/create_sheet.dart';

// ----------------------------------------------------------------- Following
// 16 · Following — Figma frame 24:1594 (390 x 844).

/// Inter at an exact Figma size, with the variable font's weight axis set.
TextStyle _inter(Color color, double size, FontWeight weight) => TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: 1.21,
      letterSpacing: 0,
    );

enum _FollowFilter {
  all('All', Icons.people),
  creators('Creators', Icons.star_rounded),
  djs('DJs', Icons.headphones_rounded),
  musicians('Musicians', CupertinoIcons.music_note_2),
  friends('Friends', Icons.emoji_emotions);

  const _FollowFilter(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _Person {
  const _Person({
    required this.name,
    required this.handle,
    required this.role,
    required this.mutual,
    required this.groups,
    this.photo,
    this.verified = false,
    this.online = false,
  });

  final String name;
  final String handle;
  final String role;
  final int mutual;
  final List<_FollowFilter> groups;
  final String? photo;
  final bool verified;
  final bool online;

  bool matches(_FollowFilter filter, String query) =>
      (filter == _FollowFilter.all || groups.contains(filter)) &&
      '$name $handle $role'.toLowerCase().contains(query);
}

// DEMO DATA — replace when the following endpoint is available.
const _followingTotal = 412;
const _mutualTotal = 86;
const _people = <_Person>[
  _Person(
    name: 'DJ King Zino',
    handle: '@djkingzino',
    role: 'DJ & Music Producer',
    mutual: 12,
    groups: [_FollowFilter.djs, _FollowFilter.musicians],
    photo: 'assets/images/trending-2.jpg',
    verified: true,
    online: true,
  ),
  _Person(
    name: 'Ada Vibes',
    handle: '@adavibes',
    role: 'Singer & Music Creator',
    mutual: 8,
    groups: [
      _FollowFilter.creators,
      _FollowFilter.musicians,
      _FollowFilter.friends,
    ],
    photo: 'assets/images/profile-ada.jpg',
    verified: true,
    online: true,
  ),
  _Person(
    name: 'DJ Bella',
    handle: '@djbella',
    role: 'DJ & Entertainer',
    mutual: 5,
    groups: [_FollowFilter.djs, _FollowFilter.creators],
    photo: 'assets/images/trending-1.jpg',
  ),
  _Person(
    name: 'MC Flex',
    handle: '@mcflex',
    role: 'Music & Entertainment',
    mutual: 3,
    groups: [_FollowFilter.creators],
    photo: 'assets/images/trending-4.jpg',
  ),
  _Person(
    name: 'Chris Beats',
    handle: '@chrisbeats',
    role: 'Music Producer',
    mutual: 2,
    groups: [_FollowFilter.musicians, _FollowFilter.friends],
  ),
];

class FollowingScreen extends ConsumerStatefulWidget {
  const FollowingScreen({super.key});

  @override
  ConsumerState<FollowingScreen> createState() => _FollowingScreenState();
}

class _FollowingScreenState extends ConsumerState<FollowingScreen> {
  final _search = TextEditingController();
  _FollowFilter _filter = _FollowFilter.all;

  /// Handles of people who are not followed (Chris Beats in the design).
  final Set<String> _notFollowed = {'@chrisbeats'};

  /// The person whose button shows a red "Unfollow" (MC Flex in the design).
  /// The first tap on "Following" asks, the second one unfollows.
  String? _confirming = '@mcflex';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // One sample account starts unfollowed, so it is not part of the total.
  int get _total => _followingTotal + 1 - _notFollowed.length;

  void _toggle(_Person person) => setState(() {
        final handle = person.handle;
        if (_notFollowed.remove(handle)) return;
        if (_confirming == handle) {
          _confirming = null;
          _notFollowed.add(handle);
        } else {
          _confirming = handle;
        }
      });

  void _seeAll() {
    _search.clear();
    setState(() => _filter = _FollowFilter.all);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('The full list is coming soon.')),
      );
  }

  void _openTab(int index) {
    const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
    context.go(tabs[index]);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final query = _search.text.trim().toLowerCase();
    final people = _people.where((p) => p.matches(_filter, query)).toList();
    final showingAll = _filter == _FollowFilter.all && query.isEmpty;
    final count = showingAll ? _total : people.length;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Scaffold(
        backgroundColor: vh.bgBase,
        bottomNavigationBar: VhBottomNav(
          currentIndex: 3,
          onTap: _openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 16),
            children: [
              _FollowingHeader(
                onBack: () => context.canPop()
                    ? context.pop()
                    : context.go(Routes.home),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _FollowStat(
                      icon: Icons.people,
                      iconColor: vh.brandBlue,
                      value: '$_total',
                      valueColor: vh.brandBlue,
                      label: 'Total Following',
                      background: vh.bgSurfaceBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FollowStat(
                      icon: Icons.person_add,
                      iconColor: const Color(0xFFF5A624),
                      value: '$_mutualTotal',
                      valueColor: vh.textPrimary,
                      label: 'Mutual Connections',
                      background: vh.bgSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              _FollowSearch(
                controller: _search,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 7),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in _FollowFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _FollowChip(
                          filter: filter,
                          selected: filter == _filter,
                          onTap: () => setState(() => _filter = filter),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'People You Follow',
                      style: _inter(vh.textPrimary, 12, FontWeight.w700),
                    ),
                  ),
                  Text(
                    count == 1 ? '1 account' : '$count accounts',
                    style: _inter(vh.textSecondary, 9.6, FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              if (people.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    'Nobody matches your search.',
                    textAlign: TextAlign.center,
                    style: _inter(vh.textSecondary, 12, FontWeight.w500),
                  ),
                ),
              for (var i = 0; i < people.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: vh.border),
                _PersonRow(
                  person: people[i],
                  followed: !_notFollowed.contains(people[i].handle),
                  confirming: _confirming == people[i].handle,
                  onButton: () => _toggle(people[i]),
                  onOpen: () => context.push(Routes.profile),
                ),
              ],
              if (showingAll)
                Center(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _seeAll,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'See all $_total following',
                            style: _inter(vh.brandBlue, 10, FontWeight.w600),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 15,
                            color: vh.brandBlue,
                          ),
                        ],
                      ),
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

class _FollowingHeader extends StatelessWidget {
  const _FollowingHeader({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;

    Widget action(IconData icon, String label, String route) => IconButton(
          tooltip: label,
          onPressed: () => context.push(route),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 32, height: 40),
          icon: Icon(icon, size: 24, color: vh.textPrimary),
        );

    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Back',
          child: Material(
            color: vh.bgSurfaceBlue,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onBack,
              child: SizedBox.square(
                dimension: 36,
                child: Icon(
                  CupertinoIcons.chevron_back,
                  size: 18,
                  color: vh.textPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Following',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(vh.textPrimary, 19.8, FontWeight.w700),
          ),
        ),
        action(Icons.search_rounded, 'Search', Routes.search),
        action(Icons.notifications, 'Notifications', Routes.notifications),
      ],
    );
  }
}

class _FollowStat extends StatelessWidget {
  const _FollowStat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.valueColor,
    required this.label,
    required this.background,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final Color valueColor;
  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: iconColor),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: _inter(valueColor, 17.4, FontWeight.w700)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(
                    context.vh.textSecondary,
                    9,
                    FontWeight.w500,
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

class _FollowSearch extends StatelessWidget {
  const _FollowSearch({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.only(left: 11, right: 6),
      decoration: BoxDecoration(
        color: vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 17, color: vh.textSecondary),
          const SizedBox(width: 7),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: (_) => onChanged(),
              textInputAction: TextInputAction.search,
              style: _inter(vh.textPrimary, 10.9, FontWeight.w500),
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: 'Search people you follow...',
                hintStyle: _inter(vh.textSecondary, 10.9, FontWeight.w400),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                controller.clear();
                onChanged();
              },
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: vh.textSecondary,
                  semanticLabel: 'Clear search',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FollowChip extends StatelessWidget {
  const _FollowChip({
    required this.filter,
    required this.selected,
    required this.onTap,
  });

  final _FollowFilter filter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = selected ? vh.white : vh.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? vh.brandBlue : vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 30),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(filter.icon, size: 13, color: color),
                const SizedBox(width: 3),
                Text(
                  filter.label,
                  style: _inter(color, 10.6, FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.followed,
    required this.confirming,
    required this.onButton,
    required this.onOpen,
  });

  final _Person person;
  final bool followed;
  final bool confirming;
  final VoidCallback onButton;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 90),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpen,
              child: Row(
                children: [
                  _avatar(vh),
                  const SizedBox(width: 10),
                  Expanded(child: _info(vh)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _button(vh),
        ],
      ),
    );
  }

  Widget _avatar(VhColors vh) {
    return SizedBox.square(
      dimension: 56,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: person.verified ? const Color(0xFFF5A624) : vh.border,
                width: 2,
              ),
            ),
            child: VhAvatar(
              image: person.photo,
              initials: person.name,
              size: 48,
            ),
          ),
          if (person.online)
            Positioned(
              left: 41,
              top: 41,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E),
                  shape: BoxShape.circle,
                  border: Border.all(color: vh.bgBase, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _info(VhColors vh) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                person.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inter(vh.textPrimary, 12.4, FontWeight.w700),
              ),
            ),
            if (person.verified) ...[
              const SizedBox(width: 3),
              Icon(Icons.check_circle, size: 13, color: vh.brandBlue),
            ],
          ],
        ),
        const SizedBox(height: 1),
        Text.rich(
          TextSpan(
            text: '${person.handle}  ',
            style: _inter(vh.textSecondary, 9.4, FontWeight.w400),
            children: [
              TextSpan(
                text: person.role,
                style: _inter(vh.brandBlue, 9.4, FontWeight.w500),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        Row(
          children: [
            Icon(Icons.people, size: 10, color: vh.textSecondary),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                '${person.mutual} mutual followers',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _inter(vh.textSecondary, 8.6, FontWeight.w400),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _button(VhColors vh) {
    final (label, icon, color, background) = !followed
        ? ('Follow', Icons.person_add, vh.white, vh.brandBlue)
        : confirming
            ? (
                'Unfollow',
                Icons.check_rounded,
                vh.liveRed,
                vh.liveRed.withValues(alpha: 0.11),
              )
            : (
                'Following',
                Icons.check_rounded,
                vh.brandBlue,
                vh.bgSurfaceBlue,
              );

    return Semantics(
      button: true,
      label: '$label ${person.name}',
      excludeSemantics: true,
      onTap: onButton,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: followed ? background : null,
            gradient: followed
                ? null
                : const LinearGradient(
                    colors: [Color(0xFF0B3BD0), Color(0xFF1F6EFF)],
                  ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onButton,
            child: Container(
              constraints: BoxConstraints(
                minWidth: followed ? 82 : 74,
                minHeight: 28,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 11, color: color),
                  const SizedBox(width: 3),
                  Text(label, style: _inter(color, 9.1, FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------- Music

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

// ---------------------------------------------------------------- Analytics
// 18 · Creator Analytics — Figma frame 30:3910 (390 x 844).

const _anBlue = Color(0xFF1659E8);
const _anGold = Color(0xFFF5A624);
const _anGreen = Color(0xFF10B878);
const _anPurple = Color(0xFF6C47E8);
const _anGrowth = Color(0xFF12A06B);

// DEMO DATA — replace when the analytics endpoint is available. The numbers
// for the week and the three months are examples; the month is the design's.
enum _Period {
  week(
    title: 'This Week',
    days: '7 Days',
    plays: ('420K', '+9%'),
    engagements: ('29K', '+12%'),
    followers: ('11.2K', '+7%'),
    gifts: ('2.9K', '+16%'),
    labels: ['Mon', 'Wed', 'Fri', 'Sun'],
    playsLine: [40, 44, 43, 49, 55, 53, 60, 66, 70],
    engagementsLine: [22, 25, 28, 27, 32, 36, 35, 41, 44],
    followersLine: [12, 14, 17, 16, 21, 24, 26, 29, 33],
  ),
  month(
    title: 'This Month',
    days: '30 Days',
    plays: ('1.8M', '+24%'),
    engagements: ('124K', '+32%'),
    followers: ('48.7K', '+28%'),
    gifts: ('12.3K', '+45%'),
    labels: ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
    playsLine: [33, 42, 46, 48, 50, 55, 63, 71, 75],
    engagementsLine: [24, 27, 27, 30, 37, 45, 47, 47, 51],
    followersLine: [17, 15, 16, 24, 27, 26, 28, 36, 39],
  ),
  quarter(
    title: 'Last 3 Months',
    days: '90 Days',
    plays: ('4.9M', '+38%'),
    engagements: ('341K', '+41%'),
    followers: ('126K', '+33%'),
    gifts: ('31.6K', '+52%'),
    labels: ['Month 1', 'Month 2', 'Month 3'],
    playsLine: [18, 24, 30, 38, 44, 52, 61, 68, 77],
    engagementsLine: [12, 16, 19, 26, 30, 35, 42, 47, 54],
    followersLine: [8, 10, 14, 17, 22, 26, 31, 37, 42],
  );

  const _Period({
    required this.title,
    required this.days,
    required this.plays,
    required this.engagements,
    required this.followers,
    required this.gifts,
    required this.labels,
    required this.playsLine,
    required this.engagementsLine,
    required this.followersLine,
  });

  final String title;
  final String days;

  /// Value and growth.
  final (String, String) plays;
  final (String, String) engagements;
  final (String, String) followers;
  final (String, String) gifts;

  /// Chart labels, and nine evenly spaced points per line, in thousands.
  final List<String> labels;
  final List<double> playsLine;
  final List<double> engagementsLine;
  final List<double> followersLine;
}

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  /// Shared by the menu at the top and the day buttons above the chart.
  _Period _period = _Period.month;

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _openTab(int index) {
    const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
    context.go(tabs[index]);
  }

  /// The Community feed with only event posts showing.
  void _openEvents() {
    ref.read(feedControllerProvider.notifier).setFilter('Events');
    context.go(Routes.discover);
  }

  void _badges() => _notify('Badges are coming soon.');

  void _copySummary() {
    final p = _period;
    Clipboard.setData(
      ClipboardData(
        text: 'My Vocalhive analytics, ${p.title.toLowerCase()}: '
            '${p.plays.$1} plays, ${p.engagements.$1} engagements, '
            '${p.followers.$1} new followers, ${p.gifts.$1} gifts.',
      ),
    );
    _notify('Summary copied. Paste it to share.');
  }

  void _openMore() {
    showVhSheet<void>(
      context: context,
      builder: (sheet) {
        Widget option(String title, IconData icon, VoidCallback onTap) =>
            VhListTile(
              title: title,
              icon: icon,
              onTap: () {
                Navigator.of(sheet).pop();
                onTap();
              },
            );
        return VhSheet(
          title: 'Analytics options',
          child: Column(
            children: [
              option('Copy summary', Icons.copy, _copySummary),
              option(
                'Wallet earnings',
                Icons.account_balance_wallet_outlined,
                () => context.push(Routes.wallet),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final period = _period;
    final during = period.title.toLowerCase();

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Scaffold(
        backgroundColor: vh.bgBase,
        bottomNavigationBar: VhBottomNav(
          currentIndex: 0,
          onTap: _openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _header(vh),
              const SizedBox(height: 10),
              Text(
                'Your Analytics — ${period.title}',
                style: _inter(vh.textPrimary, 15.9, FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Track your growth, understand your audience and discover how '
                'your content is performing.',
                style: _inter(vh.textSecondary, 9.1, FontWeight.w400)
                    .copyWith(height: 1.35),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.play_circle_fill,
                      color: _anBlue,
                      label: 'Total Plays',
                      data: period.plays,
                      details: 'Total plays across your content.',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatCard(
                      icon: CupertinoIcons.heart_fill,
                      color: _anGold,
                      label: 'Engagements',
                      data: period.engagements,
                      details: 'Total audience interactions.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.people,
                      color: _anGreen,
                      label: 'New Followers',
                      data: period.followers,
                      details: 'New followers gained $during.',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatCard(
                      icon: CupertinoIcons.gift_fill,
                      color: _anPurple,
                      label: 'Gifts Received',
                      data: period.gifts,
                      details: 'Virtual gifts received $during.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Performance Overview',
                        style: _inter(vh.textPrimary, 13, FontWeight.w700),
                      ),
                    ),
                  ),
                  for (final p in _Period.values) ...[
                    const SizedBox(width: 4),
                    _DaysButton(
                      label: p.days,
                      selected: p == period,
                      onTap: () => setState(() => _period = p),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 7),
              _ChartCard(period: period),
              const SizedBox(height: 12),
              Text(
                'Recent Activity',
                style: _inter(vh.textPrimary, 13, FontWeight.w700),
              ),
              const SizedBox(height: 4),
              _Activity(
                icon: Icons.play_arrow_rounded,
                color: _anBlue,
                text: "Your song 'Feel Alright' got 245K plays.",
                time: '2h ago',
                onTap: () => context.push(Routes.music),
              ),
              _Activity(
                icon: Icons.people,
                color: _anGreen,
                text: 'You gained 1.2K new followers.',
                time: '3h ago',
                onTap: () => context.push(Routes.notifications),
              ),
              _Activity(
                icon: CupertinoIcons.gift_fill,
                color: _anGold,
                text: 'You received a virtual gift worth 5,000 coins.',
                time: '4h ago',
                onTap: () => context.push(Routes.giftHistory),
              ),
              _Activity(
                icon: Icons.emoji_events,
                color: _anPurple,
                text: "You earned the 'Top Creator' badge.",
                time: '1d ago',
                onTap: _badges,
              ),
              const SizedBox(height: 7),
              Text(
                'Quick Access',
                style: _inter(vh.textPrimary, 13, FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  _QuickLink(
                    icon: Icons.grid_view_rounded,
                    label: 'Creator\nDashboard',
                    onTap: () => _notify('This is your creator dashboard.'),
                  ),
                  const SizedBox(width: 7),
                  _QuickLink(
                    icon: Icons.people,
                    label: 'My\nCommunities',
                    onTap: () => context.go(Routes.discover),
                  ),
                  const SizedBox(width: 7),
                  _QuickLink(
                    icon: Icons.calendar_month,
                    label: 'My Events',
                    onTap: _openEvents,
                  ),
                  const SizedBox(width: 7),
                  _QuickLink(
                    icon: Icons.emoji_events,
                    label: 'My Badges',
                    onTap: _badges,
                  ),
                  const SizedBox(width: 7),
                  _QuickLink(
                    icon: Icons.settings,
                    label: 'Settings',
                    onTap: () => context.push(Routes.settings),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(VhColors vh) {
    Widget round(IconData icon, String label, VoidCallback onTap) => Semantics(
          button: true,
          label: label,
          child: Material(
            color: vh.bgSurfaceBlue,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(
                dimension: 36,
                child: Icon(icon, size: 18, color: vh.textPrimary),
              ),
            ),
          ),
        );

    return Row(
      children: [
        round(
          CupertinoIcons.chevron_back,
          'Back',
          () => context.canPop() ? context.pop() : context.go(Routes.home),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Analytics',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(vh.textPrimary, 19.8, FontWeight.w700),
          ),
        ),
        PopupMenuButton<_Period>(
          tooltip: 'Choose a period',
          initialValue: _period,
          onSelected: (p) => setState(() => _period = p),
          itemBuilder: (_) => [
            for (final p in _Period.values)
              PopupMenuItem(value: p, child: Text(p.title)),
          ],
          child: Container(
            height: 30,
            padding: const EdgeInsets.only(left: 10, right: 7),
            decoration: BoxDecoration(
              color: vh.bgSurfaceBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _period.title,
                  style: _inter(vh.textPrimary, 9.5, FontWeight.w600),
                ),
                const SizedBox(width: 3),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 14,
                  color: vh.textPrimary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        round(Icons.more_horiz, 'More options', _openMore),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.data,
    required this.details,
  });

  final IconData icon;
  final Color color;
  final String label;
  final (String, String) data;
  final String details;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final (value, growth) = data;
    return Container(
      constraints: const BoxConstraints(minHeight: 70),
      padding: const EdgeInsets.fromLTRB(11, 8, 8, 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 22,
                decoration: BoxDecoration(
                  color: vh.bgBase,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: _inter(vh.textSecondary, 9, FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.fromLTRB(5, 3, 6, 3),
                decoration: BoxDecoration(
                  color: vh.bgBase,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up, size: 10, color: _anGrowth),
                    const SizedBox(width: 2),
                    Text(
                      growth,
                      style: _inter(_anGrowth, 8, FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Text(value, style: _inter(vh.textPrimary, 20.4, FontWeight.w700)),
          Text(
            details,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

class _DaysButton extends StatelessWidget {
  const _DaysButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? null : vh.bgSurfaceBlue,
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF0B3BD0), Color(0xFF1F6EFF)],
                  )
                : null,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            label,
            style: _inter(
              selected ? vh.white : vh.textPrimary,
              8.6,
              FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.period});
  final _Period period;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;

    Widget legend(Color color, String label) => Padding(
          padding: const EdgeInsets.only(right: 9),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: _inter(vh.textSecondary, 8.6, FontWeight.w500),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 10),
      decoration: BoxDecoration(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      legend(_anBlue, 'Plays'),
                      legend(_anGold, 'Engagements'),
                      legend(_anGreen, 'Followers'),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: vh.bgSurfaceBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, size: 9, color: vh.textSecondary),
                    const SizedBox(width: 3),
                    Text(
                      'Illustrative data',
                      style: _inter(vh.textSecondary, 7.6, FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Semantics(
            label: 'Chart for ${period.title}. Plays, engagements and '
                'followers all rise. Illustrative data.',
            child: SizedBox(
              height: 76,
              width: double.infinity,
              child: CustomPaint(
                painter: _ChartPainter(
                  period: period,
                  grid: vh.border,
                  text: vh.textSecondary.withValues(alpha: 0.75),
                  dotBorder: vh.bgBase,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.period,
    required this.grid,
    required this.text,
    required this.dotBorder,
  });

  final _Period period;
  final Color grid;
  final Color text;
  final Color dotBorder;

  /// Highest value on the scale, in thousands.
  static const _max = 80.0;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 24.0;
    const top = 5.0;
    final right = size.width - 4;
    final bottom = size.height - 17;

    void label(String value, Offset Function(Size size) place) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: _inter(text, 7.4, FontWeight.w500)),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, place(painter.size));
      painter.dispose();
    }

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = top + (bottom - top) * i / 4;
      canvas.drawLine(Offset(left, y), Offset(right, y), gridPaint);
      label(
        i == 4 ? '0' : '${80 - 20 * i}K',
        (s) => Offset(left - 5 - s.width, y - s.height / 2),
      );
    }

    final slot = (right - left) / period.labels.length;
    for (var i = 0; i < period.labels.length; i++) {
      label(
        period.labels[i],
        (s) => Offset(
          left + slot * (i + 0.5) - s.width / 2,
          size.height - s.height,
        ),
      );
    }

    List<Offset> points(List<double> values) => [
          for (var i = 0; i < values.length; i++)
            Offset(
              left + (right - left) * i / (values.length - 1),
              bottom - (bottom - top) * values[i] / _max,
            ),
        ];

    final plays = points(period.playsLine);
    final area = _smooth(plays)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = _anBlue.withValues(alpha: 0.13));

    void line(List<Offset> dots, Color color) {
      canvas.drawPath(
        _smooth(dots),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(dots.last, 3.6, Paint()..color = dotBorder);
      canvas.drawCircle(dots.last, 2.4, Paint()..color = color);
    }

    line(plays, _anBlue);
    line(points(period.engagementsLine), _anGold);
    line(points(period.followersLine), _anGreen);
  }

  /// A soft curve through every point.
  Path _smooth(List<Offset> p) {
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    for (var i = 0; i < p.length - 1; i++) {
      final before = i == 0 ? p[i] : p[i - 1];
      final after = i + 2 < p.length ? p[i + 2] : p[i + 1];
      final a = p[i] + (p[i + 1] - before) / 6;
      final b = p[i + 1] - (after - p[i]) / 6;
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, p[i + 1].dx, p[i + 1].dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.period != period || old.grid != grid || old.text != text;
}

class _Activity extends StatelessWidget {
  const _Activity({
    required this.icon,
    required this.color,
    required this.text,
    required this.time,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: vh.bgSurface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(vh.textPrimary, 9.5, FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  time,
                  style: _inter(
                    vh.textSecondary.withValues(alpha: 0.8),
                    8.4,
                    FontWeight.w400,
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

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Expanded(
      child: Semantics(
        button: true,
        child: Material(
          color: vh.bgSurface,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 64,
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: vh.bgSurfaceBlue,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 16, color: vh.brandBlue),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: _inter(vh.textPrimary, 8, FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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