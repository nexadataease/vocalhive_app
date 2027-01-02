import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/wallet/data/wallet_seed.dart';
import 'package:vocalhive_app/features/wallet/domain/wallet_models.dart';
import 'package:vocalhive_app/features/wallet/presentation/coin_wallet/coin_wallet_chrome.dart';
import 'package:vocalhive_app/features/wallet/presentation/providers/wallet_controller.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('KYC validation rejects missing and invalid fields', () {
    final c = container();
    final kyc = c.read(kycControllerProvider.notifier);
    final data = c.read(kycControllerProvider).data;

    final errors = kyc.validateStep(2, data, {'fullName': 'A', 'dob': '01-01-2000', 'gender': ''});
    expect(errors.containsKey('fullName'), isTrue);
    expect(errors.containsKey('dob'), isTrue);
    expect(errors.containsKey('gender'), isTrue);

    expect(kyc.validateStep(2, data, {'fullName': 'Ada Obi', 'dob': '01/01/2000', 'gender': 'Female'}), isEmpty);

    expect(kyc.validateStep(3, data, {'bvn': '123', 'bvnOtp': '12'}).keys, containsAll(['bvn', 'bvnOtp']));
    expect(kyc.validateStep(3, data, {'bvn': '12345678901', 'bvnOtp': '123456'}), isEmpty);

    expect(kyc.validateStep(4, data, {'nin': 'abc'}).containsKey('nin'), isTrue);
    expect(kyc.validateStep(5, data, {'livenessDone': 'false'}).containsKey('liveness'), isTrue);
    expect(kyc.validateStep(6, data, {'address': '', 'city': '', 'state': ''}).length, 3);
  });

  test('KYC next() only advances when the step is valid', () {
    final c = container();
    final kyc = c.read(kycControllerProvider.notifier);
    expect(kyc.next({'fullName': 'Ada', 'dob': '01/01/2000', 'gender': 'Female'}), isTrue); // step 2 validated at step 0? no-op
    expect(c.read(kycControllerProvider).step, 1);
    expect(kyc.next({}), isTrue); // step 1 -> 2
    expect(c.read(kycControllerProvider).step, 2);
    expect(kyc.next({'fullName': '', 'dob': 'bad', 'gender': ''}), isFalse);
    expect(c.read(kycControllerProvider).step, 2);
    expect(c.read(kycControllerProvider).errors, isNotEmpty);
  });

  test('PIN mismatch fails and three wrong attempts lock the PIN', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    wallet.setPin('1234');
    expect(wallet.verifyPin('0000'), isFalse);
    expect(wallet.verifyPin('1234'), isTrue);
    expect(wallet.verifyPin('1111'), isFalse);
    expect(wallet.verifyPin('2222'), isFalse);
    expect(c.read(walletControllerProvider).pinLocked, isFalse);
    expect(wallet.verifyPin('3333'), isFalse);
    expect(c.read(walletControllerProvider).pinLocked, isTrue);
    expect(wallet.verifyPin('1234'), isFalse);
  });

  test('Airtime purchase reduces cash and adds a transaction', () {
    final c = container();
    final flow = c.read(billsFlowProvider.notifier);
    flow.start('airtime');
    flow.selectProvider('MTN');
    expect(flow.submitIdentifier('08012345678'), isTrue);
    final plan = WalletSeed.billServices.firstWhere((s) => s.id == 'airtime').plans.first;
    flow.selectPlan(0, plan.amount);

    final before = c.read(walletControllerProvider);
    expect(flow.confirmWithPin('1234'), isTrue);
    final after = c.read(walletControllerProvider);

    expect(after.cash, before.cash - plan.amount);
    expect(after.transactions.first.title, 'Airtime purchase');
    expect(after.transactions.first.isCredit, isFalse);
    expect(after.transactions.first.amount, plan.amount);
    expect(c.read(billsFlowProvider).step, 5);
    expect(c.read(billsFlowProvider).receiptRef, isNotNull);
  });

  test('Bill purchase is refused when the balance is too low', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    // Drain the balance to a small amount.
    expect(wallet.purchaseBill(amount: WalletSeed.startingCash - 1000, title: 'Test debit', subtitle: 'setup'), isTrue);
    final flow = c.read(billsFlowProvider.notifier);
    flow.start('airtime');
    flow.selectProvider('MTN');
    flow.submitIdentifier('08012345678');
    flow.selectPlan(0, 5000);

    expect(flow.confirmWithPin('1234'), isFalse);
    expect(c.read(billsFlowProvider).error, contains('Insufficient'));
    expect(c.read(walletControllerProvider).cash, 1000);
    expect(c.read(walletControllerProvider).transactions.where((t) => t.title == 'Airtime purchase'), isEmpty);
  });

  test('Send Coins deducts amount plus fee from Purchased first', () {
    final c = container();
    final send = c.read(coinSendProvider.notifier);
    // Defaults: Ada Vibes, 2000 coins, 50 fee. No wallet PIN set yet.
    expect(send.confirmSendWithPin('0000'), isNull);
    final wallet = c.read(coinWalletProvider);
    expect(wallet.available, 6250 - 2050);
    expect(wallet.buckets.map((b) => b.amount).toList(), [1450, 1750, 1000, 2500]);
    final tx = wallet.transactions.first;
    expect(tx.kind, CoinTransactionKind.sent);
    expect(tx.subtitle, 'To @ada_vibes · Just now');
    expect(tx.amount, 2050);
    expect(tx.isCredit, isFalse);
    final receipt = c.read(coinSendResultProvider)!;
    expect(receipt.recipient.name, 'Ada Vibes');
    expect(receipt.amount, 2000);
    expect(receipt.fee, 50);
    expect(receipt.reference, matches(RegExp(r'^VH-CCN-[0-9]{6}$')));
  });

  test('Send Coins falls through to Earned and Promotional, never Pending', () {
    final c = container();
    final send = c.read(coinSendProvider.notifier);
    send.setAmount(3800); // total 3850, more than Purchased (3500)
    expect(send.confirmSendWithPin('0000'), isNull);
    final wallet = c.read(coinWalletProvider);
    expect(wallet.buckets.map((b) => b.amount).toList(), [0, 1400, 1000, 2500]);
    expect(wallet.available, 2400);
  });

  test('Send Coins checks PIN length, PIN value and balance before deducting', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    final send = c.read(coinSendProvider.notifier);
    wallet.setPin('1234');

    expect(send.confirmSendWithPin('12'), 'Enter your 4-digit PIN.');
    expect(send.confirmSendWithPin('0000'), 'Incorrect transaction PIN.');
    expect(c.read(coinWalletProvider).available, 6250);

    send.setAmount(0);
    expect(send.confirmSendWithPin('1234'), 'Not enough coins to send.');

    send.setAmount(500);
    expect(send.confirmSendWithPin('1234'), isNull);
    expect(c.read(coinWalletProvider).available, 6250 - 550);
  });

  test('Send Coins locks after three wrong PINs', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    final send = c.read(coinSendProvider.notifier);
    wallet.setPin('1234');
    expect(send.confirmSendWithPin('0000'), 'Incorrect transaction PIN.');
    expect(send.confirmSendWithPin('0000'), 'Incorrect transaction PIN.');
    expect(send.confirmSendWithPin('0000'), 'PIN locked after 3 wrong attempts.');
    expect(send.confirmSendWithPin('1234'), 'PIN locked after 3 wrong attempts.');
    expect(c.read(coinWalletProvider).available, 6250);
  });

  test('Send Money computes the 0.1% fee and total', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    var state = c.read(cashSendProvider);
    expect(state.recipient.name, 'Ada Vibes');
    expect(state.amount, 25000);
    expect(state.fee, 25);
    expect(state.total, 25025);
    expect(state.available, WalletSeed.startingCash);
    expect(state.canContinue, isTrue);

    send.selectPreset(5000);
    state = c.read(cashSendProvider);
    expect(state.fee, 5);
    expect(state.total, 5005);

    send.setAmount(0);
    expect(c.read(cashSendProvider).canContinue, isFalse);
  });

  test('Send Money caps the amount at the balance minus the fee', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    send.max();
    final state = c.read(cashSendProvider);
    expect(state.amount, 125624);
    expect(state.total, closeTo(125749.62, 0.001));
    expect(state.total, lessThanOrEqualTo(state.available));

    send.setAmount(9999999);
    expect(c.read(cashSendProvider).amount, 125624);
  });

  test('Send Money switches between Vocalhive user and bank recipient', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    expect(c.read(cashSendProvider).recipient.detail,
        '@ada_vibes · VH-20481');
    expect(c.read(cashSendProvider).recipient.confirmLabel,
        'Ada Vibes · VH-20481');

    send.setTarget(CashSendTarget.bankAccount);
    expect(c.read(cashSendProvider).recipient.detail,
        'GTBank · •••• 4821');
    expect(c.read(cashSendProvider).recipient.confirmLabel,
        'Chidi Okeke · GTBank · •••• 4821');
    expect(c.read(cashSendProvider).recipient.name, 'Chidi Okeke');
    send.selectBank(c.read(cashSendProvider).banks[1]);
    expect(c.read(cashSendProvider).recipient.name, 'Ngozi Adeyemi');

    send.setTarget(CashSendTarget.vocalhiveUser);
    expect(c.read(cashSendProvider).recipient.name, 'Ada Vibes');
    send.selectUser(c.read(cashSendProvider).users[1]);
    expect(c.read(cashSendProvider).recipient.name, 'Tunde B.');
    send.setDescription('For the studio session');
    expect(c.read(cashSendProvider).description, 'For the studio session');
  });

  test('Send Money caps the default amount when the balance is low', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    expect(
      wallet.purchaseBill(
          amount: WalletSeed.startingCash - 1000,
          title: 'Test debit',
          subtitle: 'setup'),
      isTrue,
    );
    final state = c.read(cashSendProvider);
    expect(state.amount, 999);
    expect(state.total, lessThanOrEqualTo(1000));
  });

  test('Send Money confirm debits amount plus fee and stores the receipt', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    send.setDescription('For the studio session');
    // The first send to Ada Vibes times out in the demo; the second sends.
    expect(send.confirmSend(), CashSendOutcome.failed);
    expect(send.confirmSend(), CashSendOutcome.sent);

    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, WalletSeed.startingCash - 25025);
    final tx = wallet.transactions.first;
    expect(tx.title, 'Transfer to Ada Vibes');
    expect(tx.subtitle, 'Vocalhive transfer');
    expect(tx.amount, 25025);
    expect(tx.isCredit, isFalse);
    expect(tx.category, 'Transfer');

    final receipt = c.read(cashSendResultProvider)!;
    expect(receipt.recipient.name, 'Ada Vibes');
    expect(receipt.recipient.receiptLabel, 'Ada Vibes (@ada_vibes)');
    expect(receipt.amount, 25000);
    expect(receipt.fee, 25);
    expect(receipt.reference, matches(RegExp(r'^VH-TRF-[0-9]{6}$')));
  });

  test('Send Money confirm to a bank records a bank transfer', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    send.setTarget(CashSendTarget.bankAccount);
    send.selectPreset(5000);
    expect(send.confirmSend(), CashSendOutcome.sent);

    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, WalletSeed.startingCash - 5005);
    expect(wallet.transactions.first.title, 'Transfer to Chidi Okeke');
    expect(wallet.transactions.first.subtitle, 'Bank transfer · GTBank');
    expect(wallet.transactions.first.amount, 5005);

    final receipt = c.read(cashSendResultProvider)!;
    expect(receipt.recipient.receiptLabel,
        'Chidi Okeke (GTBank · •••• 4821)');
    expect(receipt.amount, 5000);
    expect(receipt.fee, 5);
  });

  test('Send Money confirm refuses an empty amount', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    send.setAmount(0);
    expect(send.confirmSend(), CashSendOutcome.notEnoughCash);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
    expect(c.read(cashSendResultProvider), isNull);
  });

  test('Send Money MAX send keeps the kobo fee exact', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    send.selectUser(c.read(cashSendProvider).users[1]);
    send.max();
    expect(send.confirmSend(), CashSendOutcome.sent);
    final receipt = c.read(cashSendResultProvider)!;
    expect(receipt.amount, 125624);
    expect(receipt.fee, 125.62);
    expect(receipt.reference, matches(RegExp(r'^VH-TRF-[0-9]{6}$')));
    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, closeTo(0.38, 0.0001));
    expect(wallet.transactions.first.amount, closeTo(125749.62, 0.0001));
  });

  test('Send Money first send to Ada Vibes times out without debiting', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    final before = c.read(walletControllerProvider).transactions.length;

    expect(send.confirmSend(), CashSendOutcome.failed);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
    expect(c.read(walletControllerProvider).transactions.length, before);
    expect(c.read(cashSendResultProvider), isNull);
    final failure = c.read(cashSendFailureProvider)!;
    expect(failure.reason, 'Transaction timed out');
    expect(failure.recipient.name, 'Ada Vibes');
    expect(failure.amount, 25000);
    expect(failure.fee, 25);

    // Try Again: the second confirm sends the money.
    expect(send.confirmSend(), CashSendOutcome.sent);
    expect(c.read(cashSendFailureProvider), isNull);
    expect(c.read(walletControllerProvider).cash,
        WalletSeed.startingCash - 25025);
    final receipt = c.read(cashSendResultProvider)!;
    expect(receipt.recipient.name, 'Ada Vibes');
    expect(receipt.reference, matches(RegExp(r'^VH-TRF-[0-9]{6}$')));
  });

  test('Send Money to another Vocalhive user sends on the first try', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    send.selectUser(c.read(cashSendProvider).users[1]);
    send.setAmount(5000);
    expect(send.confirmSend(), CashSendOutcome.sent);
    expect(c.read(cashSendFailureProvider), isNull);
    expect(c.read(walletControllerProvider).cash,
        WalletSeed.startingCash - 5005);
    expect(c.read(cashSendResultProvider)!.recipient.name, 'Tunde B.');
  });

  test('Currency converter starts at NGN to USD with the Figma quote', () {
    final c = container();
    final state = c.read(currencyConverterProvider);
    expect(state.from.code, 'NGN');
    expect(state.to.code, 'USD');
    expect(state.amount, 50000);
    expect(state.fee, 500);
    expect(state.rate, 0.000675);
    expect(coinCurrencyRate(state.rate), '0.000675');
    expect(state.converted, closeTo(33.4125, 0.00001));
    expect(coinMoney(state.to, state.converted), r'$33.41');
    expect(coinMoney(state.from, state.amount), '₦50,000.00');
    expect(coinMoney(state.from, state.fee), '₦500.00');
    expect(state.balanceOf(state.from), WalletSeed.startingCash);
    expect(state.canContinue, isTrue);
  });

  test('Currency converter limits the amount to the NGN balance', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    conv.setAmount(0);
    expect(c.read(currencyConverterProvider).canContinue, isFalse);
    conv.setAmount(200000);
    final over = c.read(currencyConverterProvider);
    expect(over.fee, 2000);
    expect(over.canContinue, isFalse);
    conv.setAmount(-5);
    expect(c.read(currencyConverterProvider).amount, 0);
    conv.setAmount(125750);
    expect(c.read(currencyConverterProvider).canContinue, isTrue);
  });

  test('Currency converter picks other currencies and swaps them', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    final currencies = c.read(currencyConverterProvider).currencies;
    final usd = currencies.firstWhere((x) => x.code == 'USD');
    final gbp = currencies.firstWhere((x) => x.code == 'GBP');
    final ngn = currencies.firstWhere((x) => x.code == 'NGN');

    conv.selectTo(gbp);
    expect(c.read(currencyConverterProvider).to.code, 'GBP');
    expect(coinCurrencyRate(c.read(currencyConverterProvider).rate),
        '0.00053');
    expect(coinMoney(c.read(currencyConverterProvider).to,
        c.read(currencyConverterProvider).converted), '£26.23');

    // Picking the other side's currency swaps the pair: NGN to GBP
    // becomes GBP to NGN.
    conv.selectTo(ngn);
    expect(c.read(currencyConverterProvider).from.code, 'GBP');
    expect(c.read(currencyConverterProvider).to.code, 'NGN');
    expect(coinCurrencyRate(c.read(currencyConverterProvider).rate),
        '1,887.407407');
    // The demo holds no foreign currency yet.
    expect(c.read(currencyConverterProvider).canContinue, isFalse);

    conv.swap();
    expect(c.read(currencyConverterProvider).from.code, 'NGN');
    expect(c.read(currencyConverterProvider).to.code, 'GBP');
    expect(c.read(currencyConverterProvider).canContinue, isTrue);

    conv.selectFrom(usd);
    expect(c.read(currencyConverterProvider).from.code, 'USD');
    expect(c.read(currencyConverterProvider).to.code, 'GBP');
    conv.selectFrom(ngn);
    expect(c.read(currencyConverterProvider).from.code, 'NGN');
    expect(c.read(currencyConverterProvider).to.code, 'GBP');
    conv.selectTo(usd);
    expect(c.read(currencyConverterProvider).from.code, 'NGN');
    expect(c.read(currencyConverterProvider).to.code, 'USD');
  });

  test('Wallet total value in USD covers every currency', () {
    final c = container();
    final wallet = c.read(walletControllerProvider.notifier);
    // 125750 x 0.000675 + 125 + 80 x 1.274 + 65 x 1.098.
    expect(wallet.totalUsd, closeTo(383.17125, 1e-9));
    final conv = c.read(currencyConverterProvider.notifier);
    expect(conv.confirmConversion(), isNull);
    // 50000 NGN (33.75 USD) leaves the NGN wallet and 33.41 USD arrives,
    // so the 1% fee cuts the total by 0.34 USD.
    expect(wallet.totalUsd, closeTo(382.83125, 1e-9));
  });

  test('Currency converter formats rates and cross-currency amounts', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    final currencies = c.read(currencyConverterProvider).currencies;
    final usd = currencies.firstWhere((x) => x.code == 'USD');
    final eur = currencies.firstWhere((x) => x.code == 'EUR');
    expect(coinCurrencyRate(1 / 0.000675), '1,481.481481');
    expect(coinMoney(usd, 33.415), r'$33.42');

    conv.selectTo(eur);
    conv.selectFrom(usd);
    conv.setAmount(1000);
    final state = c.read(currencyConverterProvider);
    expect(state.from.code, 'USD');
    expect(state.to.code, 'EUR');
    expect(coinCurrencyRate(state.rate), '0.910747');
    expect(coinMoney(usd, state.amount - state.fee), r'$990.00');
    expect(coinMoney(state.to, state.converted), '€901.64');
  });

  test('Currency converter confirm converts NGN to USD and stores the receipt', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    expect(conv.confirmConversion(), isNull);
    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, WalletSeed.startingCash - 50000);
    expect(wallet.currencyBalances['USD'], closeTo(158.41, 1e-9));
    final tx = wallet.transactions.first;
    expect(tx.title, 'Converted to USD');
    expect(tx.subtitle, 'From NGN wallet');
    expect(tx.amount, 50000);
    expect(tx.isCredit, isFalse);
    expect(tx.category, 'Convert');
    final receipt = c.read(currencyConversionResultProvider)!;
    expect(receipt.from.code, 'NGN');
    expect(receipt.to.code, 'USD');
    expect(receipt.amount, 50000);
    expect(receipt.fee, 500);
    expect(receipt.converted, 33.41);
    expect(receipt.rate, 0.000675);
    expect(receipt.reference, matches(RegExp(r'^VH-FX-[0-9]{6}$')));
    // The converter resets and now shows the new USD balance.
    final state = c.read(currencyConverterProvider);
    expect(state.from.code, 'NGN');
    expect(state.to.code, 'USD');
    expect(state.amount, 50000);
    expect(state.balanceOf(state.to), closeTo(158.41, 1e-9));
  });

  test('Currency converter confirm refuses an amount above the balance', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    conv.setAmount(200000);
    expect(conv.confirmConversion(), 'Not enough NGN balance.');
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
    expect(c.read(currencyConversionResultProvider), isNull);
    conv.setAmount(0);
    expect(conv.confirmConversion(), 'Enter an amount to convert.');
    expect(c.read(currencyConversionResultProvider), isNull);
  });

  test('Currency converter converts back from a foreign wallet to NGN', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    expect(conv.confirmConversion(), isNull);
    final usd = c
        .read(currencyConverterProvider)
        .currencies
        .firstWhere((x) => x.code == 'USD');
    conv.selectFrom(usd);
    conv.setAmount(10);
    expect(c.read(currencyConverterProvider).from.code, 'USD');
    expect(c.read(currencyConverterProvider).to.code, 'NGN');
    expect(c.read(currencyConverterProvider).canContinue, isTrue);
    expect(conv.confirmConversion(), isNull);
    final wallet = c.read(walletControllerProvider);
    expect(wallet.currencyBalances['USD'], closeTo(148.41, 1e-9));
    // 10 USD - 0.10 fee = 9.90 USD -> 14,666.67 NGN.
    expect(wallet.cash,
        closeTo(WalletSeed.startingCash - 50000 + 14666.67, 0.005));
    final credit = wallet.transactions.first;
    expect(credit.title, 'Converted from USD');
    expect(credit.isCredit, isTrue);
    expect(credit.amount, 14666.67);
  });

  test('Currency converter refuses amounts that round to zero', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    conv.setAmount(5);
    expect(c.read(currencyConverterProvider).received, 0);
    expect(conv.confirmConversion(), 'This amount is too small to convert.');
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
    expect(c.read(currencyConversionResultProvider), isNull);
    conv.setAmount(8);
    expect(c.read(currencyConverterProvider).received, 0.01);
    expect(conv.confirmConversion(), isNull);
    expect(c.read(walletControllerProvider).currencyBalances['USD'], 125.01);
  });

  test('Add Money defaults, presets, MAX and method selection', () {
    final c = container();
    final add = c.read(addMoneyProvider.notifier);
    var s = c.read(addMoneyProvider);
    expect(s.amount, 50000);
    expect(s.method, AddMoneyMethod.bankTransfer);
    expect(s.method.label, 'Bank Transfer');
    expect(s.fee, 0);
    expect(s.total, 50000);
    expect(s.canContinue, isTrue);
    add.selectPreset(20000);
    expect(c.read(addMoneyProvider).amount, 20000);
    add.max();
    expect(c.read(addMoneyProvider).amount, WalletSeed.addMoneyMax);
    add.selectMethod(AddMoneyMethod.ussd);
    s = c.read(addMoneyProvider);
    expect(s.method.label, 'USSD · *737#');
    expect(s.amount, WalletSeed.addMoneyMax);
  });

  test('Add Money amount stays in range', () {
    final c = container();
    final add = c.read(addMoneyProvider.notifier);
    add.setAmount(-5);
    expect(c.read(addMoneyProvider).amount, 0);
    expect(c.read(addMoneyProvider).canContinue, isFalse);
    add.setAmount(9999999);
    expect(c.read(addMoneyProvider).amount, WalletSeed.addMoneyMax);
    expect(c.read(addMoneyProvider).total, WalletSeed.addMoneyMax);
    add.setAmount(double.infinity);
    expect(c.read(addMoneyProvider).amount, 0);
  });

  test('Add Money confirm stores the payment and adds nothing', () {
    final c = container();
    final add = c.read(addMoneyProvider.notifier);
    add.selectPreset(20000);
    add.selectMethod(AddMoneyMethod.debitCard);
    final rows = c.read(walletControllerProvider).transactions.length;
    final payment = add.confirm()!;
    expect(payment.amount, 20000);
    expect(payment.fee, 0);
    expect(payment.total, 20000);
    expect(payment.method, AddMoneyMethod.debitCard);
    expect(payment.method.label, 'Debit Card');
    expect(payment.status, AddMoneyStatus.awaitingTransfer);
    expect(RegExp(r'^VH-FND-[0-9]{6}$').hasMatch(payment.reference), isTrue);
    expect(c.read(addMoneyPaymentProvider), same(payment));
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
    expect(c.read(walletControllerProvider).transactions.length, rows);
  });

  test('Add Money confirm with zero amount returns null', () {
    final c = container();
    final add = c.read(addMoneyProvider.notifier);
    add.setAmount(0);
    expect(add.confirm(), isNull);
    expect(c.read(addMoneyPaymentProvider), isNull);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
  });

  test('Add Money complete adds the amount once and marks it done', () {
    final c = container();
    final add = c.read(addMoneyProvider.notifier);
    final rows = c.read(walletControllerProvider).transactions.length;
    expect(add.complete(), isNull);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);

    final payment = add.confirm()!;
    final done = add.complete()!;
    expect(done.status, AddMoneyStatus.completed);
    expect(c.read(addMoneyPaymentProvider)!.status, AddMoneyStatus.completed);
    expect(done.reference, payment.reference);
    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, WalletSeed.startingCash + 50000);
    expect(wallet.transactions.length, rows + 1);
    final tx = wallet.transactions.first;
    expect(tx.title, 'Wallet top-up');
    expect(tx.subtitle, 'Bank transfer');
    expect(tx.amount, 50000);
    expect(tx.isCredit, isTrue);
    expect(tx.category, 'Cash');

    // A second complete returns the payment as it is: no second credit.
    expect(add.complete()!.status, AddMoneyStatus.completed);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash + 50000);
    expect(c.read(walletControllerProvider).transactions.length, rows + 1);
  });

  test('Add Money confirm again makes a new payment that can be completed', () {
    final c = container();
    final add = c.read(addMoneyProvider.notifier);
    add.selectPreset(10000);
    final first = add.confirm()!;
    add.complete();
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash + 10000);

    add.selectPreset(100000);
    final second = add.confirm()!;
    expect(second.status, AddMoneyStatus.awaitingTransfer);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash + 10000);
    add.complete();
    expect(c.read(walletControllerProvider).cash,
        WalletSeed.startingCash + 110000);
    expect(second.amount, 100000);
    expect(first.amount, 10000);
  });

  test('Transaction History tabs filter the seed rows by type', () {
    List<String> titles(TransactionTab tab, {String query = ''}) =>
        transactionHistoryRows(
          WalletSeed.transactions,
          TransactionHistoryState(tab: tab, query: query),
        ).map((t) => t.title).toList();

    expect(titles(TransactionTab.all).length, WalletSeed.transactions.length);
    expect(titles(TransactionTab.cash), [
      'Gift from Ada Vibes',
      'Purchase: 2,000 Coins',
      'Airtime top-up',
      'Wallet top-up',
    ]);
    expect(titles(TransactionTab.coins), [
      'Contest Prize – VR Music',
      'Gift received',
    ]);
    expect(titles(TransactionTab.transfers), ['Transfer to DJ King Zino']);
    expect(titles(TransactionTab.conversions), isEmpty);
    expect(titles(TransactionTab.withdrawals), isEmpty);
    expect(TransactionTab.all.label, 'All');
    expect(TransactionTab.withdrawals.label, 'Withdrawals');
  });

  test('Transaction History tabs pick rows added in the session', () {
    final c = container();
    final w = c.read(walletControllerProvider.notifier);
    w.addMoney(5000);
    w.sendMoney(
      amount: 1000,
      fee: 1,
      recipient: WalletSeed.cashSendUsers.first,
    );
    w.convertToCoins(10);
    w.exchangeCurrency(
      from: WalletSeed.currencies.first,
      to: WalletSeed.currencies[1],
      amount: 1000,
      converted: 0.6,
    );
    w.payWithdrawal(
      amount: 1000,
      fee: WalletSeed.withdrawFee,
      bank: WalletSeed.withdrawBanks.first,
    );
    List<String> titles(TransactionTab tab) => transactionHistoryRows(
          c.read(walletControllerProvider).transactions,
          TransactionHistoryState(tab: tab),
        ).map((t) => t.title).toList();

    expect(titles(TransactionTab.all).length,
        WalletSeed.transactions.length + 5);
    expect(titles(TransactionTab.all).take(5), [
      'Withdrawal',
      'Converted to USD',
      'Converted to V-Coins',
      'Transfer to ${WalletSeed.cashSendUsers.first.name}',
      'Wallet top-up',
    ]);
    expect(titles(TransactionTab.cash).first, 'Withdrawal');
    expect(titles(TransactionTab.conversions), [
      'Converted to USD',
      'Converted to V-Coins',
    ]);
    expect(titles(TransactionTab.coins).first, 'Contest Prize – VR Music');
    expect(titles(TransactionTab.coins), isNot(contains('Converted to V-Coins')));
    expect(titles(TransactionTab.transfers).first, startsWith('Transfer to '));
    expect(titles(TransactionTab.withdrawals), ['Withdrawal']);
  });

  test('Transaction History search, sort, paging and reset', () {
    final c = container();
    final h = c.read(transactionHistoryProvider.notifier);
    final all = WalletSeed.transactions;
    List<String> titles() => transactionHistoryRows(
          all,
          c.read(transactionHistoryProvider),
        ).map((t) => t.title).toList();

    expect(c.read(transactionHistoryProvider).limit,
        TransactionHistoryState.pageSize);
    expect(c.read(transactionHistoryProvider).newestFirst, isTrue);

    // Search matches title and subtitle, and ignores case and spaces.
    h.setQuery('  ADA ');
    expect(titles(), ['Gift from Ada Vibes', 'Gift received']);
    h.setQuery('airtime');
    expect(titles(), ['Airtime top-up']);
    h.setQuery('nothing');
    expect(titles(), isEmpty);
    h.setQuery('');
    expect(titles().length, all.length);

    // Sort flips the order.
    h.toggleSort();
    expect(c.read(transactionHistoryProvider).newestFirst, isFalse);
    expect(titles().last, 'Gift from Ada Vibes');
    expect(titles().first, 'Transfer to DJ King Zino');
    h.toggleSort();
    expect(titles().first, 'Gift from Ada Vibes');

    // Paging: Load More adds one page; a new tab or search resets it.
    h.loadMore();
    expect(c.read(transactionHistoryProvider).limit, 10);
    h.loadMore();
    expect(c.read(transactionHistoryProvider).limit, 15);
    h.selectTab(TransactionTab.coins);
    expect(c.read(transactionHistoryProvider).tab, TransactionTab.coins);
    expect(c.read(transactionHistoryProvider).limit,
        TransactionHistoryState.pageSize);
    h.loadMore();
    h.setQuery('gift');
    expect(c.read(transactionHistoryProvider).limit,
        TransactionHistoryState.pageSize);
    expect(titles(), ['Gift received']);
    h.selectTab(TransactionTab.all);
    expect(titles(), ['Gift from Ada Vibes', 'Gift received']);
  });

  test('Transaction History date and status filters', () {
    final now = DateTime(2027, 1, 2, 10);
    List<String> titles(TransactionHistoryState s) =>
        transactionHistoryRows(WalletSeed.transactions, s, now: now)
            .map((t) => t.title)
            .toList();

    // Seed rows are dated Dec 8-15, 2026.
    expect(titles(const TransactionHistoryState()).length, 7);
    expect(
      titles(const TransactionHistoryState(
        date: TransactionDateFilter.last7,
      )),
      isEmpty,
    );
    expect(
      titles(const TransactionHistoryState(
        date: TransactionDateFilter.thisMonth,
      )),
      isEmpty,
    );
    // Dec 8 is 25 days before Jan 2; the Last 30 days cut is Dec 4.
    expect(
      titles(const TransactionHistoryState(
        date: TransactionDateFilter.last30,
      )).length,
      7,
    );

    // "Just now" rows count as today.
    const fresh = WalletTransaction(
      id: 'n',
      title: 'Wallet top-up',
      subtitle: 'Bank transfer',
      amount: 100,
      isCredit: true,
      time: 'Just now',
      category: 'Cash',
    );
    final rows = [...WalletSeed.transactions, fresh];
    List<String> freshTitles(TransactionDateFilter d) => transactionHistoryRows(
          rows,
          TransactionHistoryState(date: d),
          now: now,
        ).map((t) => t.title).toList();
    expect(freshTitles(TransactionDateFilter.thisMonth), ['Wallet top-up']);
    expect(freshTitles(TransactionDateFilter.last7), ['Wallet top-up']);
    expect(freshTitles(TransactionDateFilter.last30).length, 8);
    expect(freshTitles(TransactionDateFilter.all).length, 8);

    // Date reading from the time text.
    expect(transactionHistoryDate('Just now', now), now);
    expect(
      transactionHistoryDate('Dec 15 · 7:45 PM', now),
      DateTime(2026, 12, 15, 19, 45),
    );
    expect(
      transactionHistoryDate('Jan 1 · 9:02 AM', now),
      DateTime(2027, 1, 1, 9, 2),
    );
    expect(transactionHistoryDate('Dec 19', now), DateTime(2026, 12, 19));
    expect(transactionHistoryDate('', now), isNull);
    expect(transactionHistoryDate('Sometime', now), isNull);
    expect(transactionHistoryDate('Dec 32', now), isNull);

    // Status filter.
    const pending = WalletTransaction(
      id: 'p',
      title: 'Withdrawal',
      subtitle: 'To GTBank',
      amount: 20000,
      isCredit: false,
      time: 'Dec 19',
      category: 'Cash',
      status: 'Pending',
    );
    final mixed = [...WalletSeed.transactions, pending];
    List<String> statusTitles(TransactionStatusFilter s) =>
        transactionHistoryRows(mixed, TransactionHistoryState(status: s),
                now: now)
            .map((t) => t.title)
            .toList();
    expect(statusTitles(TransactionStatusFilter.pending), ['Withdrawal']);
    expect(statusTitles(TransactionStatusFilter.completed).length, 7);
    expect(
      statusTitles(TransactionStatusFilter.completed),
      isNot(contains('Withdrawal')),
    );
  });

  test('Transaction History filter controller resets page and keeps search',
      () {
    final c = container();
    final h = c.read(transactionHistoryProvider.notifier);
    h.loadMore();
    h.setQuery('gift');
    h.toggleSort();
    h.setFilters(
      date: TransactionDateFilter.thisMonth,
      status: TransactionStatusFilter.pending,
      tab: TransactionTab.cash,
    );
    var s = c.read(transactionHistoryProvider);
    expect(s.date, TransactionDateFilter.thisMonth);
    expect(s.status, TransactionStatusFilter.pending);
    expect(s.tab, TransactionTab.cash);
    expect(s.limit, TransactionHistoryState.pageSize);
    expect(s.query, 'gift');
    expect(s.newestFirst, isFalse);

    h.resetFilters();
    s = c.read(transactionHistoryProvider);
    expect(s.date, TransactionDateFilter.all);
    expect(s.status, TransactionStatusFilter.all);
    expect(s.tab, TransactionTab.all);
    expect(s.query, 'gift');
    expect(s.newestFirst, isFalse);
    expect(TransactionDateFilter.all.label, 'All time');
    expect(TransactionDateFilter.thisMonth.label, 'This month');
    expect(TransactionStatusFilter.pending.label, 'Pending');
  });

  test('Wallet transaction status defaults to Completed', () {
    expect(WalletSeed.transactions.every((t) => t.status == 'Completed'),
        isTrue);
    const pending = WalletTransaction(
      id: 'p',
      title: 'Withdrawal',
      subtitle: 'GTBank',
      amount: 20050,
      isCredit: false,
      time: 'Dec 19',
      category: 'Cash',
      status: 'Pending',
    );
    expect(pending.status, 'Pending');
    expect(pending.reference, '');
  });

  test('Add Money complete stores the payment reference on the new row', () {
    final c = container();
    final add = c.read(addMoneyProvider.notifier);
    add.selectPreset(50000);
    final payment = add.confirm()!;
    add.complete();
    final tx = c.read(walletControllerProvider).transactions.first;
    expect(tx.title, 'Wallet top-up');
    expect(tx.reference, payment.reference);
    expect(tx.reference, matches(RegExp(r'^VH-FND-[0-9]{6}$')));

    // Rows added without a reference keep it empty.
    c.read(walletControllerProvider.notifier).sendMoney(
          amount: 1000,
          fee: 1,
          recipient: WalletSeed.cashSendUsers.first,
        );
    expect(c.read(walletControllerProvider).transactions.first.reference, '');
  });

  test('Send Money and Withdraw rows store their receipt reference', () {
    final c = container();
    final send = c.read(cashSendProvider.notifier);
    // The first send to Ada Vibes times out in the demo; the second sends.
    expect(send.confirmSend(), CashSendOutcome.failed);
    expect(send.confirmSend(), CashSendOutcome.sent);
    final sendRef = c.read(cashSendResultProvider)!.reference;
    expect(sendRef, matches(RegExp(r'^VH-TRF-[0-9]{6}$')));
    expect(
      c.read(walletControllerProvider).transactions.first.reference,
      sendRef,
    );

    final w = c.read(withdrawProvider.notifier);
    // The first payout of the session is declined; the next one succeeds.
    w.confirm();
    w.settle();
    w.confirm();
    w.settle();
    final done = c.read(withdrawResultProvider)!;
    expect(done.status, WithdrawStatus.successful);
    final tx = c.read(walletControllerProvider).transactions.first;
    expect(tx.title, 'Withdrawal');
    expect(tx.reference, done.reference);
    expect(tx.reference, matches(RegExp(r'^VH-WDR-[0-9]{6}$')));
  });

  test('Transaction Detail select stores the picked transaction id', () {
    final c = container();
    expect(c.read(transactionDetailIdProvider), isNull);
    c.read(transactionDetailIdProvider.notifier).select('t-gift');
    expect(c.read(transactionDetailIdProvider), 't-gift');
  });

  test('Withdraw Money defaults, presets, MAX, fee and bank selection', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    var s = c.read(withdrawProvider);
    expect(s.amount, 30000);
    expect(s.available, WalletSeed.startingCash);
    expect(s.fee, 50);
    expect(s.net, 29950);
    expect(s.totalDeduction, 30050);
    expect(s.canContinue, isTrue);
    expect(s.bank.name, 'GTBank · Ada Vibes');
    expect(s.bank.bankName, 'GTBank');
    expect(s.bank.accountName, 'Ada Vibes');
    expect(s.bank.maskedNumber, '•••• 4821');
    expect(s.banks.length, 2);
    w.selectPreset(20000);
    expect(c.read(withdrawProvider).amount, 20000);
    expect(c.read(withdrawProvider).net, 19950);
    expect(c.read(withdrawProvider).totalDeduction, 20050);
    w.max();
    expect(c.read(withdrawProvider).amount, WalletSeed.startingCash);
    expect(c.read(withdrawProvider).fee, 50);
    w.selectBank(1);
    s = c.read(withdrawProvider);
    expect(s.selectedBank, 1);
    expect(s.bank.name, 'Kuda · Ada Vibes');
    expect(s.bank.bankName, 'Kuda');
    expect(s.bank.accountName, 'Ada Vibes');
    expect(s.bank.maskedNumber, '•••• 9034');
    expect(s.bank.initial, 'K');
  });

  test('Withdraw amount stays in range, fee never passes the amount', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    w.setAmount(-5);
    expect(c.read(withdrawProvider).amount, 0);
    expect(c.read(withdrawProvider).fee, 0);
    expect(c.read(withdrawProvider).net, 0);
    expect(c.read(withdrawProvider).canContinue, isFalse);
    w.setAmount(9999999);
    expect(c.read(withdrawProvider).amount, WalletSeed.startingCash);
    w.setAmount(20);
    expect(c.read(withdrawProvider).fee, 20);
    expect(c.read(withdrawProvider).net, 0);
    w.setAmount(double.infinity);
    expect(c.read(withdrawProvider).amount, 0);
    w.selectBank(9);
    expect(c.read(withdrawProvider).selectedBank, 0);
  });

  test('Withdraw keeps amount and bank when the balance changes', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    final wallet = c.read(walletControllerProvider.notifier);
    w.selectPreset(20000);
    w.selectBank(1);

    // A higher balance keeps the chosen amount and bank.
    wallet.addMoney(1000);
    var s = c.read(withdrawProvider);
    expect(s.amount, 20000);
    expect(s.selectedBank, 1);
    expect(s.available, WalletSeed.startingCash + 1000);
    expect(s.net, 19950);

    // A lower balance caps the amount at the balance and keeps the bank.
    final cash = c.read(walletControllerProvider).cash;
    wallet.sendMoney(
      amount: cash - 8000,
      fee: 0,
      recipient: WalletSeed.cashSendBanks.first,
    );
    expect(c.read(walletControllerProvider).cash, 8000);
    s = c.read(withdrawProvider);
    expect(s.amount, 8000);
    expect(s.available, 8000);
    expect(s.selectedBank, 1);
    expect(s.net, 7950);
    expect(s.totalDeduction, 8050);
    w.setAmount(9999);
    expect(c.read(withdrawProvider).amount, 8000);
  });

  test('Withdraw confirm stores the processing result and debits nothing', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    expect(c.read(withdrawResultProvider), isNull);
    final result = w.confirm()!;
    expect(result.amount, 30000);
    expect(result.fee, 50);
    expect(result.net, 29950);
    expect(result.bank.bankName, 'GTBank');
    expect(result.bank.maskedNumber, '•••• 4821');
    expect(result.reference, matches(RegExp(r'^VH-WDR-[0-9]{6}$')));
    expect(c.read(withdrawResultProvider), same(result));
    // The payout is still processing: the balance does not change yet.
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
  });

  test('Withdraw confirm uses the chosen amount and bank', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    w.selectPreset(20000);
    w.selectBank(1);
    final result = w.confirm()!;
    expect(result.amount, 20000);
    expect(result.net, 19950);
    expect(result.bank.bankName, 'Kuda');
    expect(result.bank.maskedNumber, '•••• 9034');
    expect(c.read(withdrawResultProvider)!.bank.name, 'Kuda · Ada Vibes');
  });

  test('Withdraw confirm refuses an empty amount', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    w.setAmount(0);
    expect(w.confirm(), isNull);
    expect(c.read(withdrawResultProvider), isNull);
    // A later valid confirm still works after the refusal.
    w.setAmount(500);
    expect(w.confirm()!.fee, 50);
    expect(c.read(withdrawResultProvider)!.net, 450);
  });

  test('Withdraw first payout is declined and debits nothing', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    final before = c.read(walletControllerProvider).transactions.length;
    final result = w.confirm()!;
    expect(result.status, WithdrawStatus.processing);
    final failed = w.settle()!;
    expect(failed.status, WithdrawStatus.failed);
    expect(c.read(withdrawResultProvider)!.status, WithdrawStatus.failed);
    expect(failed.reference, result.reference);
    expect(failed.amount, 30000);
    expect(failed.net, 29950);
    expect(failed.bank.maskedNumber, '•••• 4821');
    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, WalletSeed.startingCash);
    expect(wallet.transactions.length, before);
  });

  test('Withdraw second payout succeeds and debits amount plus fee', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    final first = w.confirm()!;
    expect(first.totalDeduction, 30050);
    expect(w.settle()!.status, WithdrawStatus.failed);

    final second = w.confirm()!;
    expect(second.status, WithdrawStatus.processing);
    final done = w.settle()!;
    expect(done.status, WithdrawStatus.successful);
    expect(c.read(withdrawResultProvider)!.status, WithdrawStatus.successful);
    expect(done.reference, second.reference);
    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, WalletSeed.startingCash - 30050);
    final tx = wallet.transactions.first;
    expect(tx.title, 'Withdrawal');
    expect(tx.subtitle, 'To GTBank · •••• 4821');
    expect(tx.amount, 30050);
    expect(tx.isCredit, isFalse);
    expect(tx.category, 'Cash');
  });

  test('Withdraw settle needs a started payout and runs only once', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    final startingRows = c.read(walletControllerProvider).transactions.length;
    expect(w.settle(), isNull);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);

    w.confirm();
    expect(w.settle()!.status, WithdrawStatus.failed);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
    expect(c.read(walletControllerProvider).transactions.length, startingRows);
    // A settled result is returned as it is: no second fail and no debit.
    expect(w.settle()!.status, WithdrawStatus.failed);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);
    expect(c.read(walletControllerProvider).transactions.length, startingRows);

    w.confirm();
    expect(w.settle()!.status, WithdrawStatus.successful);
    final cash = c.read(walletControllerProvider).cash;
    final rows = c.read(walletControllerProvider).transactions.length;
    expect(w.settle()!.status, WithdrawStatus.successful);
    expect(c.read(walletControllerProvider).cash, cash);
    expect(c.read(walletControllerProvider).transactions.length, rows);
  });

  test('Withdraw settle with MAX debits the balance only', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    w.max();
    final first = w.confirm()!;
    expect(first.amount, WalletSeed.startingCash);
    expect(first.fee, 50);
    expect(first.totalDeduction, WalletSeed.startingCash + 50);
    expect(w.settle()!.status, WithdrawStatus.failed);
    expect(c.read(walletControllerProvider).cash, WalletSeed.startingCash);

    w.confirm();
    expect(w.settle()!.status, WithdrawStatus.successful);
    final wallet = c.read(walletControllerProvider);
    expect(wallet.cash, 0);
    expect(wallet.transactions.first.amount, WalletSeed.startingCash);
  });

  test('Withdraw settle with a tiny balance debits what is left', () {
    final c = container();
    final w = c.read(withdrawProvider.notifier);
    c.read(walletControllerProvider.notifier).sendMoney(
          amount: WalletSeed.startingCash - 30,
          fee: 0,
          recipient: WalletSeed.cashSendBanks.first,
        );
    expect(c.read(withdrawProvider).amount, 30);
    w.confirm();
    expect(w.settle()!.status, WithdrawStatus.failed);
    expect(c.read(walletControllerProvider).cash, 30);

    w.confirm();
    expect(w.settle()!.status, WithdrawStatus.successful);
    expect(c.read(walletControllerProvider).cash, 0);
    expect(c.read(walletControllerProvider).transactions.first.amount, 30);
    expect(c.read(withdrawResultProvider)!.net, 0);
  });

  test('Withdraw default is capped by a lower balance', () {
    final c = container();
    c.read(walletControllerProvider.notifier).sendMoney(
          amount: WalletSeed.startingCash - 5000,
          fee: 0,
          recipient: WalletSeed.cashSendBanks.first,
        );
    expect(c.read(walletControllerProvider).cash, 5000);
    final s = c.read(withdrawProvider);
    expect(s.available, 5000);
    expect(s.amount, 5000);
    expect(s.net, 4950);
  });

  test('Currency converter between two foreign wallets adds no naira row', () {
    final c = container();
    final conv = c.read(currencyConverterProvider.notifier);
    expect(conv.confirmConversion(), isNull);
    final rows = c.read(walletControllerProvider).transactions.length;
    final currencies = c.read(currencyConverterProvider).currencies;
    final usd = currencies.firstWhere((x) => x.code == 'USD');
    final eur = currencies.firstWhere((x) => x.code == 'EUR');
    conv.selectFrom(usd);
    conv.selectTo(eur);
    conv.setAmount(10);
    expect(c.read(currencyConverterProvider).from.code, 'USD');
    expect(c.read(currencyConverterProvider).to.code, 'EUR');
    expect(conv.confirmConversion(), isNull);
    final wallet = c.read(walletControllerProvider);
    // 10 USD - 0.10 fee = 9.90 USD at 0.910747 = 9.02 EUR.
    expect(wallet.currencyBalances['USD'], closeTo(148.41, 1e-9));
    expect(wallet.currencyBalances['EUR'], closeTo(74.02, 1e-9));
    expect(wallet.cash, WalletSeed.startingCash - 50000);
    expect(wallet.transactions.length, rows);
    final receipt = c.read(currencyConversionResultProvider)!;
    expect(receipt.converted, 9.02);
  });
}
