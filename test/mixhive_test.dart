import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/features/mixhive/data/mixhive_seed.dart';
import 'package:vocalhive_app/features/mixhive/presentation/home/mixhive_home_screens.dart';
import 'package:vocalhive_app/features/mixhive/presentation/providers/mixhive_controllers.dart';
import 'package:vocalhive_app/features/wallet/presentation/providers/wallet_controller.dart';

import 'helpers.dart';

ProviderContainer container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  testWidgets('Mixhive home shows all six quick actions and the hero', (tester) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(await routedApp(const MixhiveHomeScreen()));
    await tester.pump();

    expect(find.text('Hire a DJ'), findsWidgets);
    expect(find.text('Go Live'), findsWidgets);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Battles'), findsOneWidget);
    expect(find.text('Academy'), findsWidgets);
    expect(find.text('Marketplace'), findsWidgets);
    expect(find.text('Featured DJs'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.textContaining('Find Your Perfect DJ'), findsOneWidget);
  });

  test('booking flow requires each step and reaches confirmation', () {
    final c = container();
    final controller = c.read(bookingControllerProvider.notifier);

    expect(controller.next(), isFalse);
    expect(c.read(bookingControllerProvider).errors.keys, contains('performanceType'));

    controller.update(c.read(bookingControllerProvider).draft.copyWith(performanceType: 'Virtual'));
    expect(controller.next(), isTrue); // 0 -> 1 category
    expect(controller.next(), isFalse);
    expect(c.read(bookingControllerProvider).errors.keys, contains('eventCategory'));

    controller.update(c.read(bookingControllerProvider).draft.copyWith(eventCategory: 'Wedding'));
    expect(controller.next(), isTrue); // 1 -> 2 requirements
    expect(controller.next(), isFalse);
    expect(c.read(bookingControllerProvider).errors.keys, containsAll(['eventDate', 'guestCount', 'venue']));

    controller.update(c.read(bookingControllerProvider).draft.copyWith(eventDate: '2027-02-14', guestCount: '250', venue: 'Eko Hotel'));
    expect(controller.next(), isTrue); // 2 -> 3 choose DJ
    expect(controller.next(), isFalse);
    expect(c.read(bookingControllerProvider).errors.keys, contains('djId'));

    controller.update(c.read(bookingControllerProvider).draft.copyWith(djId: 'dj1'));
    expect(controller.next(), isTrue); // 3 -> 4 availability
    expect(controller.next(), isFalse);
    expect(c.read(bookingControllerProvider).errors.keys, contains('available'));

    controller.update(c.read(bookingControllerProvider).draft.copyWith(available: true));
    expect(controller.next(), isTrue); // 4 -> 5 booking request
    expect(controller.next(), isFalse);
    expect(c.read(bookingControllerProvider).errors.keys, containsAll(['contactName', 'contactPhone']));

    controller.update(c.read(bookingControllerProvider).draft.copyWith(contactName: 'Ada', contactPhone: '08012345678'));
    expect(controller.next(), isTrue); // 5 -> 6 checkout
    expect(c.read(bookingControllerProvider).draft.step, 6);

    final dj = MixhiveSeed.djById('dj1');
    final deposit = BookingController.depositFor(dj.startingPrice);
    final cashBefore = c.read(walletControllerProvider).cash;
    expect(controller.next(), isTrue); // 6 -> 7 confirmation
    expect(c.read(bookingControllerProvider).draft.step, 7);
    expect(controller.next(), isTrue); // confirmation -> pays deposit and confirms
    final state = c.read(bookingControllerProvider);
    expect(state.confirmed, isTrue);
    expect(state.bookingRef, isNotNull);
    expect(c.read(walletControllerProvider).cash, cashBefore - deposit);
    expect(c.read(walletControllerProvider).transactions.first.title, contains('DJ deposit'));
  });

  test('battle creation validates title and opponent', () {
    final c = container();
    final controller = c.read(battleControllerProvider.notifier);
    final initial = c.read(battleControllerProvider).battles.length;

    var errors = controller.create();
    expect(errors.keys, containsAll(['title', 'opponent']));
    expect(c.read(battleControllerProvider).battles.length, initial);

    controller.setTitle('Afrobeat Clash');
    expect(controller.create(), isNotEmpty); // opponent still missing

    controller.setOpponent('DJ Nova');
    errors = controller.create();
    expect(errors, isEmpty);
    expect(c.read(battleControllerProvider).battles.length, initial + 1);
    expect(c.read(battleControllerProvider).battles.first.title, 'Afrobeat Clash');
    expect(c.read(battleControllerProvider).battles.first.status, 'Pending acceptance');
  });

  test('academy quiz scores answers and unlocks the certificate on a pass', () {
    final c = container();
    final quiz = c.read(quizControllerProvider.notifier);
    final total = MixhiveSeed.quizQuestions.length;

    for (var i = 0; i < total; i++) {
      quiz.select(MixhiveSeed.quizQuestions[i].$3);
      quiz.next();
    }
    var state = c.read(quizControllerProvider);
    expect(state.finished, isTrue);
    expect(state.correct, total);
    expect(state.certificate, isTrue);

    quiz.restart();
    // Answer all questions wrongly.
    for (var i = 0; i < total; i++) {
      quiz.select((MixhiveSeed.quizQuestions[i].$3 + 1) % 4);
      quiz.next();
    }
    state = c.read(quizControllerProvider);
    expect(state.finished, isTrue);
    expect(state.correct, 0);
    expect(state.certificate, isFalse);
  });

  test('marketplace cart totals include delivery fee', () {
    final c = container();
    final cart = c.read(cartControllerProvider.notifier);
    final p1 = MixhiveSeed.productById('pr1');
    final p2 = MixhiveSeed.productById('pr2');

    expect(c.read(cartControllerProvider).total, 0);

    cart.add('pr2');
    cart.add('pr2');
    var state = c.read(cartControllerProvider);
    expect(state.itemCount, 2);
    expect(state.subtotal, p2.price * 2);
    expect(state.deliveryFee, 5000);

    cart.add('pr1');
    state = c.read(cartControllerProvider);
    expect(state.itemCount, 3);
    expect(state.subtotal, p2.price * 2 + p1.price);
    expect(state.total, p2.price * 2 + p1.price + 5000);

    cart.remove('pr2');
    state = c.read(cartControllerProvider);
    expect(state.subtotal, p2.price + p1.price);
    expect(state.total, p2.price + p1.price + 5000);

    cart.clear();
    expect(c.read(cartControllerProvider).total, 0);
  });
}
