// Wallet, KYC and bills state in Riverpod.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../data/wallet_repository.dart';
import '../../data/wallet_seed.dart';
import '../../domain/wallet_models.dart';

final walletControllerProvider =
    NotifierProvider<WalletController, WalletState>(WalletController.new);

class WalletController extends Notifier<WalletState> {
  @override
  WalletState build() {
    final memberId = ref.watch(currentMemberProvider.select((m) => m?.id));
    _load++; // Drops the answer to a request made for the previous member.
    if (memberId == null) {
      return const WalletState(
        cash: WalletSeed.startingCash,
        coins: WalletSeed.startingCoins,
        transactions: WalletSeed.transactions,
        currencyBalances: WalletSeed.currencyStartingBalances,
      );
    }
    Future.microtask(refresh);
    return const WalletState(cash: 0, coins: 0, transactions: [], isLive: true, loading: true, loaded: false);
  }

  int _load = 0;

  /// Reloads balances and history from the backend. Does nothing with demo data.
  Future<void> refresh() async {
    if (!ref.mounted || !state.isLive) return;
    final load = ++_load;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final data = await ref.read(walletRepositoryProvider).load();
      if (!ref.mounted || load != _load) return;
      state = state.copyWith(
        cash: data.cash,
        coins: data.coins,
        transactions: data.transactions,
        loading: false,
        loaded: true,
      );
    } catch (e) {
      if (!ref.mounted || load != _load) return;
      state = state.copyWith(
        loading: false,
        error: e is ApiError ? e.userMessage : 'Could not load your wallet.',
      );
    }
  }

  /// Payments have no backend endpoint yet. With a real wallet they are refused,
  /// so the app never shows money moving when it did not. See VocalhiveApp for the message.
  bool refuseWhenLive() {
    if (!state.isLive) return false;
    state = state.copyWith(blockedCount: state.blockedCount + 1);
    return true;
  }

  bool get hasPin => state.hasPin;

  void toggleBalanceVisibility() {
    state = state.copyWith(balanceVisible: !state.balanceVisible);
  }

  void _addTransaction({
    required String title,
    required String subtitle,
    required num amount,
    required bool isCredit,
    required String category,
    String reference = '',
  }) {
    final tx = WalletTransaction(
      id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      subtitle: subtitle,
      amount: amount,
      isCredit: isCredit,
      time: 'Just now',
      category: category,
      reference: reference,
    );
    state = state.copyWith(transactions: [tx, ...state.transactions]);
  }

  /// Adds money to cash balance. Returns false for non-positive amounts.
  bool addMoney(num amount) {
    if (refuseWhenLive()) return false;
    if (amount <= 0) return false;
    state = state.copyWith(cash: state.cash + amount);
    _addTransaction(
      title: 'Wallet top-up',
      subtitle: 'Bank transfer',
      amount: amount,
      isCredit: true,
      category: 'Cash',
      reference: reference,
    );
    return true;
  }

  bool withdraw(num amount) {
    if (refuseWhenLive()) return false;
    if (amount <= 0 || amount > state.cash) return false;
    state = state.copyWith(cash: state.cash - amount);
    _addTransaction(
      title: 'Withdrawal',
      subtitle: 'To linked bank account',
      amount: amount,
      isCredit: false,
      category: 'Cash',
    );
    return true;
  }

  bool transfer(num amount, String recipient) {
    if (refuseWhenLive()) return false;
    if (amount <= 0 || amount > state.cash || recipient.trim().isEmpty) {
      return false;
    }
    state = state.copyWith(cash: state.cash - amount);
    _addTransaction(
      title: 'Withdrawal',
      subtitle: 'To ${bank.bankName} · ${bank.maskedNumber}',
      amount: total,
      isCredit: false,
      category: 'Cash',
      reference: reference,
    );
    return state.cash;
  }

  /// Sends cash to a recipient and debits the amount plus fee.
  /// Returns false when the balance cannot cover the total. [reference] is the
  /// transfer reference, shown on 31a · Transaction Details.
  bool sendMoney({
    required num amount,
    required num fee,
    required CashRecipient recipient,
    bool isBank = false,
    String reference = '',
  }) {
    final total = amount + fee;
    if (amount <= 0 || total > state.cash) return false;
    state = state.copyWith(cash: state.cash - total);
    final bank = recipient.id.split(' · ').first;
    _addTransaction(
      title: 'Transfer to ${recipient.name}',
      subtitle: isBank ? 'Bank transfer · $bank' : 'Vocalhive transfer',
      amount: total,
      isCredit: false,
      category: 'Transfer',
      reference: reference,
    );
    return true;
  }

  /// Cash held in [code]: NGN is the wallet cash; USD, GBP and EUR use
  /// [WalletState.currencyBalances].
  num currencyBalance(String code) =>
      code == 'NGN' ? state.cash : (state.currencyBalances[code] ?? 0);

  /// Total value of all wallets in USD, at the demo rates in
  /// [WalletSeed.currencies]. Used on 27 · Multi-Currency Wallet.
  num get totalUsd => [
        for (final c in WalletSeed.currencies)
          currencyBalance(c.code) * c.rateToUsd,
      ].fold<num>(0, (sum, value) => sum + value);

  /// Converts [amount] of [from] into [converted] of [to]. The fee is
  /// already inside [amount]. Returns false when the balance is too low.
  bool exchangeCurrency({
    required CurrencyInfo from,
    required CurrencyInfo to,
    required num amount,
    required num converted,
  }) {
    if (amount <= 0 || converted <= 0 || from.code == to.code) return false;
    if (amount > currencyBalance(from.code)) return false;
    final balances = Map<String, num>.from(state.currencyBalances);
    var cash = state.cash;
    if (from.code == 'NGN') {
      cash = _toCents(cash - amount);
    } else {
      balances[from.code] = _toCents((balances[from.code] ?? 0) - amount);
    }
    if (to.code == 'NGN') {
      cash = _toCents(cash + converted);
    } else {
      balances[to.code] = _toCents((balances[to.code] ?? 0) + converted);
    }
    state = state.copyWith(cash: cash, currencyBalances: balances);
    // Wallet history is in naira, so it only holds rows where cash moves.
    if (from.code == 'NGN') {
      _addTransaction(
        title: 'Converted to ${to.code}',
        subtitle: 'From NGN wallet',
        amount: amount,
        isCredit: false,
        category: 'Convert',
      );
    } else if (to.code == 'NGN') {
      _addTransaction(
        title: 'Converted from ${from.code}',
        subtitle: 'From ${from.code} wallet',
        amount: converted,
        isCredit: true,
        category: 'Convert',
      );
    }
    return true;
  }

  /// Cash to V-Coins conversion. 1 coin = ₦100 in this demo.
  bool convertToCoins(num coins) {
    if (refuseWhenLive()) return false;
    final cost = coins * 100;
    if (coins <= 0 || cost > state.cash) return false;
    state = state.copyWith(cash: state.cash - cost, coins: state.coins + coins);
    _addTransaction(
      title: 'Converted to V-Coins',
      subtitle: '$coins V-Coins',
      amount: coins,
      isCredit: true,
      category: 'V-Coin',
    );
    return true;
  }

  /// Debits cash for a bill/VTU purchase. Returns false when the balance is too low.
  bool purchaseBill({
    required num amount,
    required String title,
    required String subtitle,
  }) {
    if (refuseWhenLive()) return false;
    if (amount <= 0 || amount > state.cash) return false;
    state = state.copyWith(cash: state.cash - amount);
    _addTransaction(
      title: title,
      subtitle: subtitle,
      amount: amount,
      isCredit: false,
      category: 'Bills',
    );
    return true;
  }

  /// Deducts V-Coins for a gift. Returns false when the balance is too low.
  bool spendCoins(num coins, {required String reason}) {
    if (refuseWhenLive()) return false;
    if (coins <= 0) return false;
    if (coins > state.coins) return false;
    state = state.copyWith(coins: state.coins - coins);
    _addTransaction(
      title: 'Gift sent',
      subtitle: reason,
      amount: coins,
      isCredit: false,
      category: 'V-Coin',
    );
    return true;
  }

  /// Credits cash from a coin-to-cash conversion.
  void creditConvertedCash(num amount, num coins) {
    if (amount <= 0) return;
    state = state.copyWith(cash: state.cash + amount);
    _addTransaction(
      title: 'Coins to Cash',
      subtitle: '$coins Coins converted',
      amount: amount,
      isCredit: true,
      category: 'Cash',
    );
  }

  void creditCoins(num coins, {required String reason}) {
    if (coins <= 0 || state.isLive) return;
    state = state.copyWith(coins: state.coins + coins);
    _addTransaction(
      title: 'V-Coins added',
      subtitle: reason,
      amount: coins,
      isCredit: true,
      category: 'V-Coin',
    );
  }

  /// DEMO ONLY: stores a local hash of the PIN. Never persisted to prefs or sent to the API.
  static String hashPin(String pin) {
    var hash = 0;
    for (final unit in pin.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return 'demo-$hash';
  }

  void setPin(String pin) {
    state = state.copyWith(pinHash: hashPin(pin), pinAttempts: 0, pinLocked: false);
  }

  bool verifyPin(String pin) {
    if (state.pinLocked) return false;
    if (state.pinHash == hashPin(pin)) {
      state = state.copyWith(pinAttempts: 0);
      return true;
    }
    final attempts = state.pinAttempts + 1;
    state = state.copyWith(
      pinAttempts: attempts,
      pinLocked: attempts >= 3,
    );
    return false;
  }

  void resetPin() {
    state = state.copyWith(pinHash: null, pinAttempts: 0, pinLocked: false);
  }
}

