import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/gifting/data/gift_seed.dart';
import 'package:vocalhive_app/features/gifting/presentation/providers/gifting_controller.dart';
import 'package:vocalhive_app/features/wallet/presentation/providers/wallet_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('sending a gift deducts V-Coins and records the transaction', () {
    final c = container();
    final gift = GiftSeed.gifts.first;
    final before = c.read(walletControllerProvider).coins;
    final ok = c.read(giftingControllerProvider.notifier).sendGift(gift.id, 'Ada Vibes', note: 'You rock');
    expect(ok, isTrue);
    expect(c.read(walletControllerProvider).coins, before - gift.coins);
    expect(c.read(walletControllerProvider).transactions.first.title, 'Gift sent');
    expect(c.read(walletControllerProvider).transactions.first.subtitle, contains(gift.name));
    expect(c.read(giftingControllerProvider).status, GiftSendStatus.success);
  });

  test('sending a gift is refused when V-Coins are too low', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    wallet.spendCoins(c.read(walletControllerProvider).coins - 5, reason: 'drain');
    expect(c.read(walletControllerProvider).coins, 5);

    final ok = c.read(giftingControllerProvider.notifier).sendGift(GiftSeed.gifts.first.id, 'Ada Vibes');
    expect(ok, isFalse);
    expect(c.read(walletControllerProvider).coins, 5);
    expect(c.read(giftingControllerProvider).status, GiftSendStatus.insufficient);
    expect(c.read(giftingControllerProvider).message, contains('Not enough V-Coins'));
  });

  test('gift category filter limits the visible gifts', () {
    final c = container();
    final gifting = c.read(giftingControllerProvider.notifier);
    final category = GiftSeed.categories.firstWhere((cat) => cat != 'All');
    gifting.selectCategory(category);
    final visible = gifting.visibleGifts;
    expect(visible, isNotEmpty);
    expect(visible.every((g) => g.category == category), isTrue);
    expect(visible.length, lessThanOrEqualTo(GiftSeed.gifts.length));
  });
}
