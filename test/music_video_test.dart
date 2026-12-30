import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/music_video/presentation/providers/music_video_controller.dart';
import 'package:vocalhive_app/features/wallet/presentation/providers/wallet_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('video generator moves to insufficient when V-Coins are low', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    wallet.spendCoins(c.read(walletControllerProvider).coins - 100, reason: 'drain');
    final gen = c.read(musicVideoControllerProvider.notifier);
    gen.review();
    expect(gen.confirm(), isFalse);
    expect(c.read(musicVideoControllerProvider).step, VideoStep.insufficient);
    expect(c.read(walletControllerProvider).coins, 100);
  });

  test('confirm debits coins, complete adds the video to the library', () {
    final c = container();
    final gen = c.read(musicVideoControllerProvider.notifier);
    final cost = c.read(musicVideoControllerProvider).cost;
    expect(cost, 800); // 30 s = 500 + 10 * 30

    gen.review();
    expect(gen.confirm(), isTrue);
    expect(c.read(musicVideoControllerProvider).step, VideoStep.processing);
    expect(c.read(walletControllerProvider).coins, 12500 - cost);

    gen.complete();
    final state = c.read(musicVideoControllerProvider);
    expect(state.step, VideoStep.completed);
    expect(state.videos.length, 1);
    expect(state.videos.first.cost, cost);
  });

  test('failed generation refunds the coins', () {
    final c = container();
    final gen = c.read(musicVideoControllerProvider.notifier);
    gen.review();
    gen.confirm();
    gen.fail();
    expect(c.read(musicVideoControllerProvider).step, VideoStep.failed);
    expect(c.read(walletControllerProvider).coins, 12500);
  });
}
