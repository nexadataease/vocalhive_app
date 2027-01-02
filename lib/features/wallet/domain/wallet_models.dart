// Wallet domain models (W01-W66).
import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// The backend sends money as whole minor units in a string: kobo for NGN, coins for VCOIN.
num amountFromMinor(Object? value, String currency) {
  final minor = int.parse(value.toString());
  if (currency == 'VCOIN') return minor;
  return minor % 100 == 0 ? minor ~/ 100 : minor / 100;
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    required this.time,
    required this.category,
    this.status = 'Completed',
    this.reference = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final num amount;
  final bool isCredit;
  final String time;
  final String category;

  /// One row of GET /api/v1/app/wallet/transactions.
  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    final status = json['status']?.toString() ?? 'completed';
    final reference = json['subtitle']?.toString() ?? '';
    final created = DateTime.tryParse(json['createdAt']?.toString() ?? '');
    return WalletTransaction(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? 'Wallet transaction',
      subtitle: status == 'completed' ? reference : '$reference · $status',
      amount: amountFromMinor(json['amountMinor'], json['currency']?.toString() ?? 'NGN'),
      isCredit: json['direction'] == 'credit',
      time: created == null ? '' : VhFormat.dateTime(created),
      category: json['category']?.toString() ?? 'Cash',
    );
  }

  String get signedAmount =>
      '${isCredit ? '+' : '-'}${category == 'V-Coin' ? '${VhFormat.thousands(amount)} coins' : VhFormat.naira(amount)}';
}

class BillPlan {
  const BillPlan(this.label, this.amount);
  final String label;
  final num amount;
}

class BillServiceConfig {
  const BillServiceConfig({
    required this.id,
    required this.name,
    required this.tagline,
    required this.icon,
    required this.identifierLabel,
    required this.identifierHint,
    required this.providers,
    required this.plans,
    required this.plansLabel,
    required this.gradientKey,
    this.fixedAmount = false,
    this.discountPercent = 0,
  });

  final String id;
  final String name;
  final String tagline;
  final IconData icon;
  final String identifierLabel;
  final String identifierHint;
  final List<String> providers;
  final List<BillPlan> plans;
  final String plansLabel;
  final String gradientKey;
  final bool fixedAmount;
  final double discountPercent;
}

class KycData {
  const KycData({
    this.fullName = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.bvn = '',
    this.bvnOtp = '',
    this.nin = '',
    this.livenessDone = false,
    this.address = '',
    this.city = '',
    this.state = '',
    this.level = 1,
  });

  final String fullName;
  final String dateOfBirth;
  final String gender;
  final String bvn;
  final String bvnOtp;
  final String nin;
  final bool livenessDone;
  final String address;
  final String city;
  final String state;
  final int level;

  KycData copyWith({
    String? fullName,
    String? dateOfBirth,
    String? gender,
    String? bvn,
    String? bvnOtp,
    String? nin,
    bool? livenessDone,
    String? address,
    String? city,
    String? state,
    int? level,
  }) {
    return KycData(
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bvn: bvn ?? this.bvn,
      bvnOtp: bvnOtp ?? this.bvnOtp,
      nin: nin ?? this.nin,
      livenessDone: livenessDone ?? this.livenessDone,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      level: level ?? this.level,
    );
  }
}

/// Coin type on 21 · Vocalhive Coin Wallet.
enum CoinBucketKind { purchased, earned, promotional, pending }

/// Kind of row in the Coin Transactions list.
enum CoinTransactionKind { purchase, earned, sent, converted }

class CoinBucket {
  const CoinBucket({
    required this.kind,
    required this.name,
    required this.subtitle,
    required this.amount,
  });

  final CoinBucketKind kind;
  final String name;
  final String subtitle;
  final num amount;

  CoinBucket copyWith({num? amount}) => CoinBucket(
        kind: kind,
        name: name,
        subtitle: subtitle,
        amount: amount ?? this.amount,
      );
}

/// One row in the Coin Transactions list.
class CoinTransaction {
  const CoinTransaction({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    this.status = 'Completed',
  });

