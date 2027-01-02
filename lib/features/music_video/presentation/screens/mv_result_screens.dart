// Music Video results — Figma: Generating M11, Video Ready M12, Playback M13,
// Details M14, Save M16, Share M17, Failed M18 and My Music Videos M20
// (M21 when it is empty).
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_navigation.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../domain/music_video.dart';
import '../providers/music_video_controller.dart';
import 'mv_history_screens.dart';
import 'mv_sheets.dart';
import 'mv_widgets.dart';

/// Opens another page of a video: job, play, details, save or share.
void _openVideo(BuildContext context, String page, VideoJob job) =>
    context.push('/music-video/$page/${job.id}');

/// PLACEHOLDER address. Videos have no web page yet.
String _link(VideoJob job) => 'vocalhive.app/v/${job.slug}';

/// Finds the video of the address and builds the page for it.
class MusicVideoPage extends ConsumerWidget {
  const MusicVideoPage({super.key, required this.id, required this.page});
  final String id;

  /// job, play, details, save or share.
  final String page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(musicVideoControllerProvider.select((s) => s.job(id)));
    if (job == null) {
      return MvPage(
        title: 'Music Video',
        subtitle: 'Not found',
        children: [
          const SizedBox(height: 40),
          Text(
            'This video is not here any more.',
            textAlign: TextAlign.center,
            style: mvText(context.vh.textSecondary, 11),
          ),
        ],
      );
    }
    final ready = job.status == VideoStatus.completed;
    return switch (page) {
      'play' when ready => _PlaybackPage(job),
      'save' when ready => _SavePage(job),
      'share' when ready => _SharePage(job),
      'details' when ready => _DetailsPage(job),
      _ => switch (job.status) {
          VideoStatus.processing => _ProgressPage(job),
          VideoStatus.completed => _ReadyPage(job),
          VideoStatus.failed => _FailedPage(job),
        },
    };
  }
}

