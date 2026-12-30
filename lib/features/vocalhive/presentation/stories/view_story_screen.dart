// 07 · View Story — Figma frame 6:95 (caption 6:165).
// Full-screen story viewer: segmented progress, header, like/reply/share, Send Gift.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../data/home_seed.dart';
import '../../domain/models.dart';
import '../providers/feed_controller.dart';

class ViewStoryScreen extends ConsumerStatefulWidget {
  const ViewStoryScreen({super.key});

  @override
  ConsumerState<ViewStoryScreen> createState() => _ViewStoryScreenState();
}

class _ViewStoryScreenState extends ConsumerState<ViewStoryScreen> {
  int _index = 0;
  bool _liked = false;

  void _next() {
    final stories = ref.read(storiesProvider).where((s) => !s.isAdd).toList();
    setState(() {
      _liked = false;
      if (_index < stories.length - 1) {
        _index++;
      } else {
        Navigator.of(context).maybePop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final stories = ref.watch(storiesProvider).where((s) => !s.isAdd).toList();
    if (stories.isEmpty) {
      return const Scaffold(body: Center(child: Text('No stories yet')));
    }
    final story = stories[_index.clamp(0, stories.length - 1)];
    final caption = ref.read(storiesProvider.notifier).captionFor(story.id);
    final asset = story.avatarAsset == HomeSeed.djAvatar
        ? HomeSeed.djHero
        : story.avatarAsset == HomeSeed.adaAvatar
            ? HomeSeed.welcomeSinger
            : HomeSeed.userAvatar;

    return Scaffold(
      backgroundColor: vh.brandNavyDeep,
      body: GestureDetector(
        onTap: _next,
        onLongPress: () => setState(() {}),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              asset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(colors: vh.groupNavy)),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: vh.scrim,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.4, 1],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        for (var i = 0; i < stories.length; i++)
                          Expanded(
                            child: Container(
                              height: 3,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: i <= _index ? vh.white : vh.white.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      children: [
                        VhAvatar(image: story.avatarAsset, initials: story.name, size: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(story.name, style: VhTypography.bodyStrong(vh.white)),
                              Text('just now', style: VhTypography.caption(vh.white.withValues(alpha: 0.8))),
                            ],
                          ),
                        ),
                        VhIconButton(
                          icon: Icons.close,
                          filled: false,
                          color: vh.white,
                          semanticLabel: 'Close story',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (caption.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        caption,
                        textAlign: TextAlign.center,
                        style: VhTypography.title(vh.white),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            style: VhTypography.body(vh.white),
                            decoration: InputDecoration(
                              hintText: 'Reply to ${story.name}...',
                              hintStyle: VhTypography.body(vh.white.withValues(alpha: 0.7)),
                              fillColor: vh.white.withValues(alpha: 0.16),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            textInputAction: TextInputAction.send,
                            onSubmitted: (v) => ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Reply sent to ${story.name}.')),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        VhIconButton(
                          icon: _liked ? Icons.favorite : Icons.favorite_border,
                          filled: false,
                          color: _liked ? vh.liveRed : vh.white,
                          semanticLabel: 'Like story',
                          onPressed: () => setState(() => _liked = !_liked),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: vh.white,
                              side: BorderSide(color: vh.white.withValues(alpha: 0.5)),
                            ),
                            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Story link copied.')),
                            ),
                            icon: const Icon(Icons.share_outlined, size: 18),
                            label: const Text('Share'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: vh.brandOrange,
                              foregroundColor: vh.white,
                            ),
                            onPressed: () => context.push('/gifts/send/${_giftIdFor(story)}'),
                            icon: const Icon(Icons.card_giftcard, size: 18),
                            label: const Text('Send Gift'),
                          ),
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
    );
  }

  String _giftIdFor(StoryItem story) => story.id == 'vibes' ? 'g2' : 'g1';
}
