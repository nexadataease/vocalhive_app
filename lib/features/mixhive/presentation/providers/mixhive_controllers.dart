// Mixhive state: booking flow (S22-S40), battles (S50-S56), academy quizzes (S68-S74),
// marketplace cart (S75-S81).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../wallet/presentation/providers/wallet_controller.dart';
import '../../data/mixhive_seed.dart';

// ---------------------------------------------------------------------------
// Hire a DJ & booking (S22-S40)
// ---------------------------------------------------------------------------
class BookingDraft {
  const BookingDraft({
    this.step = 0,
    this.performanceType,
    this.eventCategory,
    this.eventDate = '',
    this.guestCount = '',
    this.venue = '',
    this.notes = '',
    this.djId,
    this.available = false,
    this.contactName = '',
    this.contactPhone = '',
  });

  /// 0 performance type, 1 event category, 2 event requirements, 3 discover DJs,
  /// 4 DJ profile / availability, 5 booking request, 6 checkout, 7 confirmation.
  final int step;
  final String? performanceType;
  final String? eventCategory;
  final String eventDate;
  final String guestCount;
  final String venue;
  final String notes;
  final String? djId;
  final bool available;
  final String contactName;
  final String contactPhone;

  BookingDraft copyWith({
    int? step,
    String? performanceType,
    String? eventCategory,
    String? eventDate,
    String? guestCount,
    String? venue,
    String? notes,
    String? djId,
    bool? available,
    String? contactName,
    String? contactPhone,
  }) {
    return BookingDraft(
      step: step ?? this.step,
      performanceType: performanceType ?? this.performanceType,
      eventCategory: eventCategory ?? this.eventCategory,
      eventDate: eventDate ?? this.eventDate,
      guestCount: guestCount ?? this.guestCount,
      venue: venue ?? this.venue,
      notes: notes ?? this.notes,
      djId: djId ?? this.djId,
      available: available ?? this.available,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
    );
  }
}

class BookingState {
  const BookingState({
    this.draft = const BookingDraft(),
    this.errors = const {},
    this.confirmed = false,
    this.bookingRef,
  });

  final BookingDraft draft;
  final Map<String, String> errors;
  final bool confirmed;
  final String? bookingRef;

  BookingState copyWith({
    BookingDraft? draft,
    Map<String, String>? errors,
    bool? confirmed,
    String? bookingRef,
  }) {
    return BookingState(
      draft: draft ?? this.draft,
      errors: errors ?? this.errors,
      confirmed: confirmed ?? this.confirmed,
      bookingRef: bookingRef ?? this.bookingRef,
    );
  }
}

final bookingControllerProvider =
    NotifierProvider<BookingController, BookingState>(BookingController.new);

class BookingController extends Notifier<BookingState> {
  static const stepTitles = <String>[
    'Performance type',
    'Event category',
    'Event requirements',
    'Choose a DJ',
    'Availability',
    'Booking request',
    'Checkout',
    'Confirmation',
  ];

  @override
  BookingState build() => const BookingState();

  void update(BookingDraft draft) => state = state.copyWith(draft: draft, errors: const {});

  static Map<String, String> validateStep(int step, BookingDraft d) {
    final errors = <String, String>{};
    switch (step) {
      case 0:
        if (d.performanceType == null) errors['performanceType'] = 'Choose Virtual, Physical or Hybrid.';
      case 1:
        if (d.eventCategory == null) errors['eventCategory'] = 'Choose an event category.';
      case 2:
        if (d.eventDate.trim().length < 4) errors['eventDate'] = 'Enter the event date (for example 2027-02-14).';
        if (int.tryParse(d.guestCount.trim()) == null || int.parse(d.guestCount.trim()) <= 0) {
          errors['guestCount'] = 'Enter the expected number of guests.';
        }
        if (d.venue.trim().length < 2) errors['venue'] = 'Enter the venue or city.';
      case 3:
        if (d.djId == null) errors['djId'] = 'Select a DJ.';
      case 4:
        if (!d.available) errors['available'] = 'Check availability before you continue.';
      case 5:
        if (d.contactName.trim().length < 2) errors['contactName'] = 'Enter a contact name.';
        if (d.contactPhone.trim().length < 7) errors['contactPhone'] = 'Enter a contact phone number.';
      case 6:
        if (d.djId == null) errors['checkout'] = 'No DJ selected.';
    }
    return errors;
  }

