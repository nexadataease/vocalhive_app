// Music Video Generator — Figma: M01 to M08 (390 x 844).
// Results and My Music Videos are in mv_result_screens.dart, the popups in
// mv_sheets.dart.
import 'package:file_selector/file_selector.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/vh_media.dart';
import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/music_video_seed.dart';
import '../../domain/music_video.dart';
import '../providers/music_video_controller.dart';
import 'mv_sheets.dart';
import 'mv_widgets.dart';

// M01 · Music Video Generator.
class MusicVideoScreen extends ConsumerWidget {
  const MusicVideoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final controller = ref.read(musicVideoControllerProvider.notifier);

    void createVideo() {
      controller.setKind(VideoKind.music);
      context.push(Routes.musicVideoCreate);
    }

    void createLyrics() {
      controller.setKind(VideoKind.lyrics);
      context.push(Routes.musicVideoLyrics);
    }

    return MvPage(
      title: 'Music Video Generator',
      subtitle: 'AI music videos from your songs',
      action: 'History',
      onAction: () => context.push(Routes.musicVideoHistory),
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 104),
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
          decoration: BoxDecoration(
            gradient: mvHero,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Turn Your Music Into Visual Magic',
                      style: mvText(Colors.white, 12.8, mvBold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Create stunning AI-powered music videos from your music '
                      'using Vocalhive.',
                      style: mvText(mvHeroSub, 7.8).copyWith(height: 1.25),
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      width: 152,
                      child: MvButton(
                        label: 'Start Creating',
                        icon: Icons.auto_awesome,
                        height: 28,
                        size: 8.8,
                        onTap: createVideo,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const _HeroFilm(),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 42,
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Row(
            children: [
              const MvCoin(24),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vocalhive Coin Wallet',
                      style: mvText(vh.textSecondary, 7.3),
                    ),
                    Text(
                      mvCoins(coins),
                      style: mvText(vh.textPrimary, 10.4, mvBold),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 92,
                child: MvButton(
                  label: 'View Wallet',
                  look: MvLook.blue,
                  height: 24,
                  size: 7.8,
                  onTap: () => context.push(Routes.wallet),
                ),
              ),
            ],
          ),
        ),
        const MvHeading('Choose how to create', note: 'Mureka video API'),
        _ModeCard(
          colors: const (Color(0xFF7C3AED), Color(0xFF1E40AF)),
          title: 'Music Video',
          details: 'Turn a song or audio into a full AI video.',
          tags: const ['Song', 'Upload', 'Audio URL'],
          footer: 'Prompt · reference images · subtitles',
          onTap: createVideo,
        ),
        const SizedBox(height: 10),
        _ModeCard(
          colors: const (Color(0xFFF59E0B), Color(0xFFEA580C)),
          title: 'Lyrics Video',
          details: 'Animated lyric layouts on a cover or background.',
          tags: const ['7 layouts', '4 ratios'],
          onTap: createLyrics,
        ),
        const MvHeading('Supported by the Mureka video API'),
        for (final pair in const [
          [
            (
              CupertinoIcons.music_note_2,
              Color(0xFF1558E8),
              'Song · upload · URL',
              'Three audio input types',
            ),
            (
              Icons.image_outlined,
              Color(0xFF7C3AED),
              'First & last frame, refs',
              'Images, character, video',
            ),
          ],
          [
            (
              Icons.article_outlined,
              mvOrange,
              'Lyric subtitles',
              'Toggle on or off per video',
            ),
            (
              Icons.tune,
              Color(0xFF0891B2),
              '9:16 to 16:9 · up to 4K',
              'Ratio, resolution by model',
            ),
          ],
        ]) ...[
          Row(
            spacing: 6,
            children: [
              for (final (icon, color, title, details) in pair)
                Expanded(
                  child: MvCard(
                    minHeight: 52,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                    child: Row(
                      children: [
                        MvIconDot(icon, color: color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: mvText(vh.textPrimary, 8, mvBold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                details,
                                style: mvText(vh.textSecondary, 7),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 10),
        const MvNote(
          title: 'Two Mureka video endpoints',
          text: 'Music Video /v1/video/generate · '
              'Lyrics Video /v1/lyrics-video/generate.',
          minHeight: 44,
        ),
        // For the team only: this button is not in the released app.
        if (kDebugMode)
          TextButton(
            onPressed: () => context.push(Routes.musicVideoStates),
            child: Text(
              'Test builds only: loading and error states',
              style: mvText(vh.textSecondary, 8.4, mvSemi),
            ),
          ),
      ],
    );
  }
}

/// Film icon in a pale circle with a gold star.
class _HeroFilm extends StatelessWidget {
  const _HeroFilm();

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 84,
        height: 84,
        child: Stack(
          children: [
            Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.film,
                size: 32,
                color: Colors.white,
              ),
            ),
            const Positioned(
              right: 0,
              top: 6,
              child: Icon(
                Icons.auto_awesome,
                size: 14,
                color: Color(0xFFFFC24A),
              ),
            ),
          ],
        ),
      );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.colors,
    required this.title,
    required this.details,
    required this.tags,
    required this.onTap,
    this.footer,
  });
  final VideoColors colors;
  final String title;
  final String details;
  final List<String> tags;
  final String? footer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return MvCard(
      minHeight: 78,
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 9),
      onTap: onTap,
      child: Row(
        children: [
          MvArt(colors, size: 56, icon: null),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: mvText(vh.textPrimary, 10.6, mvBold)),
                const SizedBox(height: 2),
                Text(details, style: mvText(vh.textSecondary, 7.8)),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final tag in tags)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: vh.bgSurfaceBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tag,
                          style: mvText(vh.brandBlue, 6.9, mvBold),
                        ),
                      ),
                  ],
                ),
                if (footer case final text?) ...[
                  const SizedBox(height: 7),
                  Text(text, style: mvText(vh.textSecondary, 7.2)),
                ],
              ],
            ),
          ),
          Icon(CupertinoIcons.chevron_right, size: 14, color: vh.brandBlue),
        ],
      ),
    );
  }
}

// M02 · Create Music Video.
class CreateMusicVideoScreen extends ConsumerStatefulWidget {
  const CreateMusicVideoScreen({super.key});

  @override
  ConsumerState<CreateMusicVideoScreen> createState() =>
      _CreateMusicVideoScreenState();
}

