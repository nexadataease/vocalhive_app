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
