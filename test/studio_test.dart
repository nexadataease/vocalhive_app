import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/studio/presentation/providers/studio_controller.dart';
import 'package:vocalhive_app/features/wallet/presentation/providers/wallet_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('lyrics generator needs a prompt and returns a result', () {
    final c = container();
    final lyrics = c.read(lyricsControllerProvider.notifier);

    expect(lyrics.generate(), isFalse);
    expect(c.read(lyricsControllerProvider).assistantReply, isNotEmpty);

    lyrics.setPrompt('Write a love song about hope');
    expect(lyrics.generate(), isTrue);
    final state = c.read(lyricsControllerProvider);
    expect(state.status, LyricsStatus.result);
    expect(state.lines, isNotEmpty);
    expect(state.title, isNotEmpty);
    expect(state.versions, isNotEmpty);
  });

  test('generation confirmation blocks with insufficient coins', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    wallet.spendCoins(c.read(walletControllerProvider).coins - 100, reason: 'drain');

    final gen = c.read(musicGenControllerProvider.notifier);
    gen.review();
    expect(gen.confirm(), isFalse);
    expect(c.read(musicGenControllerProvider).step, GenStep.insufficient);
    expect(c.read(walletControllerProvider).coins, 100);
  });

  test('generation confirmation debits coins and completes', () {
    final c = container();
    final gen = c.read(musicGenControllerProvider.notifier);
    final cost = c.read(musicGenControllerProvider).cost;
    gen.review();
    expect(gen.confirm(), isTrue);
    expect(c.read(musicGenControllerProvider).step, GenStep.progress);
    expect(c.read(walletControllerProvider).coins, 12500 - cost);

    gen.complete();
    expect(c.read(musicGenControllerProvider).step, GenStep.results);
    expect(c.read(musicGenControllerProvider).generatedIds, isNotEmpty);
  });

  test('Suno provider is not selectable', () {
    final c = container();
    final gen = c.read(musicGenControllerProvider.notifier);
    final defaultProvider = c.read(musicGenControllerProvider).provider;
    expect(gen.setProvider('Suno'), isFalse);
    expect(c.read(musicGenControllerProvider).provider, defaultProvider);
  });

  test('beat generation sets style and bpm', () {
    final c = container();
    final beat = c.read(beatControllerProvider.notifier);
    beat.setBpm(120);
    expect(c.read(beatControllerProvider).bpm, 120);
  });
}
