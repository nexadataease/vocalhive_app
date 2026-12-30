// Contest state: stage selection, votes, favourites, registration (C01-C81).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/vh_contest.dart';
import '../../data/contest_seed.dart';

class ContestState {
  const ContestState({
    this.selectedStage = 1,
    this.votes = const {},
    this.favourites = const {},
    this.registered = false,
    this.applied = false,
  });

  final int selectedStage;
  final Map<String, int> votes;
  final Set<String> favourites;
  final bool registered;
  final bool applied;

  ContestState copyWith({
    int? selectedStage,
    Map<String, int>? votes,
    Set<String>? favourites,
    bool? registered,
    bool? applied,
  }) {
    return ContestState(
      selectedStage: selectedStage ?? this.selectedStage,
      votes: votes ?? this.votes,
      favourites: favourites ?? this.favourites,
      registered: registered ?? this.registered,
      applied: applied ?? this.applied,
    );
  }

  /// Leaderboard ordered by score then votes, highest first.
  List<LeadershipEntry> get leaderboard {
    final list = ContestSeed.contestants.map((e) {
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
  ContestState build() => const ContestState();

  void selectStage(int stage) {
    final clamped = stage.clamp(1, ContestSeed.stages.length);
    state = state.copyWith(selectedStage: clamped);
  }

  void nextStage() => selectStage(state.selectedStage + 1);

  void previousStage() => selectStage(state.selectedStage - 1);

  bool hasVoted(String contestantId) => state.votes.containsKey(contestantId);

  /// One audience vote per contestant.
  bool vote(String contestantId) {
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

  void markRegistered() => state = state.copyWith(registered: true, applied: true);
}
