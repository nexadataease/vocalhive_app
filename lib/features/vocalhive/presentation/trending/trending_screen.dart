// 14 · Trending Now – See All — Figma frame 19:1029 (390 x 844).
// Opened from "See All" beside Trending Now on the Home tab.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../shell/create_sheet.dart';

const _white = Colors.white;
const _gold = Color(0xFFF5A624);
const _flame = Color(0xFFF5731F);
const _onGold = Color(0xFF0B1F4B);
const _navy = Color(0xFF071431);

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

enum _Filter {
  all('All', CupertinoIcons.flame_fill),
  music('Music', CupertinoIcons.music_note_2),
  djs('DJs', Icons.headphones_rounded),
  reels('Reels', CupertinoIcons.film_fill),
  creators('Creators', Icons.people),
  live('Live', CupertinoIcons.dot_radiowaves_left_right);

  const _Filter(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _Video {
  const _Video({
    required this.title,
    required this.author,
    required this.category,
    required this.views,
    required this.likes,
    required this.photo,
    required this.avatar,
    required this.filters,
  });

  final String title;
  final String author;
  final String category;
  final String views;
  final String likes;
  final String photo;
  final String avatar;

  /// Every filter that shows this video, besides All.
  final List<_Filter> filters;
}

// DEMO DATA — replace when the trending endpoint is available.
const _images = 'assets/images';
const _videos = <_Video>[
  _Video(
    title: 'Good Vibes',
    author: 'DJ Bella',
    category: 'Music',
    views: '245K',
    likes: '12.4K',
    photo: '$_images/profile-post-video.jpg',
    avatar: '$_images/trending-1.jpg',
    filters: [_Filter.music, _Filter.reels, _Filter.djs],
  ),
  _Video(
    title: 'Dream Big',
    author: 'King Zino',
    category: 'DJ Performance',
    views: '189K',
    likes: '9.8K',
    photo: '$_images/discover-live.jpg',
    avatar: '$_images/trending-2.jpg',
    filters: [_Filter.djs, _Filter.reels],
  ),
  _Video(
    title: 'Feel Alright',
    author: 'Ada Vibes',
    category: 'Music',
    views: '176K',
    likes: '8.6K',
    photo: '$_images/live-1.jpg',
    avatar: '$_images/trending-3.jpg',
    filters: [_Filter.music, _Filter.creators],
  ),
  _Video(
    title: 'Naija Groove',
    author: 'MC Flex',
    category: 'Entertainment',
    views: '132K',
    likes: '6.9K',
    photo: '$_images/live-3.jpg',
    avatar: '$_images/trending-4.jpg',
    filters: [_Filter.creators, _Filter.reels],
  ),
  _Video(
    title: 'Midnight Mix',
    author: 'DJ Bella',
    category: 'DJ Performance',
    views: '118K',
    likes: '5.4K',
    photo: '$_images/live-2.jpg',
    avatar: '$_images/trending-1.jpg',
    filters: [_Filter.djs],
  ),
  _Video(
    title: 'Golden Hour',
    author: 'Ada Vibes',
    category: 'Live',
    views: '104K',
    likes: '4.7K',
    photo: '$_images/profile-post-photo.jpg',
    avatar: '$_images/trending-3.jpg',
    filters: [_Filter.live, _Filter.creators],
  ),
];

class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});

  @override
  State<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen> {
  _Filter _filter = _Filter.all;
  final Set<String> _saved = {};

  void _openTab(int index) {
    const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
    context.go(tabs[index]);
  }

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _toggleSave(_Video video) {
    final added = _saved.add(video.title);
    if (!added) _saved.remove(video.title);
    setState(() {});
    _notify(added ? '${video.title} saved.' : '${video.title} removed.');
  }

  Future<void> _share(_Video video) async {
    await Clipboard.setData(
      ClipboardData(text: '${video.title} by ${video.author} on Vocalhive'),
    );
    if (mounted) _notify('Video details copied. Paste them to share.');
  }

  Widget _card(_Video video) => _VideoCard(
        video: video,
        saved: _saved.contains(video.title),
        onOpen: () => context.push(
          video.filters.contains(_Filter.live) ? Routes.live : Routes.reels,
        ),
        onAuthor: () => context.push(Routes.profile),
        onSave: () => _toggleSave(video),
        onShare: () => _share(video),
      );

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final videos = [
      for (final video in _videos)
        if (_filter == _Filter.all || video.filters.contains(_filter)) video,
    ];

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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 7, 11, 7),
                child: _Header(
                  onBack: () => context.canPop()
                      ? context.pop()
                      : context.go(Routes.home),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    Text(
                      'What’s Trending',
                      style: _inter(vh.textPrimary, 20.7, FontWeight.w700),
                    ),
                    Text(
                      'Explore the hottest sounds, creators and moments on '
                      'Vocalhive right now.',
                      style: _inter(vh.textSecondary, 10.3, FontWeight.w400)
                          .copyWith(height: 1.26),
                    ),
                    const SizedBox(height: 7),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final filter in _Filter.values)
                            Padding(
                              padding: EdgeInsets.only(
                                left: filter == _Filter.all ? 0 : 6,
                              ),
                              child: _FilterChip(
                                filter: filter,
                                selected: filter == _filter,
                                onTap: () => setState(() => _filter = filter),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    _Banner(onWatch: () => context.push(Routes.reels)),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Trending Videos',
                            style: _inter(vh.textPrimary, 14, FontWeight.w700),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: vh.bgSurfaceBlue,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            'This Week',
                            style: _inter(vh.textPrimary, 9, FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    for (var i = 0; i < videos.length; i += 2)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _card(videos[i])),
                            const SizedBox(width: 10),
                            Expanded(
                              child: i + 1 < videos.length
                                  ? _card(videos[i + 1])
                                  : const SizedBox(),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bundled photo with a navy stand-in for any file missing from the project.
class _Photo extends StatelessWidget {
  const _Photo(this.file, {this.alignment = Alignment.center});
  final String file;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      file,
      fit: BoxFit.cover,
      alignment: alignment,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stack) =>
          const ColoredBox(color: _onGold),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 40,
      child: Row(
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
          const SizedBox(width: 8),
          Container(
            width: 30,
            height: 30,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: vh.bgSurfaceBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Image.asset(
              '$_images/logob.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stack) => const SizedBox(),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Trending Now',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _inter(vh.textPrimary, 16.8, FontWeight.w700),
            ),
          ),
          const SizedBox(width: 5),
          const Icon(CupertinoIcons.flame_fill, size: 15, color: _flame),
          const Spacer(),
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push(Routes.search),
            constraints: const BoxConstraints.tightFor(width: 34, height: 40),
            padding: EdgeInsets.zero,
            icon: Icon(Icons.search_rounded, size: 25, color: vh.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.filter,
    required this.selected,
    required this.onTap,
  });

  final _Filter filter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = selected ? _white : vh.textPrimary;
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
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Row(
              children: [
                Icon(filter.icon, size: 13, color: color),
                const SizedBox(width: 4),
                Text(
                  filter.label,
                  style: _inter(color, 10.5, FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.onWatch});
  final VoidCallback onWatch;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 112,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _Photo(
              '$_images/discover-live.jpg',
              alignment: Alignment(0, 0.35),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _navy.withValues(alpha: 0.75),
                    _navy.withValues(alpha: 0.2),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 16,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'FEATURED',
                        textScaler: TextScaler.noScaling,
                        style: _inter(_onGold, 7.9, FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          'Hot Right Now',
                          style: _inter(_white, 18.8, FontWeight.w700),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          CupertinoIcons.flame_fill,
                          size: 16,
                          color: _gold,
                        ),
                      ],
                    ),
                    Text(
                      'Discover what everyone is watching.',
                      style: _inter(_white, 9.9, FontWeight.w500),
                    ),
                    const SizedBox(height: 9),
                    Material(
                      color: _gold,
                      shape: const StadiumBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onWatch,
                        child: Container(
                          height: 27,
                          padding: const EdgeInsets.only(left: 9, right: 11),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.play_arrow_rounded,
                                size: 15,
                                color: _onGold,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'Watch Now',
                                style: _inter(_onGold, 10.4, FontWeight.w700),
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
          ],
        ),
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.video,
    required this.saved,
    required this.onOpen,
    required this.onAuthor,
    required this.onSave,
    required this.onShare,
  });

  final _Video video;
  final bool saved;
  final VoidCallback onOpen;
  final VoidCallback onAuthor;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      decoration: BoxDecoration(
        color: vh.bgBase,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: vh.border),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: 'Play ${video.title}',
            child: GestureDetector(onTap: onOpen, child: _thumb(vh)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 5, 2, 0),
            child: Text(
              video.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _inter(vh.textPrimary, 12, FontWeight.w700),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAuthor,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Row(
                children: [
                  VhAvatar(
                    image: video.avatar,
                    initials: video.author,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      video.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(vh.textPrimary, 9.6, FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(Icons.check_circle, size: 11, color: vh.brandBlue),
                ],
              ),
            ),
          ),
          _stats(vh),
        ],
      ),
    );
  }

  Widget _thumb(VhColors vh) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: SizedBox(
        height: 83,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Photo(video.photo),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _navy.withValues(alpha: 0.65),
                    _navy.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: _white.withValues(alpha: 0.94),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: 16,
                  color: _onGold,
                ),
              ),
            ),
            Positioned(
              left: 5,
              right: 5,
              bottom: 6,
              child: Row(
                children: [
                  _Tag(
                    label: 'Trending',
                    color: _navy.withValues(alpha: 0.6),
                    flame: true,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _Tag(label: video.category, color: vh.brandBlue),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stats(VhColors vh) {
    final style = _inter(vh.textSecondary, 9.2, FontWeight.w500);

    Widget action(IconData icon, Color color, String label, VoidCallback tap) =>
        Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(3, 3, 3, 4),
              child: Icon(icon, size: 12, color: color),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(left: 6, right: 3),
      child: Row(
        children: [
          Icon(Icons.play_arrow_rounded, size: 13, color: vh.textSecondary),
          const SizedBox(width: 1),
          Text(video.views, style: style),
          const SizedBox(width: 10),
          Icon(CupertinoIcons.heart_fill, size: 10, color: vh.liveRed),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              video.likes,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          const Spacer(),
          action(
            Icons.bookmark,
            saved ? vh.brandBlue : vh.textSecondary,
            saved ? 'Remove from saved' : 'Save',
            onSave,
          ),
          action(Icons.share, vh.textSecondary, 'Share', onShare),
        ],
      ),
    );
  }
}

/// Small label at the bottom of a video.
class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, this.flame = false});
  final String label;
  final Color color;
  final bool flame;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 17,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (flame) ...[
            const Icon(CupertinoIcons.flame_fill, size: 9, color: _gold),
            const SizedBox(width: 2),
          ],
          Text(
            label,
            textScaler: TextScaler.noScaling,
            style: _inter(_white, 8.1, FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
