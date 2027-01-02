// 07 · View Story — Figma frame 6:95 (390 x 844).
// Tap right: next. Tap left: previous. Hold: pause.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_media.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../gifting/domain/gift.dart';
import '../../../gifting/presentation/gallery/gift_screens.dart';
import '../../../gifting/presentation/gallery/gift_sheets.dart';
import '../../data/home_seed.dart';
import '../../domain/models.dart';
import '../providers/feed_controller.dart';

const _white = Colors.white;
const _liked = Color(0xFFFF4D67);

/// How long each story stays on screen.
const _storyTime = Duration(seconds: 6);

/// false: dark areas with hard edges, as in the Figma design.
/// true: the same dark areas fade out smoothly.
const _softShade = false;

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

// DEMO DATA — replace when the stories endpoint is available.
class _Details {
  const _Details({
    this.name,
    this.photo,
    this.time = 'Just now',
    this.verified = false,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.track,
    this.artist,
  });

  /// Shown instead of the label from the story row.
  final String? name;
  final String? photo;
  final String time;
  final bool verified;
  final int likes;
  final int comments;
  final int shares;
  final String? track;
  final String? artist;
}

const _details = <String, _Details>{
  'live': _Details(
    name: 'DJ King Zino',
    photo: 'assets/images/story-dj.jpg',
    time: '2 hours ago',
    verified: true,
    likes: 3200,
    comments: 542,
    shares: 280,
    track: 'Neon Nights',
    artist: 'DJ King Zino',
  ),
  'mine': _Details(photo: HomeSeed.userAvatar),
  'vibes': _Details(
    photo: HomeSeed.welcomeSinger,
    time: '4 hours ago',
    likes: 1800,
    comments: 96,
    shares: 41,
  ),
  'music-life': _Details(
    photo: HomeSeed.musicLifeAvatar,
    time: '6 hours ago',
    likes: 940,
    comments: 58,
    shares: 22,
  ),
};

class ViewStoryScreen extends ConsumerStatefulWidget {
  const ViewStoryScreen({super.key});

  @override
  ConsumerState<ViewStoryScreen> createState() => _ViewStoryScreenState();
}

