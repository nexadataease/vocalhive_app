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
  }) {
    final tx = WalletTransaction(
      id: 'tx-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      subtitle: subtitle,
      amount: amount,
      isCredit: isCredit,
      time: 'Just now',
      category: category,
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
      title: 'Transfer to ${recipient.trim()}',
      subtitle: 'Vocalhive transfer',
      amount: amount,
      isCredit: false,
      category: 'Transfer',
    );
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