// M11 · Generating Music Video.
class _ProgressPage extends ConsumerWidget {
  const _ProgressPage(this.job);
  final VideoJob job;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final sure = await askMvSure(
      context,
      title: 'Cancel this video?',
      text: job.isSample
          ? 'The request stops.'
          : 'The request stops and your ${mvCoins(job.cost)} come back.',
      yes: 'Cancel video',
    );
    if (sure) ref.read(musicVideoControllerProvider.notifier).cancel(job.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    const names = [
      'Preparing request',
      'Submitted to Mureka',
      'Processing',
      'Completed',
    ];
    void studio() => context.go(Routes.musicVideo);

    return MvPage(
      title: 'Generating ${job.setup.isLyrics ? 'Lyrics' : 'Music'} Video',
      subtitle: 'Task ${job.id} · Mureka video task',
      action: 'Studio',
      onAction: studio,
      bottom: MvButtonPair(
        leftFlex: 130,
        rightFlex: 216,
        gap: 12,
        left: MvButton(
          label: 'Cancel Request',
          icon: Icons.close_rounded,
          look: MvLook.red,
          height: 38,
          size: 8.4,
          onTap: () => _cancel(context, ref),
        ),
        right: MvButton(
          label: 'Back to Studio',
          icon: CupertinoIcons.chevron_left,
          look: MvLook.blue,
          height: 38,
          onTap: studio,
        ),
      ),
      children: [
        Container(
          height: 92,
          padding: const EdgeInsets.fromLTRB(12, 0, 14, 0),
          decoration: BoxDecoration(
            gradient: mvHero,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              MvIconDot(
                CupertinoIcons.film,
                size: 52,
                iconSize: 23,
                color: Colors.white,
                background: Colors.white.withValues(alpha: 0.16),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Processing your video',
                      style: mvText(Colors.white, 12.8, mvBold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mureka status: '
                      '${job.stage < 2 ? 'queued' : 'running'}',
                      style: mvText(mvHeroSub, 7.8),
                    ),
                    const SizedBox(height: 10),
                    const _Dots(),
                  ],
                ),
              ),
              Container(
                constraints: const BoxConstraints(minWidth: 60, minHeight: 18),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  job.stage < 2 ? 'Queued' : 'Running',
                  textAlign: TextAlign.center,
                  style: mvText(Colors.white, 7.2, mvBold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final (index, name) in names.indexed)
          _StepLine(
            number: index + 1,
            name: name,
            done: index < job.stage,
            active: index == job.stage,
            isLast: index == names.length - 1,
          ),
        const SizedBox(height: 8),
        Text(
          'Mureka does not return a step percentage for this task, so '
          'Vocalhive shows status only.',
          style: mvText(vh.textPrimary, 7.1, FontWeight.w500),
        ),
        const SizedBox(height: 12),
        MvCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Task details', style: mvText(vh.textPrimary, 8.6, mvBold)),
              const SizedBox(height: 5),
              MvRows([
                ('Task reference', job.id, null),
                ('Mureka task ID', job.providerTask, null),
                ('Model', job.modelName, null),
                ('Submitted', videoDateTime(job.started), null),
                ('Coins held', mvCoins(job.cost), mvOrange),
                ('Expires after', '48 h (172,800 s)', null),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const MvNote(
          title: 'Safe to leave this screen',
          icon: Icons.schedule,
          text: 'The job runs on the Vocalhive server. The result appears in '
              'My Music Videos and you get a notification.',
        ),
      ],
    );
  }
}

/// Three dots that light up one after the other.
class _Dots extends StatefulWidget {
  const _Dots();

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _run,
        builder: (_, _) => Row(
          spacing: 4,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC24A).withValues(
                    alpha: (_run.value * 3).floor() == i ? 1 : 0.45,
                  ),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      );
}

class _StepLine extends StatelessWidget {
  const _StepLine({
    required this.number,
    required this.name,
    required this.done,
    required this.active,
    required this.isLast,
  });
  final int number;
  final String name;
  final bool done;
  final bool active;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done
                      ? mvGreen
                      : active
                          ? const Color(0xFFF9AC24)
                          : vh.bgBase.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                  border: done || active
                      ? null
                      : Border.all(color: vh.textMuted.withValues(alpha: 0.5)),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 11,
                        color: Colors.white,
                      )
                    : Text(
                        '$number',
                        textScaler: TextScaler.noScaling,
                        style: mvText(
                          active ? mvInk : vh.textMuted,
                          8.4,
                          mvBold,
                        ),
                      ),
              ),
              if (!isLast)
                Container(
                  width: 1.4,
                  height: 8,
                  margin: const EdgeInsets.symmetric(vertical: 1),
                  color: done ? mvGreen : vh.border,
                ),
            ],
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              name,
              style: mvText(
                active
                    ? const Color(0xFFB45309)
                    : done
                        ? vh.textSecondary
                        : vh.textMuted,
                9,
                active ? mvBold : mvSemi,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// M12 · Video Completed.
class _ReadyPage extends StatelessWidget {
  const _ReadyPage(this.job);
  final VideoJob job;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    Widget pair(List<(String, IconData, VoidCallback)> buttons) => Row(
          spacing: 4,
          children: [
            for (final (label, icon, onTap) in buttons)
              Expanded(
                child: MvButton(
                  label: label,
                  icon: icon,
                  look: MvLook.blue,
                  size: 8.6,
                  onTap: onTap,
                ),
              ),
          ],
        );

    return MvPage(
      title: 'Video Ready',
      subtitle: 'Task ${job.id} · succeeded',
      action: 'Done',
      onAction: () => context.go(Routes.musicVideo),
      children: [
        const Center(child: MvBadge(Icons.check_rounded, green: true)),
        const SizedBox(height: 7),
        Text(
          'Your ${job.setup.isLyrics ? 'lyrics' : 'music'} video is ready',
          textAlign: TextAlign.center,
          style: mvText(vh.textPrimary, 12.8, mvBold),
        ),
        const SizedBox(height: 2),
        Text(
          job.title,
          textAlign: TextAlign.center,
          style: mvText(vh.textSecondary, 7.9),
        ),
        const SizedBox(height: 11),
        Semantics(
          button: true,
          label: 'Play video',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => _openVideo(context, 'play', job),
            child: Container(
              height: 158,
              decoration: BoxDecoration(
                gradient: mvGradient(job.setup.track.poster),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 95,
                    height: 95,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      width: 57,
                      height: 57,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 32,
                        color: mvInk,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F7EF),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text('Ready', style: mvText(mvGreen, 7.4, mvBold)),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 50,
                    bottom: 11,
                    child: Text(
                      job.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mvText(Colors.white, 7.9, mvBold),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: MvLength(job.seconds),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          child: MvRows([
            ('Title', job.title, null),
            ('Music track', job.setup.track.titleAndLength, null),
            ('Generated', videoDateTime(job.when), null),
            (
              'Output',
              '${job.format} · ${job.resolution} · ${job.ratio} · '
                  '${job.lengthText}',
              null,
            ),
            (
              'Audio',
              job.setup.isLyrics
                  ? 'From the song'
                  : job.setup.audio
                      ? 'Mono · generated'
                      : 'None',
              null,
            ),
            ('Model · Task', '${job.modelName} · ${job.id}', null),
          ], gap: 3.1),
        ),
        const SizedBox(height: 10),
        pair([
          (
            'Download Video',
            Icons.download_rounded,
            () => showMvDownload(context, job),
          ),
          (
            'Save to My Projects',
            Icons.folder,
            () => _openVideo(context, 'save', job),
          ),
        ]),
        const SizedBox(height: 6),
        pair([
          (
            'Share Video',
            Icons.share_outlined,
            () => _openVideo(context, 'share', job),
          ),
          (
            'Generate Another',
            Icons.sync,
            () {
              context.push(
                job.setup.isLyrics
                    ? Routes.musicVideoLyrics
                    : Routes.musicVideoCreate,
              );
            },
          ),
        ]),
        const SizedBox(height: 8),
        MvButton(
          label: 'Play Video',
          icon: Icons.play_arrow_rounded,
          height: 42,
          onTap: () => _openVideo(context, 'play', job),
        ),
        const SizedBox(height: 10),
        Text(
          'The Mureka video link is valid for 24 hours. Vocalhive copies the '
          'file to secure storage when the task completes.',
          style: mvText(vh.textPrimary, 7, FontWeight.w500),
        ),
      ],
    );
  }
}

// M13 · Video Playback. There is no video file yet, so the bar runs over the
// poster. Put a video player in the stage when the files exist.
class _PlaybackPage extends StatefulWidget {
  const _PlaybackPage(this.job);
  final VideoJob job;

  @override
  State<_PlaybackPage> createState() => _PlaybackPageState();
}

class _PlaybackPageState extends State<_PlaybackPage>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.job.seconds),
  )..addStatusListener((_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _time.forward();
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_time.isAnimating) {
      _time.stop();
      setState(() {});
    } else {
      _time.forward(from: _time.isCompleted ? 0 : null);
    }
  }

  void _leaveFor(VoidCallback open) {
    _time.stop();
    setState(() {});
    open();
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final job = widget.job;
    final track = job.setup.track;
    void details() => _leaveFor(() => _openVideo(context, 'details', job));
    void download() => _leaveFor(() => showMvDownload(context, job));

    Widget chip(String text) => Container(
          constraints: const BoxConstraints(minWidth: 58),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: mvText(Colors.white, 7.1, mvBold),
          ),
        );

    return MvPage(
      title: 'Now Playing',
      subtitle: job.title,
      action: 'Details',
      onAction: details,
      bottom: MvButtonPair(
        leftFlex: 1,
        rightFlex: 1,
        gap: 12,
        left: MvButton(
          label: 'Video Details',
          icon: Icons.info_outline_rounded,
          look: MvLook.blue,
          height: 38,
          onTap: details,
        ),
        right: MvButton(
          label: 'Download',
          icon: Icons.download_rounded,
          height: 38,
          onTap: download,
        ),
      ),
      children: [
        Container(
          height: 304,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment(-1, 0.4),
              end: Alignment(1, -0.4),
              colors: [Color(0xFF1E40AF), Color(0xFF0B1220)],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  chip('${job.format} · ${job.resolution}'),
                  chip(job.ratio),
                ],
              ),
              const Spacer(flex: 5),
              Semantics(
                button: true,
                label: _time.isAnimating ? 'Pause' : 'Play',
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: _toggle,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _time.isAnimating
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 27,
                      color: mvInk,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Preview · the video file is not available yet',
                style: mvText(mvHeroSub, 7.2),
              ),
              const SizedBox(height: 8),
              Text(
                '♪  ${track.title}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mvText(Colors.white, 8.6, mvBold),
              ),
              const Spacer(flex: 2),
              AnimatedBuilder(
                animation: _time,
                builder: (_, _) => Column(
                  children: [
                    SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 3,
                        activeTrackColor: const Color(0xFFFFC24A),
                        inactiveTrackColor: Colors.white.withValues(alpha: 0.3),
                        thumbColor: const Color(0xFFFFC24A),
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 5.5),
                        overlayShape:
                            const RoundSliderOverlayShape(overlayRadius: 12),
                      ),
                      child: SizedBox(
                        height: 20,
                        child: Slider(
                          value: _time.value,
                          onChanged: (value) {
                            final playing = _time.isAnimating;
                            _time.value = value;
                            if (playing) _time.forward();
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            videoClock((_time.value * job.seconds).floor()),
                            style: mvText(Colors.white, 7.6, mvSemi),
                          ),
                          Text(
                            videoClock(job.seconds),
                            style: mvText(Colors.white, 7.6, mvSemi),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 54,
          padding: const EdgeInsets.fromLTRB(8, 7, 9, 7),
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
                      style: mvText(vh.textPrimary, 9.6, mvBold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (track.genre.isNotEmpty) track.genre,
                        if (track.length.isNotEmpty) track.length,
                        track.source == TrackSource.studio
                            ? 'Vocalhive Music Studio'
                            : track.sourceName,
                      ].join(' · '),
                      style: mvText(vh.textSecondary, 7.5),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 64,
                child: MvButton(
                  label: 'Lyrics',
                  look: MvLook.blue,
                  height: 26,
                  size: 7.8,
                  onTap: () =>
                      _leaveFor(() => context.push(Routes.studioLyrics)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 6,
          children: [
            for (final (label, icon, onTap) in [
              ('Download', Icons.download_rounded, download),
              (
                'Share',
                Icons.share_outlined,
                () => _leaveFor(() => _openVideo(context, 'share', job)),
              ),
              (
                'Save',
                Icons.folder,
                () => _leaveFor(() => _openVideo(context, 'save', job)),
              ),
              ('Details', Icons.info_outline_rounded, details),
            ])
              Expanded(
                child: MvCard(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  color:
                      mvDark(context) ? vh.bgSurfaceBlue : const Color(0xFFF7F9FD),
                  onTap: onTap,
                  child: Column(
                    children: [
                      Icon(icon, size: 16, color: vh.brandBlue),
                      const SizedBox(height: 6),
                      Text(label, style: mvText(vh.textSecondary, 7.5, mvSemi)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const MvNote(
          title: 'Stored by Vocalhive',
          icon: Icons.cloud_outlined,
          text: 'Playback uses the Vocalhive stored copy. The Mureka source '
              'link expires 24 hours after generation.',
        ),
      ],
    );
  }
}

/// Asks first, then deletes. True when it is gone.
Future<bool> _delete(BuildContext context, WidgetRef ref, VideoJob job) async {
  final sure = await askMvSure(
    context,
    title: 'Delete this video?',
    text: '“${job.title}” is removed from your library. '
        'Its coins stay in your history. '
        'This cannot be undone.',
    yes: 'Delete',
  );
  if (sure) ref.read(musicVideoControllerProvider.notifier).delete(job.id);
  return sure;
}

// M14 · Video Details.
class _DetailsPage extends ConsumerWidget {
  const _DetailsPage(this.job);
  final VideoJob job;

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final title = await askMvText(
      context,
      title: 'Video title',
      initial: job.title,
      check: (text) => text.isEmpty ? 'Type a title.' : null,
    );
    if (title != null) {
      ref.read(musicVideoControllerProvider.notifier).rename(job.id, title);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final saved = job.project;
    return MvPage(
      title: 'Video Details',
      subtitle: 'Manage this generated video',
      action: 'Edit',
      onAction: () => _rename(context, ref),
      children: [
        MvCard(
          minHeight: 94,
          padding: const EdgeInsets.fromLTRB(7, 8, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: MvPoster(job, width: 112, height: 70),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: mvText(vh.textPrimary, 9.8, mvBold)
                          .copyWith(height: 1.3),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Generated ${videoDate(job.when)} · ${job.lengthText} · '
                      '${job.resolution}',
                      style: mvText(vh.textSecondary, 7.1),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const MvPill('Completed'),
                        const Spacer(),
                        Text(
                          job.id,
                          style: mvText(vh.textPrimary, 7.1, mvSemi),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        MvCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Details', style: mvText(vh.textPrimary, 8.6, mvBold)),
              const SizedBox(height: 5),
              MvRows([
                ('Title', job.title, null),
                ('Music track', job.setup.track.titleAndLength, null),
                ('Generated', videoDateTime(job.when), null),
                ('Model', job.modelName, null),
                ('Provider task', job.providerTask, null),
                ('Aspect ratio', job.ratio, null),
                ('Resolution', job.resolution, null),
                (
                  'Output format',
                  '${job.format} · ${job.setup.audioText}',
                  null,
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 56,
          padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
          onTap: () => _openVideo(context, 'save', job),
          child: Row(
            children: [
              MvIconDot(
                saved == null ? Icons.folder_outlined : Icons.cloud_outlined,
                color: saved == null ? vh.brandBlue : mvGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      saved == null ? 'Save to My Projects' : 'Saved in $saved',
                      style: mvText(vh.textPrimary, 8.5, mvBold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      saved == null
                          ? 'This video is not in a project yet'
                          : 'Vocalhive copy stored · source link expires in '
                              '24 h',
                      style: mvText(vh.textSecondary, 7.1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Actions', style: mvText(vh.textPrimary, 8.6, mvBold)),
              const SizedBox(height: 4),
              for (final (index, (label, icon, color, onTap)) in [
                (
                  'Play Video',
                  Icons.play_arrow_rounded,
                  null,
                  () => _openVideo(context, 'play', job),
                ),
                (
                  'Download Video',
                  Icons.download_rounded,
                  null,
                  () {
                    showMvDownload(context, job);
                  },
                ),
                (
                  'Share Video',
                  Icons.share_outlined,
                  null,
                  () => _openVideo(context, 'share', job),
                ),
                (
                  'Delete Video',
                  Icons.delete_outline_rounded,
                  mvRed,
                  () async {
                    final gone = await _delete(context, ref, job);
                    if (gone && context.mounted) {
                      context.go(Routes.musicVideoLibrary);
                    }
                  },
                ),
              ].indexed) ...[
                if (index > 0) Divider(height: 1, color: vh.border),
                InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        MvIconDot(icon, size: 24, color: color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            label,
                            style: mvText(
                              color ?? vh.textSecondary,
                              8.6,
                              mvBold,
                            ),
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 11,
                          color: vh.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Small poster, title and details at the top of Save and Share.
class _VideoTop extends StatelessWidget {
  const _VideoTop(this.job, {required this.details, this.pill});
  final VideoJob job;
  final String details;
  final Widget? pill;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return MvCard(
      minHeight: 62,
      padding: const EdgeInsets.fromLTRB(8, 7, 12, 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MvPoster(job, width: 74, height: 46, glow: 27, play: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mvText(vh.textPrimary, 8.9, mvBold),
                ),
                const SizedBox(height: 4),
                Text(details, style: mvText(vh.textSecondary, 7.5)),
                if (pill case final mark?) ...[const SizedBox(height: 5), mark],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _typeOf(VideoJob job) =>
    job.setup.isLyrics ? 'Lyrics Video' : 'Music Video';

// M16 · Save to My Projects.
class _SavePage extends ConsumerStatefulWidget {
  const _SavePage(this.job);
  final VideoJob job;

  @override
  ConsumerState<_SavePage> createState() => _SavePageState();
}

class _SavePageState extends ConsumerState<_SavePage> {
  late final _name = TextEditingController(text: widget.job.title);

  /// The chosen project, or null for a new one.
  String? _folder;
  late var _inLibrary = widget.job.inLibrary;

  @override
  void initState() {
    super.initState();
    final folders = ref.read(musicVideoControllerProvider).folders;
    _folder = widget.job.project ?? folders.firstOrNull?.$1;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      mvNotice(context, 'Type a name first.');
      return;
    }
    final folder = _folder ?? name;
    ref.read(musicVideoControllerProvider.notifier).save(
          widget.job.id,
          folder: folder,
          title: _folder == null ? widget.job.title : name,
          inLibrary: _inLibrary,
        );
    mvNotice(context, 'Saved in $folder.');
    _leave();
  }

  void _leave() =>
      context.canPop() ? context.pop() : context.go(Routes.musicVideoLibrary);

  void _choose(String? folder) => setState(() => _folder = folder);

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final job = widget.job;
    final state = ref.watch(musicVideoControllerProvider);
    final folders = state.folders;

    Widget option({
      required Widget leading,
      required String title,
      required String details,
      required String? folder,
    }) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: MvCard(
            minHeight: 50,
            padding: const EdgeInsets.fromLTRB(8, 7, 23, 7),
            selected: _folder == folder,
            onTap: () => _choose(folder),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: mvText(vh.textPrimary, 8.9, mvBold)),
                      const SizedBox(height: 3),
                      Text(details, style: mvText(vh.textSecondary, 7.5)),
                    ],
                  ),
                ),
                MvRadio(_folder == folder, size: 16),
              ],
            ),
          ),
        );

    return MvPage(
      title: 'Save to My Projects',
      subtitle: 'Choose where this video should live',
      action: 'Done',
      onAction: _leave,
      bottom: MvButton(
        label: 'Save Video',
        icon: Icons.folder,
        height: 42,
        onTap: _save,
      ),
      children: [
        _VideoTop(
          job,
          details: '${_typeOf(job)} · ${job.lengthText} · ${job.resolution} · '
              '${videoDate(job.when)}',
        ),
        MvHeading('Save to project', note: '${folders.length + 1} options'),
        for (final (name, details) in folders)
          option(
            leading: MvArt(
              job.setup.track.art,
              size: 34,
              icon: Icons.folder,
            ),
            title: name,
            details: switch (
                state.jobs.where((j) => j.project == name).length) {
              0 => details,
              1 => '$details · 1 video',
              final count => '$details · $count videos',
            },
            folder: name,
          ),
        option(
          leading: const MvIconDot(Icons.add_rounded, size: 34, iconSize: 18),
          title: 'New project',
          details: 'Create a new project for this video',
          folder: null,
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 5),
          child: Text(
            _folder == null ? 'Project name' : 'Video title',
            style: mvText(vh.textSecondary, 7.8, mvSemi),
          ),
        ),
        MvField(
          controller: _name,
          maxLength: 100,
          background:
              mvDark(context) ? vh.bgSurfaceBlue : const Color(0xFFF3F6FD),
        ),
        const SizedBox(height: 12),
        MvCard(
          minHeight: 44,
          padding: const EdgeInsets.fromLTRB(12, 4, 13, 4),
          child: MvSwitchRow(
            icon: Icons.folder,
            title: 'Add to my library',
            details: 'Shows in My Studio Library and My Videos',
            value: _inLibrary,
            onChanged: (on) => setState(() => _inLibrary = on),
          ),
        ),
        const SizedBox(height: 14),
        const MvNote(
          title: 'What gets saved',
          text: 'The Vocalhive stored copy, title, music track, prompt and '
              'settings. You can download or share it later from My Music '
              'Videos.',
          minHeight: 56,
        ),
      ],
    );
  }
}

// M17 · Share Video.
class _SharePage extends StatelessWidget {
  const _SharePage(this.job);
  final VideoJob job;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final link = _link(job);

    Future<void> copy([String? app]) async {
      await Clipboard.setData(ClipboardData(text: 'https://$link'));
      if (!context.mounted) return;
      mvNotice(
        context,
        app == null ? 'Link copied.' : 'Link copied. Paste it in $app.',
      );
    }

    return MvPage(
      title: 'Share Video',
      subtitle: 'Share the Vocalhive video page',
      action: 'Copy Link',
      onAction: copy,
      bottom: MvButton(label: 'Copy Video Link', height: 42, onTap: copy),
      children: [
        _VideoTop(
          job,
          details: '${_typeOf(job)} · ${job.lengthText} · ${job.resolution} · '
              'Vocalhive',
          pill: const MvPill('Public link', icon: Icons.language),
        ),
        const MvHeading('Share to', note: 'Copies the link'),
        Row(
          spacing: 6,
          children: [
            for (final (label, icon, colors, app) in const [
              (
                'WhatsApp',
                Icons.send_rounded,
                (Color(0xFF059669), Color(0xFF34D399)),
                'WhatsApp',
              ),
              (
                'Email',
                Icons.mail_outline_rounded,
                (Color(0xFF5B5BE6), Color(0xFF818CF8)),
                'your email',
              ),
              (
                'Copy Link',
                Icons.copy_rounded,
                (Color(0xFF1D4ED8), Color(0xFF3B82F6)),
                null,
              ),
              (
                'More apps',
                Icons.share_outlined,
                (Color(0xFF1E293B), Color(0xFF475569)),
                'any app',
              ),
            ])
              Expanded(
                child: Semantics(
                  button: true,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Ink(
                      height: 66,
                      decoration: BoxDecoration(
                        gradient: mvGradient(colors),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: InkWell(
                        onTap: () => copy(app),
                        borderRadius: BorderRadius.circular(13),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon, size: 18, color: Colors.white),
                            const SizedBox(height: 10),
                            Text(
                              label,
                              style: mvText(Colors.white, 7.2, mvBold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        MvCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Video link',
                style: mvText(vh.textSecondary, 7.5, mvSemi),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 26),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: mvDark(context)
                            ? vh.bgSurfaceBlue
                            : const Color(0xFFF3F6FD),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: vh.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.link_rounded,
                            size: 12,
                            color: vh.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              link,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: mvText(vh.textPrimary, 7.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 74,
                    child: MvButton(
                      label: 'Copy',
                      look: MvLook.blue,
                      height: 26,
                      size: 7.8,
                      onTap: copy,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const MvNote(
          title: 'Anyone with the link can view',
          icon: Icons.verified_user,
          text: 'The page plays the Vocalhive stored copy. The Mureka source '
              'URL is never shared. The link works while the video stays in '
              'your library.',
          minHeight: 56,
        ),
        const SizedBox(height: 12),
        MvCard(
          minHeight: 94,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What your friends see',
                style: mvText(vh.textPrimary, 8.3, mvBold),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  MvPoster(job, width: 86, height: 54, glow: 32, play: 19),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: mvText(vh.textPrimary, 8.3, mvBold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Vocalhive · ${_typeOf(job)} · ${job.lengthText}',
                          style: mvText(vh.textSecondary, 7.1),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Watch on Vocalhive',
                          style: mvText(vh.brandBlue, 7.7, mvBold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// M18 · Generation Failed.
class _FailedPage extends ConsumerWidget {
  const _FailedPage(this.job);
  final VideoJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final dark = mvDark(context);
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final cancelled = job.errorCode == 'cancelled';
    final redText = dark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B);

    void edit() {
      ref
          .read(musicVideoControllerProvider.notifier)
          .change((_) => job.setup.copyWith());
      context.push(
        job.setup.isLyrics
            ? Routes.musicVideoLyrics
            : Routes.musicVideoSettings,
      );
    }

    return MvPage(
      title: cancelled ? 'Request Cancelled' : 'Generation Failed',
      subtitle: 'Task ${job.id} · ${cancelled ? 'cancelled' : 'failed'}',
      action: 'Help',
      onAction: () => context.push(Routes.settingsHelp),
      bottom: MvButtonPair(
        leftFlex: 140,
        rightFlex: 208,
        gap: 10,
        left: MvButton(
          label: 'Edit Settings',
          icon: Icons.edit_outlined,
          look: MvLook.pale,
          size: 8.4,
          onTap: edit,
        ),
        right: MvButton(
          label: 'Try Again',
          icon: Icons.sync,
          onTap: () => startMusicVideo(
            context,
            ref,
            choices: ref
                .read(musicVideoControllerProvider.notifier)
                .retrySetup(job),
            retryOf: job,
            replace: true,
          ),
        ),
      ),
      children: [
        const Center(child: MvBadge(Icons.close_rounded, red: true)),
        const SizedBox(height: 7),
        Text(
          cancelled
              ? 'You cancelled this video'
              : 'We could not generate your video',
          textAlign: TextAlign.center,
          style: mvText(vh.textPrimary, 12.8, mvBold),
        ),
        const SizedBox(height: 3),
        Text(
          cancelled
              ? 'Nothing was made.'
              : 'Mureka returned an error after 2 attempts.',
          textAlign: TextAlign.center,
          style: mvText(vh.textSecondary, 7.8),
        ),
        const SizedBox(height: 14),
        if (!cancelled) ...[
          Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
            decoration: BoxDecoration(
              color: dark
                  ? mvRed.withValues(alpha: 0.16)
                  : const Color(0xFFFDECEC),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFF5B5B5)),
            ),
            child: Row(
              children: [
                const MvIconDot(
                  Icons.warning_rounded,
                  size: 24,
                  iconSize: 13,
                  color: Colors.white,
                  background: mvRed,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mureka error · ${job.errorCode}',
                        style: mvText(redText, 8.7, mvBold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        job.errorText,
                        style: mvText(redText, 7.5).copyWith(height: 1.25),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        MvCard(
          minHeight: 92,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 9),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Coins returned',
                      style: mvText(vh.textPrimary, 8.6, mvBold),
                    ),
                  ),
                  const MvPill('Refunded'),
                ],
              ),
              const SizedBox(height: 2),
              MvRows(
                [
                  ('Charged', mvCoins(job.cost), null),
                  ('Refunded', '+ ${mvCoins(job.cost)}', mvGreen),
                  ('Balance', mvCoins(coins), vh.brandBlue),
                ],
                lines: false,
                gap: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        MvCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Task timeline', style: mvText(vh.textPrimary, 8.6, mvBold)),
              const SizedBox(height: 7),
              for (final (text, time, color) in [
                ('Submitted to Mureka', job.started, mvGreen),
                if (job.stage >= 2) ('Processing', job.started, mvOrange),
                (
                  cancelled ? 'Cancelled' : 'Failed · error returned',
                  job.when,
                  mvRed,
                ),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 2, right: 8),
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          text,
                          style: mvText(
                            color == mvRed ? mvRed : vh.textSecondary,
                            7.8,
                            FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        videoTime(time),
                        style: mvText(vh.textSecondary, 7.8),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const MvNote(
          title: 'Retry is a new task',
          icon: Icons.sync,
          text: 'Try Again creates a new hold and asks for confirmation again. '
              'The failed task is never charged twice.',
        ),
      ],
    );
  }
}

// M20 · My Music Videos.
class MusicVideoLibraryScreen extends ConsumerStatefulWidget {
  const MusicVideoLibraryScreen({super.key, this.previewEmpty = false});

  /// Shows the page as it looks without videos (M21).
  final bool previewEmpty;

  @override
  ConsumerState<MusicVideoLibraryScreen> createState() =>
      _MusicVideoLibraryScreenState();
}

class _MusicVideoLibraryScreenState
    extends ConsumerState<MusicVideoLibraryScreen> {
  final _search = TextEditingController();
  var _searching = false;

  /// Shows every video when null.
  VideoStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
        _searching = !_searching;
        _search.clear();
      });

  void _open(VideoJob job) => _openVideo(
        context,
        job.status == VideoStatus.completed ? 'details' : 'job',
        job,
      );

  Future<void> _openMenu(VideoJob job) async {
    final vh = context.vh;
    final ready = job.status == VideoStatus.completed;
    final choice = await showVhSheet<String>(
      context: context,
      builder: (sheet) => VhSheet(
        title: job.title,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (key, label, icon) in [
                if (ready) ...[
                  ('play', 'Play', Icons.play_arrow_rounded),
                  ('download', 'Download', Icons.download_rounded),
                  ('share', 'Share', Icons.share_outlined),
                ],
                (
                  'open',
                  ready ? 'Details' : 'Open',
                  Icons.info_outline_rounded,
                ),
                // A running request is cancelled on its own page.
                if (job.status != VideoStatus.processing)
                  ('delete', 'Delete', Icons.delete_outline_rounded),
              ])
                ListTile(
                  leading: Icon(
                    icon,
                    color: key == 'delete' ? mvRed : vh.brandBlue,
                  ),
                  title: Text(label),
                  onTap: () => Navigator.of(sheet).pop(key),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'play' || 'share':
        _openVideo(context, choice!, job);
      case 'download':
        await showMvDownload(context, job);
      case 'open':
        _open(job);
      case 'delete':
        await _delete(context, ref, job);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(musicVideoControllerProvider);
    final all =
        widget.previewEmpty ? const <VideoJob>[] : state.library;
    int count(VideoStatus status) =>
        all.where((j) => j.status == status).length;
    final words = _search.text.trim().toLowerCase();
    final shown = [
      for (final job in all)
        if ((_status == null || job.status == _status) &&
            '${job.title} ${job.setup.track.title}'
                .toLowerCase()
                .contains(words))
          job,
    ];

    return MvPage(
      title: 'My Music Videos',
      subtitle: 'Your generated videos',
      action: all.isEmpty
          ? 'History'
          : _searching
              ? 'Close'
              : 'Search',
      onAction: all.isEmpty
          ? () => context.push(Routes.musicVideoHistory)
          : _toggleSearch,
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final (label, status, number) in [
              ('All', null, all.length),
              (
                'Completed',
                VideoStatus.completed,
                count(VideoStatus.completed),
              ),
              (
                'Processing',
                VideoStatus.processing,
                count(VideoStatus.processing),
              ),
              ('Failed', VideoStatus.failed, count(VideoStatus.failed)),
            ])
              MvChip(
                label: '$label · $number',
                height: 24,
                selected: _status == status,
                onTap: () => setState(() => _status = status),
              ),
          ],
        ),
        if (_searching) ...[
          const SizedBox(height: 8),
          MvField(
            controller: _search,
            hint: 'Search your videos',
            icon: Icons.search_rounded,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
        ],
        const SizedBox(height: 12),
        if (state.load == VideoLoad.loading) ...[
          const MvSkeletonCard(),
          const SizedBox(height: 8),
          const MvSkeletonCard(),
        ] else if (state.load == VideoLoad.offline)
          MvErrorCard.offline(
            onTap: ref.read(musicVideoControllerProvider.notifier).reload,
          )
        else if (all.isEmpty)
          const MvEmptyLibrary()
        else ...[
          if (shown.isEmpty) const _NothingFound(),
          for (final job in shown) ...[
            _VideoCard(
              job,
              onTap: () => _open(job),
              onMore: () => _openMenu(job),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          const MvNote(
            title: 'Stored by Vocalhive',
            icon: Icons.cloud_outlined,
            text: 'Videos are copied to storage when the task completes. Mureka '
                'links expire after 24 hours.',
          ),
          const SizedBox(height: 14),
          MvButton(
            label: 'View Generation History',
            icon: Icons.schedule,
            look: MvLook.blue,
            height: 34,
            size: 8.6,
            onTap: () => context.push(Routes.musicVideoHistory),
          ),
        ],
      ],
    );
  }
}

/// The search or the chosen tab has no videos.
class _NothingFound extends StatelessWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Text(
          'Nothing found.',
          textAlign: TextAlign.center,
          style: mvText(context.vh.textSecondary, 11),
        ),
      );
}

MvPill _statusPill(VideoStatus status) => switch (status) {
      VideoStatus.completed => const MvPill('Completed'),
      VideoStatus.processing => const MvPill(
          'Processing',
          color: mvOrange,
          icon: Icons.schedule,
        ),
      VideoStatus.failed => const MvPill(
          'Failed',
          color: mvRed,
          icon: Icons.warning_rounded,
        ),
    };

class _VideoCard extends StatelessWidget {
  const _VideoCard(this.job, {required this.onTap, required this.onMore});
  final VideoJob job;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final line = switch (job.status) {
      VideoStatus.completed => '${videoDate(job.when)} · ${job.resolution} · '
          '${job.ratio} · ${job.lengthText}',
      VideoStatus.processing => 'Started ${videoDateTime(job.started)}',
      VideoStatus.failed => '${videoDate(job.when)} · ${job.lengthText}',
    };
    return MvCard(
      minHeight: 86,
      padding: const EdgeInsets.fromLTRB(7, 7, 4, 7),
      onTap: onTap,
      child: Row(
        children: [
          MvPoster(job, width: 112, height: 66, glow: 40, play: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mvText(vh.textPrimary, 8.7, mvBold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Music: ${job.setup.track.titleAndLength}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mvText(vh.textSecondary, 7.5),
                ),
                const SizedBox(height: 4),
                Text(
                  line,
                  style: mvText(vh.textPrimary, 7.1, FontWeight.w500),
                ),
                const SizedBox(height: 9),
                _statusPill(job.status),
              ],
            ),
          ),
          // Beside the title, not in the middle of the card.
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: IconButton(
              tooltip: 'Options for ${job.title}',
              onPressed: onMore,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 30),
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(Icons.more_horiz, size: 18, color: vh.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
