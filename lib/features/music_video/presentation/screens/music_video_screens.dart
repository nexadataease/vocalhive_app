// Music Video Generator screens — frames M01-M24 (Figma page Vocalhive 2:2).
// Landing/workspace (M01-M09), cost/balance + confirmation (M10-M11), insufficient balance
// (M12), processing (M13), completed/playback/details/download/save/share (M14-M19),
// failed/retry (M20-M21), my videos/library/history/empty/loading/error (M22-M24).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/vh_buttons.dart';
import '../../../../core/widgets/vh_inputs.dart';
import '../../../../core/widgets/vh_misc.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../../core/widgets/vh_surfaces.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../../wallet/domain/wallet_models.dart';
import '../../data/music_video_seed.dart';
import '../providers/music_video_controller.dart';

class MusicVideoScreen extends ConsumerWidget {
  const MusicVideoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(musicVideoControllerProvider);
    final controller = ref.read(musicVideoControllerProvider.notifier);
    final wallet = ref.watch(walletControllerProvider);

    return Scaffold(
      appBar: VhTopBar(
        title: 'Music Video Generator',
        subtitle: 'M01-M24',
        onBack: () {
          if (state.step == VideoStep.workspace) {
            Navigator.of(context).maybePop();
          } else if (state.step == VideoStep.processing) {
            // keep processing locked
          } else {
            controller.startOver();
          }
        },
        actions: [
          VhIconButton(
            icon: Icons.video_library_outlined,
            filled: false,
            semanticLabel: 'My videos',
            onPressed: () => context.push(Routes.musicVideoLibrary),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ..._body(context, ref, state, controller, wallet, vh),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    WidgetRef ref,
    VideoGenState state,
    MusicVideoController controller,
    WalletState wallet,
    VhColors vh,
  ) {
    switch (state.step) {
      case VideoStep.confirmation:
        return [
          const _Tag(code: 'M10-M11 · Cost, balance and confirmation'),
          const SizedBox(height: 10),
          VhCard(
            radius: 18,
            child: Column(
              children: [
                _Row(label: 'Music', value: '${state.track.title} · ${state.track.artist}'),
                _Row(label: 'Style', value: state.style),
                _Row(label: 'Aspect ratio', value: state.aspect),
                _Row(label: 'Duration', value: '${state.durationSec} seconds'),
                _Row(label: 'Cost', value: '${state.cost} V-Coins'),
                _Row(label: 'Wallet balance', value: '${wallet.coins} V-Coins'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const VhBanner(
            isError: false,
            message:
                'Demo only: no AI provider is called. Completing the run creates a placeholder video entry and debits V-Coins.',
          ),
          const SizedBox(height: 14),
          VhPrimaryButton(
            label: 'Confirm · Pay ${state.cost} V-Coins',
            onPressed: () => controller.confirm(),
          ),
          const SizedBox(height: 10),
          VhSecondaryButton(
            label: 'Edit settings',
            onPressed: controller.startOver,
          ),
        ];
      case VideoStep.insufficient:
        return [
          const _Tag(code: 'M12 · Insufficient balance'),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: vh.liveRed.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.toll_outlined, color: vh.liveRed, size: 40),
            ),
          ),
          const SizedBox(height: 14),
          Center(child: Text('Not enough V-Coins', style: VhTypography.h2(vh.textPrimary))),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'This video costs ${state.cost} V-Coins. Your balance is ${wallet.coins} V-Coins.',
              textAlign: TextAlign.center,
              style: VhTypography.body(vh.textSecondary),
            ),
          ),
          const SizedBox(height: 18),
          VhPrimaryButton(
            label: 'Buy V-Coins',
            onPressed: () => context.push('/studio/wallet'),
          ),
          const SizedBox(height: 10),
          VhSecondaryButton(label: 'Change settings', onPressed: controller.startOver),
        ];
      case VideoStep.processing:
        return [
          const _Tag(code: 'M13 · Processing'),
          const SizedBox(height: 24),
          VhCard(
            radius: 20,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const VhWaveform(bars: 32, height: 70, activeFraction: 0.6),
                const SizedBox(height: 16),
                const VhProgress(value: 0.65),
                const SizedBox(height: 10),
                Text('Generating your music video...', style: VhTypography.cardTitle(vh.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  'Demo run: finish the run to see the completed state, or simulate a failure.',
                  textAlign: TextAlign.center,
                  style: VhTypography.caption(vh.textSecondary),
                ),
                const SizedBox(height: 16),
                VhPrimaryButton(label: 'Finish run', onPressed: controller.complete),
                const SizedBox(height: 10),
                VhSecondaryButton(label: 'Simulate failure (M20)', onPressed: () => controller.fail()),
              ],
            ),
          ),
        ];
      case VideoStep.completed:
        final video = state.videos.isEmpty ? null : state.videos.first;
        return [
          const _Tag(code: 'M14-M19 · Completed, playback, details, download, save, share'),
          const SizedBox(height: 10),
          AspectRatio(
            aspectRatio: state.aspect == '16:9' ? 16 / 9 : (state.aspect == '1:1' ? 1 : 9 / 16),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 320),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(colors: vh.groupNavy),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const VhWaveform(bars: 24, height: 60, color: Color(0xFFFFFFFF)),
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(color: vh.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                      child: Icon(Icons.play_arrow_rounded, color: vh.white, size: 40),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(video?.title ?? 'Music video ready', style: VhTypography.h2(vh.textPrimary)),
          const SizedBox(height: 4),
          Text(
            '${video?.durationSec ?? state.durationSec}s · ${video?.aspect ?? state.aspect} · ${video?.style ?? state.style} · ${video?.cost ?? state.cost} V-Coins',
            style: VhTypography.caption(vh.textSecondary),
          ),
          const SizedBox(height: 14),
          VhPrimaryButton(
            label: 'Save to My Videos',
            icon: Icons.bookmark_add_outlined,
            onPressed: () => context.push(Routes.musicVideoLibrary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: VhSecondaryButton(
                  label: 'Download',
                  icon: Icons.download_outlined,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Download needs a file export on a device build.')),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VhSecondaryButton(
                  label: 'Share',
                  icon: Icons.share_outlined,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Share link copied.')),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          VhSecondaryButton(label: 'Create another video (M22)', onPressed: controller.startOver),
        ];
      case VideoStep.failed:
        return [
          const _Tag(code: 'M20-M21 · Failed and retry'),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(color: vh.liveRed.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.error_outline, color: vh.liveRed, size: 40),
            ),
          ),
          const SizedBox(height: 14),
          Center(child: Text('Generation failed', style: VhTypography.h2(vh.textPrimary))),
          const SizedBox(height: 6),
          Center(
            child: Text(
              state.error ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: VhTypography.body(vh.textSecondary),
            ),
          ),
          const SizedBox(height: 18),
          VhPrimaryButton(label: 'Retry', onPressed: () => controller.retry()),
          const SizedBox(height: 10),
          VhSecondaryButton(label: 'Back to settings', onPressed: controller.startOver),
        ];
      case VideoStep.workspace:
        final balance = wallet.coins;
        return [
          const _Tag(code: 'M01-M09 · Landing and create workspace'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(colors: vh.groupNavy),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Turn your song into a music video', style: VhTypography.h2(vh.white)),
                const SizedBox(height: 6),
                Text(
                  'Pick a track, choose a visual style and generate a video for contests, reels and your profile.',
                  style: VhTypography.body(vh.white.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.toll_rounded, color: vh.brandGold, size: 18),
                    const SizedBox(width: 6),
                    Text('${VhFormat.thousands(balance)} V-Coins available', style: VhTypography.bodyStrong(vh.white)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Select music (M03-M04)', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          for (final t in VideoGenSeed.tracks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VhCard(
                radius: 14,
                padding: const EdgeInsets.all(12),
                onTap: () => controller.setTrack(t.id),
                child: Row(
                  children: [
                    Icon(
                      state.trackId == t.id ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: state.trackId == t.id ? vh.brandBlue : vh.textMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                          Text('${t.artist} · ${t.duration}', style: VhTypography.caption(vh.textSecondary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.music_note, size: 18, color: Color(0x00000000)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text('Visual style (M05-M06)', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in VideoGenSeed.styles)
                VhChip(label: s, selected: state.style == s, onTap: () => controller.setStyle(s)),
            ],
          ),
          const SizedBox(height: 14),
          Text('Aspect ratio', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final a in VideoGenSeed.aspects)
                VhChip(label: a, selected: state.aspect == a, onTap: () => controller.setAspect(a)),
            ],
          ),
          const SizedBox(height: 14),
          Text('Duration (M07)', style: VhTypography.cardTitle(vh.textPrimary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final d in VideoGenSeed.durations)
                VhChip(
                  label: '${d}s · ${VideoGenSeed.costFor(d)} coins',
                  selected: state.durationSec == d,
                  onTap: () => controller.setDuration(d),
                ),
            ],
          ),
          const SizedBox(height: 18),
          VhCard(
            radius: 16,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Estimated cost', style: VhTypography.caption(vh.textSecondary)),
                      Text('${state.cost} V-Coins', style: VhTypography.h2(vh.brandBlue)),
                    ],
                  ),
                ),
                Icon(Icons.toll_rounded, color: vh.brandGold, size: 26),
              ],
            ),
          ),
          const SizedBox(height: 14),
          VhPrimaryButton(
            label: 'Review and confirm',
            onPressed: controller.review,
          ),
        ];
    }
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: vh.bgSurfaceBlue, borderRadius: BorderRadius.circular(999)),
      child: Text(code, style: VhTypography.badge(vh.brandBlue)),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: VhTypography.caption(vh.textSecondary))),
          Expanded(
            child: Text(
              value,
              style: VhTypography.label(vh.textPrimary).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class MusicVideoLibraryScreen extends ConsumerWidget {
  const MusicVideoLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(musicVideoControllerProvider);
    return Scaffold(
      appBar: const VhTopBar(title: 'My Videos', subtitle: 'M23-M24 · Library and history'),
      body: state.videos.isEmpty
          ? VhEmptyState(
              title: 'No videos yet',
              message: 'Generated music videos appear here.',
              icon: Icons.video_library_outlined,
              actionLabel: 'Create a video',
              onAction: () => context.push(Routes.musicVideoCreate),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: state.videos.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final v = state.videos[i];
                return VhCard(
                  radius: 16,
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push(Routes.musicVideoCreate),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(colors: vh.groupNavy),
                        ),
                        child: Icon(Icons.play_arrow_rounded, color: vh.white, size: 30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(v.title, style: VhTypography.bodyStrong(vh.textPrimary)),
                            Text('${v.durationSec}s · ${v.aspect} · ${v.cost} V-Coins', style: VhTypography.caption(vh.textSecondary)),
                            Text(v.createdAt, style: VhTypography.caption(vh.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
