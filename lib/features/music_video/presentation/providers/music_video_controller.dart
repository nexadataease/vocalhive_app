// Music Video Generator state (M01 to M20).
// Nothing is sent to a video service yet: requests finish by themselves after a
// few seconds, without a real video file. Coins come from the demo wallet.
// A signed-in member is refused, so nobody pays for a video that does not exist.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/music_video_seed.dart';
import '../../domain/music_video.dart';

class MusicVideoState {
  const MusicVideoState({
    required this.setup,
    this.jobs = const [],
    this.folders = const [],
    this.load = VideoLoad.ready,
  });

  /// What the person is working on.
  final VideoSetup setup;

  /// Newest first.
  final List<VideoJob> jobs;

  /// Projects: name and details.
  final List<(String, String)> folders;
  final VideoLoad load;

  int get cost => VideoPricing.costOf(setup);

  VideoJob? job(String id) {
    for (final job in jobs) {
      if (job.id == id && !job.isDeleted) return job;
    }
    return null;
  }

  /// My Music Videos.
  List<VideoJob> get library => [
        for (final j in jobs)
          if (j.inLibrary && !j.isDeleted) j,
      ];

  MusicVideoState copyWith({
    VideoSetup? setup,
    List<VideoJob>? jobs,
    List<(String, String)>? folders,
    VideoLoad? load,
  }) =>
      MusicVideoState(
        setup: setup ?? this.setup,
        jobs: jobs ?? this.jobs,
        folders: folders ?? this.folders,
        load: load ?? this.load,
      );
}

enum GenerateResult { started, needCoins, refused }

final musicVideoControllerProvider =
    NotifierProvider<MusicVideoController, MusicVideoState>(
  MusicVideoController.new,
);

class MusicVideoController extends Notifier<MusicVideoState> {
  static const _empty = VideoSetup(track: VideoGenSeed.neonNights);

  /// How long the demo waits before each step.
  static const _steps = [
    Duration(milliseconds: 1200),
    Duration(milliseconds: 2600),
    Duration(seconds: 9),
  ];

  final _timers = <String, List<Timer>>{};
  var _lastNumber = 48213;

  @override
  MusicVideoState build() {
    final live = ref.watch(walletControllerProvider.select((w) => w.isLive));
    ref.onDispose(() {
      for (final id in _timers.keys.toList()) {
        _stop(id);
      }
    });
    return MusicVideoState(
      setup: _empty,
      jobs: live ? const [] : VideoGenSeed.jobs,
      folders: live ? const [] : VideoGenSeed.folders,
    );
  }

  // ------------------------------------------------------------------ Setup

  void change(VideoSetup Function(VideoSetup setup) edit) =>
      state = state.copyWith(setup: edit(state.setup));

  void setTrack(MusicTrack track) =>
      change((s) => s.copyWith(track: track, fullTrack: true));

  void setKind(VideoKind kind) => change((s) => s.copyWith(kind: kind));

  void setModel(VideoModel model) => change((s) => s.withModel(model));

  /// Adds a picture. First and last frame cannot be mixed with a reference
  /// image; returns true when the other ones were removed for that reason.
  bool setImage(ImageRole role, String path) {
    final clash = switch (role) {
      ImageRole.reference => const [ImageRole.firstFrame, ImageRole.lastFrame],
      ImageRole.firstFrame ||
      ImageRole.lastFrame =>
        const [ImageRole.reference],
      _ => const <ImageRole>[],
    };
    final images = {...state.setup.images};
    final before = images.length;
    clash.forEach(images.remove);
    final removed = images.length < before;
    images[role] = path;
    change((s) => s.copyWith(images: images));
    return removed;
  }

  void removeImage(ImageRole role) => change(
        (s) => s.copyWith(images: {...s.images}..remove(role)),
      );

  /// M05 · "Clear".
  void clearReferences() => change(
        (s) => s.copyWith(
          images: {...s.images}
            ..remove(ImageRole.firstFrame)
            ..remove(ImageRole.lastFrame)
            ..remove(ImageRole.reference),
          character: '',
          background: '',
          referenceVideo: '',
        ),
      );

  /// M06 · "Defaults".
  void defaultSettings() => change(
        (s) => s.copyWith(
          model: _empty.model,
          ratio: _empty.ratio,
          resolution: _empty.resolution,
          seconds: _empty.seconds,
          format: _empty.format,
          subtitles: _empty.subtitles,
          lipSync: _empty.lipSync,
          audio: _empty.audio,
          watermark: _empty.watermark,
        ),
      );

  /// Starts again with the same music.
  void reset() => change(
        (s) => VideoSetup(track: s.track, kind: s.kind),
      );