/// 21 · Vocalhive Coin Wallet state.
final coinWalletProvider =
    NotifierProvider<CoinWalletController, CoinWalletState>(
        CoinWalletController.new);

class CoinWalletController extends Notifier<CoinWalletState> {
  @override
  CoinWalletState build() => const CoinWalletState(
        buckets: WalletSeed.coinBuckets,
        transactions: WalletSeed.coinTransactions,
      );

  /// Credits a bought package (coins + bonus) to the Purchased Coins bucket.
  bool addPurchasedCoins(CoinPackage package, CoinPaymentMethod method) {
    if (package.totalCoins <= 0) return false;
    final buckets = [
      for (final b in state.buckets)
        if (b.kind == CoinBucketKind.purchased)
          b.copyWith(amount: b.amount + package.totalCoins)
        else
          b,
    ];
    final tx = CoinTransaction(
      kind: CoinTransactionKind.purchase,
      title: 'Coin Purchase',
      subtitle: '${method.label} · Just now',
      amount: package.totalCoins,
      isCredit: true,
    );
    state = CoinWalletState(
      buckets: buckets,
      transactions: [tx, ...state.transactions],
      nairaPerCoin: state.nairaPerCoin,
    );
    return true;
  }

  /// Deducts converted coins: up to 80% of Purchased first, then Earned.
  /// Returns false when the coins are not eligible.
  bool deductConvertedCoins(num coins) {
    if (coins <= 0) return false;
    num purchased = 0;
    num earned = 0;
    for (final b in state.buckets) {
      if (b.kind == CoinBucketKind.purchased) purchased += b.amount;
      if (b.kind == CoinBucketKind.earned) earned += b.amount;
    }
    final cap = purchased * CoinCategory.purchasedConvertibleShare;
    final fromPurchased = coins <= cap ? coins : cap;
    final fromEarned = coins - fromPurchased;
    if (fromEarned > earned) return false;
    final buckets = [
      for (final b in state.buckets)
        if (b.kind == CoinBucketKind.purchased)
          b.copyWith(amount: b.amount - fromPurchased)
        else if (b.kind == CoinBucketKind.earned)
          b.copyWith(amount: b.amount - fromEarned)
        else
          b,
    ];
    final tx = CoinTransaction(
      kind: CoinTransactionKind.converted,
      title: 'Coins to Cash',
      subtitle: 'NGN Cash Wallet · Just now',
      amount: coins,
      isCredit: false,
    );
    state = CoinWalletState(
      buckets: buckets,
      transactions: [tx, ...state.transactions],
      nairaPerCoin: state.nairaPerCoin,
    );
    return true;
  }

  /// Deducts sent coins (amount + fee) and records the transfer.
  /// Uses Purchased first, then Earned, then Promotional. Pending stays locked.
  bool deductSentCoins(num total, CoinRecipient recipient) {
    if (total <= 0 || total > state.available) return false;
    num left = total;
    final buckets = <CoinBucket>[];
    for (final b in state.buckets) {
      if (b.kind == CoinBucketKind.pending) {
        buckets.add(b);
        continue;
      }
      final take = left <= 0 ? 0 : (b.amount < left ? b.amount : left);
      left -= take;
      buckets.add(b.copyWith(amount: b.amount - take));
    }
    if (left > 0) return false;
    final tx = CoinTransaction(
      kind: CoinTransactionKind.sent,
      title: 'Coins Sent',
      subtitle: 'To @${recipient.handle} · Just now',
      amount: total,
      isCredit: false,
    );
    state = CoinWalletState(
      buckets: buckets,
      transactions: [tx, ...state.transactions],
      nairaPerCoin: state.nairaPerCoin,
    );
    return true;
  }
}

/// 21a · Buy Coins – Coin Packages selection state.
class CoinPurchaseState {
  const CoinPurchaseState({
    required this.package,
    this.method = CoinPaymentMethod.visa,
  });

  final CoinPackage package;
  final CoinPaymentMethod method;

  CoinPurchaseState copyWith({CoinPackage? package, CoinPaymentMethod? method}) {
    return CoinPurchaseState(
      package: package ?? this.package,
      method: method ?? this.method,
    );
  }
}

final coinPurchaseProvider =
    NotifierProvider<CoinPurchaseController, CoinPurchaseState>(
        CoinPurchaseController.new);

class CoinPurchaseController extends Notifier<CoinPurchaseState> {
  @override
  CoinPurchaseState build() => CoinPurchaseState(
        package: WalletSeed.coinPackages.firstWhere((p) => p.popular),
      );

  void selectPackage(CoinPackage package) =>
      state = state.copyWith(package: package);

  void selectMethod(CoinPaymentMethod method) =>
      state = state.copyWith(method: method);

  /// Pays for the selected package with the selected method.
  bool confirmPurchase() {
    final wallet = ref.read(coinWalletProvider.notifier);
    return wallet.addPurchasedCoins(state.package, state.method);
  }
}

/// 21b · Coin Categories & Eligibility state.
class CoinCategoriesState {
  const CoinCategoriesState({
    required this.categories,
    this.nairaPerCoin = 1,
  });

  final List<CoinCategory> categories;

  /// DEMO rate: 1 V-Coin = ₦1.
  final num nairaPerCoin;

  num get total => categories.fold<num>(0, (sum, c) => sum + c.amount);

  /// Coins that can go to Coin-to-Cash: 80% of Purchased plus all Earned.
  num get convertibleCoins =>
      categories.fold<num>(0, (sum, c) => sum + c.convertible);

  num get convertibleNaira => convertibleCoins * nairaPerCoin;
}

final coinCategoriesProvider =
    NotifierProvider<CoinCategoriesController, CoinCategoriesState>(
        CoinCategoriesController.new);

class CoinCategoriesController extends Notifier<CoinCategoriesState> {
  @override
  CoinCategoriesState build() {
    final wallet = ref.watch(coinWalletProvider);
    final amounts = {for (final b in wallet.buckets) b.kind: b.amount};
    return CoinCategoriesState(
      categories: [
        for (final c in WalletSeed.coinCategories)
          c.copyWith(amount: amounts[c.kind] ?? 0),
      ],
      nairaPerCoin: wallet.nairaPerCoin,
    );
  }
}

