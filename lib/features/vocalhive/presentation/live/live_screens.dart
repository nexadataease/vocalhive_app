// 11 · Live — Figma frame 17:346 (390 x 844) and live viewer.
// LiveScreen: header, categories, featured session, Live Now grid, Coming Up
// and Go Live. LiveViewerScreen: the live room.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../gifting/domain/gift.dart';
import '../../../gifting/presentation/gallery/gift_sheets.dart';
import '../../data/home_seed.dart';
import '../../domain/models.dart';
import '../providers/feed_controller.dart';
import '../shell/create_sheet.dart';

const _white = Colors.white;
const _gold = Color(0xFFF5A624);
const _onGold = Color(0xFF0B1F4B);
const _navy = Color(0xFF071431);

/// Space between every section.
const _gap = SizedBox(height: 7);

/// Streams with at least this many viewers count as trending.
const _trendingViewers = 6000;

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

// DEMO DATA — replace when the backend endpoint is available.
const _upcoming = <_Session>[
  _Session(
    title: 'Weekend Mega Mix – DJ King Zino',
    time: 'Tonight  •  8:00 PM',
    avatar: 'assets/images/trending-2.jpg',
  ),
  _Session(
    title: 'Acoustic Friday – Ada Vibes',
    time: 'Tomorrow  •  7:00 PM',
    avatar: 'assets/images/trending-3.jpg',
  ),
];

class _Session {
  const _Session({
    required this.title,
    required this.time,
    required this.avatar,
  });

  final String title;
  final String time;
  final String avatar;
}

enum _Filter {
  all('All Live', CupertinoIcons.dot_radiowaves_left_right),
  djs('DJs', Icons.headphones_rounded),
  music('Music', CupertinoIcons.music_note_2),
  creators('Creators', Icons.people),
  trending('Trending', CupertinoIcons.flame_fill);

  const _Filter(this.label, this.icon);
  final String label;
  final IconData icon;

  bool matches(LiveStream stream) => switch (this) {
        all => true,
        trending => stream.viewers >= _trendingViewers,
        _ => stream.category == label,
      };
}

class LiveScreen extends ConsumerStatefulWidget {
  const LiveScreen({super.key});