  bool next() {
    final step = state.draft.step;
    final errors = validateStep(step, state.draft);
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: errors);
      return false;
    }
    if (step >= stepTitles.length - 1) {
      return confirm();
    }
    state = state.copyWith(errors: const {}, draft: state.draft.copyWith(step: step + 1));
    return true;
  }

  void back() {
    if (state.confirmed) {
      state = const BookingState();
      return;
    }
    if (state.draft.step > 0) {
      state = state.copyWith(
        draft: state.draft.copyWith(step: state.draft.step - 1),
        errors: const {},
      );
    }
  }

  /// Confirms the booking. Demo payment: pays the DJ deposit into the wallet cash flow.
  bool confirm() {
    final d = state.draft;
    if (d.djId == null) {
      state = state.copyWith(errors: const {'checkout': 'No DJ selected.'});
      return false;
    }
    final dj = MixhiveSeed.djById(d.djId!);
    final deposit = depositFor(dj.startingPrice);
    final wallet = ref.read(walletControllerProvider.notifier);
    if (wallet.refuseWhenLive()) return false;
    // Demo: deposit is charged as a bill purchase-style debit. Failure keeps the flow open.
    final ok = wallet.purchaseBill(
      amount: deposit,
      title: 'DJ deposit · ${dj.name}',
      subtitle: '${d.performanceType} · ${d.eventCategory ?? 'Event'}',
    );
    if (!ok) {
      state = state.copyWith(
        errors: const {'checkout': 'Wallet cash balance is too low for the deposit.'},
      );
      return false;
    }
    state = state.copyWith(
      confirmed: true,
      bookingRef: 'MH${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      errors: const {},
    );
    return true;
  }

  static int depositFor(int startingPrice) => (startingPrice * 0.2).round();

  void reset() => state = const BookingState();
}

// ---------------------------------------------------------------------------
// Battles (S50-S56)
// ---------------------------------------------------------------------------
class BattleState {
  const BattleState({
    this.battles = MixhiveSeed.battles,
    this.title = '',
    this.opponent,
    this.rounds = 3,
    this.errors = const {},
    this.createdId,
  });

  final List<MixBattle> battles;
  final String title;
  final String? opponent;
  final int rounds;
  final Map<String, String> errors;
  final String? createdId;

  BattleState copyWith({
    List<MixBattle>? battles,
    String? title,
    String? opponent,
    int? rounds,
    Map<String, String>? errors,
    String? createdId,
  }) {
    return BattleState(
      battles: battles ?? this.battles,
      title: title ?? this.title,
      opponent: opponent ?? this.opponent,
      rounds: rounds ?? this.rounds,
      errors: errors ?? this.errors,
      createdId: createdId ?? this.createdId,
    );
  }
}

final battleControllerProvider =
    NotifierProvider<BattleController, BattleState>(BattleController.new);

class BattleController extends Notifier<BattleState> {
  @override
  BattleState build() => const BattleState();

  void setTitle(String v) => state = state.copyWith(title: v, errors: const {});
  void setOpponent(String? v) => state = state.copyWith(opponent: v, errors: const {});
  void setRounds(int v) => state = state.copyWith(rounds: v);