/// 23 · Convert Coins to Cash state.
class CoinConvertState {
  const CoinConvertState({
    required this.amount,
    required this.available,
    this.rate = WalletSeed.coinCashRate,
    this.feePercent = WalletSeed.coinCashFeePercent,
  });

  /// Coins the user wants to convert.
  final num amount;

  /// Eligible coins from the coin wallet: 80% Purchased + all Earned.
  final num available;

  /// DEMO rate: 1 V-Coin = ₦0.95.
  final num rate;

  /// Conversion fee, as a percent of the cash to receive.
  final double feePercent;

  /// Cash before the fee.
  num get cashToReceive => amount * rate;

  num get fee => cashToReceive * feePercent / 100;

  /// Cash that lands in the NGN Wallet.
  num get netCash => cashToReceive - fee;

  bool get canConvert => amount > 0 && amount <= available;
}

final coinConvertProvider =
    NotifierProvider<CoinConvertController, CoinConvertState>(
        CoinConvertController.new);

class CoinConvertController extends Notifier<CoinConvertState> {
  @override
  CoinConvertState build() {
    final categories = ref.watch(coinCategoriesProvider);
    final available = categories.convertibleCoins;
    return CoinConvertState(
      amount: _limit(WalletSeed.coinCashDefault, available),
      available: available,
      rate: WalletSeed.coinCashRate,
      feePercent: WalletSeed.coinCashFeePercent,
    );
  }

  static num _limit(num value, num available) =>
      value.clamp(0, available).toInt();

  /// Sets the coin amount. Never more than the eligible balance.
  void setAmount(num value) {
    final next = value.isNaN ? 0 : _limit(value.round(), state.available);
    state = CoinConvertState(
      amount: next,
      available: state.available,
      rate: state.rate,
      feePercent: state.feePercent,
    );
  }

  /// Selects a quick preset. A preset above the balance is capped at it.
  void selectPreset(num preset) => setAmount(preset);

  /// Uses the full eligible balance.
  void max() => setAmount(state.available);

  /// Deducts the converted coins and credits the net cash to the wallet.
  /// Returns false when the amount is not valid.
  bool confirmConversion() {
    final current = state;
    if (!current.canConvert) return false;
    final deducted = ref
        .read(coinWalletProvider.notifier)
        .deductConvertedCoins(current.amount);
    if (!deducted) return false;
    ref
        .read(walletControllerProvider.notifier)
        .creditConvertedCash(current.netCash, current.amount);
    ref.read(coinConvertResultProvider.notifier).set(
          CoinConversionResult(
            coins: current.amount,
            cash: current.netCash,
            fee: current.fee,
            rate: current.rate,
            reference: _receiptReference('VH-C2C-', DateTime.now()),
          ),
        );
    clear();
    return true;
  }

  /// Clears the convert form. The receipt lives in coinConvertResultProvider.
  void clear() => ref.invalidateSelf();
}

/// Receipt reference like "VH-C2C-552810": prefix plus 6 digits from the time.
num _toCents(num value) => (value * 100).round() / 100;

