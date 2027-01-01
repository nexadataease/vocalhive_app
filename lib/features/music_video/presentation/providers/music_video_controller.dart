// Music Video Generator state machine (M01-M24).
// workspace/settings -> confirmation -> (insufficient balance) -> processing -> completed/failed.
// No AI call is made: results are demo placeholders. Coins are debited from the wallet.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/music_video_seed.dart';

enum VideoStep { workspace, confirmation, insufficient, processing, completed, failed }

class GeneratedVideo {
  const GeneratedVideo({
    required this.id,
    required this.title,
    required this.style,
    required this.aspect,
    required this.durationSec,
    required this.cost,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String style;
  final String aspect;
  final int durationSec;
  final int cost;
  final String createdAt;
}

class VideoGenState {
  const VideoGenState({
    this.step = VideoStep.workspace,
    this.trackId = 'm1',
    this.style = 'Cinematic',
    this.aspect = '9:16',
    this.durationSec = 30,
    this.videos = const [],
    this.error,
  });

  final VideoStep step;
  final String trackId;
  final String style;
  final String aspect;
  final int durationSec;
  final List<GeneratedVideo> videos;
  final String? error;

  int get cost => VideoGenSeed.costFor(durationSec);

  MusicTrack get track => VideoGenSeed.tracks.firstWhere(
        (t) => t.id == trackId,
        orElse: () => VideoGenSeed.tracks.first,
      );

  VideoGenState copyWith({
    VideoStep? step,
    String? trackId,
    String? style,
    String? aspect,
    int? durationSec,
    List<GeneratedVideo>? videos,
    String? error,
    bool clearError = false,
  }) {
    return VideoGenState(
      step: step ?? this.step,
      trackId: trackId ?? this.trackId,
      style: style ?? this.style,
      aspect: aspect ?? this.aspect,
      durationSec: durationSec ?? this.durationSec,
      videos: videos ?? this.videos,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final musicVideoControllerProvider =
    NotifierProvider<MusicVideoController, VideoGenState>(MusicVideoController.new);

class MusicVideoController extends Notifier<VideoGenState> {
  @override
  VideoGenState build() => const VideoGenState();

  void setTrack(String id) => state = state.copyWith(trackId: id, clearError: true);
  void setStyle(String style) => state = state.copyWith(style: style);
  void setAspect(String aspect) => state = state.copyWith(aspect: aspect);
  void setDuration(int sec) => state = state.copyWith(durationSec: sec);

  /// Settings -> confirmation.
  void review() => state = state.copyWith(step: VideoStep.confirmation, clearError: true);

  /// Confirmation -> processing when the balance covers the cost, otherwise insufficient.
  bool confirm() {
    final wallet = ref.read(walletControllerProvider.notifier);
    final coins = ref.read(walletControllerProvider).coins;
    if (coins < state.cost) {
      state = state.copyWith(
        step: VideoStep.insufficient,
        error: 'You need ${state.cost} V-Coins for this video. You have $coins.',
      );
      return false;
    }
    if (!wallet.spendCoins(state.cost, reason: 'Music video · ${state.track.title}')) return false;
    state = state.copyWith(
      step: VideoStep.processing,
      clearError: true,
    );
    return true;
  }

  /// Processing -> completed. Adds the video to the library.
  void complete() {
    final track = state.track;
    final video = GeneratedVideo(
      id: 'v-${DateTime.now().millisecondsSinceEpoch}',
      title: '${track.title} · ${state.style}',
      style: state.style,
      aspect: state.aspect,
      durationSec: state.durationSec,
      cost: state.cost,
      createdAt: 'Just now',
    );
    state = state.copyWith(
      step: VideoStep.completed,
      videos: [video, ...state.videos],
      clearError: true,
    );
  }

  /// Processing -> failed. Refunds the coins.
  void fail([String message = 'Generation failed. Your V-Coins were refunded.']) {
    final wallet = ref.read(walletControllerProvider.notifier);
    wallet.creditCoins(state.cost, reason: 'Refund · failed music video');
    state = state.copyWith(step: VideoStep.failed, error: message);
  }

  /// Retry from a failed state.
  bool retry() {
    state = state.copyWith(step: VideoStep.confirmation, clearError: true);
    return confirm();
  }

  /// Back to the workspace (M01-M09).
  void startOver() => state = state.copyWith(step: VideoStep.workspace, clearError: true);
}
