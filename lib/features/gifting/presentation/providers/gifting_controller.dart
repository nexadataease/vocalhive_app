// Gifting state in Riverpod. Sending a gift debits V-Coins from the wallet controller.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/gift_seed.dart';
import '../../domain/gift.dart';

enum GiftSendStatus { idle, sending, success, insufficient }

class GiftingState {
  const GiftingState({
    this.selectedGiftId = 'g1',
    this.category = 'All',
    this.status = GiftSendStatus.idle,
    this.message = '',
    this.sent = const [],
  });

  final String selectedGiftId;
  final String category;
  final GiftSendStatus status;
  final String message;

  /// Gifts sent since the app opened, newest first.
  final List<GiftRecord> sent;

  GiftingState copyWith({
    String? selectedGiftId,
    String? category,
    GiftSendStatus? status,
    String? message,
    List<GiftRecord>? sent,
  }) {
    return GiftingState(
      selectedGiftId: selectedGiftId ?? this.selectedGiftId,
      category: category ?? this.category,
      status: status ?? this.status,
      message: message ?? this.message,
      sent: sent ?? this.sent,
    );
  }
}

final giftingControllerProvider =
    NotifierProvider<GiftingController, GiftingState>(GiftingController.new);

/// Every change to the coins, newest first, with the balance after each one.
final coinHistoryProvider = Provider<List<CoinEntry>>((ref) {
  final wallet = ref.watch(walletControllerProvider);
  final gifts = {
    for (final record in ref.watch(giftingControllerProvider).sent)
      record.id: record,
  };
  final entries = <CoinEntry>[];
  // Starts at the coins of today and walks back in time.
  var balance = wallet.coins;
  for (final tx in wallet.transactions) {
    if (tx.category != 'V-Coin') continue;
    // The wallet's own sample lines are not part of this history.
    if (!wallet.isLive && !tx.id.startsWith('tx-')) continue;
    final change = tx.isCredit ? tx.amount : -tx.amount;
    final gift = gifts[tx.id];
    entries.add(
      CoinEntry(
        title: gift != null
            ? '${gift.giftName} ×${gift.quantity}'
            : tx.isCredit || wallet.isLive
                ? tx.title
                : tx.subtitle,
        details: gift != null
            ? 'To ${gift.counterparty} · ${gift.time}'
            : tx.isCredit || wallet.isLive
                ? '${tx.subtitle} · ${tx.time}'
                : tx.time,
        change: change,
        kind: gift != null
            ? CoinKind.sent
            : tx.isCredit && !tx.subtitle.startsWith('Refund')
                ? CoinKind.purchase
                : CoinKind.other,
        balance: wallet.isLive ? null : balance,
      ),
    );
    balance -= change;
  }
  return [...entries, if (!wallet.isLive) ...GiftSeed.history];
});

class GiftingController extends Notifier<GiftingState> {
  static const maxQuantity = 10;

  @override
  GiftingState build() => const GiftingState();

  void selectCategory(String category) => state = state.copyWith(category: category);

  void selectGift(String giftId) => state = state.copyWith(selectedGiftId: giftId);

  void resetStatus() => state = state.copyWith(status: GiftSendStatus.idle);

  /// Sends a gift to [recipient]. Deducts V-Coins; refuses when the balance is
  /// low. With a real wallet nothing is sent and the status stays idle, because
  /// the server has no gift endpoint yet.
  bool sendGift(
    String giftId,
    String recipient, {
    String note = '',
    int quantity = 1,
  }) {
    final gift = GiftSeed.byId(giftId);
    final count = quantity.clamp(1, maxQuantity);
    final cost = gift.coins * count;
    resetStatus();
    final wallet = ref.read(walletControllerProvider.notifier);
    if (wallet.refuseWhenLive()) return false;
    final name = count == 1 ? gift.name : '${gift.name} × $count';
    final ok = wallet.spendCoins(cost, reason: '$name to $recipient');
    if (!ok) {
      state = state.copyWith(
        selectedGiftId: giftId,
        status: GiftSendStatus.insufficient,
        message: 'Not enough V-Coins. You need $cost V-Coins for $name.',
      );
      return false;
    }
    final now = DateTime.now();
    state = state.copyWith(
      selectedGiftId: giftId,
      status: GiftSendStatus.success,
      message: '$name sent to $recipient.',
      sent: [
        GiftRecord(
          // The transaction that spendCoins just added.
          id: ref.read(walletControllerProvider).transactions.first.id,
          giftId: gift.id,
          giftName: gift.name,
          quantity: count,
          counterparty: recipient,
          coins: cost,
          time: 'Today ${now.hour.toString().padLeft(2, '0')}:'
              '${now.minute.toString().padLeft(2, '0')}',
        ),
        ...state.sent,
      ],
    );
    return true;
  }

  List<VhGift> get visibleGifts => GiftSeed.inCategory(state.category);
}