String _receiptReference(String prefix, DateTime at) {
  final code = (at.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0');
  return '$prefix$code';
}

/// Result of a confirmed conversion, shown on 23b · Coins to Cash Success.
class CoinConversionResult {
  const CoinConversionResult({
    required this.coins,
    required this.cash,
    required this.fee,
    required this.rate,
    required this.reference,
  });

  /// Coins deducted from the coin wallet.
  final num coins;

  /// Net cash credited to the NGN wallet.
  final num cash;

  final num fee;
  final num rate;
  final String reference;
}

final coinConvertResultProvider =
    NotifierProvider<CoinConvertResultController, CoinConversionResult?>(
        CoinConvertResultController.new);

class CoinConvertResultController extends Notifier<CoinConversionResult?> {
  @override
  CoinConversionResult? build() => null;

  void set(CoinConversionResult result) => state = result;
}

/// Receipt of a confirmed coin send, shown on 24b · Coins Sent Successfully.
class CoinSendResult {
  const CoinSendResult({
    required this.recipient,
    required this.amount,
    required this.fee,
    required this.dateTime,
    required this.reference,
  });

  final CoinRecipient recipient;

  /// Coins sent, without the fee.
  final num amount;

  /// Flat transfer fee in coins.
  final num fee;

  final DateTime dateTime;
  final String reference;
}

final coinSendResultProvider =
    NotifierProvider<CoinSendResultController, CoinSendResult?>(
        CoinSendResultController.new);

class CoinSendResultController extends Notifier<CoinSendResult?> {
  @override
  CoinSendResult? build() => null;

  void set(CoinSendResult result) => state = result;
}

/// Largest amount a send can use after the flat fee.
num _maxSendAmount(num available, num fee) =>
    available > fee ? available - fee : 0;

/// 24 · Send Coins state.
class CoinSendState {
  const CoinSendState({
    required this.recipients,
    required this.query,
    required this.selected,
    required this.amount,
    required this.message,
    required this.available,
    this.fee = WalletSeed.coinSendFee,
  });

  /// All demo recipients.
  final List<CoinRecipient> recipients;

  /// Search text for the search box.
  final String query;

  /// The recipient the coins go to.
  final CoinRecipient? selected;

  /// Coins to send, without the fee.
  final num amount;

  /// Optional message for the recipient.
  final String message;

  /// Spendable coins in the coin wallet.
  final num available;

  /// Flat transfer fee in coins.
  final num fee;

  /// Recipients that match the search text.
  List<CoinRecipient> get matching {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return recipients;
    return recipients
        .where((r) =>
            r.name.toLowerCase().contains(q) ||
            r.handle.toLowerCase().contains(q) ||
            r.id.toLowerCase().contains(q) ||
            '@${r.handle}'.contains(q))
        .toList();
  }

  /// Coins to send plus the flat fee.
  num get totalToDeduct => amount + fee;

  /// Largest amount the user can send after the fee.
  num get maxAmount => _maxSendAmount(available, fee);

  /// True when a recipient is picked and the total fits the balance.
  bool get canSend =>
      selected != null && amount > 0 && totalToDeduct <= available;
}

final coinSendProvider =
    NotifierProvider<CoinSendController, CoinSendState>(
        CoinSendController.new);

class CoinSendController extends Notifier<CoinSendState> {
  @override
  CoinSendState build() {
    final wallet = ref.watch(coinWalletProvider);
    final available = wallet.available;
    final recipients = WalletSeed.coinSendRecipients;
    final fee = WalletSeed.coinSendFee;
    final limit = _maxSendAmount(available, fee);
    final amount = WalletSeed.coinSendDefault <= limit
        ? WalletSeed.coinSendDefault
        : limit;
    return CoinSendState(
      recipients: recipients,
      query: '',
      selected: recipients.isEmpty ? null : recipients.first,
      amount: amount.toInt(),
      message: '',
      available: available,
      fee: fee,
    );
  }

  num _limit(num value) {
    final v = value.isNaN || value < 0 ? 0 : value.round();
    final max = state.maxAmount;
    return v > max ? max : v;
  }

  CoinSendState _copy({
    String? query,
    CoinRecipient? selected,
    num? amount,
    String? message,
  }) {
    return CoinSendState(
      recipients: state.recipients,
      query: query ?? state.query,
      selected: selected ?? state.selected,
      amount: amount ?? state.amount,
      message: message ?? state.message,
      available: state.available,
      fee: state.fee,
    );
  }

  /// Sets the search text. It does not change the selected recipient.
  void setQuery(String value) => state = _copy(query: value);

  /// Picks the recipient for the transfer.
  void selectRecipient(CoinRecipient recipient) =>
      state = _copy(selected: recipient);

  /// Sets the coin amount. Never more than the balance minus the fee.
  void setAmount(num value) =>
      state = _copy(amount: _limit(value));

  /// Selects a quick preset. A preset above the limit is capped.
  void selectPreset(num preset) => setAmount(preset);

  /// Uses the largest amount the balance allows.
  void max() => setAmount(state.maxAmount);

  /// Sets the optional message.
  void setMessage(String value) => state = _copy(message: value);

  /// Checks the wallet PIN, then deducts coins and fee.
  /// Returns an error text, or null when the coins were sent.
  String? confirmSendWithPin(String pin) {
    final current = state;
    final recipient = current.selected;
    if (recipient == null) return 'Select a recipient first.';
    if (!current.canSend) return 'Not enough coins to send.';
    if (pin.length != 4) return 'Enter your 4-digit PIN.';
    final wallet = ref.read(walletControllerProvider.notifier);
    if (wallet.hasPin && !wallet.verifyPin(pin)) {
      return ref.read(walletControllerProvider).pinLocked
          ? 'PIN locked after 3 wrong attempts.'
          : 'Incorrect transaction PIN.';
    }
    final ok = ref
        .read(coinWalletProvider.notifier)
        .deductSentCoins(current.totalToDeduct, recipient);
    if (!ok) return 'Not enough coins to send.';
    final now = DateTime.now();
    ref.read(coinSendResultProvider.notifier).set(
          CoinSendResult(
            recipient: recipient,
            amount: current.amount,
            fee: current.fee,
            dateTime: now,
            reference: _receiptReference('VH-CCN-', now),
          ),
        );
    return null;
  }
}

/// Receipt of a confirmed cash send, shown on 25b · Send Money – Success.
class CashSendResult {
  const CashSendResult({
    required this.recipient,
    required this.amount,
    required this.fee,
    required this.dateTime,
    required this.reference,
  });

  final CashRecipient recipient;

  /// Cash sent, without the fee.
  final num amount;

  /// Transfer fee in naira.
  final num fee;

  final DateTime dateTime;
  final String reference;
}

final cashSendResultProvider =
    NotifierProvider<CashSendResultController, CashSendResult?>(
        CashSendResultController.new);

class CashSendResultController extends Notifier<CashSendResult?> {
  @override
  CashSendResult? build() => null;

  void set(CashSendResult result) => state = result;
}

/// Outcome of Confirm Transfer on 25a · Send Money Confirmation.
enum CashSendOutcome { sent, failed, notEnoughCash }

/// Failed transfer shown on 25c · Send Money – Failed.
/// No money is debited.
class CashSendFailure {
  const CashSendFailure({
    required this.recipient,
    required this.amount,
    required this.fee,
    this.reason = 'Transaction timed out',
  });

  final CashRecipient recipient;
  final num amount;
  final num fee;
  final String reason;
}

final cashSendFailureProvider =
    NotifierProvider<CashSendFailureController, CashSendFailure?>(
        CashSendFailureController.new);

class CashSendFailureController extends Notifier<CashSendFailure?> {
  @override
  CashSendFailure? build() => null;

  void set(CashSendFailure? failure) => state = failure;
}

/// 25 · Send Money – Cash Transfer state.
class CashSendState {
  const CashSendState({
    required this.target,
    required this.users,
    required this.banks,
    required this.user,
    required this.bank,
    required this.amount,
    required this.description,
    required this.available,
  });

  /// Selected tab: Vocalhive user or bank account.
  final CashSendTarget target;

  /// Demo Vocalhive users.
  final List<CashRecipient> users;

  /// Demo bank beneficiaries.
  final List<CashRecipient> banks;

  /// Selected Vocalhive user.
  final CashRecipient user;

  /// Selected bank beneficiary.
  final CashRecipient bank;

  /// Cash to transfer, in naira. The fee is not included.
  final num amount;

  /// Optional transfer description.
  final String description;

  /// Cash in the NGN wallet.
  final num available;

  /// The recipient the money goes to.
  CashRecipient get recipient =>
      target == CashSendTarget.vocalhiveUser ? user : bank;

  /// Transfer fee: 0.1% of the amount, rounded to the kobo.
  num get fee => _cashSendFee(amount);

  /// Cash to deduct: amount plus fee.
  num get total => amount + fee;

  /// Largest amount the wallet can cover, including the fee.
  num get maxAmount => _maxCashSendAmount(available);

  /// True when the amount is above zero and the total fits the balance.
  bool get canContinue => amount > 0 && total <= available;
}

double _cashSendFee(num amount) =>
    ((amount * WalletSeed.cashSendFeePercent / 100) * 100).round() / 100;

num _maxCashSendAmount(num available) {
  if (available <= 0) return 0;
  var amount =
      (available / (1 + WalletSeed.cashSendFeePercent / 100)).floor();
  while (amount > 0 && amount + _cashSendFee(amount) > available) {
    amount--;
  }
  return amount;
}

final cashSendProvider =
    NotifierProvider<CashSendController, CashSendState>(
        CashSendController.new);

class CashSendController extends Notifier<CashSendState> {
  /// Demo rule: the first send to Ada Vibes times out.
  bool _adaTimedOut = false;

  @override
  CashSendState build() {
    final available = ref.watch(walletControllerProvider).cash;
    final users = WalletSeed.cashSendUsers;
    final banks = WalletSeed.cashSendBanks;
    final limit = _maxCashSendAmount(available);
    final amount = WalletSeed.cashSendDefault <= limit
        ? WalletSeed.cashSendDefault
        : limit;
    return CashSendState(
      target: CashSendTarget.vocalhiveUser,
      users: users,
      banks: banks,
      user: users.first,
      bank: banks.first,
      amount: amount.toInt(),
      description: '',
      available: available,
    );
  }

  num _limit(num value) {
    final v = value.isNaN || value < 0 ? 0 : value.floor();
    final max = state.maxAmount;
    return v > max ? max : v;
  }

  CashSendState _copy({
    CashSendTarget? target,
    CashRecipient? user,
    CashRecipient? bank,
    num? amount,
    String? description,
  }) {
    return CashSendState(
      target: target ?? state.target,
      users: state.users,
      banks: state.banks,
      user: user ?? state.user,
      bank: bank ?? state.bank,
      amount: amount ?? state.amount,
      description: description ?? state.description,
      available: state.available,
    );
  }

  /// Switches between Vocalhive user and bank account recipients.
  void setTarget(CashSendTarget value) => state = _copy(target: value);

  /// Picks the Vocalhive user recipient.
  void selectUser(CashRecipient recipient) => state = _copy(user: recipient);

  /// Picks the bank beneficiary.
  void selectBank(CashRecipient recipient) => state = _copy(bank: recipient);

  /// Sets the cash amount. Never more than the balance minus the fee.
  void setAmount(num value) => state = _copy(amount: _limit(value));

  /// Selects a quick preset. A preset above the limit is capped.
  void selectPreset(num preset) => setAmount(preset);

  /// Uses the largest amount the balance allows.
  void max() => setAmount(state.maxAmount);

  /// Sets the optional description.
  void setDescription(String value) => state = _copy(description: value);

  /// Tries to send the money. The first send to Ada Vibes times out in this
  /// demo: no money is debited and 25c opens. The next attempt (Try Again)
  /// sends the money.
  CashSendOutcome confirmSend() {
    final current = state;
    if (!current.canContinue) return CashSendOutcome.notEnoughCash;
    if (current.target == CashSendTarget.vocalhiveUser &&
        current.recipient.handle == 'ada_vibes' &&
        !_adaTimedOut) {
      _adaTimedOut = true;
      ref.read(cashSendFailureProvider.notifier).set(
            CashSendFailure(
              recipient: current.recipient,
              amount: current.amount,
              fee: current.fee,
            ),
          );
      return CashSendOutcome.failed;
    }
    final now = DateTime.now();
    final reference = _receiptReference('VH-TRF-', now);
    final ok = ref.read(walletControllerProvider.notifier).sendMoney(
          amount: current.amount,
          fee: current.fee,
          recipient: current.recipient,
          isBank: current.target == CashSendTarget.bankAccount,
          reference: reference,
        );
    if (!ok) return CashSendOutcome.notEnoughCash;
    ref.read(cashSendFailureProvider.notifier).set(null);
    ref.read(cashSendResultProvider.notifier).set(
          CashSendResult(
            recipient: current.recipient,
            amount: current.amount,
            fee: current.fee,
            dateTime: now,
            reference: reference,
          ),
        );
    return CashSendOutcome.sent;
  }
}

/// 26 · Currency Converter state.
class CurrencyConverterState {
  const CurrencyConverterState({
    required this.currencies,
    required this.from,
    required this.to,
    required this.amount,
    required this.ngnBalance,
    required this.updatedAt,
    this.foreignBalances = const {},
  });

  final List<CurrencyInfo> currencies;
  final CurrencyInfo from;
  final CurrencyInfo to;

  /// Source amount, whole units of [from].
  final int amount;

  /// NGN Wallet cash, shown as the NGN balance.
  final num ngnBalance;

  /// Indicative quote time.
  final DateTime updatedAt;

  /// Cash held in USD, GBP and EUR wallets.
  final Map<String, num> foreignBalances;

  /// Indicative value of 1 [from] unit in [to].
  num get rate => from.rateToUsd / to.rateToUsd;

  /// 1% of the source amount.
  num get fee => amount * WalletSeed.currencyFeePercent / 100;

  /// Amount received in [to] after the fee.
  num get converted => (amount - fee) * rate;

  /// Amount received in [to], rounded to cents.
  num get received => (converted * 100).round() / 100;

  /// Cash in the NGN wallet or in a held foreign currency.
  num balanceOf(CurrencyInfo currency) => currency.code == 'NGN'
      ? ngnBalance
      : (foreignBalances[currency.code] ?? 0);

  bool get canContinue =>
      amount > 0 && from.code != to.code && amount <= balanceOf(from);
}

final currencyConverterProvider =
    NotifierProvider<CurrencyConverterController, CurrencyConverterState>(
        CurrencyConverterController.new);

class CurrencyConverterController
    extends Notifier<CurrencyConverterState> {
  @override
  CurrencyConverterState build() {
    final wallet = ref.watch(walletControllerProvider);
    final currencies = WalletSeed.currencies;
    return CurrencyConverterState(
      currencies: currencies,
      from: currencies[0],
      to: currencies[1],
      amount: WalletSeed.currencyConvertDefault,
      ngnBalance: wallet.cash,
      foreignBalances: wallet.currencyBalances,
      // Demo quote time from the Figma frame.
      updatedAt: DateTime(2026, 12, 21, 11, 12),
    );
  }

  CurrencyConverterState _copy({
    CurrencyInfo? from,
    CurrencyInfo? to,
    int? amount,
  }) {
    return CurrencyConverterState(
      currencies: state.currencies,
      from: from ?? state.from,
      to: to ?? state.to,
      amount: amount ?? state.amount,
      ngnBalance: state.ngnBalance,
      foreignBalances: state.foreignBalances,
      updatedAt: state.updatedAt,
    );
  }

  /// Sets the source amount, never below zero.
  void setAmount(int value) => state = _copy(amount: value < 0 ? 0 : value);

  /// Picks the source currency. Picking the target currency swaps them.
  void selectFrom(CurrencyInfo currency) {
    if (currency.code == state.from.code) return;
    if (currency.code == state.to.code) {
      state = _copy(from: currency, to: state.from);
    } else {
      state = _copy(from: currency);
    }
  }

  /// Picks the target currency. Picking the source currency swaps them.
  void selectTo(CurrencyInfo currency) {
    if (currency.code == state.to.code) return;
    if (currency.code == state.from.code) {
      state = _copy(from: state.to, to: currency);
    } else {
      state = _copy(to: currency);
    }
  }

  /// Swaps the source and target currencies.
  void swap() => state = _copy(from: state.to, to: state.from);

  /// Converts the money: debits the source wallet and credits the target
  /// wallet. Returns an error text, or null when the conversion was made.
  String? confirmConversion() {
    final current = state;
    if (!current.canContinue) {
      return current.amount <= 0
          ? 'Enter an amount to convert.'
          : 'Not enough ${current.from.code} balance.';
    }
    final received = current.received;
    if (received <= 0) return 'This amount is too small to convert.';
    final ok = ref.read(walletControllerProvider.notifier).exchangeCurrency(
          from: current.from,
          to: current.to,
          amount: current.amount,
          converted: received,
        );
    if (!ok) return 'Not enough ${current.from.code} balance.';
    final now = DateTime.now();
    ref.read(currencyConversionResultProvider.notifier).set(
          CurrencyConversionResult(
            from: current.from,
            to: current.to,
            amount: current.amount,
            fee: current.fee,
            converted: received,
            rate: current.rate,
            dateTime: now,
            reference: _receiptReference('VH-FX-', now),
          ),
        );
    return null;
  }
}

/// Funding methods on 29 · Add Money.
enum AddMoneyMethod {
  bankTransfer('Bank Transfer'),
  debitCard('Debit Card'),
  bankAccount('Bank Account'),
  ussd('USSD · *737#');

  const AddMoneyMethod(this.label);

  final String label;
}

/// 29 · Add Money state.
class AddMoneyState {
  const AddMoneyState({
    required this.amount,
    this.method = AddMoneyMethod.bankTransfer,
  });

  /// Amount to add, in naira. Whole naira only.
  final int amount;

  final AddMoneyMethod method;

  /// DEMO rule: no fees for any funding method.
  num get fee => 0;

  /// Amount plus fees.
  num get total => amount + fee;

  /// True when the amount is above zero.
  bool get canContinue => amount > 0;
}

final addMoneyProvider =
    NotifierProvider<AddMoneyController, AddMoneyState>(
        AddMoneyController.new);

class AddMoneyController extends Notifier<AddMoneyState> {
  @override
  AddMoneyState build() =>
      const AddMoneyState(amount: WalletSeed.addMoneyDefault);

  /// Sets the amount. Never below zero or above the top-up limit.
  void setAmount(num value) {
    final next = !value.isFinite || value < 0
        ? 0
        : value.floor().clamp(0, WalletSeed.addMoneyMax);
    state = AddMoneyState(amount: next, method: state.method);
  }

  /// Selects a quick preset.
  void selectPreset(num preset) => setAmount(preset);

  /// Uses the top-up limit.
  void max() => setAmount(WalletSeed.addMoneyMax);

  /// Picks the funding method.
  void selectMethod(AddMoneyMethod method) =>
      state = AddMoneyState(amount: state.amount, method: method);

  /// Starts a top-up for 29a · Add Money – Confirmation: makes the reference
  /// and stores the payment. No money is added yet. Returns null when the
  /// amount is zero.
  AddMoneyPayment? confirm() {
    final current = state;
    if (!current.canContinue) return null;
    final now = DateTime.now();
    final payment = AddMoneyPayment(
      amount: current.amount,
      fee: current.fee,
      method: current.method,
      reference: _receiptReference('VH-FND-', now),
      dateTime: now,
    );
    ref.read(addMoneyPaymentProvider.notifier).set(payment);
    return payment;
  }

  /// Completes the payment for 29b · Add Money – Payment Successful: adds the
  /// amount to the NGN wallet. It runs once; a completed payment is returned
  /// as it is. Returns null when nothing was started.
  AddMoneyPayment? complete() {
    final current = ref.read(addMoneyPaymentProvider);
    if (current == null) return null;
    if (current.status == AddMoneyStatus.completed) return current;
    ref.read(walletControllerProvider.notifier).addMoney(
          current.amount,
          reference: current.reference,
        );
    final done = current.copyWith(status: AddMoneyStatus.completed);
    ref.read(addMoneyPaymentProvider.notifier).set(done);
    return done;
  }
}

/// Status of a top-up started on 29 · Add Money.
enum AddMoneyStatus { awaitingTransfer, completed }

/// Payment shown on 29a · Add Money – Confirmation and 29b · Add Money –
/// Payment Successful.
class AddMoneyPayment {
  const AddMoneyPayment({
    required this.amount,
    required this.fee,
    required this.method,
    required this.reference,
    required this.dateTime,
    this.status = AddMoneyStatus.awaitingTransfer,
  });

  /// Amount to add, in naira.
  final int amount;

  final num fee;

  final AddMoneyMethod method;

  /// "VH-FND-330615"
  final String reference;

  final DateTime dateTime;

  final AddMoneyStatus status;

  /// Amount plus fees, shown on 29a as "Total Payable".
  num get total => amount + fee;

  AddMoneyPayment copyWith({AddMoneyStatus? status}) => AddMoneyPayment(
        amount: amount,
        fee: fee,
        method: method,
        reference: reference,
        dateTime: dateTime,
        status: status ?? this.status,
      );
}

final addMoneyPaymentProvider =
    NotifierProvider<AddMoneyPaymentController, AddMoneyPayment?>(
        AddMoneyPaymentController.new);

class AddMoneyPaymentController extends Notifier<AddMoneyPayment?> {
  @override
  AddMoneyPayment? build() => null;

  void set(AddMoneyPayment? payment) => state = payment;
}

/// 30 · Withdraw Money state.
class WithdrawState {
  const WithdrawState({
    required this.amount,
    required this.banks,
    required this.selectedBank,
    required this.available,
  });

  /// Amount to withdraw, in naira. Whole naira only.
  final int amount;

  final List<WithdrawBank> banks;

  /// Index of the bank account the money goes to.
  final int selectedBank;

  /// NGN wallet cash that can be withdrawn.
  final num available;

  /// The bank account the money goes to.
  WithdrawBank get bank => banks[selectedBank];

  /// DEMO flat fee. Never more than the amount.
  num get fee => amount <= 0
      ? 0
      : (WalletSeed.withdrawFee > amount ? amount : WalletSeed.withdrawFee);

  /// Amount that lands in the bank account.
  num get net => amount - fee;

  /// Amount plus fee, shown on 30a · Withdraw – Confirmation.
  num get totalDeduction => amount + fee;

  /// True when the amount is above zero.
  bool get canContinue => amount > 0;
}

final withdrawProvider =
    NotifierProvider<WithdrawController, WithdrawState>(
        WithdrawController.new);

class WithdrawController extends Notifier<WithdrawState> {
  @override
  WithdrawState build() {
    // Keep the chosen amount and bank when the balance changes. Only the
    // available amount and the upper limit follow the balance.
    ref.listen<WalletState>(walletControllerProvider, (_, next) {
      final limit = _limitOf(next.cash);
      final amount = state.amount > limit ? limit : state.amount;
      if (amount == state.amount && next.cash == state.available) return;
      state = _copy(amount: amount, available: next.cash);
    });
    final available = ref.read(walletControllerProvider).cash;
    final limit = _limitOf(available);
    final amount =
        WalletSeed.withdrawDefault <= limit ? WalletSeed.withdrawDefault : limit;
    return WithdrawState(
      amount: amount,
      banks: WalletSeed.withdrawBanks,
      selectedBank: 0,
      available: available,
    );
  }

  static int _limitOf(num available) =>
      available <= 0 || !available.isFinite ? 0 : available.floor();

  // DEMO: the first payout of the session is declined; see [settle].
  bool _declinedOnce = false;

  WithdrawState _copy({int? amount, int? selectedBank, num? available}) =>
      WithdrawState(
        amount: amount ?? state.amount,
        banks: state.banks,
        selectedBank: selectedBank ?? state.selectedBank,
        available: available ?? state.available,
      );

  /// Sets the amount. Never below zero or above the available balance.
  void setAmount(num value) {
    final limit = _limitOf(state.available);
    final next = !value.isFinite || value < 0
        ? 0
        : value.floor().clamp(0, limit);
    state = _copy(amount: next);
  }

  /// Selects a quick preset.
  void selectPreset(num preset) => setAmount(preset);

  /// Uses the full available balance.
  void max() => setAmount(state.available);

  /// Picks the saved bank account.
  void selectBank(int index) {
    if (index < 0 || index >= state.banks.length) return;
    state = _copy(selectedBank: index);
  }

  /// Starts the payout and stores the receipt for 30b · Withdraw –
  /// Processing. No money is debited while the payout is processing.
  /// Returns null when the amount is zero.
  WithdrawResult? confirm() {
    final current = state;
    if (!current.canContinue) return null;
    final now = DateTime.now();
    final result = WithdrawResult(
      amount: current.amount,
      fee: current.fee,
      net: current.net,
      bank: current.bank,
      reference: _receiptReference('VH-WDR-', now),
      dateTime: now,
    );
    ref.read(withdrawResultProvider.notifier).set(result);
    return result;
  }

  /// Finishes a processing payout. DEMO: the first payout of the session is
  /// declined by the bank: no money is debited and the result becomes failed
  /// (30d · Withdraw – Failed). The next payout succeeds (30c · Withdraw –
  /// Successful) and debits amount plus fee. It runs once; a settled result
  /// is returned as it is. Returns null when nothing was started.
  WithdrawResult? settle() {
    final current = ref.read(withdrawResultProvider);
    if (current == null) return null;
    if (current.status != WithdrawStatus.processing) return current;
    if (!_declinedOnce) {
      _declinedOnce = true;
      final failed = current.copyWith(status: WithdrawStatus.failed);
      ref.read(withdrawResultProvider.notifier).set(failed);
      return failed;
    }
    ref.read(walletControllerProvider.notifier).payWithdrawal(
          amount: current.amount,
          fee: current.fee,
          bank: current.bank,
          reference: current.reference,
        );
    final done = current.copyWith(status: WithdrawStatus.successful);
    ref.read(withdrawResultProvider.notifier).set(done);
    return done;
  }
}

/// Status of a payout started on 30a · Withdraw – Confirmation.
enum WithdrawStatus { processing, successful, failed }

/// Result of a started withdrawal, shown on 30b · Withdraw – Processing,
/// 30c · Withdraw – Successful and 30d · Withdraw – Failed.
class WithdrawResult {
  const WithdrawResult({
    required this.amount,
    required this.fee,
    required this.net,
    required this.bank,
    required this.reference,
    required this.dateTime,
    this.status = WithdrawStatus.processing,
  });

  /// Amount leaving the NGN wallet, before the fee.
  final int amount;

  final num fee;

  /// Amount that lands in the bank account.
  final num net;

  final WithdrawBank bank;

  /// "VH-WDR-661204"
  final String reference;

  final DateTime dateTime;

  final WithdrawStatus status;

  /// Amount plus fee, debited when the payout completes.
  num get totalDeduction => amount + fee;

  WithdrawResult copyWith({WithdrawStatus? status}) => WithdrawResult(
        amount: amount,
        fee: fee,
        net: net,
        bank: bank,
        reference: reference,
        dateTime: dateTime,
        status: status ?? this.status,
      );
}

final withdrawResultProvider =
    NotifierProvider<WithdrawResultController, WithdrawResult?>(
        WithdrawResultController.new);

class WithdrawResultController extends Notifier<WithdrawResult?> {
  @override
  WithdrawResult? build() => null;

  void set(WithdrawResult? result) => state = result;
}

/// Data for 26b · Currency Conversion – Success.
class CurrencyConversionResult {
  const CurrencyConversionResult({
    required this.from,
    required this.to,
    required this.amount,
    required this.fee,
    required this.converted,
    required this.rate,
    required this.dateTime,
    required this.reference,
  });

  final CurrencyInfo from;
  final CurrencyInfo to;
  final num amount;
  final num fee;
  final num converted;
  final num rate;
  final DateTime dateTime;
  final String reference;
}

final currencyConversionResultProvider =
    NotifierProvider<CurrencyConversionResultController,
        CurrencyConversionResult?>(CurrencyConversionResultController.new);

class CurrencyConversionResultController
    extends Notifier<CurrencyConversionResult?> {
  @override
  CurrencyConversionResult? build() => null;

  void set(CurrencyConversionResult? result) => state = result;
}

/// KYC multi-step state (W01-W13).
class KycState {
  const KycState({
    this.step = 0,
    this.data = const KycData(),
    this.errors = const {},
    this.submitted = false,
  });

  final int step;
  final KycData data;
  final Map<String, String> errors;
  final bool submitted;

  KycState copyWith({
    int? step,
    KycData? data,
    Map<String, String>? errors,
    bool? submitted,
  }) {
    return KycState(
      step: step ?? this.step,
      data: data ?? this.data,
      errors: errors ?? this.errors,
      submitted: submitted ?? this.submitted,
    );
  }
}

final kycControllerProvider = NotifierProvider<KycController, KycState>(KycController.new);

class KycController extends Notifier<KycState> {
  @override
  KycState build() => const KycState();

  static const int stepCount = 8;

  Map<String, String> validateStep(int step, KycData data, Map<String, String> draft) {
    final errors = <String, String>{};
    switch (step) {
      case 2: // Personal info (W03)
        if ((draft['fullName'] ?? data.fullName).trim().length < 3) {
          errors['fullName'] = 'Enter your full name as it appears on your ID.';
        }
        if (!RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch((draft['dob'] ?? data.dateOfBirth).trim())) {
          errors['dob'] = 'Use the DD/MM/YYYY format.';
        }
        if ((draft['gender'] ?? data.gender).isEmpty) {
          errors['gender'] = 'Select a gender.';
        }
      case 3: // BVN + OTP (W04-W05)
        final bvn = (draft['bvn'] ?? data.bvn).trim();
        if (!RegExp(r'^\d{11}$').hasMatch(bvn)) {
          errors['bvn'] = 'BVN must be 11 digits.';
        }
        final otp = (draft['bvnOtp'] ?? data.bvnOtp).trim();
        if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
          errors['bvnOtp'] = 'Enter the 6-digit OTP sent to your bank phone.';
        }
      case 4: // NIN (W06)
        if (!RegExp(r'^\d{11}$').hasMatch((draft['nin'] ?? data.nin).trim())) {
          errors['nin'] = 'NIN must be 11 digits.';
        }
      case 5: // Liveness (W07)
        if (!(draft['livenessDone'] == 'true' || data.livenessDone)) {
          errors['liveness'] = 'Complete the liveness check to continue.';
        }
      case 6: // Address (W08)
        if ((draft['address'] ?? data.address).trim().length < 5) {
          errors['address'] = 'Enter your street address.';
        }
        if ((draft['city'] ?? data.city).trim().isEmpty) {
          errors['city'] = 'Enter your city.';
        }
        if ((draft['state'] ?? data.state).trim().isEmpty) {
          errors['state'] = 'Select your state.';
        }
    }
    return errors;
  }

  void updateDraft(Map<String, String> draft) {
    final d = state.data;
    state = state.copyWith(
      data: d.copyWith(
        fullName: draft['fullName'],
        dateOfBirth: draft['dob'],
        gender: draft['gender'],
        bvn: draft['bvn'],
        bvnOtp: draft['bvnOtp'],
        nin: draft['nin'],
        livenessDone: draft['livenessDone'] == null ? null : draft['livenessDone'] == 'true',
        address: draft['address'],
        city: draft['city'],
        state: draft['state'],
      ),
    );
  }

  bool next(Map<String, String> draft) {
    final errors = validateStep(state.step, state.data, draft);
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: errors);
      return false;
    }
    updateDraft(draft);
    state = state.copyWith(errors: const {}, step: state.step + 1);
    return true;
  }

  void back() {
    if (state.step > 0) {
      state = state.copyWith(step: state.step - 1, errors: const {});
    }
  }

  void submit() {
    state = state.copyWith(submitted: true);
  }

  void reset() => state = const KycState();
}

