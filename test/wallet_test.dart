import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/wallet/data/wallet_seed.dart';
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
    wallet.purchaseBill(amount: 1249000, title: 'Test debit', subtitle: 'setup');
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
}
