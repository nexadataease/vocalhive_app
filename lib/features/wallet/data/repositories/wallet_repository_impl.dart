import '../../../../core/utils/currency_format.dart';
import '../../domain/entities/wallet_models.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_data_source.dart';
import '../models/wallet_response_models.dart';

/// Wallet repository backed by the Vocalhive wallet endpoints.
class WalletRepositoryImpl implements WalletRepository {
  const WalletRepositoryImpl(this._remote);

  final WalletRemoteDataSource _remote;

  @override
  Future<WalletSummary> getSummary() async {
    return WalletSummaryModel.fromJson(await _remote.getSummary());
  }

  @override
  Future<List<WalletTransaction>> getTransactions(
    WalletTransactionScope scope,
  ) async {
    final rows = await _remote.getTransactions(scope.name);
    return rows.map(WalletTransactionModel.fromJson).toList();
  }

  @override
  Future<CoinStore> getCoinStore() async {
    return CoinStoreModel.fromJson(await _remote.getCoinStore());
  }

  @override
  Future<CoinPurchaseResult> purchaseCoins({
    required String packageId,
    required String paymentMethodId,
  }) async {
    final json = await _remote.purchaseCoins(
      packageId: packageId,
      paymentMethod: paymentMethodId,
    );
    return CoinPurchaseResultModel.fromJson(json);
  }

  @override
  Future<TransferResult> transferCashToCoins({required double amount}) async {
    final json = await _remote.transferCashToCoins(amount: amount);
    return TransferResultModel.fromJson(json);
  }

  @override
  Future<List<CoinInfoRow>> getCoinInformation() async {
    final summary = await getSummary();
    return [
      CoinInfoRow(
        title: 'Purchased Coins',
        subtitle: 'Spend anywhere · 80% convertible',
        amount: formatGrouped(summary.coinPurchased),
        kind: CoinCategoryKind.purchased,
      ),
      CoinInfoRow(
        title: 'Earned Coins',
        subtitle: 'Convertible to cash · eligible',
        amount: formatGrouped(summary.coinEarned),
        kind: CoinCategoryKind.earned,
      ),
      CoinInfoRow(
        title: 'Promotional Coins',
        subtitle: 'Spend only · non-withdrawable',
        amount: formatGrouped(summary.coinPromotional),
        kind: CoinCategoryKind.promotional,
      ),
      CoinInfoRow(
        title: 'Pending Coins',
        subtitle: 'Clears in 24-48 hrs',
        amount: formatGrouped(summary.coinPending),
        kind: CoinCategoryKind.pending,
      ),
    ];
  }

  @override
  Future<List<CoinCategory>> getCoinCategories() async {
    final summary = await getSummary();
    return [
      CoinCategory(
        title: 'Purchased Coins',
        amount: '${formatGrouped(summary.coinPurchased)} Coins',
        note: 'Up to 80% convertible to cash.',
        kind: CoinCategoryKind.purchased,
        canSpend: summary.coinPurchased > 0,
        canConvert: summary.coinPurchased > 0,
        canWithdraw: false,
      ),
      CoinCategory(
        title: 'Earned Coins',
        amount: '${formatGrouped(summary.coinEarned)} Coins',
        note: 'Convertible after contest settlement.',
        kind: CoinCategoryKind.earned,
        canSpend: summary.coinEarned > 0,
        canConvert: summary.coinEarned > 0,
        canWithdraw: summary.coinEarned > 0,
      ),
      CoinCategory(
        title: 'Promotional Coins',
        amount: '${formatGrouped(summary.coinPromotional)} Coins',
        note: 'Spend only · non-withdrawable.',
        kind: CoinCategoryKind.promotional,
        canSpend: summary.coinPromotional > 0,
        canConvert: false,
        canWithdraw: false,
      ),
      CoinCategory(
        title: 'Pending Coins',
        amount: '${formatGrouped(summary.coinPending)} Coins',
        note: 'Clears in 24-48 hrs after payment.',
        kind: CoinCategoryKind.pending,
        canSpend: false,
        canConvert: false,
        canWithdraw: false,
      ),
    ];
  }
}
