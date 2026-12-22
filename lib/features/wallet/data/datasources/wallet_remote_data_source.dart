import '../../../../core/network/api_client.dart';

abstract interface class WalletRemoteDataSource {
  Future<Map<String, dynamic>> getSummary();

  Future<List<Map<String, dynamic>>> getTransactions(String scope);

  Future<Map<String, dynamic>> getCoinStore();

  Future<Map<String, dynamic>> purchaseCoins({
    required String packageId,
    required String paymentMethod,
  });

  Future<Map<String, dynamic>> transferCashToCoins({
    required double amount,
  });
}

/// Talks to the Vocalhive wallet endpoints.
///
/// Endpoints (relative to `API_BASE_URL`), all with a Bearer token:
/// - `GET  /wallet/summary`
/// - `GET  /wallet/transactions?scope=recent|cash|coin`
/// - `GET  /wallet/coin-packages`
/// - `POST /wallet/coins/purchase`
/// - `POST /wallet/transfer-cash-to-coins`
class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  const WalletRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  Map<String, dynamic> _unwrap(Map<String, dynamic> json) {
    final data = json['data'];
    return data is Map ? Map<String, dynamic>.from(data) : json;
  }

  List<Map<String, dynamic>> _unwrapList(
    Map<String, dynamic> json,
    String key,
  ) {
    final data = json['data'];
    final list = data is Map ? data[key] : json[key];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  @override
  Future<Map<String, dynamic>> getSummary() async {
    final json = await _client.get('/wallet/summary');
    return _unwrap(json);
  }

  @override
  Future<List<Map<String, dynamic>>> getTransactions(String scope) async {
    final json = await _client.get(
      '/wallet/transactions',
      query: {'scope': scope},
    );
    return _unwrapList(json, 'transactions');
  }

  @override
  Future<Map<String, dynamic>> getCoinStore() async {
    final json = await _client.get('/wallet/coin-packages');
    return _unwrap(json);
  }

  @override
  Future<Map<String, dynamic>> purchaseCoins({
    required String packageId,
    required String paymentMethod,
  }) async {
    final json = await _client.post(
      '/wallet/coins/purchase',
      body: {
        'package_id': packageId,
        'payment_method': paymentMethod,
      },
    );
    return _unwrap(json);
  }

  @override
  Future<Map<String, dynamic>> transferCashToCoins({
    required double amount,
  }) async {
    final json = await _client.post(
      '/wallet/transfer-cash-to-coins',
      body: {'amount': amount},
    );
    return _unwrap(json);
  }
}
