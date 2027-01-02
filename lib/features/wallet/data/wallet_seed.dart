// DEMO DATA — replace when backend endpoint is available.
// Wallet balances, transactions, KYC labels and bill/VTU services (W01-W66).
import 'package:flutter/material.dart';

import '../domain/wallet_models.dart';

class WalletSeed {
  const WalletSeed._();

  static const num startingCash = 125750;
  static const num startingCoins = 8750;

  // DEMO DATA — pending payout shown on 19 and 28.
  static const num pendingCash = 12500;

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

  // 21 · Vocalhive Coin Wallet (49:4654) — DEMO DATA.
  static const List<CoinBucket> coinBuckets = [
    CoinBucket(
      kind: CoinBucketKind.purchased,
      name: 'Purchased Coins',
      subtitle: 'Spend anywhere · 80% convertible',
      amount: 3500,
    ),
    CoinBucket(
      kind: CoinBucketKind.earned,
      name: 'Earned Coins',
      subtitle: 'Convertible to cash · eligible',
      amount: 1750,
    ),
    CoinBucket(
      kind: CoinBucketKind.promotional,
      name: 'Promotional Coins',
      subtitle: 'Spend only · non-withdrawable',
      amount: 1000,
    ),
    CoinBucket(
      kind: CoinBucketKind.pending,
      name: 'Pending Coins',
      subtitle: 'Clears in 24–48 hrs',
      amount: 2500,
    ),
  ];

  static const List<CoinTransaction> coinTransactions = [
    CoinTransaction(
      kind: CoinTransactionKind.purchase,
      title: 'Coin Purchase',
      subtitle: 'Visa •••• 4242 · Dec 19, 09:30',
      amount: 2000,
      isCredit: true,
    ),
    CoinTransaction(
      kind: CoinTransactionKind.earned,
      title: 'Coins Earned',
      subtitle: 'Contest Prize · Dec 18, 20:15',
      amount: 1250,
      isCredit: true,
    ),
    CoinTransaction(
      kind: CoinTransactionKind.sent,
      title: 'Coins Sent',
      subtitle: 'To @ada_vibes · Dec 17, 12:15',
      amount: 2025,
      isCredit: false,
    ),
  ];

  // 21a · Buy Coins – Coin Packages (49:4802) — DEMO DATA. 1 coin = ₦1.
  static const List<CoinPackage> coinPackages = [
    CoinPackage(coins: 500, price: 500),
    CoinPackage(coins: 1000, price: 1000, popular: true),
    CoinPackage(coins: 2500, price: 2500),
    CoinPackage(coins: 5000, price: 5000),
  ];

  // 21b · Coin Categories & Eligibility (49:4948) — DEMO RULES.
  // Amounts are filled from the live coin wallet buckets.
  static const List<CoinCategory> coinCategories = [
    CoinCategory(
      kind: CoinBucketKind.purchased,
      amount: 0,
      spend: true,
      convert: true,
      withdraw: false,
      note: 'Up to 80% convertible to cash.',
    ),
    CoinCategory(
      kind: CoinBucketKind.earned,
      amount: 0,
      spend: true,
      convert: true,
      withdraw: true,
      note: 'Convertible after contest settlement.',
    ),
    CoinCategory(
      kind: CoinBucketKind.promotional,
      amount: 0,
      spend: true,
      convert: false,
      withdraw: false,
      note: 'Spend only · non-withdrawable.',
    ),
    CoinCategory(
      kind: CoinBucketKind.pending,
      amount: 0,
      spend: false,
      convert: false,
      withdraw: false,
      note: 'Clears in 24–48 hrs after payment.',
    ),
  ];

  // 23 · Convert Coins to Cash — DEMO RULES. 1 Coin = ₦0.95, 1% conversion fee.
  static const num coinCashRate = 0.95;
  static const double coinCashFeePercent = 1;
  static const num coinCashDefault = 2000;
  static const List<num> coinCashPresets = [500, 1000, 2000, 5000];

  // 24 · Send Coins — DEMO recipients and rules. Flat transfer fee of 50 coins.
  static const num coinSendFee = 50;
  static const num coinSendDefault = 2000;
  static const List<num> coinSendPresets = [500, 1000, 2000, 5000];
  static const List<CoinRecipient> coinSendRecipients = [
    CoinRecipient(
      name: 'Ada Vibes',
      handle: 'ada_vibes',
      id: 'VH-20481',
      initial: 'A',
      colorValue: 0xFF6D28D9,
    ),
    CoinRecipient(
      name: 'Tunde B.',
      handle: 'tundebeats',
      id: 'VH-19872',
      initial: 'T',
      colorValue: 0xFF1558E8,
    ),
    CoinRecipient(
      name: 'Kemi O.',
      handle: 'kemi_sings',
      id: 'VH-21034',
      initial: 'K',
      colorValue: 0xFF16A34A,
    ),
  ];