  /// Validates title and opponent. Returns error map (empty on success).
  Map<String, String> create() {
    final errors = <String, String>{};
    if (state.title.trim().length < 4) errors['title'] = 'Enter a battle title (at least 4 characters).';
    if (state.opponent == null || state.opponent!.trim().isEmpty) {
      errors['opponent'] = 'Choose an opponent DJ.';
    }
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: errors);
      return errors;
    }
    final id = 'battle-${DateTime.now().millisecondsSinceEpoch}';
    final battle = MixBattle(id, state.title.trim(), state.opponent!, 'Pending acceptance', 0, 0);
    state = BattleState(
      battles: [battle, ...state.battles],
      createdId: id,
    );
    return const {};
  }

  /// Casts a demo vote for the first live battle.
  void vote(String battleId, bool forMe) {
    final list = state.battles.map((b) {
      if (b.id != battleId) return b;
      return MixBattle(
        b.id,
        b.title,
        b.opponent,
        b.status,
        b.votesFor + (forMe ? 1 : 0),
        b.votesAgainst + (forMe ? 0 : 1),
      );
    }).toList();
    state = state.copyWith(battles: list);
  }

  void resetDraft() => state = state.copyWith(title: '', opponent: null, errors: const {}, createdId: null);
}

// ---------------------------------------------------------------------------
// Academy quiz (S68-S74)
// ---------------------------------------------------------------------------
class QuizState {
  const QuizState({
    this.index = 0,
    this.selected,
    this.correct = 0,
    this.finished = false,
    this.certificate = false,
  });

  final int index;
  final int? selected;
  final int correct;
  final bool finished;
  final bool certificate;

  QuizState copyWith({
    int? index,
    int? selected,
    bool clearSelected = false,
    int? correct,
    bool? finished,
    bool? certificate,
  }) {
    return QuizState(
      index: index ?? this.index,
      selected: clearSelected ? null : (selected ?? this.selected),
      correct: correct ?? this.correct,
      finished: finished ?? this.finished,
      certificate: certificate ?? this.certificate,
    );
  }
}

final quizControllerProvider =
    NotifierProvider<AcademyQuizController, QuizState>(AcademyQuizController.new);

class AcademyQuizController extends Notifier<QuizState> {
  @override
  QuizState build() => const QuizState();

  int get total => MixhiveSeed.quizQuestions.length;

  void select(int option) {
    if (state.finished || state.selected != null) return;
    final q = MixhiveSeed.quizQuestions[state.index];
    final isCorrect = q.$3 == option;
    state = state.copyWith(selected: option, correct: isCorrect ? state.correct + 1 : state.correct);
  }

  void next() {
    if (state.selected == null) return;
    if (state.index >= total - 1) {
      final passed = state.correct * 2 >= total;
      state = state.copyWith(finished: true, certificate: passed, clearSelected: true);
      return;
    }
    state = state.copyWith(index: state.index + 1, clearSelected: true);
  }

  void restart() => state = const QuizState();
}

// ---------------------------------------------------------------------------
// Marketplace cart (S75-S81)
// ---------------------------------------------------------------------------
class CartState {
  const CartState({this.quantities = const {}});
  final Map<String, int> quantities;

  int get itemCount => quantities.values.fold<int>(0, (a, b) => a + b);

  int get subtotal {
    var total = 0;
    quantities.forEach((id, qty) {
      total += MixhiveSeed.productById(id).price * qty;
    });
    return total;
  }

  int get deliveryFee => quantities.isEmpty ? 0 : 5000;

  int get total => subtotal + deliveryFee;

  CartState copyWith({Map<String, int>? quantities}) => CartState(quantities: quantities ?? this.quantities);
}

final cartControllerProvider =
    NotifierProvider<CartController, CartState>(CartController.new);

class CartController extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  void add(String productId) {
    final next = Map<String, int>.from(state.quantities);
    next[productId] = (next[productId] ?? 0) + 1;
    state = state.copyWith(quantities: next);
  }

  void remove(String productId) {
    final next = Map<String, int>.from(state.quantities);
    final current = next[productId] ?? 0;
    if (current <= 1) {
      next.remove(productId);
    } else {
      next[productId] = current - 1;
    }
    state = state.copyWith(quantities: next);
  }

  void clear() => state = const CartState();
}
