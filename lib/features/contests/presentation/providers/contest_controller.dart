// Contest state: stage selection, votes, favourites, registration (C01-C81).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/vh_contest.dart';
import '../../../../core/network/api_error.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../data/contest_repository.dart';
import '../../data/contest_seed.dart';
import '../../domain/contest_models.dart';

class ContestState {
  const ContestState({
    this.selectedStage = 1,
    this.votes = const {},
    this.favourites = const {},
    this.registered = false,
    this.applied = false,
    this.info = ContestSeed.info,
    this.isLive = false,
    this.loading = false,
    this.error,
  });

  final int selectedStage;
  final Map<String, int> votes;
  final Set<String> favourites;
  final bool registered;
  final bool applied;

  /// The contest on screen: from the backend when [isLive], otherwise demo data.
  final ContestInfo info;
  final bool isLive;
  final bool loading;
  final String? error;

  /// False while loading, after an error, or when no contest is published.
  bool get ready => info.stages.isNotEmpty;

  ContestState copyWith({
    int? selectedStage,
    Map<String, int>? votes,
    Set<String>? favourites,
    bool? registered,
    bool? applied,
    ContestInfo? info,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return ContestState(
      selectedStage: selectedStage ?? this.selectedStage,
      votes: votes ?? this.votes,
      favourites: favourites ?? this.favourites,
      registered: registered ?? this.registered,
      applied: applied ?? this.applied,
      info: info ?? this.info,
      isLive: isLive,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  /// Leaderboard ordered by score then votes, highest first.
  List<LeadershipEntry> get leaderboard {
    final list = info.contestants.map((e) {
      final extra = votes[e.id] ?? 0;
      return LeadershipEntry(
        id: e.id,
        name: e.name,
        title: e.title,
        score: e.score,
        votes: e.votes + extra,
        avatarAsset: e.avatarAsset,
      );
    }).toList();
    list.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.votes.compareTo(a.votes);
    });
    return list;
  }
}

final contestControllerProvider =
    NotifierProvider<ContestController, ContestState>(ContestController.new);

class ContestController extends Notifier<ContestState> {
  @override
  ContestState build() {
    final memberId = ref.watch(currentMemberProvider.select((m) => m?.id));
    _load++; // Drops the answer to a request made for the previous member.
    if (memberId == null) return const ContestState();
    Future.microtask(refresh);
    return const ContestState(info: ContestInfo(), isLive: true, loading: true);
  }

  int _load = 0;

  /// Reloads the contest from the backend. Does nothing with demo data.
  Future<void> refresh() async {
    if (!ref.mounted || !state.isLive) return;
    final load = ++_load;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final info = await ref.read(contestRepositoryProvider).current() ?? const ContestInfo();
      if (!ref.mounted || load != _load) return;
      state = state.copyWith(
        info: info,
        selectedStage: info.currentStage,
        registered: info.registration != null,
        applied: info.registration != null,
        loading: false,
      );
    } catch (e) {
      if (!ref.mounted || load != _load) return;
      state = state.copyWith(
        loading: false,
        error: e is ApiError ? e.userMessage : 'Could not load the contest.',
      );
    }
  }

  /// Sends the application. Throws [ApiError] when the backend refuses it.
  Future<void> register({
    required String displayName,
    required String genre,
    required String email,
    required String phone,
    required String auditionUrl,
  }) async {
    if (!state.isLive) {
      state = state.copyWith(registered: true, applied: true);
      return;
    }
    await ref.read(contestRepositoryProvider).register(
          state.info.id,
          displayName: displayName,
          genre: genre,
          email: email,
          phone: phone,
          auditionUrl: auditionUrl,
        );
    await refresh();
  }

  void selectStage(int stage) {
    if (!state.ready) return;
    final clamped = stage.clamp(1, state.info.stages.length);
    state = state.copyWith(selectedStage: clamped);
  }

  void nextStage() => selectStage(state.selectedStage + 1);

  void previousStage() => selectStage(state.selectedStage - 1);

  bool hasVoted(String contestantId) => state.votes.containsKey(contestantId);

  /// One audience vote per contestant. Demo data only: voting has no member endpoint yet.
  bool vote(String contestantId) {
    if (state.isLive) return false;
    if (state.votes.containsKey(contestantId)) return false;
    final next = Map<String, int>.from(state.votes);
    next[contestantId] = 1;
    state = state.copyWith(votes: next);
    return true;
  }

  void toggleFavourite(String contestantId) {
    final next = Set<String>.from(state.favourites);
    if (!next.remove(contestantId)) next.add(contestantId);
    state = state.copyWith(favourites: next);
  }
}
