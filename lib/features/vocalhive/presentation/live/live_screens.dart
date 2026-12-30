// 11 · Live — Figma frame 17:346 (Vocalhive page) and live viewer.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../data/home_seed.dart';
import '../../domain/models.dart';
import '../providers/feed_controller.dart';

class LiveScreen extends ConsumerWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streams = ref.watch(liveStreamsProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'Live', subtitle: 'Live DJ shows and rooms'),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: streams.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _LiveCard(stream: streams[i]),
      ),
    );
  }
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.stream});
  final LiveStream stream;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return VhCard(
      padding: const EdgeInsets.all(10),
      radius: 18,
      onTap: () => context.push('/live/${stream.id}'),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 108,
              height: 76,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    stream.imageAsset ?? HomeSeed.djHero,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(color: vh.bgSurfaceBlue),
                  ),
                  const Positioned(left: 6, top: 6, child: VhBadge(live: true, compact: true)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stream.title, style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    VhAvatar(image: stream.avatarAsset, initials: stream.host, size: 20),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        stream.host,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VhTypography.caption(vh.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 14, color: vh.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${VhFormat.compact(stream.viewers)} watching',
                      style: VhTypography.caption(vh.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.play_circle_fill, color: vh.brandBlue, size: 32),
        ],
      ),
    );
  }
}

class LiveViewerScreen extends ConsumerStatefulWidget {
  const LiveViewerScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends ConsumerState<LiveViewerScreen> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final streams = ref.watch(liveStreamsProvider);
    final stream = streams.firstWhere(
      (s) => s.id == widget.id,
      orElse: () => streams.first,
    );
    return Scaffold(
      backgroundColor: vh.brandNavyDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            stream.imageAsset ?? HomeSeed.djHero,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(colors: vh.groupNavy)),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [vh.brandNavyDeep.withValues(alpha: 0.35), vh.brandNavyDeep.withValues(alpha: 0.9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      VhAvatar(image: stream.avatarAsset, initials: stream.host, size: 38, ring: true),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(stream.host, style: VhTypography.bodyStrong(vh.white)),
                            Text(stream.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VhTypography.caption(vh.white.withValues(alpha: 0.85))),
                          ],
                        ),
                      ),
                      const VhBadge(live: true),
                      const SizedBox(width: 6),
                      VhIconButton(
                        icon: Icons.close,
                        filled: false,
                        color: vh.white,
                        semanticLabel: 'Close live stream',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: vh.brandNavyDeep.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.visibility_outlined, size: 14, color: vh.white),
                            const SizedBox(width: 4),
                            Text(
                              '${VhFormat.compact(stream.viewers)} watching',
                              style: VhTypography.caption(vh.white),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: vh.brandOrange,
                          foregroundColor: vh.white,
                        ),
                        onPressed: () => context.push('/gifts/send/g1'),
                        icon: const Icon(Icons.card_giftcard, size: 18),
                        label: const Text('Send Gift'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _message,
                          style: VhTypography.body(vh.white),
                          decoration: InputDecoration(
                            hintText: 'Say something to the room...',
                            hintStyle: VhTypography.body(vh.white.withValues(alpha: 0.7)),
                            fillColor: vh.white.withValues(alpha: 0.16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (v) {
                            _message.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Message sent to the live room.')),
                            );
                          },
                        ),
                      ),
                    ],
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
