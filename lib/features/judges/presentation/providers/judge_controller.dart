// Judge scorecard state with validation (J37-J54).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/judge_seed.dart';

class JudgeState {
  const JudgeState({
    this.scores = const {},
    this.submitted = const {},
    this.errors = const [],
  });

  /// assignmentId -> criterion key -> score (0..10).
  final Map<String, Map<String, int?>> scores;
  final Set<String> submitted;
  final List<String> errors;

  JudgeState copyWith({
    Map<String, Map<String, int?>>? scores,
    Set<String>? submitted,
    List<String>? errors,
  }) {
    return JudgeState(
      scores: scores ?? this.scores,
      submitted: submitted ?? this.submitted,
      errors: errors ?? this.errors,
    );
  }

  Map<String, int?> scoresFor(String assignmentId) =>
      scores[assignmentId] ?? const {};

  bool isSubmitted(String assignmentId) => submitted.contains(assignmentId);

  double? totalScore(String assignmentId) {
    final values = scoresFor(assignmentId).values.whereType<int>().toList();
    if (values.length < JudgeSeed.criteria.length) return null;
    return values.fold<int>(0, (a, b) => a + b) / values.length;
  }
}

final judgeControllerProvider =
    NotifierProvider<JudgeController, JudgeState>(JudgeController.new);

class JudgeController extends Notifier<JudgeState> {
  @override
  JudgeState build() => const JudgeState();

  /// Validates a scorecard. Returns error messages; empty list means valid.
  static List<String> validate(Map<String, int?> scores) {
    final errors = <String>[];
    for (final c in JudgeSeed.criteria) {
      final value = scores[c.key];
      if (value == null) {
        errors.add('${c.label}: score is required.');
      } else if (value < 0 || value > c.max) {
        errors.add('${c.label}: score must be between 0 and ${c.max}.');
      }
    }
    return errors;
  }

  void setScore(String assignmentId, String criterion, int? value) {
    if (value != null && (value < 0 || value > 10)) return;
    final all = Map<String, Map<String, int?>>.from(state.scores);
    final current = Map<String, int?>.from(all[assignmentId] ?? {});
    current[criterion] = value;
    all[assignmentId] = current;
    state = state.copyWith(scores: all, errors: const []);
  }

  /// Validates and submits one scorecard. Returns the error list (empty on success).
  List<String> submit(String assignmentId) {
    final errors = validate(state.scoresFor(assignmentId));
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: errors);
      return errors;
    }
    final submitted = Set<String>.from(state.submitted)..add(assignmentId);
    state = state.copyWith(submitted: submitted, errors: const []);
    return const [];
  }

  void clearDraft(String assignmentId) {
    final all = Map<String, Map<String, int?>>.from(state.scores)..remove(assignmentId);
    state = state.copyWith(scores: all, errors: const []);
  }
}
