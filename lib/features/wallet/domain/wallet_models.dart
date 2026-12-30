// Wallet domain models (W01-W66).
import 'package:flutter/material.dart';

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

  String get signedAmount =>
      '${isCredit ? '+' : '-'}${category == 'V-Coin' ? '$amount coins' : '₦$amount'}';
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
  });

  final num cash;
  final num coins;
  final List<WalletTransaction> transactions;
  final bool balanceVisible;

  /// Demo-only local PIN state. Never stored in SharedPreferences.
  final String? pinHash;
  final int pinAttempts;
  final bool pinLocked;

  bool get hasPin => pinHash != null;

  WalletState copyWith({
    num? cash,
    num? coins,
    List<WalletTransaction>? transactions,
    bool? balanceVisible,
    String? pinHash,
    int? pinAttempts,
    bool? pinLocked,
  }) {
    return WalletState(
      cash: cash ?? this.cash,
      coins: coins ?? this.coins,
      transactions: transactions ?? this.transactions,
      balanceVisible: balanceVisible ?? this.balanceVisible,
      pinHash: pinHash ?? this.pinHash,
      pinAttempts: pinAttempts ?? this.pinAttempts,
      pinLocked: pinLocked ?? this.pinLocked,
    );
  }
}
