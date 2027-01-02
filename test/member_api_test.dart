// The JSON below has the shape of real answers from /api/v1/app.
import 'package:flutter_test/flutter_test.dart';
import 'package:vocalhive_app/core/utils/formatters.dart';
import 'package:vocalhive_app/features/contests/domain/contest_models.dart';
import 'package:vocalhive_app/features/wallet/domain/wallet_models.dart';

void main() {
  test('money is converted from kobo and coins stay whole', () {
    expect(amountFromMinor('250000', 'NGN'), 2500);
    expect(amountFromMinor('250075', 'NGN'), 2500.75);
    expect(amountFromMinor('300', 'VCOIN'), 300);
    expect(VhFormat.naira(2500.75), '₦2,500.75');
    expect(VhFormat.naira(1250000), '₦1,250,000');
  });

  test('wallet transaction maps the backend row', () {
    final tx = WalletTransaction.fromJson({
      'id': '1',
      'title': 'Wallet debit',
      'subtitle': 'ADJ-1',
      'amountMinor': '75',
      'currency': 'NGN',
      'direction': 'debit',
      'category': 'Cash',
      'status': 'pending',
      'createdAt': '2026-12-31T10:10:23.061Z',
    });
    expect(tx.isCredit, isFalse);
    expect(tx.signedAmount, '-₦0.75');
    expect(tx.subtitle, 'ADJ-1 · pending');
  });

  test('contest maps stages, prizes, hidden scores and my registration', () {
    final info = ContestInfo.fromJson({
      'id': 'c1',
      'title': 'Vocalhive VR Music Contest',
      'season': 'Season 3 · 2027',
      'description': null,
      'prizePoolMinor': '800000000',
      'currency': 'NGN',
      'registrationOpen': true,
      'resultsPublished': false,
      'rules': ['One entry per creator.'],
      'stages': [
        {'number': 1, 'title': 'Screening', 'status': 'done', 'judgeWeight': 100, 'publicWeight': 0, 'startsAt': null, 'endsAt': null},
        {'number': 2, 'title': 'Pitch', 'status': 'active', 'judgeWeight': 70, 'publicWeight': 30, 'startsAt': '2027-02-01T12:00:00.000Z', 'endsAt': null},
      ],
      'prizes': [
        {'rank': 1, 'title': 'Grand Prize', 'amountMinor': '500000000', 'description': 'Recording deal'},
      ],
      'judges': <Object>[],
      'contestants': [
        {'id': 'r1', 'name': 'Ada Vibes', 'genre': 'Soul', 'votes': 4, 'score': null},
      ],
      'myRegistration': {'displayName': 'Ada Vibes', 'entryReference': 'VH-2027-1', 'status': 'submitted'},
    });
    expect(info.prizePool, '₦8,000,000');
    expect(info.currentStage, 2);
    expect(info.stages.first.code, 'C04');
    expect(info.stages.first.dates, 'Dates to be announced');
    expect(info.stages.last.dates, 'Feb 1, 2027');
    expect(info.prizes.single.$2, '₦5,000,000 + Recording deal');
    expect(info.contestants.single.score, 0);
    expect(info.registration!.statusLabel, 'Under review (C22)');
  });
}
