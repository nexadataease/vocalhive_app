// DEMO DATA — replace when backend endpoint is available.
// Wallet balances, transactions, KYC labels and bill/VTU services (W01-W66).
import 'package:flutter/material.dart';

import '../domain/wallet_models.dart';

class WalletSeed {
  const WalletSeed._();

  static const num startingCash = 125750;
  static const num startingCoins = 8750;

  static const List<WalletTransaction> transactions = [
    WalletTransaction(
      id: 't-gift',
      title: 'Gift from Ada Vibes',
      subtitle: 'Cash gift',
      amount: 5000,
      isCredit: true,
      time: 'Dec 15 · 7:45 PM',
      category: 'Cash',
    ),
    WalletTransaction(
      id: 't-contest',
      title: 'Contest Prize – VR Music',
      subtitle: 'Contest reward',
      amount: 10000,
      isCredit: true,
      time: 'Dec 12 · 9:15 PM',
      category: 'V-Coin',
    ),
    WalletTransaction(
      id: 't-coins',
      title: 'Purchase: 2,000 Coins',
      subtitle: 'Paid from wallet cash',
      amount: 2000,
      isCredit: false,
      time: 'Dec 10 · 11:32 AM',
      category: 'Cash',
    ),
    WalletTransaction(
      id: 't1',
      title: 'Airtime top-up',
      subtitle: 'MTN · 0801 234 5678',
      amount: 1000,
      isCredit: false,
      time: 'Dec 9 · 10:24 AM',
      category: 'Bills',
    ),
    WalletTransaction(
      id: 't2',
      title: 'Gift received',
      subtitle: 'From Ada Vibes · Golden Mic',
      amount: 500,
      isCredit: true,
      time: 'Dec 9 · 9:02 AM',
      category: 'V-Coin',
    ),
    WalletTransaction(
      id: 't3',
      title: 'Wallet top-up',
      subtitle: 'Bank transfer · GTBank',
      amount: 250000,
      isCredit: true,
      time: 'Dec 8 · 6:45 PM',
      category: 'Cash',
    ),
    WalletTransaction(
      id: 't4',
      title: 'Transfer to DJ King Zino',
      subtitle: 'Vocalhive transfer',
      amount: 50000,
      isCredit: false,
      time: 'Dec 8 · 2:10 PM',
      category: 'Transfer',
    ),
  ];

  static const kycSteps = <String>[
    'Welcome',
    'KYC intro',
    'Personal info',
    'BVN + OTP',
    'NIN',
    'Liveness',
    'Address',
    'Review',
  ];

  static const kycLevels = <(String, String, int)>[
    ('Level 1', 'Phone and e-mail verified', 100000),
    ('Level 2', 'BVN, NIN and liveness check', 500000),
    ('Level 3', 'Full address and income documents', 5000000),
  ];

  static const states = <String>[
    'Abia', 'Adamawa', 'Akwa Ibom', 'Anambra', 'Bauchi', 'Bayelsa', 'Benue',
    'Borno', 'Cross River', 'Delta', 'Ebonyi', 'Edo', 'Ekiti', 'Enugu', 'FCT - Abuja',
    'Gombe', 'Imo', 'Jigawa', 'Kaduna', 'Kano', 'Katsina', 'Kebbi', 'Kogi',
    'Kwara', 'Lagos', 'Nasarawa', 'Niger', 'Ogun', 'Ondo', 'Osun', 'Oyo',
    'Plateau', 'Rivers', 'Sokoto', 'Taraba', 'Yobe', 'Zamfara',
  ];

  static const bankNames = <String>[
    'Access Bank', 'Fidelity Bank', 'First Bank', 'GTBank', 'Kuda',
    'Moniepoint', 'Opay', 'Sterling Bank', 'UBA', 'Zenith Bank',
  ];

