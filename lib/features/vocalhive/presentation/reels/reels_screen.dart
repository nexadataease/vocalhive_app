// 10 · Reels — Figma frame 17:242 (390 x 844).
// Full-screen vertical reels with Following / For You, action rail, creator
// info and the dark bottom bar.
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
import 'reel_gift_screen.dart';

final reelLikesProvider = NotifierProvider<ReelIdSet, Set<String>>(ReelIdSet.new);
final reelSavesProvider = NotifierProvider<ReelIdSet, Set<String>>(ReelIdSet.new);

/// Names of the creators followed from Reels.
final reelFollowsProvider = NotifierProvider<ReelIdSet, Set<String>>(ReelIdSet.new);

/// A set of ids that can be switched on and off. Local session state only.
class ReelIdSet extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.remove(id)) next.add(id);
    state = next;
  }
}

const _white = Colors.white;
const _bar = Color(0xFF081129);
const _tagBlue = Color(0xFF8FC2FF);
const _checkBlue = Color(0xFF4DA3FF);
const _underline = Color(0xFFF5A624);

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

void _notify(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// G22 · The creator's page with the gift wall.
void _openCreator(BuildContext context, String name) => context.push(
      '${Routes.creatorGifts}?name=${Uri.encodeQueryComponent(name)}',
    );

/// Opens the gifts over the reel, then shows the one that was sent (G23).
Future<void> _sendGift(BuildContext context, Reel reel) async {
  final creator = GiftPerson(reel.author, photo: reel.avatarAsset);
  var again = true;
  while (again) {
    final sent = await showGiftSheet(context, to: creator, live: true);
    if (sent == null || !context.mounted) return;
    again = await showReelGift(context, reel: reel, sent: sent);
    if (!context.mounted) return;
  }
}

class ReelsScreen extends ConsumerStatefulWidget {
  const ReelsScreen({super.key});

  @override
  ConsumerState<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends ConsumerState<ReelsScreen> {
  bool _following = false;

  /// Creators shown under Following. Fixed when the tab opens, so a reel does
  /// not vanish the moment someone taps "Following" to unfollow.
  Set<String> _creators = const {};

  void _setTab({required bool following}) {
    setState(() {
      _following = following;
      _creators = {...ref.read(reelFollowsProvider)};
    });
  }

  void _openTab(int index) {
    const tabs = [Routes.home, Routes.discover, Routes.contests, Routes.more];
    context.go(tabs[index]);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(reelsProvider);
    final reels = _following
        ? all.where((r) => _creators.contains(r.author)).toList()
        : all;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bar,
        bottomNavigationBar: VhBottomNav(
          dark: true,
          currentIndex: 0,
          onTap: _openTab,
          onCreate: () => showCreateSheet(context),
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (reels.isEmpty)
              const _NoReels()
            else
              PageView.builder(
                // A new key starts each tab from its first reel.
                key: ValueKey(_following),
                scrollDirection: Axis.vertical,
                itemCount: reels.length,
                itemBuilder: (_, i) => _ReelPage(reel: reels[i]),
              ),
            Align(
              alignment: Alignment.topCenter,
              child: SafeArea(
                bottom: false,
                child: _Header(following: _following, onTab: _setTab),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.following, required this.onTab});
  final bool following;
  final void Function({required bool following}) onTab;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Text('Reels', style: _inter(_white, 18, FontWeight.w700)),
                    const SizedBox(width: 4),
                    _HeaderTab(
                      label: 'Following',
                      active: following,
                      onTap: () => onTab(following: true),
                    ),
                    _HeaderTab(
                      label: 'For You',
                      active: !following,
                      onTap: () => onTab(following: false),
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
              icon: Icons.photo_camera,
              label: 'Create a post',
              onTap: () => context.push(Routes.createPost),
            ),
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: 'Home',
              child: GestureDetector(
                onTap: () => context.go(Routes.home),
                child: Container(
                  width: 30,
                  height: 30,
                  
                  child: Image.asset(
                    'assets/images/logow.png',
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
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

class _HeaderTab extends StatelessWidget {
  const _HeaderTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Equal space above and below keeps both tabs level.
                const SizedBox(height: 6),
                Text(
                  label,
                  style: active
                      ? _inter(_white, 12, FontWeight.w700)
                      : _inter(
                          _white.withValues(alpha: 0.75),
                          12,
                          FontWeight.w500,
                        ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 36,
                  height: 3,
                  decoration: BoxDecoration(
                    color: active ? _underline : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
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

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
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
        child: SizedBox(
          width: 32,
          height: 40,
          child: Icon(icon, size: 24, color: _white),
        ),
      ),
    );
  }
}

class _NoReels extends StatelessWidget {
  const _NoReels();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Follow creators in For You\nto see their reels here.',
          textAlign: TextAlign.center,
          style: _inter(_white, 14, FontWeight.w600),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------- Reel

class _ReelPage extends StatelessWidget {
  const _ReelPage({required this.reel});
  final Reel reel;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          reel.imageAsset ?? HomeSeed.welcomeSinger,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Image.asset(
            HomeSeed.welcomeSinger,
            fit: BoxFit.cover,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0),
                Colors.black.withValues(alpha: 0),
                Colors.black.withValues(alpha: 0.8),
              ],
              stops: const [0, 0.27, 0.52, 1],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 64,
          bottom: 17,
          child: _CreatorInfo(reel: reel),
        ),
        Positioned(right: 4, bottom: 52, child: _ActionRail(reel: reel)),
      ],
    );
  }
}

class _CreatorInfo extends ConsumerWidget {
  const _CreatorInfo({required this.reel});
  final Reel reel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final followed = ref.watch(reelFollowsProvider).contains(reel.author);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: GestureDetector(
                onTap: () => _openCreator(context, reel.author),
                child: Text(
                  '@${reel.author.replaceAll(' ', '')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _inter(_white, 15, FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 7),
            const Icon(Icons.check_circle, size: 15, color: _checkBlue),
            const SizedBox(width: 7),
            Semantics(
              button: true,
              child: GestureDetector(
                onTap: () =>
                    ref.read(reelFollowsProvider.notifier).toggle(reel.author),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 60, minHeight: 26),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: _white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: _white),
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      followed ? 'Following' : 'Follow',
                      style: _inter(_white, 10, FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          reel.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _inter(_white, 11.5, FontWeight.w500),
        ),
        if (reel.hashtags.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            reel.hashtags.join('  '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _inter(_tagBlue, 10.5, FontWeight.w600),
          ),
        ],
        const SizedBox(height: 7),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push(Routes.music),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF12343F), Color(0xFF5A2320)],
                    begin: Alignment.bottomRight,
                    end: Alignment.topLeft,
                  ),
                  border: Border.all(color: _white, width: 1.5),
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
                      reel.music,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(_white, 10.5, FontWeight.w700),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Original audio · Tap to open',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        _white.withValues(alpha: 0.65),
                        8.5,
                        FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionRail extends ConsumerWidget {
  const _ActionRail({required this.reel});
  final Reel reel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final liked = ref.watch(reelLikesProvider).contains(reel.id);
    final saved = ref.watch(reelSavesProvider).contains(reel.id);
    final followed = ref.watch(reelFollowsProvider).contains(reel.author);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 46,
          height: 46,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: () => _openCreator(context, reel.author),
                child: Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: _white,
                    shape: BoxShape.circle,
                  ),
                  child: VhAvatar(
                    image: reel.avatarAsset,
                    initials: reel.author,
                    size: 40,
                    semanticLabel: '${reel.author}, open profile',
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Semantics(
                  button: true,
                  label: followed ? 'Unfollow' : 'Follow',
                  child: GestureDetector(
                    onTap: () => ref
                        .read(reelFollowsProvider.notifier)
                        .toggle(reel.author),
                    child: Container(
                      width: 17,
                      height: 17,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1558E8),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        followed ? Icons.check_rounded : Icons.add_rounded,
                        size: 12,
                        color: _white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        _RailButton(
          icon: Icons.favorite,
          color: liked ? vh.liveRed : _white,
          label: VhFormat.compact(reel.likes + (liked ? 1 : 0)),
          hint: liked ? 'Unlike' : 'Like',
          onTap: () => ref.read(reelLikesProvider.notifier).toggle(reel.id),
        ),
        _RailButton(
          icon: CupertinoIcons.chat_bubble_fill,
          label: VhFormat.compact(reel.comments),
          hint: 'Comments',
          onTap: () => _notify(context, 'Comments are coming soon.'),
        ),
        _RailButton(
          icon: CupertinoIcons.paperplane_fill,
          label: 'Share',
          hint: 'Share',
          onTap: () => _notify(context, 'Sharing is coming soon.'),
        ),
        _RailButton(
          icon: Icons.bookmark,
          color: saved ? _underline : _white,
          label: saved ? 'Saved' : 'Save',
          hint: saved ? 'Remove from saved' : 'Save',
          onTap: () => ref.read(reelSavesProvider.notifier).toggle(reel.id),
        ),
        ReelGiftButton(onTap: () => _sendGift(context, reel)),
        Semantics(
          button: true,
          label: 'More options',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _showMore(context),
            child: const SizedBox(
              width: 50,
              height: 40,
              child: Icon(Icons.more_horiz, size: 26, color: _white),
            ),
          ),
        ),
      ],
    );
  }

  void _showMore(BuildContext context) {
    final vh = context.vh;
    showVhSheet<void>(
      context: context,
      builder: (sheet) => VhSheet(
        title: 'Reel options',
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.card_giftcard, color: vh.brandOrange),
                title: const Text('Send a gift'),
                onTap: () {
                  Navigator.of(sheet).pop();
                  _sendGift(context, reel);
                },
              ),
              ListTile(
                leading: Icon(Icons.flag_outlined, color: vh.textSecondary),
                title: const Text('Report'),
                onTap: () {
                  Navigator.of(sheet).pop();
                  _notify(context, 'Reporting is coming soon.');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.color = _white,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$hint, $label',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 50,
          height: 50,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Icon(icon, size: 26, color: color),
                const SizedBox(height: 1),
                Text(label, style: _inter(_white, 9.6, FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}