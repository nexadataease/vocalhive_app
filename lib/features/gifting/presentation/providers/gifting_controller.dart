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
  });

  final String selectedGiftId;
  final String category;
  final GiftSendStatus status;
  final String message;

  GiftingState copyWith({
    String? selectedGiftId,
    String? category,
    GiftSendStatus? status,
    String? message,
  }) {
    return GiftingState(
      selectedGiftId: selectedGiftId ?? this.selectedGiftId,
      category: category ?? this.category,
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }
}

final giftingControllerProvider =
    NotifierProvider<GiftingController, GiftingState>(GiftingController.new);

class GiftingController extends Notifier<GiftingState> {
  @override
  GiftingState build() => const GiftingState();

  void selectCategory(String category) => state = state.copyWith(category: category);

  void selectGift(String giftId) => state = state.copyWith(selectedGiftId: giftId);

  void resetStatus() => state = state.copyWith(status: GiftSendStatus.idle);

  /// Sends a gift to [recipient]. Deducts V-Coins; refuses when the balance is low.
  bool sendGift(String giftId, String recipient, {String note = ''}) {
    final gift = GiftSeed.byId(giftId);
    final wallet = ref.read(walletControllerProvider.notifier);
    if (wallet.refuseWhenLive()) return false;
    final ok = wallet.spendCoins(gift.coins, reason: '${gift.name} to $recipient');
    if (!ok) {
      state = state.copyWith(
        selectedGiftId: giftId,
        status: GiftSendStatus.insufficient,
        message: 'Not enough V-Coins. You need ${gift.coins} V-Coins for ${gift.name}.',
      );
      return false;
    }
    state = state.copyWith(
      selectedGiftId: giftId,
      status: GiftSendStatus.success,
      message: '${gift.name} sent to $recipient.',
    );
    return true;
  }

  List<VhGift> get visibleGifts {
    if (state.category == 'All') return GiftSeed.gifts;
    return GiftSeed.gifts.where((g) => g.category == state.category).toList();
  }
}