  final CoinTransactionKind kind;
  final String title;
  final String subtitle;
  final num amount;
  final bool isCredit;
  final String status;
}

/// 21 · Vocalhive Coin Wallet state.
class CoinWalletState {
  const CoinWalletState({
    required this.buckets,
    required this.transactions,
    this.nairaPerCoin = 1,
  });

  final List<CoinBucket> buckets;
  final List<CoinTransaction> transactions;

  /// DEMO rate: 1 V-Coin = ₦1 for the monetary equivalent.
  final num nairaPerCoin;

  num get total => buckets.fold<num>(0, (sum, b) => sum + b.amount);

  num get pending => buckets
      .where((b) => b.kind == CoinBucketKind.pending)
      .fold<num>(0, (sum, b) => sum + b.amount);

  num get available => total - pending;
}

/// A person you can send coins to on 24 · Send Coins.
class CoinRecipient {
  const CoinRecipient({
    required this.name,
    required this.handle,
    required this.id,
    required this.initial,
    required this.colorValue,
  });

  final String name;
  final String handle;
  final String id;
  final String initial;

  /// Avatar fill colour (ARGB) from the Figma frame.
  final int colorValue;

  /// "Ada Vibes (@ada_vibes)"
  String get label => '$name (@$handle)';
}

/// Target of a cash transfer on 25 · Send Money.
enum CashSendTarget { vocalhiveUser, bankAccount }

/// Recipient of a cash transfer: a Vocalhive user or a bank beneficiary.
class CashRecipient {
  const CashRecipient({
    required this.name,
    required this.detail,
    required this.id,
    this.handle,
    required this.initial,
    required this.colorValue,
  });

  final String name;

  /// "@ada_vibes · VH-20481" for a user, "GTBank · •••• 4821" for a bank.
  final String detail;

  /// "VH-20481" for a user, "GTBank · •••• 4821" for a bank.
  final String id;

  /// Vocalhive username without the "@". Null for a bank beneficiary.
  final String? handle;

  final String initial;

  /// Avatar fill colour (ARGB) from the Figma frame.
  final int colorValue;

  /// "Ada Vibes · VH-20481" on 25a · Send Money – Confirmation.
  String get confirmLabel => '$name · $id';

  /// "Ada Vibes (@ada_vibes)" on 25b · Send Money – Success.
  String get receiptLabel =>
      handle == null ? '$name ($id)' : '$name (@$handle)';
}

/// One supported currency on 26 · Currency Converter.
class CurrencyInfo {
  const CurrencyInfo({
    required this.code,
    required this.name,
    required this.symbol,
    required this.colorValue,
    required this.rateToUsd,
  });

  /// "NGN"
  final String code;

  /// "Nigerian Naira"
  final String name;

  /// "₦"
  final String symbol;

  /// Flag disc colour (ARGB) from 26 and 27a.
  final int colorValue;

  /// Indicative value of 1 unit of this currency in USD.
  final num rateToUsd;
}

/// One buyable V-Coin package on 21a · Buy Coins – Coin Packages.
class CoinPackage {
  const CoinPackage({
    required this.coins,
    required this.price,
    this.bonusPercent = 10,
    this.popular = false,
  });

  /// Base coins in the package.
  final num coins;

  /// Price in naira.
  final num price;

  /// Extra coins added on top, as a percent of [coins].
  final int bonusPercent;

  /// Shows the "Popular" badge and is selected by default.
  final bool popular;

  num get bonusCoins => coins * bonusPercent ~/ 100;

  num get totalCoins => coins + bonusCoins;
}

/// One coin type card on 21b · Coin Categories & Eligibility.
class CoinCategory {
  const CoinCategory({
    required this.kind,
    required this.amount,
    required this.spend,
    required this.convert,
    required this.withdraw,
    required this.note,
  });

  final CoinBucketKind kind;

  /// Live balance from the coin wallet.
  final num amount;

  /// What you can do with this coin type.
  final bool spend;
  final bool convert;
  final bool withdraw;

