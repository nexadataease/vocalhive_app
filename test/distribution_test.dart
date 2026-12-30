import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/distribution/presentation/providers/distribution_controller.dart';
import 'package:vocalhive_app/features/wallet/presentation/providers/wallet_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

const _completeDraft = DistributionDraft(
  trackId: 't1',
  title: 'Rise Up',
  genre: 'Afrobeat',
  artist: 'Ada Vibes',
  artworkId: 'art-blue',
  platforms: {'Vocalhive', 'Spotify'},
  releaseDate: '2027-01-15',
  copyright: true,
  ownership: true,
);

void main() {
  test('every wizard step blocks until its required fields are present', () {
    const d = DistributionDraft();
    expect(DistributionController.validateStep(0, d).keys, contains('track'));
    expect(DistributionController.validateStep(1, d).keys, containsAll(['title', 'genre']));
    expect(DistributionController.validateStep(2, d).keys, contains('artist'));
    expect(DistributionController.validateStep(3, d).keys, contains('artwork'));
    expect(DistributionController.validateStep(4, d).keys, contains('platforms'));
    expect(DistributionController.validateStep(5, d).keys, contains('releaseDate'));
    expect(DistributionController.validateStep(6, d).keys, containsAll(['copyright', 'ownership']));
    expect(DistributionController.validateStep(7, _completeDraft), isEmpty);
    expect(DistributionController.validateStep(0, _completeDraft), isEmpty);
  });

  test('wizard validates and reaches Review, then payment', () {
    final c = container();
    final controller = c.read(distributionControllerProvider.notifier);

    expect(controller.next(), isFalse); // step 0 blocked
    expect(c.read(distributionControllerProvider).errors, isNotEmpty);

    // Fill each step and advance.
    controller.setDraft(const DistributionDraft(trackId: 't1'));
    expect(controller.next(), isTrue); // 0 -> 1
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(title: 'Rise Up', genre: 'Afrobeat'));
    expect(controller.next(), isTrue); // 1 -> 2
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(artist: 'Ada Vibes'));
    expect(controller.next(), isTrue); // 2 -> 3
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(artworkId: 'art-blue'));
    expect(controller.next(), isTrue); // 3 -> 4
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(platforms: {'Vocalhive', 'Spotify'}));
    expect(controller.next(), isTrue); // 4 -> 5
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(releaseDate: '2027-01-15'));
    expect(controller.next(), isTrue); // 5 -> 6
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(copyright: true, ownership: true));
    expect(c.read(distributionControllerProvider).draft.step, 6);

    // Step 6 fails when the rights are not confirmed.
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(copyright: false));
    expect(controller.next(), isFalse);
    controller.setDraft(c.read(distributionControllerProvider).draft.copyWith(copyright: true));

    expect(controller.next(), isTrue); // 6 -> 7 Review
    expect(c.read(distributionControllerProvider).draft.step, 7);
    expect(DistributionController.stepTitles[7], 'Review');

    // Review -> payment confirmation.
    expect(controller.next(), isTrue);
    expect(c.read(distributionControllerProvider).status, DistributionStatus.payment);

    // Back returns to Review.
    controller.back();
    expect(c.read(distributionControllerProvider).status, DistributionStatus.editing);
    expect(c.read(distributionControllerProvider).draft.step, 7);
  });

  test('publish flow debits the fee and shows success', () {
    final c = container();
    final controller = c.read(distributionControllerProvider.notifier);
    controller.setDraft(_completeDraft.copyWith(step: 7));
    controller.next(); // to payment
    final before = c.read(walletControllerProvider).cash;

    expect(controller.publish(), isTrue);
    final state = c.read(distributionControllerProvider);
    expect(state.status, DistributionStatus.published);
    expect(state.releases.length, 1);
    expect(state.releases.first.title, 'Rise Up');
    expect(state.releases.first.status, contains('Submitted'));
    expect(c.read(walletControllerProvider).cash, before - DistributionController.releaseFee);
    expect(c.read(walletControllerProvider).transactions.first.title, 'Music distribution fee');
  });

  test('publish flow reports insufficient balance without adding a release', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    wallet.purchaseBill(amount: 1250000, title: 'drain', subtitle: 'setup');
    final controller = c.read(distributionControllerProvider.notifier);
    controller.setDraft(_completeDraft.copyWith(step: 7));
    controller.next();

    expect(controller.publish(), isFalse);
    expect(c.read(distributionControllerProvider).status, DistributionStatus.insufficient);
    expect(c.read(distributionControllerProvider).releases, isEmpty);
    expect(c.read(walletControllerProvider).cash, 0);
  });
}
