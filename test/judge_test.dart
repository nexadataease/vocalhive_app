import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/judges/data/judge_seed.dart';
import 'package:vocalhive_app/features/judges/presentation/providers/judge_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('scorecard validation rejects empty and out-of-range scores', () {
    expect(JudgeController.validate({}).length, JudgeSeed.criteria.length);

    final invalid = <String, int?>{for (final c in JudgeSeed.criteria) c.key: 8};
    invalid[JudgeSeed.criteria.first.key] = 11;
    final errors = JudgeController.validate(invalid);
    expect(errors.length, 1);
    expect(errors.first, contains('between 0 and'));

    final valid = <String, int?>{for (final c in JudgeSeed.criteria) c.key: 8};
    expect(JudgeController.validate(valid), isEmpty);
  });

  test('setScore ignores values outside 0..10 and submit requires every criterion', () {
    final c = container();
    final controller = c.read(judgeControllerProvider.notifier);
    final assignment = JudgeSeed.assignments.first.id;

    controller.setScore(assignment, JudgeSeed.criteria.first.key, 12);
    expect(c.read(judgeControllerProvider).scoresFor(assignment), isEmpty);

    expect(controller.submit(assignment), isNotEmpty);
    expect(c.read(judgeControllerProvider).isSubmitted(assignment), isFalse);

    for (final criterion in JudgeSeed.criteria) {
      controller.setScore(assignment, criterion.key, 7);
    }
    expect(controller.submit(assignment), isEmpty);
    expect(c.read(judgeControllerProvider).isSubmitted(assignment), isTrue);
    expect(c.read(judgeControllerProvider).totalScore(assignment), 7);
  });
}