  /// Short rule shown under the chips.
  final String note;

  /// Max share of Purchased coins that can go to Coin-to-Cash.
  static const double purchasedConvertibleShare = 0.8;

  /// Max share of this balance that can go to Coin-to-Cash.
  /// Purchased coins: up to 80%. Earned coins: fully.
  double get convertibleShare {
    switch (kind) {
      case CoinBucketKind.purchased:
        return purchasedConvertibleShare;
      case CoinBucketKind.earned:
        return 1;
      case CoinBucketKind.promotional:
      case CoinBucketKind.pending:
        return 0;
    }
  }

  /// Coins from this balance that can be converted to cash.
  num get convertible => convert ? amount * convertibleShare : 0;

  CoinCategory copyWith({num? amount}) => CoinCategory(
        kind: kind,
        amount: amount ?? this.amount,
        spend: spend,
        convert: convert,
        withdraw: withdraw,
        note: note,
      );
}

/// Payment methods on 21a · Buy Coins – Coin Packages.
enum CoinPaymentMethod {
  visa('Visa'),
  mastercard('Mastercard'),
  verve('Verve'),
  bankTransfer('Bank Transfer'),
  ussd('*737# USSD'),
  mobileMoney('Mobile Money'),
  applePay('Apple Pay'),
  googlePay('Google Pay');

  const CoinPaymentMethod(this.label);
  final String label;
}

class WalletState {
  const WalletState({
    required this.cash,
    required this.coins,
    required this.transactions,
    this.balanceVisible = true,
    this.pinHash,
    this.pinAttempts = 0,
    this.pinLocked = false,
    this.isLive = false,
    this.loading = false,
    this.loaded = true,
    this.error,
    this.blockedCount = 0,
  });

  final num cash;
  final num coins;
  final List<WalletTransaction> transactions;
  final bool balanceVisible;

  /// Cash held in each foreign currency (USD, GBP, EUR). NGN uses [cash].
  final Map<String, num> currencyBalances;

  /// Demo-only local PIN state. Never stored in SharedPreferences.
  final String? pinHash;
  final int pinAttempts;
  final bool pinLocked;

  /// True when the balances come from the backend, false for demo data.
  final bool isLive;
  final bool loading;

  /// False until the first answer from the backend arrives.
  final bool loaded;
  final String? error;

  /// Goes up each time a payment is refused because it has no backend yet.
  final int blockedCount;

  bool get hasPin => pinHash != null;

  WalletState copyWith({
    num? cash,
    num? coins,
    List<WalletTransaction>? transactions,
    bool? balanceVisible,
    String? pinHash,
    int? pinAttempts,
    bool? pinLocked,
    bool? loading,
    bool? loaded,
    String? error,
    bool clearError = false,
    int? blockedCount,
  }) {
    return WalletState(
      cash: cash ?? this.cash,
      coins: coins ?? this.coins,
      transactions: transactions ?? this.transactions,
      balanceVisible: balanceVisible ?? this.balanceVisible,
      pinHash: pinHash ?? this.pinHash,
      pinAttempts: pinAttempts ?? this.pinAttempts,
      pinLocked: pinLocked ?? this.pinLocked,
      isLive: isLive,
      loading: loading ?? this.loading,
      loaded: loaded ?? this.loaded,
      error: clearError ? null : (error ?? this.error),
      blockedCount: blockedCount ?? this.blockedCount,
    );
  }
}

/// Saved bank account on 30 · Withdraw Money.
class WithdrawBank {
  const WithdrawBank({
    required this.bankName,
    required this.accountName,
    required this.maskedNumber,
    required this.initial,
    required this.colorValue,
  });

  /// "GTBank"
  final String bankName;

  /// "Ada Vibes"
  final String accountName;

  /// "GTBank · Ada Vibes"
  String get name => '$bankName · $accountName';

  /// "•••• 4821"
  final String maskedNumber;

  final String initial;

  /// Avatar fill colour (ARGB) from the Figma frame.
  final int colorValue;
}