/// Bills / VTU purchase flow (W24-W66).
class BillsFlowState {
  const BillsFlowState({
    this.serviceId,
    this.step = 0,
    this.provider,
    this.identifier = '',
    this.planIndex,
    this.amount,
    this.error,
    this.receiptRef,
  });

  final String? serviceId;

  /// 0 provider, 1 identifier, 2 plan/amount, 3 confirm + PIN, 4 processing, 5 receipt.
  final int step;
  final String? provider;
  final String identifier;
  final int? planIndex;
  final num? amount;
  final String? error;
  final String? receiptRef;

  BillsFlowState copyWith({
    String? serviceId,
    int? step,
    String? provider,
    String? identifier,
    int? planIndex,
    num? amount,
    String? error,
    bool clearError = false,
    String? receiptRef,
  }) {
    return BillsFlowState(
      serviceId: serviceId ?? this.serviceId,
      step: step ?? this.step,
      provider: provider ?? this.provider,
      identifier: identifier ?? this.identifier,
      planIndex: planIndex ?? this.planIndex,
      amount: amount ?? this.amount,
      error: clearError ? null : (error ?? this.error),
      receiptRef: receiptRef ?? this.receiptRef,
    );
  }
}

final billsFlowProvider =
    NotifierProvider<BillsFlowController, BillsFlowState>(BillsFlowController.new);

