import '../entities/wallet_models.dart';

/// Data for the wallet frames: dashboard, cash wallet, coins, buy coins
/// and coin categories. Backed by the Vocalhive wallet endpoints.
abstract interface class WalletRepository {
  /// Balances shared by all wallet screens.
  Future<WalletSummary> getSummary();

  /// Transaction rows for one screen: recent, cash or coin.
  Future<List<WalletTransaction>> getTransactions(
    WalletTransactionScope scope,
  );

  /// "Coin Information" rows on the Vocalhive Coins screen.
  Future<List<CoinInfoRow>> getCoinInformation();

  /// Category cards on the Coin Categories screen.
  Future<List<CoinCategory>> getCoinCategories();

  /// Package cards, payment methods and bonus on the Buy Coins screen.
  Future<CoinStore> getCoinStore();

  /// Buy a coin package and return the updated summary.
  Future<CoinPurchaseResult> purchaseCoins({
    required String packageId,
    required String paymentMethodId,
  });

  /// Convert a cash amount into coins and return the updated summary.
  Future<TransferResult> transferCashToCoins({required double amount});
}
