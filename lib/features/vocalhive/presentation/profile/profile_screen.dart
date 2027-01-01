// 15 · User Profile — Figma frame 25:2298 (390 x 844).
// Header, cover, identity, stats, actions, tabs and the posts grid.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../providers/feed_controller.dart';
import '../shell/create_sheet.dart';

const _white = Colors.white;
const _gold = Color(0xFFF5A623);
const _navy = Color(0xFF0B1F4B);
const _blueGradient = LinearGradient(
  colors: [Color(0xFF0B3BD0), Color(0xFF1F6EFF)],
);

// DEMO DATA — replace when the profile endpoint is available.
const _name = 'Ada Vibes';
const _handle = '@adavibes';
const _about = 'Singer | Music Creator | Entertainer';
const _bio = 'Creating sounds, sharing vibes and connecting through music. 💙';
const _location = 'Lagos, Nigeria';
const _posts = 256;
const _followers = 48700;
const _followingCount = 412;
const _plays = '12.4M';

const _images = 'assets/images';
const _avatar = '$_images/profile-ada.jpg';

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

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _following = true;
  bool _menuOpen = false;

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(Routes.home);

  void _openTab(int index) {
    const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
    context.go(tabs[index]);
  }

  Future<void> _copy(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _notify(message);
  }

  void _shareProfile() => _copy(
        '$_name ($_handle) on Vocalhive',
        'Profile details copied. Paste them to share.',
      );

  void _sharePost(String title) => _copy(
        '$title, by $_name on Vocalhive',
        'Post details copied. Paste them to share.',
      );

  void _comment() => _notify('Comments are coming soon.');

  void _openMenu() => setState(() => _menuOpen = true);

  void _closeMenu() => setState(() => _menuOpen = false);

  /// Closes the menu, then runs [action].
  VoidCallback _fromMenu(VoidCallback action) => () {
        _closeMenu();
        action();
      };

  /// The Community feed with only event posts showing.
  void _openEvents() {
    ref.read(feedControllerProvider.notifier).setFilter('Events');
    context.go(Routes.discover);
  }

  Future<void> _logOut() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(
              'Log Out',
              style: TextStyle(color: dialog.vh.liveRed),
            ),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await ref.read(authControllerProvider.notifier).logout();
    if (mounted) context.go(Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return PopScope(
      // The phone's back button closes the menu first.
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeMenu();
      },
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: Scaffold(
          backgroundColor: vh.bgBase,
          bottomNavigationBar: VhBottomNav(
            currentIndex: _menuOpen ? 3 : 0,
            onTap: _openTab,
            onCreate: () => showCreateSheet(context),
          ),
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _Header(
                      unread: ref.watch(unreadNotificationsProvider),
                      onBack: _back,
                      onAvatar: _openMenu,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Stack(
                          children: [
                            const _Cover(),
                            Container(
                              margin: const EdgeInsets.only(top: 154),
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                              decoration: BoxDecoration(
                                color: vh.bgBase,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(28),
                                ),
                              ),
                              child: Column(
                                children: [
                                  _Identity(onMore: _openMenu),
                                  const SizedBox(height: 2),
                                  _Stats(
                                    onFollowing: () => context.push(Routes.following),
                                  ),
                                  const SizedBox(height: 6),
                                  _Actions(
                                    following: _following,
                                    onFollow: () =>
                                        setState(() => _following = !_following),
                                    onMessage: () => context.push(Routes.messages),
                                    onShare: _shareProfile,
                                    onGift: () => context.push('/gifts/send/g1'),
                                  ),
                                  const SizedBox(height: 8),
                                  const _Tabs(),
                                  const SizedBox(height: 8),
                                  _postsGrid(),
                                ],
                              ),
                            ),
                            const Positioned(left: 16, top: 110, child: _Avatar()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: _ProfileMenu(
                  open: _menuOpen,
                  onClose: _closeMenu,
                  onFollowing: _fromMenu(() => context.push(Routes.following)),
                  onSettings: _fromMenu(() => context.push(Routes.settings)),
                  onAnalytics: _fromMenu(() => context.push(Routes.analytics)),
                  onEditProfile:
                      _fromMenu(() => context.push(Routes.settingsAccount)),
                  onCommunities: _fromMenu(() => context.go(Routes.discover)),
                  onEvents: _fromMenu(_openEvents),
                  onBadges: _fromMenu(() => _notify('Badges are coming soon.')),
                  onHelp: _fromMenu(() => context.push(Routes.settingsHelp)),
                  onLogOut: _fromMenu(_logOut),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _postsGrid() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VideoPost(
                onTap: () => context.push(Routes.reels),
                onMore: () => _sharePost('Reset Naija to Greatness'),
              ),
              const SizedBox(height: 10),
              const _Caption(
                text: 'Reset Naija to Greatness',
                hashtags: '#MakeDaura2027 #MusicForChange',
                size: 11,
                hashtagSize: 8.4,
              ),
              const SizedBox(height: 2),
              _PostStats(
                likes: 12800,
                comments: 842,
                shares: 1200,
                onComment: _comment,
                onShare: () => _sharePost('Reset Naija to Greatness'),
              ),
              const SizedBox(height: 4),
              _LivePost(onTap: () => context.push('/live/l0')),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MusicPost(onTap: () => context.push(Routes.music)),
              const SizedBox(height: 2),
              _PostStats(
                likes: 8700,
                comments: 421,
                shares: 980,
                onComment: _comment,
                onShare: () => _sharePost('Feel Alright'),
              ),
              const SizedBox(height: 3),
              _PhotoPost(onTap: () => context.push(Routes.media)),
              const SizedBox(height: 4),
              const _Caption(
                text: 'Thank you all for the amazing\nsupport! 🙏💙',
                hashtags: '#VocalhiveFamily #Gratitude',
                size: 9,
                hashtagSize: 8.8,
              ),
              _PostStats(
                likes: 15200,
                comments: 721,
                shares: 1100,
                onComment: _comment,
                onShare: () => _sharePost('Thank you all'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Profile menu
// GS01 · Profile · General Settings Entry — Figma frame 317:6361.
// Slides up from the three-dot button and stays above the bottom bar.
// Texts under 8 px in the design are a little larger here, for readability.

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({
    required this.open,
    required this.onClose,
    required this.onFollowing,
    required this.onSettings,
    required this.onAnalytics,
    required this.onEditProfile,
    required this.onCommunities,
    required this.onEvents,
    required this.onBadges,
    required this.onHelp,
    required this.onLogOut,
  });

  final bool open;
  final VoidCallback onClose;
  final VoidCallback onFollowing;
  final VoidCallback onSettings;
  final VoidCallback onAnalytics;
  final VoidCallback onEditProfile;
  final VoidCallback onCommunities;
  final VoidCallback onEvents;
  final VoidCallback onBadges;
  final VoidCallback onHelp;
  final VoidCallback onLogOut;

  static const _time = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return ExcludeSemantics(
      excluding: !open,
      child: IgnorePointer(
        ignoring: !open,
        child: Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                button: true,
                label: 'Close menu',
                child: GestureDetector(
                  onTap: onClose,
                  child: AnimatedOpacity(
                    opacity: open ? 1 : 0,
                    duration: _time,
                    child: const ColoredBox(color: Color(0x8A0A1022)),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedSlide(
                offset: open ? Offset.zero : const Offset(0, 1.2),
                duration: _time,
                curve: Curves.easeOutCubic,
                child: Padding(
                  // Leaves some of the page visible at the top.
                  padding: const EdgeInsets.only(top: 72),
                  child: Material(
                    color: vh.bgBase,
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 9, 16, 28),
                      child: _content(vh),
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

  Widget _content(VhColors vh) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) > 100) onClose();
          },
          child: Column(
            children: [
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: vh.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 5),
              _identity(vh),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _MenuCard(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                _stat(vh, '$_posts', 'Posts'),
                _line(vh),
                _stat(vh, VhFormat.compact(_followers), 'Followers'),
                _line(vh),
                _stat(vh, '$_followingCount', 'Following', onFollowing),
                _line(vh),
                _stat(vh, _plays, 'Plays'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        _generalSettings(vh),
        const SizedBox(height: 10),
        _MenuCard(
          child: Column(
            children: [
              _MenuRow(
                icon: Icons.bar_chart_rounded,
                title: 'Analytics',
                subtitle: 'Performance and audience growth',
                onTap: onAnalytics,
              ),
              Divider(
                height: 1,
                thickness: 1,
                indent: 13,
                endIndent: 13,
                color: vh.border,
              ),
              _MenuRow(
                icon: CupertinoIcons.pencil,
                title: 'Edit Profile',
                subtitle: 'Name, bio, photo and links',
                onTap: onEditProfile,
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Text(
          'Quick Access',
          style: _inter(vh.textPrimary, 10.5, FontWeight.w700),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            _MenuTile(
              icon: Icons.grid_view_rounded,
              label: 'Creator\nDashboard',
              onTap: onAnalytics,
            ),
            const SizedBox(width: 7),
            _MenuTile(
              icon: Icons.people,
              label: 'Communities',
              onTap: onCommunities,
            ),
            const SizedBox(width: 7),
            _MenuTile(
              icon: Icons.schedule,
              label: 'Events',
              onTap: onEvents,
            ),
            const SizedBox(width: 7),
            _MenuTile(
              icon: Icons.emoji_events,
              label: 'Badges',
              onTap: onBadges,
            ),
            const SizedBox(width: 7),
            _MenuTile(
              icon: CupertinoIcons.sun_max,
              label: 'Settings',
              selected: true,
              onTap: onSettings,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _MenuCard(
          child: _MenuRow(
            icon: Icons.help_outline_rounded,
            title: 'Help Center',
            subtitle: 'Support, policies and app info',
            onTap: onHelp,
          ),
        ),
        const SizedBox(height: 8),
        _MenuCard(
          child: _MenuRow(
            icon: Icons.logout_rounded,
            title: 'Log Out',
            color: vh.liveRed,
            onTap: onLogOut,
          ),
        ),
      ],
    );
  }

  Widget _identity(VhColors vh) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 2),
        Container(
          width: 62,
          height: 62,
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFFF5A50F), Color(0xFFFBBF2F)],
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: vh.bgBase, shape: BoxShape.circle),
            child: const ClipOval(child: _Photo(_avatar)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      _name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(vh.textPrimary, 14, FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.check_circle, size: 13, color: vh.brandBlue),
                ],
              ),
              Text(
                _handle,
                style: _inter(vh.textSecondary, 9, FontWeight.w400),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: vh.bgSurfaceBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.music_note_2,
                      size: 10,
                      color: vh.brandBlue,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Music Creator',
                      style: _inter(vh.brandBlue, 8, FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Material(
            color: vh.bgSurfaceBlue,
            borderRadius: BorderRadius.circular(15),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onClose,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                child: Text(
                  'View Profile',
                  style: _inter(vh.brandBlue, 9, FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Semantics(
          button: true,
          label: 'Close menu',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: Padding(
              padding: const EdgeInsets.only(left: 4, top: 9, bottom: 9),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: vh.bgSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: vh.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stat(VhColors vh, String value, String label, [VoidCallback? onTap]) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Text(value, style: _inter(vh.textPrimary, 11, FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, style: _inter(vh.textSecondary, 8, FontWeight.w400)),
          ],
        ),
      ),
    );
  }

  Widget _line(VhColors vh) =>
      Container(width: 1, height: 24, color: vh.border);

  Widget _generalSettings(VhColors vh) {
    return Semantics(
      button: true,
      child: Material(
        color: vh.bgSurfaceBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: vh.brandBlue, width: 1.3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onSettings,
          child: Container(
            constraints: const BoxConstraints(minHeight: 66),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF3B82F6), Color(0xFF1A56D0)],
                    ),
                  ),
                  child: const Icon(
                    CupertinoIcons.sun_max,
                    size: 18,
                    color: _white,
                  ),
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
                              'General Settings',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  _inter(vh.textPrimary, 12, FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFDB93B), Color(0xFFF59E0B)],
                              ),
                            ),
                            child: Text(
                              'NEW',
                              style: _inter(_navy, 7, FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Language, theme, privacy, security & account',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: vh.brandBlue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White card with a thin outline.
class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Material(
      color: vh.bgBase,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: vh.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;

  /// Tints the whole row, as on Log Out.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final details = subtitle;
    final tint = color;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 8, 8, 8),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: tint?.withValues(alpha: 0.1) ?? vh.bgSurfaceBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: tint ?? vh.brandBlue),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: _inter(
                      tint ?? vh.textPrimary,
                      10.5,
                      FontWeight.w700,
                    ),
                  ),
                  if (details != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(vh.textSecondary, 8.5, FontWeight.w400),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 17,
              color: vh.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Expanded(
      child: Semantics(
        button: true,
        child: Material(
          color: selected ? vh.bgSurfaceBlue : vh.bgSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: selected
                ? BorderSide(color: vh.brandBlue, width: 1.3)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 66,
              child: Column(
                children: [
                  const SizedBox(height: 11),
                  Icon(
                    icon,
                    size: 22,
                    color: selected ? vh.brandBlue : vh.textSecondary,
                  ),
                  const SizedBox(height: 5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: _inter(
                          selected ? vh.textPrimary : vh.textSecondary,
                          7.8,
                          selected ? FontWeight.w700 : FontWeight.w600,
                        ),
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

// ------------------------------------------------------------------- Header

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
      errorBuilder: (_, _, _) => const ColoredBox(color: _navy),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: vh.bgSurfaceBlue,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Icon(icon, size: 18, color: vh.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.unread,
    required this.onBack,
    required this.onAvatar,
  });

  final int unread;
  final VoidCallback onBack;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SizedBox(
        height: 42,
        child: Row(
          children: [
            _RoundButton(
              icon: CupertinoIcons.chevron_back,
              label: 'Back',
              size: 38,
              onTap: onBack,
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 34,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Image.asset(
                '$_images/logob.png',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox(),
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
                      'Vocalhive',
                      style: _inter(vh.brandBlue, 18.7, FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '...unmute the future',
                      style: _inter(vh.textSecondary, 7.9, FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Search',
              onPressed: () => context.push(Routes.search),
              constraints: const BoxConstraints.tightFor(width: 34, height: 40),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.search_rounded,
                size: 25,
                color: vh.textPrimary,
              ),
            ),
            Semantics(
              button: true,
              label: 'Notifications, $unread unread',
              excludeSemantics: true,
              onTap: () => context.push(Routes.notifications),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.push(Routes.notifications),
                child: SizedBox(
                  width: 38,
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.notifications,
                        size: 25,
                        color: vh.textPrimary,
                      ),
                      if (unread > 0)
                        Positioned(
                          top: 3,
                          right: 1,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 15),
                            height: 15,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: vh.liveRed,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              unread > 9 ? '9+' : '$unread',
                              textScaler: TextScaler.noScaling,
                              style: _inter(_white, 7.8, FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: 'Profile options',
              child: GestureDetector(
                onTap: onAvatar,
                child: Container(
                  width: 38,
                  height: 38,
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: _gold,
                    shape: BoxShape.circle,
                  ),
                  child: const ClipOval(child: _Photo(_avatar)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 196,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _Photo('$_images/profile-cover.jpg'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Music', style: _inter(_white, 23.7, FontWeight.w700)),
                Text(
                  'Connects Us',
                  style: _inter(_gold, 23.7, FontWeight.w700)
                      .copyWith(height: 1.1),
                ),
                const SizedBox(height: 7),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _gold,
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

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      image: true,
      label: '$_name, verified',
      child: SizedBox.square(
        dimension: 104,
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF7B231), Color(0xFFFF7A00)],
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: vh.bgBase,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(
                  dimension: 88,
                  child: ClipOval(child: _Photo(_avatar)),
                ),
              ),
            ),
            Positioned(
              left: 74,
              top: 72,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: vh.brandBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: vh.bgBase, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: _white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- Identity

class _Identity extends StatelessWidget {
  const _Identity({required this.onMore});
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 100),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 116),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 46),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          _name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _inter(vh.textPrimary, 20.9, FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(Icons.check_circle, size: 17, color: vh.brandBlue),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _handle,
                  style: _inter(vh.textSecondary, 10.9, FontWeight.w500),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _about,
                    style: _inter(vh.textPrimary, 11, FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 2),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(
                    _bio,
                    style: _inter(vh.brandBlue, 10, FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 11,
                      color: vh.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _location,
                      style: _inter(vh.textSecondary, 8.9, FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: 2,
            child: _RoundButton(
              icon: Icons.more_horiz,
              label: 'Profile options',
              size: 36,
              onTap: onMore,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.onFollowing});
  final VoidCallback onFollowing;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;

    Widget stat(IconData icon, String value, String label) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 26),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Icon(icon, size: 16, color: vh.textPrimary),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: _inter(vh.textPrimary, 14.7, FontWeight.w700),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        label,
                        style: _inter(vh.textSecondary, 9, FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

    Widget divider() => Container(width: 1, height: 24, color: vh.border);

    return SizedBox(
      height: 42,
      child: Row(
        children: [
          stat(Icons.grid_view_rounded, '$_posts', 'Posts'),
          divider(),
          stat(Icons.people, VhFormat.compact(_followers), 'Followers'),
          divider(),
          Expanded(
            child: InkWell(
              onTap: onFollowing,
              child: Row(
                children: [
                  stat(Icons.person_add, '$_followingCount', 'Following'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.following,
    required this.onFollow,
    required this.onMessage,
    required this.onShare,
    required this.onGift,
  });

  final bool following;
  final VoidCallback onFollow;
  final VoidCallback onMessage;
  final VoidCallback onShare;
  final VoidCallback onGift;

  @override
  Widget build(BuildContext context) {
    Widget half(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 10, right: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Icon(icon, size: 16, color: _white),
                    const SizedBox(width: 4),
                    Text(label, style: _inter(_white, 12, FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        );

    return Row(
      children: [
        Expanded(
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              height: 42,
              decoration: BoxDecoration(
                gradient: _blueGradient,
                borderRadius: BorderRadius.circular(21),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(21),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    half(
                      following ? Icons.people : Icons.person_add,
                      following ? 'Following' : 'Follow',
                      onFollow,
                    ),
                    Center(
                      child: Container(
                        width: 1,
                        height: 20,
                        color: _white.withValues(alpha: 0.6),
                      ),
                    ),
                    half(CupertinoIcons.chat_bubble_fill, 'Message', onMessage),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _RoundButton(
          icon: Icons.share,
          label: 'Share profile',
          size: 42,
          onTap: onShare,
        ),
        const SizedBox(width: 10),
        _RoundButton(
          icon: CupertinoIcons.gift_fill,
          label: 'Send a gift',
          size: 42,
          onTap: onGift,
        ),
      ],
    );
  }
}

/// Posts is this page; the other tabs open their own pages.
class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;

    Widget tab(String label, IconData icon, [String? route]) {
      final selected = route == null;
      final color = selected ? _white : vh.textPrimary;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              height: 34,
              decoration: BoxDecoration(
                color: selected ? null : vh.bgSurfaceBlue,
                gradient: selected ? _blueGradient : null,
                borderRadius: BorderRadius.circular(17),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: route == null ? null : () => context.push(route),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        Text(
                          label,
                          style: _inter(color, 11, FontWeight.w600),
                        ),
                        const SizedBox(width: 5),
                        Icon(icon, size: 15, color: color),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tab('Posts', Icons.grid_view_rounded),
        const SizedBox(width: 8),
        tab('Reels', CupertinoIcons.film_fill, Routes.reels),
        const SizedBox(width: 8),
        tab('Music', CupertinoIcons.music_note_2, Routes.music),
        const SizedBox(width: 8),
        tab('Media', Icons.photo_library, Routes.media),
      ],
    );
  }
}

// -------------------------------------------------------------------- Posts

/// Rounded, tappable tile with a photo or gradient behind its content.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.height,
    required this.label,
    required this.onTap,
    required this.children,
    this.photo,
  });

  final double height;
  final String label;
  final VoidCallback onTap;
  final List<Widget> children;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final file = photo;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF241A78), Color(0xFF3C33C6), Color(0xFF1641DC)],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [if (file != null) _Photo(file), ...children],
          ),
        ),
      ),
    );
  }
}

/// Small dark label on a tile.
class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.icon, this.height = 18});
  final String text;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: _navy.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: height * 0.6, color: _white),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            textScaler: TextScaler.noScaling,
            style: _inter(_white, height >= 20 ? 9 : 8.2, FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _VideoPost extends StatelessWidget {
  const _VideoPost({required this.onTap, required this.onMore});
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      height: 100,
      label: 'Video, Reset Naija to Greatness',
      photo: '$_images/profile-post-video.jpg',
      onTap: onTap,
      children: [
        const Positioned(
          left: 8,
          top: 8,
          child: _Pill(text: '245K', icon: Icons.play_arrow_rounded, height: 20),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: Semantics(
            button: true,
            label: 'Share this post',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onMore,
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(Icons.more_vert, size: 17, color: _white),
              ),
            ),
          ),
        ),
        const Positioned(
          right: 8,
          bottom: 6,
          child: _Pill(text: '03:45', height: 20),
        ),
      ],
    );
  }
}

class _LivePost extends StatelessWidget {
  const _LivePost({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      height: 108,
      label: 'Join the MIXHIVE live session',
      photo: '$_images/profile-post-live.jpg',
      onTap: onTap,
      children: [
        Positioned(
          left: 8,
          top: 8,
          child: Container(
            height: 18,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: context.vh.liveRed,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: _white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  'LIVE',
                  textScaler: TextScaler.noScaling,
                  style: _inter(_white, 8.2, FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        const Positioned(
          right: 8,
          top: 8,
          child: _Pill(text: '4.3K', icon: Icons.visibility),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: 31,
          bottom: 10,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MIXHIVE\nLive Session',
                  style: _inter(_white, 12.8, FontWeight.w700)
                      .copyWith(height: 1.17),
                ),
                const SizedBox(height: 1),
                Text(
                  'Good Music. Great Vibes.',
                  style: _inter(_white, 7.9, FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 82,
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: _gold,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Join Live',
                        textScaler: TextScaler.noScaling,
                        style: _inter(_navy, 9.1, FontWeight.w700),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.play_arrow_rounded,
                        size: 14,
                        color: _navy,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MusicPost extends StatelessWidget {
  const _MusicPost({required this.onTap});
  final VoidCallback onTap;

  static const _bars = <double>[
    8, 14, 18, 10, 16, 20, 12, 8, 16, 22, 14, //
    10, 18, 12, 20, 16, 10, 8, 14, 18, 12, 8,
  ];

  @override
  Widget build(BuildContext context) {
    return _Tile(
      height: 104,
      label: 'Song, Feel Alright by DJ King Zino',
      onTap: onTap,
      children: [
        Positioned(
          left: 10,
          right: 10,
          top: 12,
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.music_note_2,
                  size: 16,
                  color: _white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feel Alright',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(_white, 11, FontWeight.w700),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'DJ King Zino',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        _white.withValues(alpha: 0.85),
                        8.8,
                        FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: _white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 18,
                  color: context.vh.brandBlue,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 12,
          bottom: 10,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final height in _bars)
                Container(
                  width: 3,
                  height: height,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: _white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhotoPost extends StatelessWidget {
  const _PhotoPost({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      height: 82,
      label: 'Album with 6 photos',
      photo: '$_images/profile-post-photo.jpg',
      onTap: onTap,
      children: const [
        Positioned(
          left: 8,
          bottom: 8,
          child: _Pill(text: '6', icon: Icons.photo_library),
        ),
      ],
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({
    required this.text,
    required this.hashtags,
    required this.size,
    required this.hashtagSize,
  });

  final String text;
  final String hashtags;
  final double size;
  final double hashtagSize;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _inter(vh.textPrimary, size, FontWeight.w700)
                .copyWith(height: 1.3),
          ),
          const SizedBox(height: 2),
          Text(
            hashtags,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(vh.brandBlue, hashtagSize, FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

/// Like, comment, share and save under a post. The design shows posts that
/// are already liked and saved.
class _PostStats extends StatefulWidget {
  const _PostStats({
    required this.likes,
    required this.comments,
    required this.shares,
    required this.onComment,
    required this.onShare,
  });

  final int likes;
  final int comments;
  final int shares;
  final VoidCallback onComment;
  final VoidCallback onShare;

  @override
  State<_PostStats> createState() => _PostStatsState();
}

class _PostStatsState extends State<_PostStats> {
  bool _liked = true;
  bool _saved = true;

  Widget _item(
    IconData icon,
    Color color,
    String semantics,
    VoidCallback onTap, [
    int? count,
  ]) {
    return Semantics(
      button: true,
      label: semantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(icon, size: 13, color: color),
              if (count != null) ...[
                const SizedBox(width: 3),
                Text(
                  VhFormat.compact(count),
                  style:
                      _inter(context.vh.textPrimary, 8.8, FontWeight.w500),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  _item(
                    _liked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                    vh.liveRed,
                    _liked ? 'Unlike' : 'Like',
                    () => setState(() => _liked = !_liked),
                    _liked ? widget.likes : widget.likes - 1,
                  ),
                  const SizedBox(width: 16),
                  _item(
                    CupertinoIcons.chat_bubble_fill,
                    vh.textSecondary,
                    'Comments',
                    widget.onComment,
                    widget.comments,
                  ),
                  const SizedBox(width: 9),
                  _item(
                    CupertinoIcons.arrowshape_turn_up_right_fill,
                    vh.textSecondary,
                    'Share',
                    widget.onShare,
                    widget.shares,
                  ),
                ],
              ),
            ),
          ),
          _item(
            _saved ? Icons.bookmark : Icons.bookmark_border,
            vh.textPrimary,
            _saved ? 'Remove from saved' : 'Save',
            () => setState(() => _saved = !_saved),
          ),
        ],
      ),
    );
  }
}