// 10 · Reels — Figma frame 17:242 (Vocalhive page).
// Vertical full-screen lower/lower list, right rail (like, comment, share, gift, more).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../data/home_seed.dart';
import '../providers/feed_controller.dart';

final reelLikesProvider = NotifierProvider<ReelLikes, Set<String>>(ReelLikes.new);
final reelSavesProvider = NotifierProvider<ReelSaves, Set<String>>(ReelSaves.new);

class ReelLikes extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.remove(id)) next.add(id);
    state = next;
  }
}

class ReelSaves extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.remove(id)) next.add(id);
    state = next;
  }
}

class ReelsScreen extends ConsumerStatefulWidget {
  const ReelsScreen({super.key});

  @override
  ConsumerState<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends ConsumerState<ReelsScreen> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final reels = ref.watch(reelsProvider);
    final likes = ref.watch(reelLikesProvider);
    return Scaffold(
      backgroundColor: vh.brandNavyDeep,
      body: Stack(
        children: [
          PageView.builder(
            controller: _page,
            scrollDirection: Axis.vertical,
            itemCount: reels.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final r = reels[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    r.imageAsset ?? HomeSeed.djHero,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => DecoratedBox(
                      decoration: BoxDecoration(gradient: LinearGradient(colors: vh.groupNavy)),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [vh.brandNavyDeep.withValues(alpha: 0.1), vh.brandNavyDeep.withValues(alpha: 0.85)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Text('Reels', style: VhTypography.title(vh.white)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close reels',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close, color: vh.white),
                  ),
                ],
              ),
            ),
          ),
          if (reels.isNotEmpty)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                VhAvatar(image: reels[_index].avatarAsset, initials: reels[_index].author, size: 36),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    reels[_index].author,
                                    style: VhTypography.bodyStrong(vh.white),
                                  ),
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: vh.white,
                                    side: BorderSide(color: vh.white.withValues(alpha: 0.7)),
                                    minimumSize: const Size(44, 32),
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                  ),
                                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Following ${reels[_index].author}.')),
                                  ),
                                  child: const Text('Follow'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(reels[_index].title, style: VhTypography.title(vh.white)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.music_note, size: 14, color: vh.white.withValues(alpha: 0.85)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    reels[_index].music,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: VhTypography.caption(vh.white.withValues(alpha: 0.85)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _RailButton(
                            icon: likes.contains(reels[_index].id) ? Icons.favorite : Icons.favorite_border,
                            color: likes.contains(reels[_index].id) ? vh.liveRed : vh.white,
                            label: VhFormat.compact(reels[_index].likes + (likes.contains(reels[_index].id) ? 1 : 0)),
                            onTap: () => ref.read(reelLikesProvider.notifier).toggle(reels[_index].id),
                          ),
                          _RailButton(
                            icon: Icons.chat_bubble_outline,
                            label: '${reels[_index].comments}',
                            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${reels[_index].comments} comments.')),
                            ),
                          ),
                          _RailButton(
                            icon: Icons.share_outlined,
                            label: '${reels[_index].shares}',
                            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Reel link copied.')),
                            ),
                          ),
                          _RailButton(
                            icon: Icons.card_giftcard,
                            label: 'Gift',
                            color: vh.brandGold,
                            onTap: () => context.push('/gifts/send/g1'),
                          ),
                          _RailButton(
                            icon: Icons.bookmark_border,
                            label: 'Save',
                            onTap: () {
                              ref.read(reelSavesProvider.notifier).toggle(reels[_index].id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Reel saved.')),
                              );
                            },
                          ),
                          _RailButton(
                            icon: Icons.more_horiz,
                            label: 'More',
                            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Report or hide this reel from the "..." menu.')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final fg = color ?? vh.white;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 24),
              const SizedBox(height: 2),
              Text(label, style: VhTypography.caption(fg).copyWith(fontSize: 10.5)),
            ],
          ),
        ),
      ),
    );
  }
}