class BillsFlowController extends Notifier<BillsFlowState> {
  @override
  BillsFlowState build() => const BillsFlowState();

  void start(String serviceId) {
    state = BillsFlowState(serviceId: serviceId);
  }

  void selectProvider(String provider) {
    state = state.copyWith(provider: provider, step: 1, error: null, clearError: true);
  }

  bool submitIdentifier(String identifier) {
    if (identifier.trim().length < 5) {
      state = state.copyWith(error: 'Enter a valid identifier.');
      return false;
    }
    state = state.copyWith(identifier: identifier.trim(), step: 2, error: null, clearError: true);
    return true;
  }

  void selectPlan(int index, num amount) {
    state = state.copyWith(planIndex: index, amount: amount, step: 3, error: null, clearError: true);
  }

  void setAmount(num amount) {
    if (amount <= 0) {
      state = state.copyWith(error: 'Enter an amount above zero.');
      return;
    }
    state = state.copyWith(amount: amount, planIndex: -1, step: 3, error: null, clearError: true);
  }

  /// Confirms with the wallet PIN and debits the wallet cash balance.
  bool confirmWithPin(String pin) {
    final s = state;
    if (s.amount == null || s.amount! <= 0) {
      state = s.copyWith(error: 'Select an amount first.');
      return false;
    }
    final wallet = ref.read(walletControllerProvider.notifier);
    if (wallet.hasPin && !wallet.verifyPin(pin)) {
      state = s.copyWith(error: 'Incorrect transaction PIN.');
      return false;
    }
    if (pin.length != 4) {
      state = s.copyWith(error: 'Enter your 4-digit transaction PIN.');
      return false;
    }
    if (wallet.refuseWhenLive()) return false;
    final service = WalletSeed.serviceById(s.serviceId ?? '');
    final ok = wallet.purchaseBill(
      amount: s.amount!,
      title: '${service.name} purchase',
      subtitle: '${s.provider ?? ''} · ${s.identifier}',
    );
    if (!ok) {
      state = s.copyWith(error: 'Insufficient wallet balance for this purchase.');
      return false;
    }
    final ref_ = 'VH${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    state = s.copyWith(step: 5, receiptRef: ref_, error: null, clearError: true);
    return true;
  }