  static const billServices = <BillServiceConfig>[
    BillServiceConfig(
      id: 'airtime',
      name: 'Airtime',
      tagline: 'Top up airtime for any network',
      icon: Icons.phone_android,
      identifierLabel: 'Phone number',
      identifierHint: '0801 234 5678',
      providers: ['MTN', 'Airtel', 'Glo', '9mobile'],
      plansLabel: 'Amount',
      plans: [
        BillPlan('₦100', 100),
        BillPlan('₦200', 200),
        BillPlan('₦500', 500),
        BillPlan('₦1,000', 1000),
        BillPlan('₦2,000', 2000),
      ],
      gradientKey: 'blue',
    ),
    BillServiceConfig(
      id: 'data',
      name: 'Data',
      tagline: 'Buy mobile data bundles',
      icon: Icons.wifi,
      identifierLabel: 'Phone number',
      identifierHint: '0801 234 5678',
      providers: ['MTN', 'Airtel', 'Glo', '9mobile'],
      plansLabel: 'Bundle',
      plans: [
        BillPlan('1GB · 30 days', 1000),
        BillPlan('2GB · 30 days', 1500),
        BillPlan('6GB · 30 days', 3500),
        BillPlan('20GB · 30 days', 9000),
      ],
      gradientKey: 'green',
    ),
    BillServiceConfig(
      id: 'electricity',
      name: 'Electricity',
      tagline: 'Pay power bills and buy units',
      icon: Icons.bolt,
      identifierLabel: 'Meter number',
      identifierHint: 'Enter meter number',
      providers: ['EKEDC', 'IKEDC', 'AEDC', 'PHED', 'KEDCO'],
      plansLabel: 'Amount',
      plans: [
        BillPlan('₦1,000', 1000),
        BillPlan('₦2,500', 2500),
        BillPlan('₦5,000', 5000),
        BillPlan('₦10,000', 10000),
      ],
      gradientKey: 'orange',
    ),
    BillServiceConfig(
      id: 'cabletv',
      name: 'Cable TV',
      tagline: 'Renew DStv, GOtv and StarTimes',
      icon: Icons.live_tv,
      identifierLabel: 'Smartcard / IUC number',
      identifierHint: 'Enter smartcard number',
      providers: ['DStv', 'GOtv', 'StarTimes', 'Showmax'],
      plansLabel: 'Package',
      plans: [
        BillPlan('GOtv Jinja', 3300),
        BillPlan('GOtv Jolli', 4850),
        BillPlan('DStv Compact', 19000),
        BillPlan('DStv Premium', 44500),
      ],
      gradientKey: 'navy',
    ),
    BillServiceConfig(
      id: 'airtime2cash',
      name: 'Airtime2Cash',
      tagline: 'Convert airtime to wallet cash',
      icon: Icons.currency_exchange,
      identifierLabel: 'Phone number',
      identifierHint: '0801 234 5678',
      providers: ['MTN', 'Airtel', 'Glo', '9mobile'],
      plansLabel: 'Airtime value',
      plans: [
        BillPlan('₦500 (get ₦400)', 500),
        BillPlan('₦1,000 (get ₦800)', 1000),
        BillPlan('₦2,000 (get ₦1,600)', 2000),
      ],
      gradientKey: 'green',
      discountPercent: 20,
    ),
    BillServiceConfig(
      id: 'internet',
      name: 'Internet',
      tagline: 'Pay ISP and internet subscriptions',
      icon: Icons.router,
      identifierLabel: 'Account / customer ID',
      identifierHint: 'Enter customer ID',
      providers: ['Spectranet', 'Smile', 'Swift', 'Tizeti'],
      plansLabel: 'Plan',
      plans: [
        BillPlan('Monthly Basic', 12000),
        BillPlan('Monthly Plus', 20000),
        BillPlan('Quarterly Pro', 55000),
      ],
      gradientKey: 'blue',
    ),
    BillServiceConfig(
      id: 'education',
      name: 'Education',
      tagline: 'Pay school fees and exam pins',
      icon: Icons.school,
      identifierLabel: 'Student / registration ID',
      identifierHint: 'Enter student ID',
      providers: ['WAEC', 'JAMB', 'NECO', 'University of Lagos'],
      plansLabel: 'Fee',
      plans: [
        BillPlan('WAEC result checker', 3500),
        BillPlan('JAMB ePIN', 7700),
        BillPlan('Tuition instalment', 120000),
      ],
      gradientKey: 'navy',
    ),
    BillServiceConfig(
      id: 'betting',
      name: 'Betting',
      tagline: 'Fund your betting wallet',
      icon: Icons.sports_soccer,
      identifierLabel: 'Betting user ID',
      identifierHint: 'Enter user ID',
      providers: ['Bet9ja', 'SportyBet', '1xBet', 'BetKing'],
      plansLabel: 'Amount',
      plans: [
        BillPlan('₦500', 500),
        BillPlan('₦1,000', 1000),
        BillPlan('₦5,000', 5000),
      ],
      gradientKey: 'orange',
    ),
    BillServiceConfig(
      id: 'giftcards',
      name: 'Gift Cards',
      tagline: 'Buy iTunes, Steam and Google Play cards',
      icon: Icons.card_giftcard,
      identifierLabel: 'Recipient e-mail',
      identifierHint: 'name@example.com',
      providers: ['iTunes', 'Steam', 'Google Play', 'Amazon'],
      plansLabel: 'Card value',
      plans: [
        BillPlan('\$10 card', 16000),
        BillPlan('\$25 card', 40000),
        BillPlan('\$50 card', 80000),
      ],
      gradientKey: 'green',
    ),
  ];

  static BillServiceConfig serviceById(String id) => billServices.firstWhere(
        (s) => s.id == id,
        orElse: () => billServices.first,
      );
}