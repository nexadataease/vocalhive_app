// 09 · Discover — Figma frame 17:6 (390 x 844). Shown on the Home tab.
// Header, search, categories, featured banner, Trending Now, Live Now and
// Explore More. Everything lines up on the same 16 px side margins.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

const _gold = Color(0xFFF5A624);
const _onGold = Color(0xFF0B1F4B);
const _navy = Color(0xFF071431);
const _white = Colors.white;

/// Space between every section, and between a heading and its content.
const _gap = SizedBox(height: 8);

/// Space between the four cards in a row.
const _cardGap = SizedBox(width: 7);

/// Inter at an exact Figma size, with the variable font's weight axis set.
TextStyle _inter(
  Color color,
  double size,
  FontWeight weight, {
  double height = 1.21,
}) =>
    TextStyle(
      fontFamily: VhTypography.family,
      color: color,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      letterSpacing: 0,
    );

// DEMO DATA — replace when the backend endpoint is available.
// Each photo has a second one that shows until the Figma export is added.

const _slides = <_Slide>[
  _Slide(
    title: 'Discover\nAmazing Talent\non ',
    highlight: 'Vocalhive',
    details: 'Watch  •  Listen  •  Engage',
    action: 'Explore Now',
    route: Routes.reels,
    photo: 'assets/images/discover-hero.jpg',
    fallback: HomeSeed.welcomeSinger,
  ),
  _Slide(
    title: 'Compete.\nPerform.\n',
    highlight: 'Win.',
    details: 'VR Music Contest',
    action: 'Compete Now',
    route: Routes.contests,
    photo: 'assets/images/discover-hero.jpg',
    fallback: HomeSeed.welcomeSinger,
  ),
  _Slide(
    title: 'Entertainment\nWithout\n',
    highlight: 'Limits',
    details: 'DJs  •  Live sets  •  Battles',
    action: 'Open Mixhive',
    route: Routes.mixhiveHome,
    photo: 'assets/images/discover-live.jpg',
    fallback: HomeSeed.welcomeSinger,
  ),
  _Slide(
    title: 'Your Studio,\nPowered\n',
    highlight: 'by AI',
    details: 'Songs  •  Beats  •  Vocals',
    action: 'Open Studio',
    route: Routes.studio,
    photo: 'assets/images/discover-live.jpg',
    fallback: HomeSeed.welcomeSinger,
  ),
];

const _trending = <_Trend>[
  _Trend('Good Vibes', 'DJ Bella', '245K', 'assets/images/trending-1.jpg',
      HomeSeed.musicLifeAvatar),
  _Trend('Dream Big', 'King Zino', '189K', 'assets/images/trending-2.jpg',
      HomeSeed.djAvatar),
  _Trend('Feel Alright', 'Ada Vibes', '176K', 'assets/images/trending-3.jpg',
      HomeSeed.userAvatar),
  _Trend('Naija Groove', 'MC Flex', '132K', 'assets/images/trending-4.jpg',
      HomeSeed.welcomeSinger),
];

class _Slide {
  const _Slide({
    required this.title,
    required this.highlight,
    required this.details,
    required this.action,
    required this.route,
    required this.photo,
    required this.fallback,
  });

  final String title;
  final String highlight;
  final String details;
  final String action;
  final String route;
  final String photo;
  final String fallback;
}

