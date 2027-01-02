// Popups of the Music Video Generator — Figma: Confirm Generation M09,
// Insufficient Balance M10, Download Video M15 and Retry Confirmation M19.
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../domain/music_video.dart';
import '../providers/music_video_controller.dart';
import 'mv_widgets.dart';

/// Asks for a yes, takes the coins and opens the progress page. With too few
/// coins it opens "Not Enough V-Coins" instead.
/// [retryOf] is the failed request when this is a new try.
Future<void> startMusicVideo(
  BuildContext context,
  WidgetRef ref, {
  VideoSetup? choices,
  VideoJob? retryOf,
  bool replace = false,
}) async {
  final controller = ref.read(musicVideoControllerProvider.notifier);
  final setup = choices ?? ref.read(musicVideoControllerProvider).setup;
  final cost = VideoPricing.costOf(setup);
  final wallet = ref.read(walletControllerProvider);

  // A signed-in member is told below why it does not work yet.
  if (!wallet.isLive) {
    if (wallet.coins < cost) {
      final choice = await _openSheet<_LowCoins>(
        context,
        _LowCoinsSheet(setup: setup, coins: wallet.coins),
      );
      if (!context.mounted) return;
      switch (choice) {
        case _LowCoins.buy:
          await context.push(Routes.studioWallet);
        case _LowCoins.cheaper:
          final cheaper = setup.lowerCost;
          controller.change((_) => cheaper);
          await startMusicVideo(
            context,
            ref,
            choices: cheaper,
            retryOf: retryOf,
            replace: replace,
          );
        case null:
          break;
      }
      return;
    }
    final sure = await _openSheet<bool>(
      context,
      retryOf == null
          ? _ConfirmSheet(setup: setup, coins: wallet.coins)
          : _RetrySheet(job: retryOf, setup: setup, coins: wallet.coins),
    );
    if (sure != true || !context.mounted) return;
  }

  final (result, job) = controller.generate(setup);
  switch (result) {
    case GenerateResult.started:
      final page = '/music-video/job/${job!.id}';
      replace ? context.pushReplacement(page) : context.push(page);
    case GenerateResult.needCoins:
      mvNotice(context, 'You do not have enough V-Coins.');
    case GenerateResult.refused:
      break; // The app says why at the bottom of the screen.
  }
}

/// M15 · Download Video.
Future<void> showMvDownload(BuildContext context, VideoJob job) async {
  final sure = await _openSheet<bool>(context, _DownloadSheet(job));
  if (sure == true && context.mounted) {
    mvNotice(context, 'This demo video has no file to download yet.');
  }
}

Future<T?> _openSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.vh.bgBase,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (_) => child,
    );

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
    this.footnote,
    this.red = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;
  final String? footnote;
  final bool red;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 9, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: vh.brandBlue.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Center(child: MvBadge(icon, red: red)),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: mvText(vh.textPrimary, 13.6, mvBold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: mvText(vh.textSecondary, 7.9),
            ),
            const SizedBox(height: 11),
            ...children,
            if (footnote case final text?) ...[
              const SizedBox(height: 14),
              Text(
                text,
                textAlign: TextAlign.center,
                style: mvText(vh.textPrimary, 7.2, FontWeight.w500),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Large round icon at the top of a popup or a result.
class MvBadge extends StatelessWidget {
  const MvBadge(this.icon, {super.key, this.red = false, this.green = false});
  final IconData icon;
  final bool red;
  final bool green;

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: red
                ? const [Color(0xFFF87171), Color(0xFFDC2626)]
                : green
                    ? const [Color(0xFF22C55E), Color(0xFF15803D)]
                    : const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
          ),
        ),
        child: Icon(icon, size: 22, color: Colors.white),
      );
}

class _CostBox extends StatelessWidget {
  const _CostBox(this.rows);
  final List<(String, String, Color?)> rows;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 86),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: mvCostBox(context),
        child: MvRows(rows, lines: false, gap: 5),
      );
}