  // 26 · Currency Converter — DEMO currencies. rateToUsd is the
  // indicative value of 1 unit in USD; 1 NGN = 0.000675 USD matches
  // the Figma frame. Conversion fee: 1% of the source amount.
  static const int currencyConvertDefault = 50000;
  static const double currencyFeePercent = 1;
  static const String currencyRateSource = 'Provider API · Indicative';
  static const List<CurrencyInfo> currencies = [
    CurrencyInfo(
      code: 'NGN',
      name: 'Nigerian Naira',
      symbol: '₦',
      colorValue: 0xFF16A34A,
      rateToUsd: 0.000675,
    ),
    CurrencyInfo(
      code: 'USD',
      name: 'US Dollar',
      symbol: r'$',
      colorValue: 0xFF1558E8,
      rateToUsd: 1,
    ),
    CurrencyInfo(
      code: 'GBP',
      name: 'British Pound',
      symbol: '£',
      colorValue: 0xFF6D28D9,
      rateToUsd: 1.274,
    ),
    CurrencyInfo(
      code: 'EUR',
      name: 'Euro',
      symbol: '€',
      colorValue: 0xFFF5A623,
      rateToUsd: 1.098,
    ),
  ];

  // 27 · Multi-Currency Wallet — DEMO starting balances for the foreign
  // wallets. NGN uses the wallet cash balance (startingCash).
  static const Map<String, num> currencyStartingBalances = {
    'USD': 125,
    'GBP': 80,
    'EUR': 65,
  };

  // 29 · Add Money — DEMO defaults and rules. Fees are ₦0.00 for every
  // funding method in this demo. MAX uses the top-up limit.
  static const int addMoneyDefault = 50000;
  static const int addMoneyMax = 500000;
  static const List<int> addMoneyPresets = [10000, 20000, 50000, 100000];
  // 29a · Add Money – Confirmation — DEMO account that receives transfers.
  static const String addMoneyBankName = 'Vocalhive Ltd · Wema Bank';
  static const String addMoneyAccountNumber = '0123456789';

  // 30 · Withdraw Money — DEMO defaults and rules. Flat ₦50 fee per
  // withdrawal; the fee never exceeds the amount.
  static const int withdrawDefault = 30000;
  static const num withdrawFee = 50;
  // DEMO: 30b · Withdraw – Processing shows for this time, then 30c opens.
  static const Duration withdrawProcessDelay = Duration(milliseconds: 1800);
  static const List<int> withdrawPresets = [10000, 20000, 30000, 50000];
  static const List<WithdrawBank> withdrawBanks = [
    WithdrawBank(
      bankName: 'GTBank',
      accountName: 'Ada Vibes',
      maskedNumber: '•••• 4821',
      initial: 'G',
      colorValue: 0xFF1558E8,
    ),
    WithdrawBank(
      bankName: 'Kuda',
      accountName: 'Ada Vibes',
      maskedNumber: '•••• 9034',
      initial: 'K',
      colorValue: 0xFFF5A623,
    ),
  ];

  // 25 · Send Money – Cash Transfer — DEMO recipients and rules.
  // Transfer fee: 0.1% of the amount (₦25 on ₦25,000).
  static const double cashSendFeePercent = 0.1;
  static const num cashSendDefault = 25000;
  static const List<num> cashSendPresets = [5000, 10000, 25000, 50000];
  static const List<CashRecipient> cashSendUsers = [
    CashRecipient(
      name: 'Ada Vibes',
      detail: '@ada_vibes · VH-20481',
      handle: 'ada_vibes',
      id: 'VH-20481',
      initial: 'A',
      colorValue: 0xFF6D28D9,
    ),
    CashRecipient(
      name: 'Tunde B.',
      detail: '@tundebeats · VH-19872',
      handle: 'tundebeats',
      id: 'VH-19872',
      initial: 'T',
      colorValue: 0xFF1558E8,
    ),
    CashRecipient(
      name: 'Kemi O.',
      detail: '@kemi_sings · VH-21034',
      handle: 'kemi_sings',
      id: 'VH-21034',
      initial: 'K',
      colorValue: 0xFF16A34A,
    ),
  ];
  static const List<CashRecipient> cashSendBanks = [
    CashRecipient(
      name: 'Chidi Okeke',
      detail: 'GTBank · •••• 4821',
      id: 'GTBank · •••• 4821',
      initial: 'C',
      colorValue: 0xFF1659E8,
    ),
    CashRecipient(
      name: 'Ngozi Adeyemi',
      detail: 'Access Bank · •••• 7390',
      id: 'Access Bank · •••• 7390',
      initial: 'N',
      colorValue: 0xFF16A34A,
    ),
    CashRecipient(
      name: 'Tunde Bello',
      detail: 'Kuda · •••• 1502',
      id: 'Kuda · •••• 1502',
      initial: 'T',
      colorValue: 0xFF6D28D9,
    ),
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