  @override
  ConsumerState<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends ConsumerState<LiveScreen> {
  _Filter _filter = _Filter.all;

  /// Titles of the sessions with a reminder switched on.
  final Set<String> _reminders = {};

  void _open(LiveStream stream) => context.push('/live/${stream.id}');

  void _openTab(int index) {
    const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
    context.go(tabs[index]);
  }

  void _toggleReminder(_Session session) {
    final added = _reminders.add(session.title);
    if (!added) _reminders.remove(session.title);
    setState(() {});
    if (!added) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Marked for now. Phone alerts are coming soon.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final streams = ref.watch(liveStreamsProvider).where(_filter.matches).toList();
    final featured = streams.where((s) => s.isFeatured).firstOrNull;
    final others = streams.where((s) => s != featured).toList();

    return Scaffold(
      backgroundColor: vh.bgBase,
      bottomNavigationBar: VhBottomNav(
        currentIndex: 0,
        onTap: _openTab,
        onCreate: () => showCreateSheet(context),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 7, 16, 14),
          children: [
            _Header(unread: ref.watch(unreadNotificationsProvider) > 0),
            _gap,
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
            if (featured != null) ...[
              _gap,
              _FeaturedCard(stream: featured, onTap: () => _open(featured)),
            ],
            _gap,
            _LiveNowHeader(
              onSeeAll: () => context.push(Routes.mixhiveLiveShows),
            ),
            _gap,
            if (others.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  'Nobody else is live here right now.',
                  textAlign: TextAlign.center,
                  style: _inter(vh.textSecondary, 12, FontWeight.w500),
                ),
              ),
            for (var i = 0; i < others.length; i += 2)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _LiveCard(
                        stream: others[i],
                        onTap: () => _open(others[i]),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: i + 1 < others.length
                          ? _LiveCard(
                              stream: others[i + 1],
                              onTap: () => _open(others[i + 1]),
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
            _gap,
            Text(
              'Coming Up',
              style: _inter(vh.textPrimary, 15, FontWeight.w700),
            ),
            _gap,
            for (var i = 0; i < _upcoming.length; i++)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                child: _UpcomingCard(
                  session: _upcoming[i],
                  primary: i == 0,
                  reminded: _reminders.contains(_upcoming[i].title),
                  onRemind: () => _toggleReminder(_upcoming[i]),
                ),
              ),
            _gap,
            _GoLiveButton(onTap: () => context.push(Routes.mixhiveLiveShows)),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Header

class _Header extends StatelessWidget {
  const _Header({required this.unread});
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live on Vocalhive',
                    style: _inter(vh.textPrimary, 20, FontWeight.w700),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Experience the moment. Join the vibe.',
                    style: _inter(vh.textSecondary, 10, FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _HeaderIcon(
            icon: Icons.search_rounded,
            label: 'Search',
            onTap: () => context.push(Routes.search),
          ),
          _HeaderIcon(
            icon: Icons.notifications,
            label: unread ? 'Notifications, unread' : 'Notifications',
            dot: unread,
            onTap: () => context.push(Routes.notifications),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Home',
            child: GestureDetector(
              onTap: () => context.go(Routes.home),
              child: Container(
                width: 34,
                height: 34,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3FB),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Image.asset(
                  'assets/images/vocalhive-logo-official.png',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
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
    this.dot = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: SizedBox(
          width: 36,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 24, color: vh.textPrimary),
              if (dot)
                Positioned(
                  top: 9,
                  right: 6,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: vh.liveRed,
                      shape: BoxShape.circle,
                      border: Border.all(color: vh.bgBase),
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
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 30),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Icon(filter.icon, size: 13, color: color),
                const SizedBox(width: 4),
                Text(
                  filter.label,
                  style: _inter(color, 10.8, FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveNowHeader extends StatelessWidget {
  const _LiveNowHeader({required this.onSeeAll});
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: vh.liveRed, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text('Live Now', style: _inter(vh.textPrimary, 15, FontWeight.w700)),
        const Spacer(),
        InkWell(
          onTap: onSeeAll,
          child: Row(
            children: [
              Text('See All', style: _inter(vh.brandBlue, 11, FontWeight.w600)),
              Icon(Icons.chevron_right_rounded, size: 16, color: vh.brandBlue),
            ],
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------------- Cards

/// Bundled photo with a stand-in for any file missing from the project.
class _Photo extends StatelessWidget {
  const _Photo(this.asset);
  final String? asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset ?? HomeSeed.welcomeSinger,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Image.asset(
        HomeSeed.welcomeSinger,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.4),
        errorBuilder: (_, _, _) => const ColoredBox(color: _onGold),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({this.height = 16});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: context.vh.liveRed,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4.5,
            height: 4.5,
            decoration: const BoxDecoration(
              color: _white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'LIVE',
            textScaler: TextScaler.noScaling,
            style: _inter(_white, 7.7, FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.stream, required this.onTap});
  final LiveStream stream;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 156,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _Photo(stream.imageAsset),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _navy.withValues(alpha: 0.6),
                      _navy.withValues(alpha: 0.05),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
                            Row(
                              children: [
                                const _LiveBadge(height: 18),
                                const SizedBox(width: 5),
                                Container(
                                  height: 18,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _white.withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    stream.tag,
                                    textScaler: TextScaler.noScaling,
                                    style:
                                        _inter(_white, 8.1, FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              stream.title,
                              style: _inter(_white, 17, FontWeight.w700),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Text(
                                  'Host: ${stream.host}',
                                  style: _inter(_white, 10, FontWeight.w500),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.check_circle,
                                  size: 11,
                                  color: Color(0xFF4DA3FF),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.visibility, size: 15, color: _white),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${VhFormat.compact(stream.viewers)} viewers',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _inter(_white, 10.6, FontWeight.w600),
                          ),
                        ),
                        Material(
                          color: _gold,
                          shape: const StadiumBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: onTap,
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 26),
                              padding: const EdgeInsets.fromLTRB(13, 0, 9, 0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Join Live',
                                    style:
                                        _inter(_onGold, 10.6, FontWeight.w700),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 14,
                                    color: _onGold,
                                  ),
                                ],
                              ),
                            ),
                          ),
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

/// Card colours: near-white in light mode, the app's surface in dark mode.
BoxDecoration _cardDecoration(BuildContext context, double radius) {
  final vh = context.vh;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: dark ? vh.bgSurface : const Color(0xFFF7F9FE),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: vh.border),
  );
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.stream, required this.onTap});
  final LiveStream stream;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: _cardDecoration(context, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 78,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Photo(stream.imageAsset),
                  const Positioned(left: 7, top: 7, child: _LiveBadge()),
                  Positioned(
                    left: 7,
                    bottom: 7,
                    child: Container(
                      height: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: _navy.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.visibility, size: 10, color: _white),
                          const SizedBox(width: 3),
                          Text(
                            '${VhFormat.compact(stream.viewers)} Watching',
                            textScaler: TextScaler.noScaling,
                            style: _inter(_white, 8.5, FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stream.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      VhAvatar(
                        image: stream.avatarAsset,
                        initials: stream.host,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${stream.host}  ·  ${stream.tag}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _inter(vh.textSecondary, 9, FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({
    required this.session,
    required this.primary,
    required this.reminded,
    required this.onRemind,
  });

  final _Session session;

  /// The next session gets the solid blue button.
  final bool primary;
  final bool reminded;
  final VoidCallback onRemind;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final foreground = primary ? _white : vh.brandBlue;
    return Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: _cardDecoration(context, 14),
      child: Row(
        children: [
          VhAvatar(image: session.avatar, initials: session.title, size: 34),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  session.time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(vh.textSecondary, 9, FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            toggled: reminded,
            child: Material(
              color: primary ? vh.brandBlue : vh.bgSurfaceBlue,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onRemind,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 89, minHeight: 26),
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        reminded
                            ? Icons.check_rounded
                            : Icons.notifications_none_rounded,
                        size: 12,
                        color: foreground,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        reminded ? 'Marked' : 'Remind Me',
                        style: _inter(foreground, 9.6, FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoLiveButton extends StatelessWidget {
  const _GoLiveButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.vh.brandBlue,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.videocam, size: 21, color: _white),
              const SizedBox(width: 7),
              Text('Go Live', style: _inter(_white, 13, FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Live viewer
// 12 · MIXHIVE Live DJ Session — Figma frame 17:548 (390 x 844).

const _panel = Color(0xFF060F30);
const _soft = Color(0xFFC9D3EA);
const _heartPink = Color(0xFFFF6B81);
const _giftYellow = Color(0xFFFFD166);

// DEMO DATA — replace when the live backend is available.
class _Room {
  const _Room({
    this.photo,
    this.tagline = 'Live on Vocalhive.',
    this.followers = 0,
    this.track,
    this.trackArt,
    this.likes = 4200,
    this.comments = 310,
  });

  /// Tall stage photo. It already carries the design's dark areas.
  final String? photo;
  final String tagline;
  final int followers;
  final String? track;
  final String? trackArt;
  final int likes;
  final int comments;
}

const _rooms = <String, _Room>{
  'l0': _Room(
    photo: 'assets/images/live-session.jpg',
    tagline: 'Good Music. Great Vibes.',
    followers: 2400000,
    track: 'Naija Groove',
    trackArt: 'assets/images/album-naija-groove.jpg',
    likes: 38200,
    comments: 2100,
  ),
};

class _Comment {
  const _Comment(this.name, this.text, this.avatar, this.color);
  final String name;
  final String text;
  final String avatar;
  final Color color;
}

const _demoComments = <_Comment>[
  _Comment('Ada Vibes', 'This mix is fire! 🔥', 'assets/images/trending-3.jpg',
      _giftYellow),
  _Comment('MC Flex', 'DJ, give us more Naija vibes!',
      'assets/images/trending-4.jpg', Color(0xFF7CC4FF)),
  _Comment('Bella', 'Loving this session! 🤍', 'assets/images/trending-1.jpg',
      Color(0xFFFF9DB0)),
  _Comment('Chris', 'Vocalhive is the place to be!',
      'assets/images/avatar-chris.jpg', Color(0xFF8DF0B8)),
];

class LiveViewerScreen extends ConsumerStatefulWidget {
  const LiveViewerScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends ConsumerState<LiveViewerScreen> {
  final _message = TextEditingController();
  final _messageFocus = FocusNode();
  final List<_Comment> _comments = [..._demoComments];

  bool _following = false;
  bool _liked = false;
  bool _showChat = true;

  /// Hides everything except the video.
  bool _expanded = false;

  /// Goes up on every like so the hearts float up again.
  int _hearts = 0;

  @override
  void dispose() {
    _message.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(Routes.live);

  void _like() => setState(() {
        _liked = !_liked;
        if (_liked) _hearts++;
      });

  void _send() {
    final text = _message.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _comments.add(_Comment('You', text, HomeSeed.userAvatar, _giftYellow));
      _showChat = true;
    });
    _message.clear();
  }

  /// Opens the gifts over the room, then shows the one that was sent.
  Future<void> _sendGift(LiveStream stream) async {
    final host = GiftPerson(stream.host, photo: stream.avatarAsset);
    // DJ rooms have their own gallery (G20) and animation (G21).
    final dj = stream.category == 'DJs';
    var again = true;
    while (again) {
      final sent = dj
          ? await showDjGiftSheet(context, to: host)
          : await showGiftSheet(context, to: host, live: true);
      if (sent == null || !mounted) return;
      setState(() {
        _comments.add(
          _Comment('You', 'sent ${sent.gift.name} 🎁', HomeSeed.userAvatar,
              _giftYellow),
        );
      });
      again = await showLiveGift(
        context,
        sent: sent,
        room: '${stream.host} · ${dj ? 'Live DJ' : 'Live Session'}',
        viewers: '${VhFormat.compact(stream.viewers)} watching',
        dj: dj,
      );
      if (!mounted) return;
    }
  }

  void _openComments() {
    setState(() => _showChat = true);
    _messageFocus.requestFocus();
  }

  Future<void> _share(LiveStream stream) async {
    await Clipboard.setData(
      ClipboardData(text: '${stream.title} with ${stream.host}, live on Vocalhive'),
    );
    if (mounted) _notify('Session details copied. Paste them to share.');
  }

  void _addEmoji(String emoji) {
    final text = _message.text + emoji;
    _message.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _openEmojis() {
    const emojis = ['🔥', '❤️', '😍', '👏', '🎶', '🙌', '😂', '💯'];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _panel,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final emoji in emojis)
                IconButton(
                  onPressed: () {
                    Navigator.of(sheet).pop();
                    _addEmoji(emoji);
                  },
                  icon: Text(emoji, style: const TextStyle(fontSize: 26)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMore(LiveStream stream) {
    Widget option(BuildContext sheet, IconData icon, String label,
            VoidCallback onTap) =>
        ListTile(
          leading: Icon(icon, color: _white),
          title: Text(label, style: _inter(_white, 14, FontWeight.w600)),
          onTap: () {
            Navigator.of(sheet).pop();
            onTap();
          },
        );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _panel,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(
              sheet,
              _showChat ? Icons.speaker_notes_off : Icons.chat,
              _showChat ? 'Hide chat' : 'Show chat',
              () => setState(() => _showChat = !_showChat),
            ),
            option(sheet, Icons.copy, 'Copy session details',
                () => _share(stream)),
            option(sheet, Icons.podcasts, 'All live sessions',
                () => context.go(Routes.live)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final streams = ref.watch(liveStreamsProvider);
    final stream = streams.firstWhere(
      (s) => s.id == widget.id,
      orElse: () => streams.first,
    );
    final room = _rooms[stream.id] ?? const _Room();
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final typing = keyboard > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Scaffold(
          backgroundColor: _navy,
          // The photo stays still; only the controls move with the keyboard.
          resizeToAvoidBottomInset: false,
          body: Stack(
            fit: StackFit.expand,
            children: [
              _Photo(room.photo ?? stream.imageAsset),
              if (room.photo == null) const _StageShade(),
              if (_expanded)
                Semantics(
                  button: true,
                  label: 'Show controls',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _expanded = false),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.only(
                    top: media.padding.top + 7,
                    bottom: typing ? keyboard + 8 : media.padding.bottom + 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _ViewerHeader(
                          stream: stream,
                          onBack: _back,
                          onMore: () => _openMore(stream),
                          onExpand: () {
                            _messageFocus.unfocus();
                            setState(() => _expanded = true);
                          },
                        ),
                      ),
                      if (!typing) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stream.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _inter(_white, 15.9, FontWeight.w700),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                room.tagline,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _inter(_soft, 10.5, FontWeight.w500),
                              ),
                              const SizedBox(height: 16),
                              _HostCard(
                                stream: stream,
                                followers: room.followers,
                                following: _following,
                                onFollow: () =>
                                    setState(() => _following = !_following),
                              ),
                            ],
                          ),
                        ),
                      ],
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) =>
                              _stage(stream, room, box.maxHeight),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _MessageBar(
                        controller: _message,
                        focusNode: _messageFocus,
                        onMic: () => _notify('Voice chat is coming soon.'),
                        onEmoji: _openEmojis,
                        onSend: _send,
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

  /// Track and chat on the left, actions on the right. Parts drop out when a
  /// short screen or the keyboard leaves no room for them.
  Widget _stage(LiveStream stream, _Room room, double height) {
    final track = room.track;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (track != null && height >= 210) ...[
                  _NowPlayingCard(
                    track: track,
                    artist: stream.host,
                    art: room.trackArt,
                  ),
                  const SizedBox(height: 14),
                ],
                if (_showChat)
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 112),
                      child: ListView.separated(
                        reverse: true,
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _comments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 5),
                        itemBuilder: (_, i) => _CommentPill(
                          comment: _comments[_comments.length - 1 - i],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (height >= 340)
          Padding(
            padding: const EdgeInsets.only(right: 9, bottom: 47),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (height >= 440) ...[
                  _FloatingHearts(key: ValueKey(_hearts), animate: _hearts > 0),
                  const SizedBox(height: 22),
                ],
                _Action(
                  icon: CupertinoIcons.heart_fill,
                  size: 24,
                  color: _liked ? _heartPink : _white,
                  label: VhFormat.compact(room.likes + (_liked ? 1 : 0)),
                  semantics: _liked ? 'Unlike' : 'Like',
                  onTap: _like,
                ),
                const SizedBox(height: 9),
                _Action(
                  icon: CupertinoIcons.chat_bubble_fill,
                  size: 22,
                  label: VhFormat.compact(
                    room.comments + _comments.length - _demoComments.length,
                  ),
                  semantics: 'Comment',
                  onTap: _openComments,
                ),
                const SizedBox(height: 9),
                _Action(
                  icon: CupertinoIcons.paperplane_fill,
                  size: 21,
                  label: 'Share',
                  semantics: 'Share',
                  onTap: () => _share(stream),
                ),
                const SizedBox(height: 9),
                _GiftAction(onTap: () => _sendGift(stream)),
                const SizedBox(height: 9),
                _Action(
                  icon: Icons.visibility,
                  size: 21,
                  label: VhFormat.compact(stream.viewers),
                  semantics: 'Viewers',
                ),
                const SizedBox(height: 9),
                _Action(
                  icon: Icons.more_horiz,
                  size: 22,
                  semantics: 'More options',
                  onTap: () => _openMore(stream),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Keeps text readable over streams that have no shaded photo of their own.
class _StageShade extends StatelessWidget {
  const _StageShade();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.3, 0.45, 1],
          colors: [
            _navy.withValues(alpha: 0.8),
            _navy.withValues(alpha: 0.15),
            _navy.withValues(alpha: 0.2),
            _navy.withValues(alpha: 0.92),
          ],
        ),
      ),
    );
  }
}

/// Dark see-through panel with a thin light outline.
BoxDecoration _glass(double radius, {double alpha = 0.75}) => BoxDecoration(
      color: _panel.withValues(alpha: alpha),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _white.withValues(alpha: 0.18)),
    );

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.iconSize,
    required this.size,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final double iconSize;
  final double size;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: _glass(size / 2),
          child: Icon(icon, size: iconSize, color: _white),
        ),
      ),
    );
  }
}

class _ViewerHeader extends StatelessWidget {
  const _ViewerHeader({
    required this.stream,
    required this.onBack,
    required this.onMore,
    required this.onExpand,
  });

  final LiveStream stream;
  final VoidCallback onBack;
  final VoidCallback onMore;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    // DJ rooms belong to Mixhive, all others to Vocalhive.
    final brand = stream.category == 'DJs' ? 'MIX' : 'VOCAL';
    return SizedBox(
      height: 38,
      child: Row(
        children: [
          _GlassButton(
            icon: CupertinoIcons.chevron_back,
            iconSize: 18,
            size: 34,
            label: 'Back',
            onTap: onBack,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text.rich(
                    TextSpan(
                      text: brand,
                      children: [
                        TextSpan(
                          text: 'HIVE',
                          style: _inter(_gold, 14.7, FontWeight.w800),
                        ),
                      ],
                    ),
                    style: _inter(_white, 14.7, FontWeight.w800),
                  ),
                  const SizedBox(width: 8),
                  const _LiveBadge(height: 18),
                  const SizedBox(width: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Container(
                      width: 26,
                      height: 26,
                      color: _white,
                      child: Image.asset(
                        'assets/images/vocalhive-logo-official.png',
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const SizedBox(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: _glass(14),
            child: Row(
              children: [
                const Icon(Icons.visibility, size: 14, color: _white),
                const SizedBox(width: 4),
                Text(
                  VhFormat.compact(stream.viewers),
                  style: _inter(_white, 9.9, FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _GlassButton(
            icon: Icons.more_horiz,
            iconSize: 18,
            size: 30,
            label: 'More options',
            onTap: onMore,
          ),
          const SizedBox(width: 6),
          _GlassButton(
            icon: Icons.zoom_out_map,
            iconSize: 14,
            size: 30,
            label: 'Show the video only',
            onTap: onExpand,
          ),
        ],
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  const _HostCard({
    required this.stream,
    required this.followers,
    required this.following,
    required this.onFollow,
  });

  final LiveStream stream;
  final int followers;
  final bool following;
  final VoidCallback onFollow;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      width: 270,
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.fromLTRB(5, 4, 7, 4),
      decoration: _glass(27),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => context.push(Routes.profile),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: _gold,
                      shape: BoxShape.circle,
                    ),
                    child: VhAvatar(
                      image: stream.avatarAsset,
                      initials: stream.host,
                      size: 40,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                stream.host,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _inter(_white, 12.1, FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.check_circle,
                              size: 12,
                              color: Color(0xFF4DA3FF),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          followers == 0
                              ? 'Host'
                              : 'Host  ·  ${VhFormat.compact(followers)} followers',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _inter(_soft, 8.5, FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            button: true,
            toggled: following,
            child: Material(
              color: following ? _white.withValues(alpha: 0.18) : vh.brandBlue,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onFollow,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(
                    following ? 'Following' : 'Follow',
                    style: _inter(_white, 9.5, FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NowPlayingCard extends StatelessWidget {
  const _NowPlayingCard({required this.track, required this.artist, this.art});
  final String track;
  final String artist;
  final String? art;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 252, minHeight: 58),
      padding: const EdgeInsets.fromLTRB(6, 5, 10, 5),
      decoration: _glass(18),
      child: Row(
        children: [
          // Vinyl disc.
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _navy,
              shape: BoxShape.circle,
              border: Border.all(color: _white.withValues(alpha: 0.18)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipOval(
                  child: SizedBox(width: 32, height: 32, child: _Photo(art)),
                ),
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: _navy,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.music_note_2,
                      size: 9,
                      color: _gold,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'NOW PLAYING',
                      style: _inter(_gold, 7.1, FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  track,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(_white, 12.1, FontWeight.w700),
                ),
                const SizedBox(height: 1),
                Text(
                  artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(_soft, 8.5, FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          for (final bar in const <double>[6, 16, 22, 10, 18])
            Container(
              width: 3,
              height: bar,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: _gold,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommentPill extends StatelessWidget {
  const _CommentPill({required this.comment});
  final _Comment comment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(minHeight: 24),
        padding: const EdgeInsets.fromLTRB(3, 2, 9, 2),
        decoration: BoxDecoration(
          color: _panel.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VhAvatar(image: comment.avatar, initials: comment.name, size: 18),
            const SizedBox(width: 5),
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: comment.name,
                  style: _inter(comment.color, 8.6, FontWeight.w700),
                  children: [
                    TextSpan(
                      text: '  ${comment.text}',
                      style: _inter(_white, 8.6, FontWeight.w500),
                    ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The three pink hearts. They rise into place again after each like.
class _FloatingHearts extends StatelessWidget {
  const _FloatingHearts({super.key, required this.animate});
  final bool animate;

  @override
  Widget build(BuildContext context) {
    Widget heart(double size, double iconSize) => Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _heartPink.withValues(alpha: 0.25),
            shape: BoxShape.circle,
          ),
          child: Icon(
            CupertinoIcons.heart_fill,
            size: iconSize,
            color: _heartPink,
          ),
        );

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: animate ? 0 : 1, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOut,
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 60 * (1 - t)), child: child),
        ),
        child: SizedBox(
          width: 44,
          height: 80,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: -31, top: 0, child: heart(16, 10)),
              Positioned(left: -13, top: 26, child: heart(20, 12)),
              Positioned(left: -37, top: 56, child: heart(24, 14)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.size,
    required this.semantics,
    this.label,
    this.color = _white,
    this.onTap,
  });

  final IconData icon;
  final double size;
  final String semantics;
  final String? label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = label;
    const shadow = [Shadow(color: Color(0x66000000), blurRadius: 4)];
    return Semantics(
      button: onTap != null,
      label: semantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          child: Column(
            children: [
              Icon(icon, size: size, color: color, shadows: shadow),
              if (text != null) ...[
                const SizedBox(height: 2),
                Text(
                  text,
                  maxLines: 1,
                  style: _inter(_white, 8.5, FontWeight.w700)
                      .copyWith(shadows: shadow),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GiftAction extends StatelessWidget {
  const _GiftAction({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Send a gift',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFBC47), Color(0xFFF28424)],
                ),
              ),
              child: const Icon(
                CupertinoIcons.gift_fill,
                size: 22,
                color: _white,
              ),
            ),
            const SizedBox(height: 2),
            Text('Gift', style: _inter(_giftYellow, 9.2, FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _MessageBar extends StatelessWidget {
  const _MessageBar({
    required this.controller,
    required this.focusNode,
    required this.onMic,
    required this.onEmoji,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onMic;
  final VoidCallback onEmoji;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          _GlassButton(
            icon: CupertinoIcons.mic_fill,
            iconSize: 18,
            size: 38,
            label: 'Voice chat',
            onTap: onMic,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.only(left: 14, right: 5),
              decoration: _glass(20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      cursorColor: _white,
                      textInputAction: TextInputAction.send,
                      onEditingComplete: onSend,
                      style: _inter(_white, 11, FontWeight.w500),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Say something...',
                        hintStyle: _inter(
                          _soft.withValues(alpha: 0.8),
                          11,
                          FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Emoji',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onEmoji,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                        child: Icon(
                          Icons.emoji_emotions,
                          size: 20,
                          color: _giftYellow,
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Send message',
                    child: GestureDetector(
                      onTap: onSend,
                      child: Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.vh.brandBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          size: 16,
                          color: _white,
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
    );
  }
}