/// The choices of a request, for the popups.
List<(String, String, Color?)> _choiceRows(VideoSetup setup) => setup.isLyrics
    ? [
        ('Layout', 'layout_${setup.layout}', null),
        ('Ratio', setup.lyricsRatio, null),
        (
          'Lyric range',
          setup.byRows
              ? 'Rows ${setup.rangeStart} to ${setup.rangeEnd}'
              : '${videoClock(setup.rangeStart)} – '
                  '${videoClock(setup.rangeEnd)}',
          null,
        ),
        ('Author name', setup.showAuthor ? 'Shown' : 'Hidden', null),
      ]
    : [
        ('Model', setup.model.label, null),
        ('Ratio · resolution', '${setup.ratio} · ${setup.resolution}', null),
        ('Duration', '${setup.seconds} s', null),
        ('Output', '${setup.format} · ${setup.audioText}', null),
        (
          'Extras',
          setup.subtitles || setup.lipSync || setup.watermark
              ? [
                  if (setup.subtitles) 'Lyrics subtitles',
                  if (setup.lipSync) 'lip sync',
                  if (setup.watermark) 'watermark',
                ].join(' · ')
              : 'None',
          null,
        ),
      ];

// M09 · Confirm Generation. True for yes.
class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.setup, required this.coins});
  final VideoSetup setup;
  final num coins;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final cost = VideoPricing.costOf(setup);
    final track = setup.track;
    return _Sheet(
      icon: Icons.auto_awesome,
      title: 'Confirm Generation',
      subtitle: 'Check the cost before you generate',
      footnote: 'One hold per job · duplicate taps never charge twice',
      children: [
        MvCard(
          minHeight: 48,
          padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
          child: Row(
            children: [
              MvArt(track.art, size: 38),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mvText(vh.textPrimary, 9.2, mvBold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        track.sourceName,
                        if (track.length.isNotEmpty) track.length,
                        '${setup.isLyrics ? setup.lyricsRatio : setup.ratio} '
                            'clip',
                      ].join(' · '),
                      style: mvText(vh.textSecondary, 7.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        MvCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: MvRows(_choiceRows(setup)),
        ),
        const SizedBox(height: 10),
        _CostBox([
          ('Available Coin Balance', mvCoins(coins), null),
          ('Video Generation Cost', '− ${mvCoins(cost)}', mvOrange),
          ('Remaining Balance', mvCoins(coins - cost), vh.brandBlue),
        ]),
        const SizedBox(height: 16),
        MvButton(
          label: 'Confirm & Generate · ${mvCoins(cost)}',
          icon: Icons.check_rounded,
          height: 44,
          onTap: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 8),
        MvButton(
          label: 'Cancel',
          look: MvLook.blue,
          height: 36,
          onTap: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

enum _LowCoins { buy, cheaper }

// M10 · Insufficient Balance. Null for "Cancel".
class _LowCoinsSheet extends StatelessWidget {
  const _LowCoinsSheet({required this.setup, required this.coins});
  final VideoSetup setup;
  final num coins;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final cost = VideoPricing.costOf(setup);
    final missing = cost - coins;
    final cheaper = setup.lowerCost;
    final lowCost = VideoPricing.costOf(cheaper);
    return _Sheet(
      icon: Icons.toll,
      red: true,
      title: 'Not Enough V-Coins',
      subtitle: 'You need ${mvCoins(missing).replaceFirst(' ', ' more ')} for '
          'this video',
      footnote: 'Your music, references and settings stay as they are.',
      children: [
        MvCard(
          minHeight: 46,
          padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      setup.orderName,
                      style: mvText(vh.textPrimary, 8.9, mvBold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      setup.shortLine,
                      style: mvText(vh.textSecondary, 7.3),
                    ),
                  ],
                ),
              ),
              Text(mvCoins(cost), style: mvText(mvOrange, 8.6, mvBold)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 86,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: MvRows(
            [
              ('Available Coin Balance', mvCoins(coins), null),
              ('Video Generation Cost', '− ${mvCoins(cost)}', mvOrange),
              ('Shortfall', mvCoins(missing), mvRed),
            ],
            lines: false,
            gap: 6,
          ),
        ),
        const SizedBox(height: 14),
        MvButton(
          label: 'Buy V-Coins',
          icon: Icons.circle,
          height: 42,
          onTap: () => Navigator.of(context).pop(_LowCoins.buy),
        ),
        if (!setup.isLyrics && lowCost < cost) ...[
          const SizedBox(height: 8),
          MvButton(
            label: 'Lower-Cost Option · ${mvCoins(lowCost)}',
            look: MvLook.blue,
            height: 34,
            onTap: () => Navigator.of(context).pop(_LowCoins.cheaper),
          ),
          const SizedBox(height: 4),
          Text(
            '${cheaper.model.label} · ${cheaper.resolution} · '
            '${cheaper.seconds} s',
            textAlign: TextAlign.center,
            style: mvText(vh.textPrimary, 7.2, FontWeight.w500),
          ),
        ],
        const SizedBox(height: 9),
        MvButton(
          label: 'Cancel',
          look: MvLook.pale,
          height: 32,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// M19 · Retry Confirmation. True for yes.
class _RetrySheet extends StatelessWidget {
  const _RetrySheet({
    required this.job,
    required this.setup,
    required this.coins,
  });
  final VideoJob job;
  final VideoSetup setup;
  final num coins;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final cost = VideoPricing.costOf(setup);
    final old = job.setup;
    return _Sheet(
      icon: Icons.sync,
      title: 'Try Again?',
      subtitle: 'A new task and a new coin hold',
      footnote: 'The failed task will not be charged again.',
      children: [
        MvCard(
          minHeight: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MvRows(
                [('Previous attempt', '${job.id} · refunded', mvGreen)],
                gap: 0,
              ),
              const SizedBox(height: 6),
              Text(
                '${old.orderName} · ${mvCoins(job.cost)} returned',
                style: mvText(vh.textSecondary, 7.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: MvRows([
            (
              'Music',
              '${setup.track.title} · ${setup.track.sourceName}',
              null,
            ),
            if (setup.isLyrics)
              ..._choiceRows(setup)
            else ...[
              ('Model', setup.model.label, null),
              if (setup.seconds == old.seconds)
                ('Duration', '${setup.seconds} s', null)
              else
                (
                  'Duration',
                  '${setup.seconds} s · changed from ${old.seconds} s',
                  vh.brandBlue,
                ),
              (
                'Ratio · resolution',
                '${setup.ratio} · ${setup.resolution}',
                null,
              ),
              ('Output', '${setup.format} · ${setup.audioText}', null),
            ],
          ]),
        ),
        const SizedBox(height: 10),
        _CostBox([
          ('Available Coin Balance', mvCoins(coins), null),
          ('New hold', mvCoins(cost), mvOrange),
          ('After acceptance', mvCoins(coins - cost), vh.brandBlue),
        ]),
        const SizedBox(height: 14),
        MvButton(
          label: 'Confirm Retry · ${mvCoins(cost)}',
          icon: Icons.sync,
          height: 42,
          onTap: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 8),
        MvButton(
          label: 'Cancel',
          look: MvLook.blue,
          height: 34,
          onTap: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

// M15 · Download Video. True for "Download".
class _DownloadSheet extends StatelessWidget {
  const _DownloadSheet(this.job);
  final VideoJob job;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final sound = job.setup.isLyrics || job.setup.audio;
    return _Sheet(
      icon: Icons.download_rounded,
      title: 'Download Video',
      subtitle: 'Save the Vocalhive copy to your device',
      footnote: 'The file is saved to your device downloads folder.',
      children: [
        MvCard(
          minHeight: 58,
          padding: const EdgeInsets.fromLTRB(8, 7, 12, 7),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: mvGradient(job.setup.track.poster),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: MvIconDot(
                  CupertinoIcons.film,
                  size: 23,
                  color: Colors.white,
                  background: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mvText(vh.textPrimary, 8.3, mvBold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${job.format} · ${job.resolution} · ${job.ratio} · '
                      '${job.lengthText}${sound ? ' · mono audio' : ''}',
                      style: mvText(vh.textSecondary, 7.1),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Task ${job.id} · ${videoDate(job.when)}',
                      style: mvText(vh.textPrimary, 7.1, FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 86,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: MvRows(
            [
              ('Format', '${job.format} (original output)', null),
              ('Quality', 'Original · ${job.resolution}', null),
              ('Source', 'Vocalhive stored copy', null),
            ],
            lines: false,
            gap: 5.5,
          ),
        ),
        const SizedBox(height: 12),
        const MvNote(
          title: 'Before you download',
          text: 'The Mureka link lasts 24 hours. Seedance 2.5 videos can be '
              'downloaded up to 100 times. Vocalhive keeps a stored copy in '
              'your library.',
        ),
        const SizedBox(height: 14),
        MvButton(
          label: 'Download ${job.format}',
          icon: Icons.download_rounded,
          height: 44,
          onTap: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 8),
        MvButton(
          label: 'Cancel',
          look: MvLook.blue,
          height: 36,
          onTap: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
