// Wallet data from the member API.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../domain/wallet_models.dart';

typedef WalletSnapshot = ({num cash, num coins, List<WalletTransaction> transactions});

final walletRepositoryProvider =
    Provider<WalletRepository>((ref) => WalletRepository(ref.watch(apiClientProvider)));

class WalletRepository {
  const WalletRepository(this._api);

  final ApiClient _api;

  Future<WalletSnapshot> load() async {
    final summary = jsonObject(await _api.get(AppConfig.walletPath));
    final history = await _api.get(AppConfig.walletTransactionsPath, query: {'pageSize': 100});
    return (
      cash: _balance(summary['cash']),
      coins: _balance(summary['coins']),
      transactions: jsonList(history).map(WalletTransaction.fromJson).toList(growable: false),
    );
  }

  static num _balance(Object? value) {
    final json = jsonObject(value);
    return amountFromMinor(json['balanceMinor'], json['currency'].toString());
  }
}