  void back() {
    if (state.step > 0 && state.step < 4) {
      state = state.copyWith(step: state.step - 1, error: null, clearError: true);
    }
  }

  void reset() => state = const BillsFlowState();
}

// ------------------------------------------------ 31 · Transaction History

/// Filter tabs on 31 · Transaction History.
enum TransactionTab {
  all('All'),
  cash('Cash'),
  coins('Coins'),
  transfers('Transfers'),
  conversions('Conversions'),
  withdrawals('Withdrawals');

  const TransactionTab(this.label);

  final String label;
}

/// Date range options on the Date chip of 31 · Transaction History.
enum TransactionDateFilter {
  all('All time'),
  last7('Last 7 days'),
  last30('Last 30 days'),
  thisMonth('This month');

  const TransactionDateFilter(this.label);

  final String label;
}

/// Status options on the Status chip of 31 · Transaction History.
enum TransactionStatusFilter {
  all('All'),
  completed('Completed'),
  pending('Pending');

  const TransactionStatusFilter(this.label);

  final String label;
}

/// 31 · Transaction History state: search text, tab, date and status filters,
/// sort order and page size.
class TransactionHistoryState {
  const TransactionHistoryState({
    this.query = '',
    this.tab = TransactionTab.all,
    this.date = TransactionDateFilter.all,
    this.status = TransactionStatusFilter.all,
    this.newestFirst = true,
    this.limit = pageSize,
  });