class _Trend {
  const _Trend(this.title, this.author, this.views, this.photo, this.fallback);
  final String title;
  final String author;
  final String views;
  final String photo;
  final String fallback;
}

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;

    /// The Community feed (Discover tab), with only event posts showing.
    void openEvents() {
      ref.read(feedControllerProvider.notifier).setFilter('Events');
      context.go(Routes.discover);
    }

    return Scaffold(
      backgroundColor: vh.bgBase,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _Header(unread: ref.watch(unreadNotificationsProvider)),
            _gap,
            const _SearchField(),
            _gap,
            _Categories(onEvents: openEvents),
            _gap,
            const _FeaturedBanner(),
            _gap,
            _SectionHeader(
              title: 'Trending Now',
              trailing: const Icon(
                CupertinoIcons.flame_fill,
                size: 16,
                color: Color(0xFFF5731F),
              ),
              onSeeAll: () => context.push(Routes.trending),
            ),
            _gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _trending.length; i++) ...[
                  if (i > 0) _cardGap,
                  Expanded(child: _TrendCard(_trending[i])),
                ],
              ],
            ),
            const SizedBox(height: 11),
            _SectionHeader(
              title: 'Live Now',
              leading: Icon(
                CupertinoIcons.dot_radiowaves_left_right,
                size: 16,
                color: vh.liveRed,
              ),
              trailing: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: vh.liveRed,
                  shape: BoxShape.circle,
                ),
              ),
              onSeeAll: () => context.push(Routes.live),
            ),
            _gap,
            const _LiveBanner(),
            _gap,
            const _SectionHeader(title: 'Explore More'),
            _gap,
            Row(
              children: [
                Expanded(
                  child: _ExploreCard(
                    title: 'VR Music\nContest',
                    action: 'Compete Now',
                    icon: Icons.emoji_events,
                    color: const Color(0xFF2F6BF3),
                    onTap: () => context.go(Routes.contests),
                  ),
                ),
                _cardGap,
                Expanded(
                  child: _ExploreCard(
                    title: 'Events &\nChallenges',
                    action: 'Join Now',
                    icon: Icons.calendar_month,
                    color: const Color(0xFFF5901F),
                    onTap: openEvents,
                  ),
                ),
                _cardGap,
                Expanded(
                  child: _ExploreCard(
                    title: 'Vocalhive\nCommunity',
                    action: 'Be Part',
                    icon: Icons.people,
                    color: const Color(0xFF7C40F2),
                    onTap: () => context.go(Routes.discover),
                  ),
                ),
                _cardGap,
                Expanded(
                  child: _ExploreCard(
                    title: 'Marketplace',
                    action: 'Shop Now',
                    icon: Icons.shopping_cart,
                    color: const Color(0xFF14B26B),
                    onTap: () => context.push(Routes.mixhiveMarketplace),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Header

class _Header extends StatelessWidget {
  const _Header({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,          
            child: Image.asset(
              'assets/images/logob.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConfig.appName,
                    style: _inter(vh.brandBlue, 20, FontWeight.w700, height: 1.1),
                  ),
                  Text(
                    AppConfig.appTagline,
                    style: _inter(vh.textSecondary, 8.5, FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          _HeaderIcon(
            icon: Icons.search_rounded,
            label: 'Search',
            onTap: () => context.push(Routes.search),
          ),
          _HeaderIcon(
            icon: Icons.notifications,
            label: 'Notifications',
            count: unread,
            onTap: () => context.push(Routes.notifications),
          ),
          const SizedBox(width: 4),
          Semantics(
            button: true,
            label: 'Your profile',
            child: GestureDetector(
              onTap: () => context.push(Routes.profile),
              child: Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: _gold,
                  shape: BoxShape.circle,
                ),
                child: const VhAvatar(image: HomeSeed.userAvatar, size: 34),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: count > 0 ? '$label, $count unread' : label,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: SizedBox(
          width: 38,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 24, color: vh.textPrimary),
              if (count > 0)
                Positioned(
                  top: 5,
                  right: 3,
                  child: ExcludeSemantics(
                    child: Container(
                      height: 14,
                      constraints: const BoxConstraints(minWidth: 14),
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: vh.liveRed,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        count > 9 ? '9+' : '$count',
                        textScaler: TextScaler.noScaling,
                        style: _inter(_white, 8, FontWeight.w700, height: 1),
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

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      child: Material(
        color: vh.bgSurfaceBlue,
        borderRadius: BorderRadius.circular(19),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.search),
          child: Container(
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 18, color: vh.textSecondary),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Search for creators, songs, DJs, or events...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(vh.textSecondary, 11.5, FontWeight.w400),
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

class _Categories extends StatelessWidget {
  const _Categories({required this.onEvents});
  final VoidCallback onEvents;

  @override
  Widget build(BuildContext context) {
    final items = <(String, IconData, VoidCallback)>[
      ('Reels', CupertinoIcons.film_fill, () => context.push(Routes.reels)),
      ('Music', CupertinoIcons.music_note_2, () => context.push(Routes.music)),
      ('Creators', Icons.people, () => context.push(Routes.following)),
      (
        'Live',
        CupertinoIcons.dot_radiowaves_left_right,
        () => context.push(Routes.live),
      ),
      ('Events', Icons.calendar_month, onEvents),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
              child: _CategoryChip(
                label: items[i].$1,
                icon: items[i].$2,
                highlighted: i == 0,
                onTap: items[i].$3,
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.highlighted,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = highlighted ? _white : vh.textPrimary;
    return Material(
      color: highlighted ? vh.brandBlue : vh.bgSurfaceBlue,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Row(
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
              Text(label, style: _inter(color, 10.8, FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.leading,
    this.trailing,
    this.onSeeAll,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 22),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 4)],
          Text(title, style: _inter(vh.textPrimary, 15, FontWeight.w700)),
          if (trailing != null) ...[const SizedBox(width: 4), trailing!],
          const Spacer(),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              child: Row(
                children: [
                  Text(
                    'See All',
                    style: _inter(vh.brandBlue, 11, FontWeight.w600),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: vh.brandBlue,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Banners

/// Bundled photo that shows [fallback] while [asset] is not in the project.
class _Photo extends StatelessWidget {
  const _Photo(this.asset, {required this.fallback});
  final String asset;
  final String fallback;

  static const _focus = Alignment(0, -0.4);

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: _focus,
      errorBuilder: (_, _, _) => Image.asset(
        fallback,
        fit: BoxFit.cover,
        alignment: _focus,
        errorBuilder: (_, _, _) => const ColoredBox(color: _onGold),
      ),
    );
  }
}

class _GoldButton extends StatelessWidget {
  const _GoldButton({
    required this.label,
    required this.icon,
    required this.height,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final double height;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _gold,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          padding: const EdgeInsets.fromLTRB(13, 0, 10, 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: _inter(_onGold, fontSize, FontWeight.w700)),
              const SizedBox(width: 5),
              Icon(icon, size: fontSize + 3, color: _onGold),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedBanner extends StatefulWidget {
  const _FeaturedBanner();

  @override
  State<_FeaturedBanner> createState() => _FeaturedBannerState();
}

class _FeaturedBannerState extends State<_FeaturedBanner> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 150,
        child: Stack(
          children: [
            PageView(
              onPageChanged: (i) => setState(() => _index = i),
              children: [for (final slide in _slides) _SlideView(slide)],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 15,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _index ? 14 : 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: i == _index
                              ? _gold
                              : _white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(3),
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

class _SlideView extends StatelessWidget {
  const _SlideView(this.slide);
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final titleStyle = _inter(_white, 20, FontWeight.w700, height: 23 / 20);
    return Stack(
      fit: StackFit.expand,
      children: [
        _Photo(slide.photo, fallback: slide.fallback),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _navy.withValues(alpha: 0.9),
                _navy.withValues(alpha: 0.2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: slide.title,
                    children: [
                      TextSpan(
                        text: slide.highlight,
                        style: titleStyle.copyWith(color: _gold),
                      ),
                    ],
                  ),
                  style: titleStyle,
                ),
                const SizedBox(height: 4),
                Text(
                  slide.details,
                  style: _inter(_white, 10, FontWeight.w500),
                ),
                const SizedBox(height: 7),
                _GoldButton(
                  label: slide.action,
                  icon: Icons.arrow_forward_rounded,
                  height: 30,
                  fontSize: 11,
                  // Contests and Home are tabs; the others open on top.
                  onTap: () => slide.route == Routes.contests
                      ? context.go(slide.route)
                      : context.push(slide.route),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LiveBanner extends ConsumerWidget {
  const _LiveBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final streams = ref.watch(liveStreamsProvider);
    void join() => context.push(
          streams.isEmpty ? Routes.live : '/live/${streams.first.id}',
        );
    return GestureDetector(
      onTap: join,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 116,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const _Photo(
                'assets/images/discover-live.jpg',
                fallback: HomeSeed.welcomeSinger,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _navy.withValues(alpha: 0.8),
                      _navy.withValues(alpha: 0.25),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 16,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: vh.liveRed,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: const BoxDecoration(
                                      color: _white,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'LIVE',
                                    textScaler: TextScaler.noScaling,
                                    style: _inter(_white, 8, FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'MIXHIVE Live DJ Session',
                              style: _inter(_white, 15, FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Good Music. Great Vibes.',
                              style: _inter(_white, 10, FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.visibility, size: 14, color: _white),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '12.5K Watching',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _inter(_white, 10, FontWeight.w600),
                          ),
                        ),
                        _GoldButton(
                          label: 'Join Live',
                          icon: Icons.play_arrow_rounded,
                          height: 24,
                          fontSize: 10,
                          onTap: join,
                        ),
                      ],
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

// -------------------------------------------------------------------- Cards

class _TrendCard extends StatelessWidget {
  const _TrendCard(this.trend);
  final _Trend trend;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(Routes.reels),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 72,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Photo(trend.photo, fallback: trend.fallback),
                  Positioned(
                    left: 5,
                    bottom: 5,
                    child: Container(
                      height: 16,
                      padding: const EdgeInsets.fromLTRB(3, 0, 5, 0),
                      decoration: BoxDecoration(
                        color: _navy.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            size: 12,
                            color: _white,
                          ),
                          Text(
                            trend.views,
                            textScaler: TextScaler.noScaling,
                            style: _inter(_white, 9, FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Flexible(
                child: Text(
                  trend.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(vh.textPrimary, 10, FontWeight.w700),
                ),
              ),
              const SizedBox(width: 3),
              Icon(Icons.check_circle, size: 11, color: vh.brandBlue),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'by ${trend.author}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(vh.textSecondary, 8.5, FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({
    required this.title,
    required this.action,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String action;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 86,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 11, 4, 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Icon(icon, size: 21, color: _white),
                    const SizedBox(height: 3),
                    // Always two lines tall, so the buttons line up.
                    SizedBox(
                      height: 22,
                      child: Center(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          textScaler: TextScaler.noScaling,
                          style: _inter(
                            _white,
                            9,
                            FontWeight.w700,
                            height: 11 / 9,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      height: 16,
                      padding: const EdgeInsets.fromLTRB(6, 0, 3, 0),
                      decoration: BoxDecoration(
                        color: _white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            action,
                            textScaler: TextScaler.noScaling,
                            style: _inter(_white, 7.2, FontWeight.w700),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 11,
                            color: _white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}