class _CreateMusicVideoScreenState
    extends ConsumerState<CreateMusicVideoScreen> {
  late final _prompt = TextEditingController(text: _setup.prompt);
  var _idea = 0;

  VideoSetup get _setup => ref.read(musicVideoControllerProvider).setup;
  MusicVideoController get _controller =>
      ref.read(musicVideoControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Also right when the page is opened by its address.
    Future.microtask(() {
      if (mounted) _controller.setKind(VideoKind.music);
    });
  }

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  void _writeIdea() {
    final text = VideoGenSeed.ideas[_idea++ % VideoGenSeed.ideas.length];
    _prompt.text = text;
    _controller.change((s) => s.copyWith(prompt: text));
  }

  void _reset() {
    _controller.reset();
    _prompt.clear();
  }

  Future<void> _customRange(VideoSetup setup) async {
    final range = await showDialog<(int, int)>(
      context: context,
      builder: (_) => _RangeDialog(
        length: setup.track.seconds!,
        start: setup.clip?.$1 ?? 0,
        end: setup.clip?.$2 ?? setup.track.seconds!,
      ),
    );
    if (range != null) _controller.change((s) => s.copyWith(clip: range));
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final state = ref.watch(musicVideoControllerProvider);
    final setup = state.setup;
    final track = setup.track;
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final after = coins - state.cost;
    final length = track.seconds;
    final pictures = setup.images.keys
        .where((r) => r.index <= ImageRole.reference.index)
        .length;
    final isHalfMinute = setup.clip == (30, 60);

    return MvPage(
      title: 'Create Music Video',
      subtitle: 'Mureka video API · ${setup.model.label}',
      action: 'Reset',
      onAction: _reset,
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final (index, (label, route)) in const [
              ('1 Music', ''),
              ('2 References', Routes.musicVideoReferences),
              ('3 Settings', Routes.musicVideoSettings),
              ('4 Cost', Routes.musicVideoCost),
            ].indexed)
              MvChip(
                label: label,
                selected: index == 0,
                onTap: () {
                  if (route.isNotEmpty) context.push(route);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        MvCard(
          minHeight: 62,
          padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
          onTap: () => context.push(Routes.musicVideoMusic),
          child: Row(
            children: [
              MvArt(track.art, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mvText(vh.textPrimary, 10.4, mvBold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (track.source == TrackSource.studio)
                          'My Studio'
                        else
                          track.sourceName,
                        if (track.genre.isNotEmpty) track.genre,
                        if (track.length.isNotEmpty) track.length,
                      ].join(' · '),
                      style: mvText(vh.textSecondary, 7.6),
                    ),
                    const SizedBox(height: 5),
                    const MvPill('Selected'),
                  ],
                ),
              ),
              Text('Change', style: mvText(vh.brandBlue, 8.4, mvBold)),
            ],
          ),
        ),
        MvHeading(
          'Clip range',
          note: setup.clip == null
              ? track.length
              : '${videoClock(setup.clip!.$1)} – ${videoClock(setup.clip!.$2)}',
        ),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            MvChip(
              label: 'Full track',
              selected: setup.clip == null,
              onTap: () =>
                  _controller.change((s) => s.copyWith(fullTrack: true)),
            ),
            if (length != null) ...[
              if (length >= 60)
                MvChip(
                  label: '0:30 – 1:00',
                  selected: isHalfMinute,
                  onTap: () =>
                      _controller.change((s) => s.copyWith(clip: (30, 60))),
                ),
              MvChip(
                label: 'Custom range',
                selected: setup.clip != null && !isHalfMinute,
                onTap: () => _customRange(setup),
              ),
            ],
          ],
        ),
        const MvHeading('Visual direction', note: 'Optional'),
        Stack(
          children: [
            MvField(
              controller: _prompt,
              hint: VideoGenSeed.ideas.first,
              minLines: 4,
              maxLines: 6,
              maxLength: VideoSetup.promptLimit,
              trailing: const SizedBox(width: 34),
              onChanged: (text) =>
                  _controller.change((s) => s.copyWith(prompt: text)),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: 'Write an idea for me',
                onPressed: _writeIdea,
                constraints:
                    const BoxConstraints.tightFor(width: 36, height: 30),
                padding: EdgeInsets.zero,
                icon: Icon(Icons.auto_awesome, size: 13, color: vh.brandBlue),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 8,
              child: IgnorePointer(
                child: Text(
                  '${setup.prompt.length} / ${VideoSetup.promptLimit}',
                  style: mvText(vh.textPrimary, 7, mvSemi),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        MvCard(
          minHeight: 30,
          color: mvDark(context) ? vh.bgSurfaceBlue : const Color(0xFFF3F6FD),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          onTap: () => context.push(Routes.musicVideoReferences),
          child: Row(
            children: [
              Icon(Icons.image_outlined, size: 13, color: vh.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  setup.background.isEmpty
                      ? 'Background: not set'
                      : 'Background: ${setup.background}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mvText(vh.textSecondary, 8.2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 8,
          children: [
            for (final (icon, title, details, onTap) in [
              (
                Icons.image_outlined,
                'Images',
                pictures == 0 ? '3 roles' : '$pictures added',
                () {
                  context.push(Routes.musicVideoReferences);
                },
              ),
              (
                Icons.person,
                'Character',
                'Lip sync ${setup.lipSync ? 'on' : 'off'}',
                () {
                  context.push(Routes.musicVideoReferences);
                },
              ),
              (
                Icons.subtitles_outlined,
                'Subtitles',
                setup.subtitles ? 'Shown' : 'Hidden',
                () {
                  context.push(Routes.musicVideoSettings);
                },
              ),
            ])
              Expanded(
                child: MvCard(
                  minHeight: 44,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  onTap: onTap,
                  child: Row(
                    children: [
                      MvIconDot(icon, size: 22),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: mvText(vh.textPrimary, 7.8, mvBold),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              details,
                              style: mvText(vh.textSecondary, 6.9),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        MvCard(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Settings summary',
                      style: mvText(vh.textPrimary, 8.6, mvBold),
                    ),
                  ),
                  InkWell(
                    onTap: () => context.push(Routes.musicVideoSettings),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Text(
                        'Edit settings',
                        style: mvText(vh.brandBlue, 7.8, mvBold),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              MvRows([
                ('Model', setup.model.label, null),
                ('Aspect ratio', setup.ratio, null),
                ('Resolution', setup.resolution, null),
                ('Duration', '${setup.seconds} s', null),
                ('Output', '${setup.format} · ${setup.audioText}', null),
                ('Subtitles', setup.subtitles ? 'On' : 'Off', null),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: mvCostBox(context),
          child: Row(
            children: [
              const MvCoin(22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated cost · ${mvCoins(state.cost)}',
                      style: mvText(mvCostText(context), 8.8, mvBold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      after < 0
                          ? 'You have ${mvCoins(coins)}'
                          : 'Balance ${mvCoins(coins)} → after '
                              '${mvCoins(after)}',
                      style: mvText(mvCostText(context), 7.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvButton(
          label: 'Generate Music Video · ${mvCoins(state.cost)}',
          icon: Icons.auto_awesome,
          height: 44,
          onTap: () => startMusicVideo(context, ref),
        ),
        const SizedBox(height: 8),
        MvButtonPair(
          leftFlex: 1,
          rightFlex: 1,
          gap: 12,
          left: MvButton(
            label: 'Save Draft',
            icon: Icons.folder,
            look: MvLook.blue,
            height: 30,
            size: 8.4,
            onTap: () => mvNotice(
              context,
              'Your draft is kept until you close the app.',
            ),
          ),
          right: MvButton(
            label: 'My Videos',
            icon: CupertinoIcons.film,
            look: MvLook.blue,
            height: 30,
            size: 8.4,
            onTap: () => context.push(Routes.musicVideoLibrary),
          ),
        ),
      ],
    );
  }
}

/// Chooses a part of the song.
class _RangeDialog extends StatefulWidget {
  const _RangeDialog({
    required this.length,
    required this.start,
    required this.end,
  });
  final int length;
  final int start;
  final int end;

  @override
  State<_RangeDialog> createState() => _RangeDialogState();
}

class _RangeDialogState extends State<_RangeDialog> {
  late var _range = RangeValues(
    widget.start.toDouble(),
    widget.end.toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final start = _range.start.round();
    final end = _range.end.round();
    return AlertDialog(
      backgroundColor: vh.bgBase,
      title: Text('Custom range', style: mvText(vh.textPrimary, 15, mvBold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${videoClock(start)} – ${videoClock(end)}',
            style: mvText(vh.brandBlue, 16, mvBold),
          ),
          RangeSlider(
            values: _range,
            max: widget.length.toDouble(),
            divisions: widget.length,
            activeColor: vh.brandBlue,
            onChanged: (range) => setState(() => _range = range),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: end - start < 5
              ? null
              : () => Navigator.of(context).pop((start, end)),
          child: const Text('Use this part'),
        ),
      ],
    );
  }
}

// M03 · Select Music.
class SelectMusicScreen extends ConsumerStatefulWidget {
  const SelectMusicScreen({super.key});

  @override
  ConsumerState<SelectMusicScreen> createState() => _SelectMusicScreenState();
}

class _SelectMusicScreenState extends ConsumerState<SelectMusicScreen> {
  final _search = TextEditingController();

  /// Shows only the saved projects.
  var _onlyProjects = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _choose(MusicTrack track) {
    ref.read(musicVideoControllerProvider.notifier).setTrack(track);
    context.canPop() ? context.pop() : context.go(Routes.musicVideoCreate);
  }

  List<MusicTrack> _matching(List<MusicTrack> tracks) {
    final words = _search.text.trim().toLowerCase();
    return [
      for (final t in tracks)
        if ('${t.title} ${t.genre}'.toLowerCase().contains(words)) t,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final chosen =
        ref.watch(musicVideoControllerProvider.select((s) => s.setup.track.id));
    final live = ref.watch(walletControllerProvider.select((w) => w.isLive));
    final songs =
        live ? const <MusicTrack>[] : _matching(VideoGenSeed.tracks);
    final projects =
        live ? const <MusicTrack>[] : _matching(VideoGenSeed.projects);
    void upload({bool url = false}) =>
        context.push('${Routes.musicVideoUpload}${url ? '?mode=url' : ''}');

    return MvPage(
      title: 'Select Music',
      subtitle: 'Choose the audio for your music video',
      action: 'Upload',
      onAction: upload,
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            MvChip(
              label: 'My Studio',
              height: 24,
              selected: !_onlyProjects,
              onTap: () => setState(() => _onlyProjects = false),
            ),
            MvChip(
              label: 'Saved Projects',
              height: 24,
              selected: _onlyProjects,
              onTap: () => setState(() => _onlyProjects = true),
            ),
            MvChip(
              label: 'Upload',
              height: 24,
              selected: false,
              onTap: upload,
            ),
            MvChip(
              label: 'Audio URL',
              height: 24,
              selected: false,
              onTap: () => upload(url: true),
            ),
          ],
        ),
        const SizedBox(height: 8),
        MvField(
          controller: _search,
          hint: 'Search songs and projects',
          icon: Icons.search_rounded,
          background:
              mvDark(context) ? vh.bgSurfaceBlue : const Color(0xFFF3F6FD),
          onChanged: (_) => setState(() {}),
        ),
        if (!_onlyProjects) ...[
          MvHeading('My Studio songs', note: '${songs.length} songs'),
          if (songs.isEmpty) const _NothingFound(),
          for (final track in songs) ...[
            _TrackRow(
              track: track,
              selected: track.id == chosen,
              onTap: () => _choose(track),
            ),
            const SizedBox(height: 6),
          ],
        ],
        MvHeading(
          'Saved projects',
          note: _onlyProjects ? null : 'View all',
          onNote: () => setState(() => _onlyProjects = true),
        ),
        if (projects.isEmpty) const _NothingFound(),
        for (final track in projects) ...[
          _TrackRow(
            track: track,
            selected: track.id == chosen,
            onTap: () => _choose(track),
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 6),
        const MvNote(
          title: 'Older songs? Use Upload audio',
          text: 'Mureka accepts songs generated in the last month. For older '
              'songs, upload MP3 or M4A (max 10 MB) or paste a public audio '
              'URL.',
          minHeight: 58,
        ),
        const SizedBox(height: 16),
        Text(
          'Tap a song to use it in the workspace.',
          textAlign: TextAlign.center,
          style: mvText(vh.textPrimary, 7.8, mvSemi),
        ),
      ],
    );
  }
}

class _NothingFound extends StatelessWidget {
  const _NothingFound();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          'Nothing found.',
          style: mvText(context.vh.textSecondary, 9),
        ),
      );
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.track,
    required this.selected,
    required this.onTap,
  });
  final MusicTrack track;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final isSong = track.source == TrackSource.studio;
    return MvCard(
      minHeight: 50,
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          MvArt(
            track.art,
            icon: isSong ? CupertinoIcons.music_note_2 : Icons.folder,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(track.title, style: mvText(vh.textPrimary, 9.2, mvBold)),
                const SizedBox(height: 3),
                Text(
                  '${track.genre} · ${track.length} · ${track.made}',
                  style: mvText(vh.textSecondary, 7.5),
                ),
              ],
            ),
          ),
          if (selected)
            const MvPill('Selected')
          else if (isSong)
            Semantics(
              button: true,
              label: 'Listen to ${track.title}',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => mvNotice(
                  context,
                  'This sample song has no audio to play yet.',
                ),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: MvIconDot(
                    Icons.play_arrow_rounded,
                    size: 24,
                    iconSize: 15,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// M04 · Upload Audio.
class UploadAudioScreen extends ConsumerStatefulWidget {
  const UploadAudioScreen({super.key, this.startWithUrl = false});
  final bool startWithUrl;

  @override
  ConsumerState<UploadAudioScreen> createState() => _UploadAudioScreenState();
}

class _UploadAudioScreenState extends ConsumerState<UploadAudioScreen> {
  static const _maxBytes = 10 * 1024 * 1024;

  final _url = TextEditingController();
  final _urlFocus = FocusNode();
  late var _useUrl = widget.startWithUrl;
  MusicTrack? _track;
  var _details = '';

  @override
  void dispose() {
    _url.dispose();
    _urlFocus.dispose();
    super.dispose();
  }

  MusicTrack _make(String name, TrackSource source, String path) => MusicTrack(
        id: 'up-${DateTime.now().microsecondsSinceEpoch}',
        title: name,
        source: source,
        path: path,
        art: VideoGenSeed.uploadArt,
        poster: VideoGenSeed.uploadPoster,
      );

  Future<void> _chooseFile() async {
    const audio = XTypeGroup(
      label: 'Audio',
      extensions: ['mp3', 'm4a'],
      mimeTypes: ['audio/mpeg', 'audio/mp4', 'audio/x-m4a'],
      uniformTypeIdentifiers: ['public.mp3', 'public.mpeg-4-audio'],
    );
    try {
      final file = await openFile(acceptedTypeGroups: const [audio]);
      if (file == null) return;
      final bytes = await file.length();
      if (!mounted) return;
      final name = file.name;
      final ending = name.toLowerCase();
      if (!ending.endsWith('.mp3') && !ending.endsWith('.m4a')) {
        mvNotice(context, 'Choose an MP3 or M4A file.');
        return;
      }
      if (bytes > _maxBytes) {
        mvNotice(context, 'This file is larger than 10 MB.');
        return;
      }
      setState(() {
        _track = _make(name, TrackSource.upload, file.path);
        _details = '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB · Audio · '
            'Ready';
      });
    } on PlatformException {
      if (mounted) mvNotice(context, 'Could not open your files. Try again.');
    }
  }

  void _addUrl() {
    final text = _url.text.trim();
    if (!isPublicUrl(text)) {
      mvNotice(context, 'Paste a full address that starts with https://');
      return;
    }
    FocusScope.of(context).unfocus();
    final parts = Uri.parse(text).pathSegments;
    final name = parts.isEmpty || parts.last.isEmpty
        ? Uri.parse(text).host
        : parts.last;
    setState(() {
      _track = _make(name, TrackSource.url, text);
      _details = 'Public audio URL · Ready';
    });
  }

  bool get _isLyrics => ref.read(musicVideoControllerProvider).setup.isLyrics;

  void _next() {
    final track = _track;
    if (track == null) {
      mvNotice(context, 'Add an audio file or a URL first.');
      return;
    }
    ref.read(musicVideoControllerProvider.notifier).setTrack(track);
    context.push(
      _isLyrics ? Routes.musicVideoLyrics : Routes.musicVideoReferences,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final dark = mvDark(context);
    return MvPage(
      title: 'Upload Audio',
      subtitle: 'MP3 or M4A · maximum 10 MB',
      action: 'Help',
      onAction: () => context.push(Routes.settingsHelp),
      bottom: MvButtonPair(
        left: MvButton(
          label: 'Back',
          look: MvLook.pale,
          height: 38,
          onTap: () => context.canPop()
              ? context.pop()
              : context.go(Routes.musicVideoMusic),
        ),
        right: MvButton(
          label: _isLyrics
              ? 'Continue to Lyrics Video'
              : 'Continue to References',
          height: 38,
          onTap: _next,
        ),
      ),
      children: [
        Wrap(
          spacing: 5,
          children: [
            MvChip(
              label: 'Upload File',
              height: 24,
              selected: !_useUrl,
              onTap: () => setState(() => _useUrl = false),
            ),
            MvChip(
              label: 'Audio URL',
              height: 24,
              selected: _useUrl,
              onTap: () {
                setState(() => _useUrl = true);
                _urlFocus.requestFocus();
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 156,
          color: dark ? vh.bgSurface : const Color(0xFFF5F7FC),
          borderColor: dark ? vh.border : const Color(0xFFC3D0EE),
          onTap: _chooseFile,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const MvIconDot(
                  Icons.file_upload_outlined,
                  size: 46,
                  iconSize: 22,
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap to upload audio',
                  style: mvText(vh.textPrimary, 9.8, mvBold),
                ),
                const SizedBox(height: 4),
                Text(
                  'MP3 or M4A · up to 10 MB',
                  style: mvText(vh.textSecondary, 7.6),
                ),
                const SizedBox(height: 11),
                Container(
                  width: 112,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: vh.bgBase,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    'Choose File',
                    style: mvText(vh.brandBlue, 8.4, mvBold),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_track case final track?) ...[
          const SizedBox(height: 12),
          MvCard(
            minHeight: 48,
            color: dark
                ? mvGreen.withValues(alpha: 0.16)
                : const Color(0xFFF2FBF6),
            borderColor: const Color(0xFFA5DDC2),
            padding: const EdgeInsets.fromLTRB(10, 7, 20, 7),
            child: Row(
              children: [
                const MvIconDot(
                  CupertinoIcons.music_note_2,
                  size: 28,
                  color: Colors.white,
                  background: mvGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: mvText(vh.textPrimary, 8.6, mvBold),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _details,
                        style: mvText(vh.textSecondary, 7.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const MvPill('Added'),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        MvCard(
          minHeight: 102,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Audio requirements',
                style: mvText(vh.textPrimary, 8.6, mvBold),
              ),
              const SizedBox(height: 2),
              for (final line in const [
                'Format: MP3 or M4A',
                'Maximum size: 10 MB',
                'Sent to Mureka as purpose audio',
                'Public audio URL (HTTP or HTTPS) also accepted',
              ])
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 4, 0, 4),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: vh.brandBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(line, style: mvText(vh.textSecondary, 7.8)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(child: Divider(height: 1, color: vh.border)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'or use a public audio URL',
                style: mvText(vh.textPrimary, 7.4, mvSemi),
              ),
            ),
            Expanded(child: Divider(height: 1, color: vh.border)),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: MvField(
                controller: _url,
                focusNode: _urlFocus,
                hint: 'https://…/track.mp3',
                icon: Icons.link_rounded,
                keyboard: TextInputType.url,
                onSubmitted: (_) => _addUrl(),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 90,
              child: MvButton(
                label: 'Use URL',
                look: MvLook.blue,
                height: 36,
                size: 8.4,
                onTap: _addUrl,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const MvNote(
          title: 'How the upload works',
          icon: Icons.verified_user,
          text: 'Vocalhive sends the file to Mureka (files/upload) and keeps '
              'the returned upload_audio_id. The app never holds the API key.',
          minHeight: 58,
        ),
      ],
    );
  }
}

// M05 · Visual References.
class VisualReferencesScreen extends ConsumerStatefulWidget {
  const VisualReferencesScreen({super.key});

  @override
  ConsumerState<VisualReferencesScreen> createState() =>
      _VisualReferencesScreenState();
}

class _VisualReferencesScreenState
    extends ConsumerState<VisualReferencesScreen> {
  late final _background = TextEditingController(text: _setup.background);
  late final _video = TextEditingController(text: _setup.referenceVideo);

  VideoSetup get _setup => ref.read(musicVideoControllerProvider).setup;
  MusicVideoController get _controller =>
      ref.read(musicVideoControllerProvider.notifier);

  @override
  void dispose() {
    _background.dispose();
    _video.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageRole role) async {
    final photos = await pickPhotos(context);
    if (photos.isEmpty || !mounted) return;
    if (_controller.setImage(role, photos.first)) {
      mvNotice(
        context,
        role == ImageRole.reference
            ? 'First and last frame were removed. They cannot be mixed with a '
                'reference image.'
            : 'The reference image was removed. It cannot be mixed with first '
                'and last frame.',
      );
    }
  }

  Future<void> _addCharacter(String current) async {
    final url = await askMvText(
      context,
      title: 'Character image',
      initial: current,
      hint: 'https://…/character-01.png',
      action: 'Use',
      check: (text) => isPublicUrl(text)
          ? null
          : 'Paste a full address that starts with https://',
    );
    if (url != null) _controller.change((s) => s.copyWith(character: url));
  }

  void _clear() {
    _controller.clearReferences();
    _background.clear();
    _video.clear();
  }

  void _next() {
    final video = _video.text.trim();
    if (video.isNotEmpty && !isPublicUrl(video)) {
      mvNotice(context, 'The video address must start with https://');
      return;
    }
    context.push(Routes.musicVideoSettings);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final setup = ref.watch(musicVideoControllerProvider.select((s) => s.setup));
    final character = setup.character;

    return MvPage(
      title: 'Visual References',
      subtitle: 'Images, character and lip sync',
      action: 'Clear',
      onAction: _clear,
      bottom: MvButtonPair(
        left: MvButton(
          label: 'Back',
          look: MvLook.pale,
          height: 38,
          onTap: () => context.canPop()
              ? context.pop()
              : context.go(Routes.musicVideoCreate),
        ),
        right: MvButton(
          label: 'Continue to Settings',
          height: 38,
          onTap: _next,
        ),
      ),
      children: [
        const MvNote(
          title: 'No real faces in Seedance references',
          icon: Icons.warning_rounded,
          warning: true,
          text: 'Seedance 2.0 and 2.5 block reference media with real human '
              'faces. Use preset digital characters or authorised assets.',
          minHeight: 50,
        ),
        const MvHeading('Image roles', note: 'Optional'),
        Row(
          spacing: 4,
          children: [
            for (final role in const [
              ImageRole.firstFrame,
              ImageRole.lastFrame,
              ImageRole.reference,
            ])
              Expanded(
                child: _ImageSlot(
                  role: role,
                  path: setup.images[role],
                  onPick: () => _pick(role),
                  onRemove: () => _controller.removeImage(role),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'First + last frame and reference images cannot be mixed. Pick one '
          'image mode.',
          style: mvText(vh.textSecondary, 7.5),
        ),
        MvHeading(
          'Character',
          note: 'Add URL',
          onNote: () => _addCharacter(character),
        ),
        MvCard(
          minHeight: 48,
          padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
          onTap: () => _addCharacter(character),
          child: Row(
            children: [
              const MvIconDot(Icons.person, color: Color(0xFF7C3AED)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      character.isEmpty
                          ? 'No character'
                          : Uri.parse(character).pathSegments.lastOrNull ??
                              character,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mvText(vh.textPrimary, 8.6, mvBold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      character.isEmpty
                          ? 'Add the public URL of a character image'
                          : 'Character image · public URL',
                      style: mvText(vh.textSecondary, 7.5),
                    ),
                  ],
                ),
              ),
              if (character.isNotEmpty)
                IconButton(
                  tooltip: 'Remove the character',
                  onPressed: () =>
                      _controller.change((s) => s.copyWith(character: '')),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints.tightFor(width: 30, height: 30),
                  style: IconButton.styleFrom(
                    backgroundColor: vh.bgSurfaceBlue,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: vh.textPrimary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        MvCard(
          minHeight: 34,
          padding: const EdgeInsets.fromLTRB(12, 2, 13, 2),
          child: MvSwitchRow(
            icon: Icons.sentiment_satisfied_alt,
            title: 'Lip sync',
            details: 'Needs a clearly visible face',
            value: setup.lipSync,
            onChanged: (on) =>
                _controller.change((s) => s.copyWith(lipSync: on)),
          ),
        ),
        const MvHeading('Background & video reference'),
        MvField(
          controller: _background,
          hint: VideoGenSeed.backgroundIdea,
          background:
              mvDark(context) ? vh.bgSurfaceBlue : const Color(0xFFF3F6FD),
          onChanged: (text) => _controller
              .change((s) => s.copyWith(background: text.trim())),
        ),
        const SizedBox(height: 6),
        if (setup.model.isNewest)
          MvField(
            controller: _video,
            hint: 'Reference video URL (optional · Seedance 2.5)',
            icon: Icons.link_rounded,
            keyboard: TextInputType.url,
            onChanged: (text) => _controller
                .change((s) => s.copyWith(referenceVideo: text.trim())),
          )
        else
          Text(
            'A reference video works with Seedance 2.5 only.',
            style: mvText(vh.textSecondary, 7.8),
          ),
        const SizedBox(height: 12),
        const MvNote(
          title: 'Mapped to the Mureka content array',
          text: 'Each image becomes image_url with role first_frame, '
              'last_frame or reference_image. Characters go in the character '
              'list.',
          minHeight: 56,
        ),
      ],
    );
  }
}

class _ImageSlot extends StatelessWidget {
  const _ImageSlot({
    required this.role,
    required this.path,
    required this.onPick,
    required this.onRemove,
  });
  final ImageRole role;
  final String? path;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return MvCard(
      minHeight: 90,
      padding: const EdgeInsets.all(7),
      selected: path != null,
      onTap: onPick,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 50,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: mvDark(context)
                      ? vh.bgSurfaceBlue
                      : const Color(0xFFF5F7FC),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: vh.border),
                ),
                child: path == null
                    ? Icon(Icons.add_rounded, size: 17, color: vh.brandBlue)
                    : VhMediaImage(
                        path!,
                        width: double.infinity,
                        height: 50,
                        cacheWidth: 400,
                      ),
              ),
              if (path != null)
                Positioned(
                  top: -2,
                  right: 4,
                  child: Semantics(
                    button: true,
                    label: 'Remove ${role.label.toLowerCase()}',
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: onRemove,
                      child: const MvIconDot(
                        Icons.close_rounded,
                        size: 18,
                        iconSize: 12,
                        color: Colors.white,
                        background: mvGreen,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 5),
          Text(role.label, style: mvText(vh.textPrimary, 7.7, mvBold)),
          const SizedBox(height: 3),
          Text(
            path == null ? 'Add image' : 'Replace',
            style: mvText(vh.brandBlue, 7, mvBold),
          ),
        ],
      ),
    );
  }
}

// M06 · Generation Settings.
class GenerationSettingsScreen extends ConsumerWidget {
  const GenerationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final setup = ref.watch(musicVideoControllerProvider.select((s) => s.setup));
    final controller = ref.read(musicVideoControllerProvider.notifier);
    void change(VideoSetup Function(VideoSetup s) edit) =>
        controller.change(edit);

    Widget modelCard(VideoModel model) => Expanded(
          child: MvCard(
            minHeight: 44,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            selected: setup.model == model,
            onTap: () => controller.setModel(model),
            child: Row(
              children: [
                MvRadio(setup.model == model),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        model.label,
                        style: mvText(vh.textPrimary, 8.6, mvBold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        model.details,
                        style: mvText(vh.textSecondary, 7),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

    Widget label(String text, [String? note, Color? color]) => Padding(
          padding: const EdgeInsets.only(top: 9, bottom: 5),
          child: Row(
            children: [
              Expanded(child: Text(text, style: mvText(vh.textSecondary, 7.9))),
              if (note != null)
                Text(
                  note,
                  style: mvText(color ?? vh.textPrimary, 7.1, mvSemi),
                ),
              const SizedBox(width: 7),
            ],
          ),
        );

    Widget chips(List<Widget> children) =>
        Wrap(spacing: 5, runSpacing: 5, children: children);

    return MvPage(
      title: 'Generation Settings',
      subtitle: 'Only settings the Mureka video API supports',
      action: 'Defaults',
      onAction: controller.defaultSettings,
      bottom: MvButtonPair(
        left: MvButton(
          label: 'Back',
          look: MvLook.pale,
          onTap: () => context.canPop()
              ? context.pop()
              : context.go(Routes.musicVideoCreate),
        ),
        right: MvButton(
          label: 'Continue to Cost',
          icon: Icons.arrow_forward_rounded,
          onTap: () => context.push(Routes.musicVideoCost),
        ),
      ),
      children: [
        MvHeading('Model', note: '${setup.model.label} selected', top: 0),
        Row(
          spacing: 4,
          children: [
            modelCard(VideoModel.seedance25),
            modelCard(VideoModel.seedance20),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          spacing: 4,
          children: [
            modelCard(VideoModel.seedance20Fast),
            modelCard(VideoModel.seedance20Mini),
          ],
        ),
        const SizedBox(height: 5),
        const MvHeading('Format'),
        label('Aspect ratio'),
        chips([
          for (final ratio in VideoSetup.ratios)
            MvChip(
              label: ratio,
              selected: setup.ratio == ratio,
              onTap: () => change((s) => s.copyWith(ratio: ratio)),
            ),
        ]),
        label('Resolution', '1080p & 4K: Seedance 2.0 only', mvOrange),
        chips([
          for (final size in VideoSetup.allResolutions)
            MvChip(
              label: size,
              selected: setup.resolution == size,
              enabled: setup.model.resolutions.contains(size),
              onTap: () => setup.model.resolutions.contains(size)
                  ? change((s) => s.copyWith(resolution: size))
                  : mvNotice(context, 'Choose Seedance 2.0 to use $size.'),
            ),
        ]),
        label('Duration', 'API field: duration'),
        chips([
          for (final seconds in VideoSetup.lengths)
            MvChip(
              label: '$seconds s',
              selected: setup.seconds == seconds,
              onTap: () => change((s) => s.copyWith(seconds: seconds)),
            ),
        ]),
        label('Output format'),
        chips([
          MvChip(
            label: 'MP4',
            selected: setup.format == 'MP4',
            onTap: () => change((s) => s.copyWith(format: 'MP4')),
          ),
          MvChip(
            label: 'MOV · Seedance 2.5',
            selected: setup.format == 'MOV',
            enabled: setup.model.isNewest,
            onTap: () => setup.model.isNewest
                ? change((s) => s.copyWith(format: 'MOV'))
                : mvNotice(context, 'Choose Seedance 2.5 to use MOV.'),
          ),
        ]),
        const MvHeading('Options'),
        MvCard(
          padding: const EdgeInsets.fromLTRB(12, 0, 13, 0),
          child: Column(
            children: [
              MvSwitchRow(
                icon: Icons.subtitles_outlined,
                title: 'Lyrics subtitles',
                details: 'Burn timed lyrics into the video',
                value: setup.subtitles,
                onChanged: (on) => change((s) => s.copyWith(subtitles: on)),
              ),
              Divider(height: 1, color: vh.border),
              MvSwitchRow(
                icon: Icons.sentiment_satisfied_alt,
                title: 'Lip sync',
                details: 'Match character mouth to vocals',
                value: setup.lipSync,
                onChanged: (on) => change((s) => s.copyWith(lipSync: on)),
              ),
              Divider(height: 1, color: vh.border),
              MvSwitchRow(
                icon: Icons.volume_up,
                title: 'Generate audio',
                details: 'Mono synced audio (default on)',
                value: setup.audio,
                onChanged: (on) => change((s) => s.copyWith(audio: on)),
              ),
              Divider(height: 1, color: vh.border),
              MvSwitchRow(
                icon: Icons.verified_user,
                title: 'Watermark',
                details: 'AI Generated mark, bottom right',
                value: setup.watermark,
                onChanged: (on) => change((s) => s.copyWith(watermark: on)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Advanced: priority 0–9 and the web search tool are available on '
          'Seedance 2.0 series only.',
          style: mvText(vh.textPrimary, 7.1, FontWeight.w500),
        ),
      ],
    );
  }
}

// M07 · Lyrics Video Setup.
class LyricsVideoScreen extends ConsumerStatefulWidget {
  const LyricsVideoScreen({super.key});

  @override
  ConsumerState<LyricsVideoScreen> createState() => _LyricsVideoScreenState();
}

class _LyricsVideoScreenState extends ConsumerState<LyricsVideoScreen> {
  late final _title = TextEditingController(text: _setup.lyricsHeading);
  late final _start = TextEditingController(text: _show(_setup.rangeStart));
  late final _end = TextEditingController(text: _show(_setup.rangeEnd));

  VideoSetup get _setup => ref.read(musicVideoControllerProvider).setup;
  MusicVideoController get _controller =>
      ref.read(musicVideoControllerProvider.notifier);

  String _show(int value) => _setup.byRows ? '$value' : videoClock(value);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) _controller.setKind(VideoKind.lyrics);
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  void _reset() {
    _controller.reset();
    _refill();
  }

  void _refill() {
    _title.text = _setup.lyricsHeading;
    _start.text = _show(_setup.rangeStart);
    _end.text = _show(_setup.rangeEnd);
  }

  void _setMode({required bool rows}) {
    if (rows == _setup.byRows) return;
    _controller.change(
      (s) => s.copyWith(
        byRows: rows,
        rangeStart: rows ? 1 : 12,
        rangeEnd: rows ? 8 : 42,
      ),
    );
    _refill();
  }

  Future<void> _changeSong() async {
    await context.push(Routes.musicVideoMusic);
    if (mounted && _setup.lyricsTitle == null) {
      _title.text = _setup.lyricsHeading;
    }
  }

  Future<void> _pick(ImageRole role) async {
    if (role == ImageRole.cover && _setup.layout == 1) {
      mvNotice(context, 'layout_1 does not support a cover image.');
      return;
    }
    final photos = await pickPhotos(context);
    if (photos.isNotEmpty && mounted) {
      _controller.setImage(role, photos.first);
    }
  }

  void _setLayout(int layout) {
    _controller.change((s) => s.copyWith(layout: layout));
    if (layout == 1) _controller.removeImage(ImageRole.cover);
  }

  void _next() {
    final rows = _setup.byRows;
    int? read(String text) =>
        rows ? int.tryParse(text.trim()) : parseVideoClock(text);
    final start = read(_start.text);
    final end = read(_end.text);
    final length = _setup.track.seconds;
    final error = start == null || end == null
        ? rows
            ? 'Type the first and last row as numbers.'
            : 'Type the times as minutes and seconds, like 0:12.'
        : rows && start < 1
            ? 'Rows start at 1.'
            : end < start || (!rows && end == start)
                ? 'The end must come after the start.'
                : !rows && length != null && end > length
                    ? 'This song ends at ${videoClock(length)}.'
                    : null;
    if (error != null) {
      mvNotice(context, error);
      return;
    }
    _controller.change((s) => s.copyWith(rangeStart: start, rangeEnd: end));
    context.push(Routes.musicVideoCost);
  }

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final setup = ref.watch(musicVideoControllerProvider.select((s) => s.setup));
    final track = setup.track;

    Widget layoutTile(int number) => Expanded(
          child: _LayoutTile(
            number: number,
            selected: setup.layout == number,
            onTap: () => _setLayout(number),
          ),
        );

    Widget picture(ImageRole role, IconData icon, String details) {
      final path = setup.images[role];
      final off = role == ImageRole.cover && setup.layout == 1;
      return Expanded(
        child: Opacity(
          opacity: off ? 0.5 : 1,
          child: MvCard(
            minHeight: 46,
            padding: const EdgeInsets.fromLTRB(8, 7, 6, 7),
            selected: path != null,
            onTap: () => path == null ? _pick(role) : _controller.removeImage(role),
            child: Row(
              children: [
                if (path == null)
                  MvIconDot(icon, size: 22)
                else
                  ClipOval(child: VhMediaImage(path, width: 22, height: 22)),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role.label,
                        style: mvText(vh.textPrimary, 7.8, mvBold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        path == null ? details : 'Added',
                        style: mvText(vh.textSecondary, 6.9),
                      ),
                    ],
                  ),
                ),
                Text(
                  path == null ? 'Add' : 'Remove',
                  style: mvText(vh.brandBlue, 7.6, mvBold),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget rangeBox(String label, TextEditingController text) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: mvText(vh.textSecondary, 7.8)),
              const SizedBox(height: 4),
              MvField(
                controller: text,
                keyboard: setup.byRows
                    ? TextInputType.number
                    : TextInputType.datetime,
              ),
            ],
          ),
        );

    return MvPage(
      title: 'Lyrics Video',
      subtitle: 'Animated lyric layouts · Mureka lyrics video API',
      action: 'Reset',
      onAction: _reset,
      bottom: MvButton(
        label: 'Continue to Cost · ${mvCoins(VideoPricing.lyricsVideo)}',
        icon: Icons.auto_awesome,
        height: 42,
        onTap: _next,
      ),
      children: [
        MvCard(
          minHeight: 50,
          padding: const EdgeInsets.fromLTRB(8, 6, 9, 6),
          onTap: _changeSong,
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
                      style: mvText(vh.textPrimary, 9.3, mvBold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        track.sourceName,
                        if (track.length.isNotEmpty) track.length,
                        if (track.source == TrackSource.studio) 'lyrics ready',
                      ].join(' · '),
                      style: mvText(vh.textSecondary, 7.6),
                    ),
                  ],
                ),
              ),
              Text('Change', style: mvText(vh.brandBlue, 7.9, mvBold)),
            ],
          ),
        ),
        MvHeading('Layout template', note: 'layout_${setup.layout} selected'),
        Row(spacing: 10, children: [for (var i = 1; i <= 4; i++) layoutTile(i)]),
        const SizedBox(height: 6),
        Row(
          spacing: 10,
          children: [
            for (var i = 5; i <= VideoSetup.layouts; i++) layoutTile(i),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          'layout_1 does not support a cover image. Cover and background are '
          'optional.',
          style: mvText(vh.textSecondary, 7.4),
        ),
        const MvHeading('Text & images'),
        MvField(
          controller: _title,
          hint: 'Title on the video',
          maxLength: 100,
          background:
              mvDark(context) ? vh.bgSurfaceBlue : const Color(0xFFF3F6FD),
          trailing: Icon(Icons.edit_outlined, size: 13, color: vh.textSecondary),
          onChanged: (text) =>
              _controller.change((s) => s.copyWith(lyricsTitle: text)),
        ),
        const SizedBox(height: 6),
        Row(
          spacing: 4,
          children: [
            picture(
              ImageRole.cover,
              Icons.image_outlined,
              'Optional · layout_2+',
            ),
            picture(
              ImageRole.background,
              Icons.layers,
              'JPG, PNG, WebP, GIF',
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                'Aspect ratio',
                style: mvText(vh.textSecondary, 7.9),
              ),
            ),
            Expanded(
              child: Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (final ratio in VideoSetup.lyricsRatios)
                    MvChip(
                      label: ratio,
                      selected: setup.lyricsRatio == ratio,
                      onTap: () => _controller
                          .change((s) => s.copyWith(lyricsRatio: ratio)),
                    ),
                ],
              ),
            ),
          ],
        ),
        MvHeading(
          'Lyric range',
          note: setup.byRows ? 'Row numbers' : 'Minutes : seconds',
        ),
        MvCard(
          minHeight: 86,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 5,
                children: [
                  MvChip(
                    label: 'Time range',
                    height: 20,
                    selected: !setup.byRows,
                    onTap: () => _setMode(rows: false),
                  ),
                  MvChip(
                    label: 'Lyric rows',
                    height: 20,
                    selected: setup.byRows,
                    onTap: () => _setMode(rows: true),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                spacing: 14,
                children: [
                  rangeBox(setup.byRows ? 'First row' : 'Start', _start),
                  rangeBox(setup.byRows ? 'Last row' : 'End', _end),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Rows use lyrics_start_row / lyrics_end_row (1-based). Instrumental '
          'songs support time range only.',
          style: mvText(vh.textSecondary, 7),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: MvSwitchRow(
            icon: Icons.person,
            title: 'Show author name',
            details: 'Displayed on the lyrics video',
            value: setup.showAuthor,
            onChanged: (on) =>
                _controller.change((s) => s.copyWith(showAuthor: on)),
          ),
        ),
      ],
    );
  }
}

/// Small drawing of a lyrics layout.
class _LayoutTile extends StatelessWidget {
  const _LayoutTile({
    required this.number,
    required this.selected,
    required this.onTap,
  });
  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final color = selected ? vh.brandBlue : vh.brandBlue.withValues(alpha: 0.2);
    Widget line(double width, double height) => Container(
          width: width,
          height: height,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        );
    final drawing = switch (number) {
      // A cover with two lines next to it.
      2 || 5 => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [line(26, 3), line(20, 3)],
              ),
            ),
          ],
        ),
      // Two large lines.
      3 || 6 => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [line(52, 4), line(40, 4)],
        ),
      // Three thin lines.
      _ => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [line(50, 2.6), line(42, 2.6), line(34, 2.6)],
        ),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: 'layout $number',
      excludeSemantics: true,
      child: MvCard(
        radius: 9,
        padding: EdgeInsets.zero,
        selected: selected,
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Stack(
            children: [
              Positioned(
                left: 7,
                top: 4,
                child: Text(
                  'layout_$number',
                  style: mvText(
                    selected ? vh.brandBlue : vh.textSecondary,
                    6.4,
                    mvBold,
                  ),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                top: 16,
                child: FittedBox(fit: BoxFit.scaleDown, child: drawing),
              ),
              if (selected)
                Positioned(
                  right: 2,
                  top: 2,
                  child: MvIconDot(
                    Icons.check_rounded,
                    size: 15,
                    iconSize: 10,
                    color: Colors.white,
                    background: vh.brandBlue,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// M08 · Cost & Coin Balance.
class VideoCostScreen extends ConsumerWidget {
  const VideoCostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vh = context.vh;
    final state = ref.watch(musicVideoControllerProvider);
    final setup = state.setup;
    final coins = ref.watch(walletControllerProvider.select((w) => w.coins));
    final after = coins - state.cost;
    void buy() => context.push(Routes.studioWallet);

    int price(VideoModel model, String resolution) => VideoPricing.costOf(
          const VideoSetup(track: VideoGenSeed.neonNights)
              .copyWith(model: model, resolution: resolution),
        );

    return MvPage(
      title: 'Cost & Coin Balance',
      subtitle: 'Vocalhive Coin Wallet preview',
      action: 'Buy Coins',
      onAction: buy,
      bottom: MvButtonPair(
        left: MvButton(label: 'Buy Coins', look: MvLook.pale, onTap: buy),
        right: MvButton(
          label: 'Review & Confirm',
          icon: Icons.check_rounded,
          onTap: () => startMusicVideo(context, ref, replace: true),
        ),
      ),
      children: [
        Container(
          height: 80,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: mvHero,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 30,
                top: 6,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const MvCoin(34),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Vocalhive Coin Wallet',
                              style: mvText(mvHeroSub, 7.5),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                mvCoins(coins),
                                style: mvText(Colors.white, 15.8, mvBold),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Available balance',
                              style: mvText(mvHeroSub, 7.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 82,
          padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                setup.orderName,
                style: mvText(vh.textPrimary, 9.6, mvBold),
              ),
              const SizedBox(height: 3),
              Text(
                setup.isLyrics
                    ? '${setup.shortLine} · '
                        '${setup.byRows ? 'rows ${setup.rangeStart} to ${setup.rangeEnd}' : '${videoClock(setup.rangeStart)} – ${videoClock(setup.rangeEnd)}'}'
                    : '${setup.shortLine} · ${setup.format} · '
                        '${setup.audio ? 'Audio on' : 'No audio'} · '
                        'Lyrics subtitles ${setup.subtitles ? 'on' : 'off'}',
                style: mvText(vh.textSecondary, 7.5),
              ),
              const SizedBox(height: 18),
              const MvPill(
                'Sample price',
                color: mvOrange,
                icon: Icons.verified_user,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        MvCard(
          minHeight: 126,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cost breakdown',
                style: mvText(vh.textPrimary, 8.6, mvBold),
              ),
              const SizedBox(height: 5),
              MvRows(
                [
                  ('Available Coin Balance', mvCoins(coins), null),
                  (
                    'Video Generation Cost',
                    '− ${mvCoins(state.cost)}',
                    mvOrange,
                  ),
                  if (after < 0)
                    ('Coins needed', mvCoins(-after), mvRed)
                  else
                    ('Remaining Balance', mvCoins(after), vh.brandBlue),
                ],
                gap: 4.8,
              ),
              const SizedBox(height: 2),
              Divider(height: 1, color: vh.border),
              const SizedBox(height: 8),
              Text(
                '${mvCoins(state.cost)} are held now, then charged when Mureka '
                'accepts the task.',
                style: mvText(vh.textSecondary, 7.1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MvCard(
          minHeight: 98,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sample price list · set by the server',
                style: mvText(vh.textPrimary, 8.4, mvBold),
              ),
              const SizedBox(height: 5),
              MvRows(
                [
                  (
                    'Seedance 2.5 · 720p · 10 s',
                    mvCoins(price(VideoModel.seedance25, '720p')),
                    null,
                  ),
                  (
                    'Seedance 2.0 · 1080p · 10 s',
                    mvCoins(price(VideoModel.seedance20, '1080p')),
                    null,
                  ),
                  (
                    'Seedance 2.0 · 4K · 10 s',
                    mvCoins(price(VideoModel.seedance20, '4K')),
                    null,
                  ),
                  (
                    'Lyrics Video · one layout',
                    mvCoins(VideoPricing.lyricsVideo),
                    null,
                  ),
                ],
                lines: false,
                gap: 2.7,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const MvNote(
          title: 'No duplicate charges',
          icon: Icons.verified_user,
          text: 'One hold per job. Repeated taps return the same job. If '
              'Mureka fails or the task expires, the hold is released or '
              'refunded.',
        ),
      ],
    );
  }
}