  /// Rows shown at most. "Load More Transactions" adds one page.
  static const int pageSize = 5;

  final String query;
  final TransactionTab tab;

  /// Date chip value. "All time" keeps rows with no readable date.
  final TransactionDateFilter date;

  /// Status chip value.
  final TransactionStatusFilter status;
  final bool newestFirst;
  final int limit;

  TransactionHistoryState copyWith({
    String? query,
    TransactionTab? tab,
    TransactionDateFilter? date,
    TransactionStatusFilter? status,
    bool? newestFirst,
    int? limit,
  }) =>
      TransactionHistoryState(
        query: query ?? this.query,
        tab: tab ?? this.tab,
        date: date ?? this.date,
        status: status ?? this.status,
        newestFirst: newestFirst ?? this.newestFirst,
        limit: limit ?? this.limit,
      );
}

bool _isCoinConversion(WalletTransaction t) =>
    t.category == 'V-Coin' && t.title.startsWith('Converted');

const _txMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Date of a row, read from its time text: "Just now", "Dec 15 · 7:45 PM"
/// or "Dec 19". The year is the latest one that is not after [now]. Returns
/// null when the text has no date that can be read.
DateTime? transactionHistoryDate(String time, DateTime now) {
  final text = time.trim();
  if (text.isEmpty) return null;
  if (text.toLowerCase() == 'just now') return now;
  final parts = text.split('·').map((s) => s.trim()).toList();
  final bits = parts.first.split(RegExp(r'\s+'));
  if (bits.length != 2) return null;
  final month = _txMonths.indexOf(bits[0]);
  final day = int.tryParse(bits[1]);
  if (month < 0 || day == null || day < 1 || day > 31) return null;
  var hour = 0;
  var minute = 0;
  if (parts.length > 1) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$', caseSensitive: false)
        .firstMatch(parts[1]);
    if (m != null) {
      hour = int.parse(m.group(1)!);
      minute = int.parse(m.group(2)!);
      final ap = m.group(3)?.toUpperCase();
      if (ap == 'PM' && hour < 12) hour += 12;
      if (ap == 'AM' && hour == 12) hour = 0;
    }
  }
  // DateTime moves a day past the month end (Feb 31 -> Mar 3), and the month
  // check below keeps out texts like "Dec 32".
  final date = DateTime(now.year, month + 1, day, hour, minute);
  if (date.month != month + 1 || date.day != day) return null;
  if (date.isAfter(now)) return DateTime(now.year - 1, month + 1, day, hour, minute);
  return date;
}

/// Rows for the chosen filters, tab and search text, in the chosen order.
List<WalletTransaction> transactionHistoryRows(
  List<WalletTransaction> all,
  TransactionHistoryState state, {
  DateTime? now,
}) {
  final query = state.query.trim().toLowerCase();
  final today = now ?? DateTime.now();
  final DateTime? from = switch (state.date) {
    TransactionDateFilter.all => null,
    TransactionDateFilter.last7 =>
      DateTime(today.year, today.month, today.day - 6),
    TransactionDateFilter.last30 =>
      DateTime(today.year, today.month, today.day - 29),
    TransactionDateFilter.thisMonth => DateTime(today.year, today.month, 1),
  };
  bool inTab(WalletTransaction t) => switch (state.tab) {
        TransactionTab.all => true,
        TransactionTab.cash =>
          t.category == 'Cash' || t.category == 'Bills',
        TransactionTab.coins =>
          t.category == 'V-Coin' && !_isCoinConversion(t),
        TransactionTab.transfers => t.category == 'Transfer',
        TransactionTab.conversions =>
          t.category == 'Convert' || _isCoinConversion(t),
        TransactionTab.withdrawals => t.title == 'Withdrawal',
      };
  final rows = all.where((t) {
    if (!inTab(t)) return false;
    if (from != null) {
      final when = transactionHistoryDate(t.time, today);
      if (when == null || when.isBefore(from)) return false;
    }
    if (state.status == TransactionStatusFilter.completed &&
        t.status != 'Completed') {
      return false;
    }
    if (state.status == TransactionStatusFilter.pending &&
        t.status != 'Pending') {
      return false;
    }
    if (query.isEmpty) return true;
    return t.title.toLowerCase().contains(query) ||
        t.subtitle.toLowerCase().contains(query);
  }).toList();
  return state.newestFirst ? rows : rows.reversed.toList();
}

final transactionHistoryProvider =
    NotifierProvider<TransactionHistoryController, TransactionHistoryState>(
        TransactionHistoryController.new);

class TransactionHistoryController extends Notifier<TransactionHistoryState> {
  @override
  TransactionHistoryState build() => const TransactionHistoryState();

  /// New search text: back to the first page.
  void setQuery(String value) => state = state.copyWith(
        query: value,
        limit: TransactionHistoryState.pageSize,
      );

  /// New tab: back to the first page.
  void selectTab(TransactionTab tab) => state = state.copyWith(
        tab: tab,
        limit: TransactionHistoryState.pageSize,
      );

  /// Date, status or type filter changed: back to the first page.
  void setFilters({
    TransactionDateFilter? date,
    TransactionStatusFilter? status,
    TransactionTab? tab,
  }) => state = state.copyWith(
        date: date,
        status: status,
        tab: tab,
        limit: TransactionHistoryState.pageSize,
      );

  /// Clears the date, status and type filters. Search and sort stay.
  void resetFilters() => state = state.copyWith(
        date: TransactionDateFilter.all,
        status: TransactionStatusFilter.all,
        tab: TransactionTab.all,
        limit: TransactionHistoryState.pageSize,
      );

  /// "Newest first" <-> "Oldest first".
  void toggleSort() => state = state.copyWith(newestFirst: !state.newestFirst);

  /// Shows one more page of rows.
  void loadMore() => state = state.copyWith(
        limit: state.limit + TransactionHistoryState.pageSize,
      );
}

/// Transaction picked on 31 · Transaction History, shown on 31a · Transaction
/// Details as the transaction with this id.
final transactionDetailIdProvider =
    NotifierProvider<TransactionDetailController, String?>(
        TransactionDetailController.new);

class TransactionDetailController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String id) => state = id;
}