class _ViewStoryScreenState extends ConsumerState<ViewStoryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  final _reply = TextEditingController();
  final _replyFocus = FocusNode();
  final Set<String> _likedIds = {};

  int _index = 0;
  bool _started = false;
  bool _closing = false;

  List<StoryItem> get _stories =>
      ref.read(storiesProvider).where((s) => !s.isAdd).toList();

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: _storyTime)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _next();
      });
    _replyFocus.addListener(_onFocusChange);
  }

  /// Opens on the story that was tapped in the story row.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final id = GoRouterState.of(context).extra;
    final start = _stories.indexWhere((s) => s.id == id);
    if (start > 0) _index = start;
    if (_stories.isNotEmpty) _progress.forward();
  }

  @override
  void dispose() {
    _replyFocus.removeListener(_onFocusChange);
    _progress.dispose();
    _reply.dispose();
    _replyFocus.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- Playback

  void _pause() => _progress.stop();

  void _play() {
    if (mounted && !_closing && !_replyFocus.hasFocus) _progress.forward();
  }

  void _onFocusChange() => _replyFocus.hasFocus ? _pause() : _play();

  void _show(int index) {
    _reply.clear();
    setState(() => _index = index);
    _progress.forward(from: 0);
  }

  void _next() {
    if (_index < _stories.length - 1) {
      _show(_index + 1);
    } else {
      _close();
    }
  }

  void _previous() => _show(_index > 0 ? _index - 1 : 0);

  void _close() {
    if (!mounted || _closing) return;
    _closing = true;
    _pause();
    context.canPop() ? context.pop() : context.go(Routes.home);
  }

  void _onTapUp(TapUpDetails details) {
    if (_replyFocus.hasFocus) {
      _replyFocus.unfocus();
      return;
    }
    final third = MediaQuery.sizeOf(context).width / 3;
    details.globalPosition.dx < third ? _previous() : _next();
  }

  // ----------------------------------------------------------------- Actions

  /// Opens another page and carries on with the story afterwards.
  Future<void> _open(String location) async {
    _pause();
    await context.push(location);
    _play();
  }

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _toggleLike(StoryItem story) => setState(() {
        if (!_likedIds.add(story.id)) _likedIds.remove(story.id);
      });

  Future<void> _share(String name) async {
    await Clipboard.setData(
      ClipboardData(text: "See $name's story on Vocalhive"),
    );
    if (mounted) _notify('Story details copied. Paste them to share.');
  }

  void _sendReply(String name) {
    if (_reply.text.trim().isEmpty) return;
    _reply.clear();
    _replyFocus.unfocus();
    _notify('Reply sent to $name.');
  }

  /// G24 over the story, then G13 once the gift is sent.
  Future<void> _sendGift(String name, String photo) async {
    final sent = await sendStoryGift(
      context,
      ref,
      // Photos picked on this phone are not app pictures, so they are left out.
      to: GiftPerson(
        name,
        photo: photo.startsWith('assets/') ? photo : null,
      ),
    );
    if (!mounted) return;
    if (sent != null) await showGiftSent(context, sent);
    _play();
  }

  Future<void> _openMore(StoryItem story, String name, String photo) async {
    _pause();
    final vh = context.vh;
    final choice = await showVhSheet<String>(
      context: context,
      builder: (sheet) => VhSheet(
        title: 'Story options',
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (story.id != 'mine')
                ListTile(
                  leading: Icon(Icons.card_giftcard, color: vh.brandOrange),
                  title: const Text('Send a gift'),
                  onTap: () => Navigator.of(sheet).pop('gift'),
                ),
              ListTile(
                leading: Icon(Icons.copy, color: vh.textSecondary),
                title: const Text('Copy story details'),
                onTap: () => Navigator.of(sheet).pop('copy'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'gift':
        await _sendGift(name, photo);
      case 'copy':
        await _share(name);
        _play();
      default:
        _play();
    }
  }

  // ------------------------------------------------------------------ Layout

  @override
  Widget build(BuildContext context) {
    final stories =
        ref.watch(storiesProvider).where((s) => !s.isAdd).toList();
    if (stories.isEmpty) {
      return const Scaffold(body: Center(child: Text('No stories yet')));
    }
    final index = _index.clamp(0, stories.length - 1);
    final story = stories[index];
    final details = _details[story.id] ?? const _Details();
    final name = details.name ?? story.name;
    final photo = story.photo ?? details.photo ?? HomeSeed.userAvatar;
    final caption = ref.read(storiesProvider.notifier).captionFor(story.id);

    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final typing = keyboard > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Scaffold(
          backgroundColor: Colors.black,
          // The photo stays still; only the reply bar moves with the keyboard.
          resizeToAvoidBottomInset: false,
          body: Stack(
            fit: StackFit.expand,
            children: [
              VhMediaImage(photo),
              const _Shade(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: _onTapUp,
                onLongPressStart: (_) => _pause(),
                onLongPressEnd: (_) => _play(),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: media.padding.top + 8,
                  bottom: typing ? keyboard + 8 : media.padding.bottom + 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProgressBars(
                      count: stories.length,
                      index: index,
                      progress: _progress,
                    ),
                    const SizedBox(height: 8),
                    _StoryHeader(
                      name: name,
                      photo: details.name == null
                          ? story.avatarAsset ?? photo
                          : photo,
                      time: details.time,
                      verified: details.verified,
                      onProfile: () => _open(Routes.profile),
                      onMore: () => _openMore(story, name, photo),
                      onClose: _close,
                    ),
                    Expanded(
                      child: typing
                          ? const SizedBox()
                          : LayoutBuilder(
                              builder: (context, box) => _middle(
                                story,
                                details,
                                name,
                                photo,
                                caption,
                                box.maxHeight,
                              ),
                            ),
                    ),
                    _ReplyBar(
                      name: name,
                      controller: _reply,
                      focusNode: _replyFocus,
                      onSend: () => _sendReply(name),
                    ),
                    if (!typing) ...[
                      const SizedBox(height: 6),
                      IgnorePointer(
                        child: Text(
                          'Tap right · next   Tap left · previous   Hold · pause',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _inter(
                            _white.withValues(alpha: 0.65),
                            9.8,
                            FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Actions on the right, caption and track on the left. They sit where the
  /// design has them and move down on shorter screens.
  Widget _middle(
    StoryItem story,
    _Details details,
    String name,
    String photo,
    String caption,
    double height,
  ) {
    final track = details.track;
    final isLiked = _likedIds.contains(story.id);
    final trackBottom = height >= 440 ? 106.0 : 12.0;
    final actionsBottom = (height - 300).clamp(8.0, 202.0);

    return Stack(
      children: [
        if (caption.isNotEmpty)
          Positioned(
            left: 0,
            right: 60,
            bottom: trackBottom + (track == null ? 0 : 58),
            child: IgnorePointer(
              child: Text(
                caption,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: _inter(_white, 16, FontWeight.w600).copyWith(
                  height: 1.3,
                  shadows: const [
                    Shadow(color: Color(0x99000000), blurRadius: 6),
                  ],
                ),
              ),
            ),
          ),
        if (track != null && height >= 80)
          Positioned(
            left: 0,
            bottom: trackBottom,
            child: _TrackCard(
              track: track,
              artist: details.artist ?? name,
              art: photo,
              onTap: () => _open(Routes.music),
            ),
          ),
        if (height >= 310)
          Positioned(
            right: 0,
            bottom: actionsBottom,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RailAction(
                  icon: isLiked
                      ? CupertinoIcons.heart_fill
                      : CupertinoIcons.heart,
                  color: isLiked ? _liked : _white,
                  label: isLiked ? 'Unlike story' : 'Like story',
                  count: details.likes + (isLiked ? 1 : 0),
                  onTap: () => _toggleLike(story),
                ),
                _RailAction(
                  icon: CupertinoIcons.chat_bubble,
                  label: 'Messages',
                  count: details.comments,
                  onTap: () => _open(Routes.messages),
                ),
                _RailAction(
                  icon: CupertinoIcons.arrowshape_turn_up_right,
                  label: 'Share story',
                  count: details.shares,
                  onTap: () => _share(name),
                ),
                _CircleButton(
                  icon: Icons.more_horiz,
                  label: 'More options',
                  size: 44,
                  iconSize: 22,
                  onTap: () => _openMore(story, name, photo),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The dark areas behind the header and the reply bar.
class _Shade extends StatelessWidget {
  const _Shade();

  @override
  Widget build(BuildContext context) {
    // Edges at 170 and 560 on the 844-high design.
    const top = 170 / 844;
    const bottom = 560 / 844;
    final topShade = Colors.black.withValues(alpha: 0.45);
    final bottomShade = Colors.black.withValues(alpha: 0.55);
    const clear = Color(0x00000000);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _softShade
              ? [topShade, clear, clear, bottomShade]
              : [topShade, topShade, clear, clear, bottomShade, bottomShade],
          stops: _softShade
              ? const [0, 0.3, 0.55, 1]
              : const [0, top, top, bottom, bottom, 1],
        ),
      ),
    );
  }
}

class _ProgressBars extends StatelessWidget {
  const _ProgressBars({
    required this.count,
    required this.index,
    required this.progress,
  });

  final int count;
  final int index;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Story ${index + 1} of $count',
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) => Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    value: i < index
                        ? 1
                        : i == index
                            ? progress.value
                            : 0,
                    color: _white,
                    backgroundColor: _white.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Round see-through button.
class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.iconSize,
    required this.onTap,
    this.color = _white,
  });

  final IconData icon;
  final String label;
  final double size;
  final double iconSize;
  final VoidCallback onTap;
  final Color color;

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
          decoration: BoxDecoration(
            color: _white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: iconSize, color: color),
        ),
      ),
    );
  }
}

class _StoryHeader extends StatelessWidget {
  const _StoryHeader({
    required this.name,
    required this.photo,
    required this.time,
    required this.verified,
    required this.onProfile,
    required this.onMore,
    required this.onClose,
  });

  final String name;
  final String photo;
  final String time;
  final bool verified;
  final VoidCallback onProfile;
  final VoidCallback onMore;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onProfile,
              child: Row(
                children: [
                  ClipOval(child: VhMediaImage(photo, width: 36, height: 36)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _inter(_white, 14, FontWeight.w700),
                              ),
                            ),
                            if (verified) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Color(0xFF2F8BFF),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          time,
                          style: _inter(
                            _white.withValues(alpha: 0.75),
                            11,
                            FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _CircleButton(
            icon: Icons.more_horiz,
            label: 'More options',
            size: 32,
            iconSize: 18,
            onTap: onMore,
          ),
          const SizedBox(width: 8),
          _CircleButton(
            icon: Icons.close_rounded,
            label: 'Close story',
            size: 32,
            iconSize: 18,
            onTap: onClose,
          ),
        ],
      ),
    );
  }
}

class _RailAction extends StatelessWidget {
  const _RailAction({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
    this.color = _white,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CircleButton(
            icon: icon,
            label: label,
            size: 44,
            iconSize: 22,
            color: color,
            onTap: onTap,
          ),
          const SizedBox(height: 2),
          Text(
            VhFormat.compact(count),
            style: _inter(_white, 11, FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.artist,
    required this.art,
    required this.onTap,
  });

  final String track;
  final String artist;
  final String art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 230,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: VhMediaImage(art, width: 28, height: 28),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        _white.withValues(alpha: 0.85),
                        11.9,
                        FontWeight.w600,
                      ),
                    ),
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _inter(
                        _white.withValues(alpha: 0.6),
                        9.9,
                        FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                CupertinoIcons.music_note_2,
                size: 16,
                color: _white.withValues(alpha: 0.85),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReplyBar extends StatelessWidget {
  const _ReplyBar({
    required this.name,
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  final String name;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.only(left: 16, right: 6),
      decoration: BoxDecoration(
        color: _white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(23),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              cursorColor: _white,
              textInputAction: TextInputAction.send,
              onEditingComplete: onSend,
              style: _inter(_white, 12.7, FontWeight.w400),
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: 'Reply to $name...',
                hintMaxLines: 1,
                hintStyle: _inter(
                  _white.withValues(alpha: 0.7),
                  12.7,
                  FontWeight.w400,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Dim until there is something to send.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final ready = value.text.trim().isNotEmpty;
              return Semantics(
                button: true,
                enabled: ready,
                label: 'Send reply',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: ready ? onSend : null,
                  child: Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.vh.brandBlue
                          .withValues(alpha: ready ? 1 : 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.send_rounded,
                      size: 17,
                      color: _white.withValues(alpha: ready ? 1 : 0.6),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}