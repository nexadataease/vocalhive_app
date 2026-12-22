import '../../domain/entities/wallet_models.dart';

double _toDouble(Object? value) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? 0;

int _toInt(Object? value) => value is num
    ? value.toInt()
    : int.tryParse(value?.toString() ?? '') ?? 0;

WalletTransactionKind _parseKind(String? type) => switch (type) {
      'gift_received' => WalletTransactionKind.giftReceived,
      'contest_prize' => WalletTransactionKind.contestPrize,
      'coin_purchase' => WalletTransactionKind.coinPurchase,
      'cash_added' => WalletTransactionKind.cashAdded,
      'withdrawal' => WalletTransactionKind.withdrawal,
      'coins_earned' => WalletTransactionKind.coinsEarned,
      'coins_sent' => WalletTransactionKind.coinsSent,
      'cash_to_coins' => WalletTransactionKind.cashToCoins,
      _ => WalletTransactionKind.cashAdded,
    };

WalletAmountTone _parseTone(String? tone) => switch (tone) {
      'negative' => WalletAmountTone.negative,
      'neutral' => WalletAmountTone.neutral,
      'coin' => WalletAmountTone.coin,
      _ => WalletAmountTone.positive,
    };

/// Maps the wallet summary JSON from `GET /wallet/summary`.
class WalletSummaryModel extends WalletSummary {
  const WalletSummaryModel({
    required super.cashBalance,
    required super.cashPending,
    required super.cashWithdrawable,
    required super.usdEquivalent,
    required super.currencyCount,
    required super.coinTotal,
    required super.coinAvailable,
    required super.coinPending,
    required super.coinPurchased,
    required super.coinEarned,
    required super.coinPromotional,
    required super.coinNgnEquivalent,
    required super.coinRate,
  });

  factory WalletSummaryModel.fromJson(Map<String, dynamic> json) {
    return WalletSummaryModel(
      cashBalance: _toDouble(json['cash_balance']),
      cashPending: _toDouble(json['cash_pending']),
      cashWithdrawable: _toDouble(json['cash_withdrawable']),
      usdEquivalent: _toDouble(json['usd_equivalent']),
      currencyCount: _toInt(json['currency_count']),
      coinTotal: _toInt(json['coin_total']),
      coinAvailable: _toInt(json['coin_available']),
      coinPending: _toInt(json['coin_pending']),
      coinPurchased: _toInt(json['coin_purchased']),
      coinEarned: _toInt(json['coin_earned']),
      coinPromotional: _toInt(json['coin_promotional']),
      coinNgnEquivalent: _toDouble(json['coin_ngn_equivalent']),
      coinRate: _toDouble(json['coin_rate']),
    );
  }
}

/// Maps one transaction row from `GET /wallet/transactions`.
class WalletTransactionModel extends WalletTransaction {
  const WalletTransactionModel({
    required super.id,
    required super.title,
    required super.subtitle,
    required super.status,
    required super.kind,
    required super.tone,
    super.amountCash,
    super.amountCoins,
  });

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    final rawCash = json['amount_cash'];
    final rawCoins = json['amount_coins'];
    return WalletTransactionModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      kind: _parseKind(json['type']?.toString()),
      tone: _parseTone(json['tone']?.toString()),
      amountCash: rawCash == null ? null : _toDouble(rawCash),
      amountCoins: rawCoins == null ? null : _toInt(rawCoins),
    );
  }
}

/// Maps one package from `GET /wallet/coin-packages`.
class CoinPackageModel extends CoinPackage {
  const CoinPackageModel({
    required super.id,
    required super.coins,
    required super.price,
    super.bonusPercent,
    super.popular,
  });

  factory CoinPackageModel.fromJson(Map<String, dynamic> json) {
    return CoinPackageModel(
      id: (json['package_id'] ?? '').toString(),
      coins: _toInt(json['coins']),
      price: _toDouble(json['price']),
      bonusPercent: _toInt(json['bonus_percent']),
      popular: json['popular'] == true,
    );
  }
}

/// Maps one payment method from `GET /wallet/coin-packages`.
class PaymentMethodModel extends PaymentMethod {
  const PaymentMethodModel({
    required super.id,
    required super.label,
    required super.colorValue,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      colorValue: _toInt(json['color_value']),
    );
  }
}

/// Maps the coin store from `GET /wallet/coin-packages`.
class CoinStoreModel extends CoinStore {
  const CoinStoreModel({
    required super.packages,
    required super.paymentMethods,
    required super.bonusPercent,
    required super.coinRate,
  });

  factory CoinStoreModel.fromJson(Map<String, dynamic> json) {
    final packages = (json['packages'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => CoinPackageModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
    final methods = (json['payment_methods'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => PaymentMethodModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
    return CoinStoreModel(
      packages: packages,
      paymentMethods: methods,
      bonusPercent: _toInt(json['bonus_percent']),
      coinRate: _toDouble(json['coin_rate']),
    );
  }
}

/// Maps the response from `POST /wallet/coins/purchase`.
class CoinPurchaseResultModel extends CoinPurchaseResult {
  const CoinPurchaseResultModel({
    required super.summary,
    required super.transaction,
    required super.coinsAdded,
    required super.bonusCoins,
  });

  factory CoinPurchaseResultModel.fromJson(Map<String, dynamic> json) {
    return CoinPurchaseResultModel(
      summary: WalletSummaryModel.fromJson(
        Map<String, dynamic>.from(json['summary'] as Map? ?? const {}),
      ),
      transaction: WalletTransactionModel.fromJson(
        Map<String, dynamic>.from(json['transaction'] as Map? ?? const {}),
      ),
      coinsAdded: _toInt(json['coins_added']),
      bonusCoins: _toInt(json['bonus_coins']),
    );
  }
}

/// Maps the response from `POST /wallet/transfer-cash-to-coins`.
class TransferResultModel extends TransferResult {
  const TransferResultModel({
    required super.summary,
    required super.transaction,
    required super.coinsReceived,
    required super.rate,
    required super.amount,
  });

  factory TransferResultModel.fromJson(Map<String, dynamic> json) {
    return TransferResultModel(
      summary: WalletSummaryModel.fromJson(
        Map<String, dynamic>.from(json['summary'] as Map? ?? const {}),
      ),
      transaction: WalletTransactionModel.fromJson(
        Map<String, dynamic>.from(json['transaction'] as Map? ?? const {}),
      ),
      coinsReceived: _toInt(json['coins_received']),
      rate: _toDouble(json['rate']),
      amount: _toDouble(json['amount']),
    );
  }
}
