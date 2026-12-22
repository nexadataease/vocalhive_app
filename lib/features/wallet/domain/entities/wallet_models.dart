import 'package:equatable/equatable.dart';

import '../../../../core/utils/currency_format.dart';

/// Balances shown on the My Wallet dashboard and the Cash Wallet screen.
class WalletSummary extends Equatable {
  const WalletSummary({
    required this.cashBalance,
    required this.cashPending,
    required this.cashWithdrawable,
    required this.usdEquivalent,
    required this.currencyCount,
    required this.coinTotal,
    required this.coinAvailable,
    required this.coinPending,
    required this.coinPurchased,
    required this.coinEarned,
    required this.coinPromotional,
    required this.coinNgnEquivalent,
    required this.coinRate,
  });

  final double cashBalance;
  final double cashPending;
  final double cashWithdrawable;
  final double usdEquivalent;
  final int currencyCount;

  /// Vocalhive Coins balances.
  final int coinTotal;
  final int coinAvailable;
  final int coinPending;
  final int coinPurchased;
  final int coinEarned;
  final int coinPromotional;

  /// Naira value of all coins.
  final double coinNgnEquivalent;

  /// Naira price of one coin for cash-to-coins transfers.
  final double coinRate;

  String get availableBalanceText => formatNaira(cashBalance);
  String get usdEquivalentText => '\$${usdEquivalent.toStringAsFixed(2)}';
  String get cashBalanceText => formatNaira(cashBalance);
  String get cashPendingText => formatNaira(cashPending);
  String get withdrawableBalanceText => formatNaira(cashWithdrawable);
  String get coinBalanceText => formatGrouped(coinTotal);
  String get coinAvailableText => formatGrouped(coinAvailable);
  String get coinPendingText => formatGrouped(coinPending);
  String get coinNgnEquivalentText => formatNaira(coinNgnEquivalent);
  String get coinRateText => '1 Coin = ${formatNaira(coinRate)}';

  @override
  List<Object?> get props => [
        cashBalance,
        cashPending,
        cashWithdrawable,
        usdEquivalent,
        currencyCount,
        coinTotal,
        coinAvailable,
        coinPending,
        coinPurchased,
        coinEarned,
        coinPromotional,
        coinNgnEquivalent,
        coinRate,
      ];
}

enum WalletTransactionKind {
  giftReceived,
  contestPrize,
  coinPurchase,
  cashAdded,
  withdrawal,
  coinsEarned,
  coinsSent,
  cashToCoins,
}

enum WalletAmountTone { positive, negative, neutral, coin }

/// Which rows to load for the wallet screens.
enum WalletTransactionScope { recent, cash, coin }

/// One row in "Recent Transactions", "Recent Cash Activity" or
/// "Coin Transactions".
class WalletTransaction extends Equatable {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.kind,
    this.tone = WalletAmountTone.positive,
    this.amountCash,
    this.amountCoins,
  });

  final String id;
  final String title;
  final String subtitle;
  final String status;
  final WalletTransactionKind kind;
  final WalletAmountTone tone;

  /// Signed naira amount for cash transactions.
  final double? amountCash;

  /// Signed coin amount for coin transactions.
  final int? amountCoins;

  /// Text with sign and unit, for example `+₦5,000.00` or `-2,025 Coins`.
  String get amountText {
    if (amountCoins != null) {
      final coins = amountCoins!;
      return '${coins >= 0 ? '+' : '-'}'
          '${formatGrouped(coins.abs())} Coins';
    }
    final cash = amountCash ?? 0;
    return '${cash >= 0 ? '+' : '-'}${formatNaira(cash.abs())}';
  }

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        status,
        kind,
        tone,
        amountCash,
        amountCoins,
      ];
}

enum CoinCategoryKind { purchased, earned, promotional, pending }

/// One card on the "Coin Categories" screen.
class CoinCategory extends Equatable {
  const CoinCategory({
    required this.title,
    required this.amount,
    required this.note,
    required this.kind,
    required this.canSpend,
    required this.canConvert,
    required this.canWithdraw,
  });

  final String title;
  final String amount;
  final String note;
  final CoinCategoryKind kind;
  final bool canSpend;
  final bool canConvert;
  final bool canWithdraw;

  @override
  List<Object?> get props => [title, amount, kind];
}

/// One row in "Coin Information" on the Vocalhive Coins screen.
class CoinInfoRow extends Equatable {
  const CoinInfoRow({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.kind,
  });

  final String title;
  final String subtitle;
  final String amount;
  final CoinCategoryKind kind;

  @override
  List<Object?> get props => [title, amount, kind];
}

/// One package card on the "Buy Coins" screen.
class CoinPackage extends Equatable {
  const CoinPackage({
    required this.id,
    required this.coins,
    required this.price,
    this.bonusPercent = 0,
    this.popular = false,
  });

  final String id;
  final int coins;

  /// Price in naira.
  final double price;
  final int bonusPercent;
  final bool popular;

  String get coinsLabel => '${formatGrouped(coins)} Coins';
  String get priceLabel => formatNaira(price, showCents: false);

  @override
  List<Object?> get props => [id, coins, price, bonusPercent, popular];
}

/// One payment method chip on the "Buy Coins" screen.
class PaymentMethod extends Equatable {
  const PaymentMethod({
    required this.id,
    required this.label,
    required this.colorValue,
  });

  final String id;
  final String label;

  /// ARGB colour of the small dot in front of the label.
  final int colorValue;

  @override
  List<Object?> get props => [id, label, colorValue];
}

/// Data for the Buy Coins screen: packages, payment methods and bonus.
class CoinStore extends Equatable {
  const CoinStore({
    required this.packages,
    required this.paymentMethods,
    required this.bonusPercent,
    required this.coinRate,
  });

  final List<CoinPackage> packages;
  final List<PaymentMethod> paymentMethods;
  final int bonusPercent;
  final double coinRate;

  @override
  List<Object?> get props => [
        packages,
        paymentMethods,
        bonusPercent,
        coinRate,
      ];
}

/// Result of a coin package purchase.
class CoinPurchaseResult extends Equatable {
  const CoinPurchaseResult({
    required this.summary,
    required this.transaction,
    required this.coinsAdded,
    required this.bonusCoins,
  });

  final WalletSummary summary;
  final WalletTransaction transaction;
  final int coinsAdded;
  final int bonusCoins;

  @override
  List<Object?> get props => [summary, transaction, coinsAdded, bonusCoins];
}

/// Result of a cash-to-coins transfer.
class TransferResult extends Equatable {
  const TransferResult({
    required this.summary,
    required this.transaction,
    required this.coinsReceived,
    required this.rate,
    required this.amount,
  });

  final WalletSummary summary;
  final WalletTransaction transaction;
  final int coinsReceived;
  final double rate;
  final double amount;

  @override
  List<Object?> get props => [
        summary,
        transaction,
        coinsReceived,
        rate,
        amount,
      ];
}
