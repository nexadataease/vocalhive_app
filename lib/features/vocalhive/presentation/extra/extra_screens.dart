// Social extra screens: Following (24:1594), Music (25:2060), Media (29:2648),
// Media Delete (29:3367), Media Empty (29:3452), Creator Analytics (30:3965),
// Search, Group (Featured group).
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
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
                  onTap: () => context.go(Routes.home),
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