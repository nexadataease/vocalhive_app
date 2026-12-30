import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/contests/data/contest_seed.dart';
import 'package:vocalhive_app/features/contests/presentation/providers/contest_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('stage navigation moves across all 8 stages and clamps at the ends', () {
    final c = container();
    final controller = c.read(contestControllerProvider.notifier);
    expect(ContestSeed.stages.length, 8);
    expect(c.read(contestControllerProvider).selectedStage, 1);

    for (var i = 2; i <= 8; i++) {
      controller.nextStage();
      expect(c.read(contestControllerProvider).selectedStage, i);
    }
    controller.nextStage();
    expect(c.read(contestControllerProvider).selectedStage, 8);

    controller.selectStage(0);
    expect(c.read(contestControllerProvider).selectedStage, 1);
    controller.previousStage();
    expect(c.read(contestControllerProvider).selectedStage, 1);
  });

  test('leaderboard is ordered by score and then votes, highest first', () {
    final c = container();
    final board = c.read(contestControllerProvider).leaderboard;
    expect(board.length, greaterThan(1));
    for (var i = 1; i < board.length; i++) {
      final prev = board[i - 1];
      final cur = board[i];
      final ordered = prev.score > cur.score || (prev.score == cur.score && prev.votes >= cur.votes);
      expect(ordered, isTrue, reason: 'entry $i must not rank above entry ${i - 1}');
    }
  });

  test('audience vote applies once per contestant and updates the leaderboard', () {
    final c = container();
    final controller = c.read(contestControllerProvider.notifier);
    final id = ContestSeed.contestants.last.id;
    final before = c.read(contestControllerProvider).leaderboard.firstWhere((e) => e.id == id).votes;
    expect(controller.vote(id), isTrue);
    expect(controller.vote(id), isFalse);
    expect(c.read(contestControllerProvider).leaderboard.firstWhere((e) => e.id == id).votes, before + 1);
  });
}