  // ---------------------------------------------------------------- Requests

  /// Takes the coins and starts a video. Asking again with the same choices
  /// while it runs gives the same request, so nobody pays twice.
  (GenerateResult, VideoJob?) generate([VideoSetup? choices]) {
    final setup = choices ?? state.setup;
    for (final job in state.jobs) {
      if (job.status == VideoStatus.processing &&
          identical(job.setup, setup)) {
        return (GenerateResult.started, job);
      }
    }
    final cost = VideoPricing.costOf(setup);
    final wallet = ref.read(walletControllerProvider.notifier);
    if (wallet.refuseWhenLive()) return (GenerateResult.refused, null);
    final paid = wallet.spendCoins(
      cost,
      reason: '${setup.isLyrics ? 'Lyrics' : 'Music'} video · '
          '${setup.track.title}',
    );
    if (!paid) return (GenerateResult.needCoins, null);

    final number = ++_lastNumber;
    final job = VideoJob(
      id: 'MV-$number',
      providerTask: 'demo-task-$number',
      title: setup.isLyrics
          ? setup.lyricsHeading
          : '${setup.track.title} — Official Music Video',
      setup: setup,
      cost: cost,
      status: VideoStatus.processing,
      started: DateTime.now(),
      stage: 0,
    );
    state = state.copyWith(setup: setup, jobs: [job, ...state.jobs]);
    _timers[job.id] = [
      Timer(_steps[0], () => _update(job.id, (j) => j.copyWith(stage: 1))),
      Timer(_steps[1], () => _update(job.id, (j) => j.copyWith(stage: 2))),
      Timer(_steps[2], () => complete(job.id)),
    ];
    return (GenerateResult.started, job);
  }

  void complete(String id) {
    if (state.job(id)?.status != VideoStatus.processing) return;
    _stop(id);
    _update(
      id,
      (j) => j.copyWith(
        status: VideoStatus.completed,
        finished: DateTime.now(),
      ),
    );
  }

  /// Ends a running request and gives the coins back.
  void fail(
    String id, {
    String code = 'generation_failed',
    String text = 'The video could not be made. Please try again.',
  }) {
    final job = state.job(id);
    if (job == null || job.status != VideoStatus.processing) return;
    _stop(id);
    if (!job.isSample) {
      ref.read(walletControllerProvider.notifier).creditCoins(
            job.cost,
            reason: 'Refund · ${job.setup.track.title} video',
          );
    }
    _update(
      id,
      (j) => j.copyWith(
        status: VideoStatus.failed,
        finished: DateTime.now(),
        errorCode: code,
        errorText: text,
      ),
    );
  }

  /// M11 · "Cancel Request".
  void cancel(String id) => fail(
        id,
        code: 'cancelled',
        text: 'You cancelled this request before it was finished.',
      );

  /// The choices for a new try. A length that the model refused is changed.
  VideoSetup retrySetup(VideoJob job) => job.errorCode == 'invalid_parameter' &&
          !job.setup.isLyrics &&
          job.setup.seconds > 8
      ? job.setup.copyWith(seconds: 8)
      : job.setup.copyWith();

  // ------------------------------------------------------------------ Videos

  void rename(String id, String title) {
    if (title.trim().isEmpty) return;
    _update(id, (j) => j.copyWith(title: title.trim()));
  }

  /// Removes the video. Its coins stay in the history.
  void delete(String id) {
    _stop(id);
    _update(id, (j) => j.copyWith(isDeleted: true));
  }

  /// "Try Again" after a connection error. Load the videos from the server
  /// here; until then there is nothing to wait for.
  void reload() => state = state.copyWith(load: VideoLoad.ready);

  /// M16 · Puts the video in a project, which is made when it is new.
  void save(
    String id, {
    required String folder,
    required String title,
    required bool inLibrary,
  }) {
    final known = state.folders.any((f) => f.$1 == folder);
    state = state.copyWith(
      folders: [
        ...state.folders,
        if (!known) (folder, 'Music project'),
      ],
    );
    _update(
      id,
      (j) => j.copyWith(
        title: title.trim().isEmpty ? null : title.trim(),
        project: folder,
        inLibrary: inLibrary,
      ),
    );
  }

  void _update(String id, VideoJob Function(VideoJob job) edit) {
    if (!ref.mounted) return;
    state = state.copyWith(
      jobs: [for (final j in state.jobs) j.id == id ? edit(j) : j],
    );
  }

  void _stop(String id) {
    for (final timer in _timers.remove(id) ?? const <Timer>[]) {
      timer.cancel();
    }
  }
}
