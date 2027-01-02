import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/music_video/domain/music_video.dart';
import 'package:vocalhive_app/features/music_video/presentation/providers/music_video_controller.dart';
import 'package:vocalhive_app/features/wallet/presentation/providers/wallet_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('a video is refused when V-Coins are low', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    wallet.spendCoins(c.read(walletControllerProvider).coins - 100, reason: 'drain');
    final (result, job) = c.read(musicVideoControllerProvider.notifier).generate();
    expect(result, GenerateResult.needCoins);
    expect(job, isNull);
    expect(c.read(walletControllerProvider).coins, 100);
  });

  test('a video takes the coins once, also after a second tap', () {
    final c = container();
    final videos = c.read(musicVideoControllerProvider.notifier);
    final before = c.read(walletControllerProvider).coins;
    final cost = c.read(musicVideoControllerProvider).cost;
    expect(cost, 500);

    final (result, first) = videos.generate();
    final (_, second) = videos.generate();
    expect(result, GenerateResult.started);
    expect(second!.id, first!.id);
    expect(c.read(walletControllerProvider).coins, before - cost);

    videos.complete(first.id);
    final job = c.read(musicVideoControllerProvider).job(first.id)!;
    expect(job.status, VideoStatus.completed);
    expect(c.read(musicVideoControllerProvider).library.first.id, first.id);
  });

  test('a cancelled video gives the coins back once', () {
    final c = container();
    final videos = c.read(musicVideoControllerProvider.notifier);
    final before = c.read(walletControllerProvider).coins;
    final (_, job) = videos.generate();
    videos.cancel(job!.id);
    videos.cancel(job.id);
    expect(c.read(musicVideoControllerProvider).job(job.id)!.status, VideoStatus.failed);
    expect(c.read(walletControllerProvider).coins, before);
  });

  test('prices follow the design and a model change drops what it cannot do', () {
    final c = container();
    final videos = c.read(musicVideoControllerProvider.notifier);
    int cost() => c.read(musicVideoControllerProvider).cost;
    videos.setModel(VideoModel.seedance20);
    videos.change((s) => s.copyWith(resolution: '4K'));
    expect(cost(), 1800);
    videos.setModel(VideoModel.seedance20Fast);
    expect(c.read(musicVideoControllerProvider).setup.resolution, '720p');
    videos.change((s) => s.lowerCost);
    expect(cost(), 250);
    videos.setKind(VideoKind.lyrics);
    expect(cost(), 150);
  });
}
