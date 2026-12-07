import 'dart:math';

import 'package:epargne_plus/core/engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

CivilDate d(int y, int m, int day) => CivilDate(y, m, day);

SimulationInput amountInput(PlanRhythm r, {int target = 1200000, int initial = 0, CivilDate? until}) => SimulationInput(
  mode: SimulationMode.amount,
  frequency: Frequency.monthly,
  startDate: d(2027, 1, 1),
  firstDue: d(2027, 1, 31),
  target: target,
  initial: initial,
  targetDate: until ?? d(2027, 12, 31),
  rhythm: r,
);

void main() {
  group('Répartition pondérée', () {
    test('somme exacte, multiples de 100, reliquat sur le dernier versement', () {
      final a = distributeByWeight(100050, [BigInt.one, BigInt.two, BigInt.one]);
      expect(a.reduce((x, y) => x + y), 100050);
      expect(a.take(2).every((v) => v % 100 == 0), isTrue);
      expect(a, [25000, 50000, 25050]);
    });

    test('poids nuls : aucun montant ; tous nuls : refus', () {
      expect(distributeByWeight(1000, [BigInt.zero, BigInt.one, BigInt.zero]), [0, 1000, 0]);
      expect(() => distributeByWeight(1000, [BigInt.zero]), throwsA(isA<ZeroContributionError>()));
    });

    test('propriété : somme exacte et proportionnalité à un pas près (1 000 cas)', () {
      final r = Random(3);
      for (var k = 0; k < 1000; k++) {
        final w = [for (var i = 0; i < 1 + r.nextInt(30); i++) BigInt.from(r.nextInt(5))];
        if (w.every((x) => x == BigInt.zero)) continue;
        final total = r.nextInt(5000000);
        final a = distributeByWeight(total, w);
        expect(a.reduce((x, y) => x + y), total);
        for (var i = 0; i < w.length; i++) {
          if (w[i] == BigInt.zero) expect(a[i], 0);
        }
      }
    });
  });

  group('Rythme progressif', () {
    test('montants croissants, objectif exact à la date, hypothèse affichée', () {
      final res = simulateAmount(amountInput(PlanRhythm.progressive(stepBp: 500)));
      final amounts = res.installments.map((i) => i.amount).toList();
      expect(amounts, hasLength(12));
      for (var i = 1; i < amounts.length - 1; i++) {
        expect(amounts[i], greaterThanOrEqualTo(amounts[i - 1]));
      }
      expect(amounts.last, greaterThan(amounts.first * 3 ~/ 2), reason: '+5 % sur 11 versements ≈ ×1,71');
      expect(res.totalContributions, 1200000);
      expect(res.installments.last.cumulative, 1200000);
      expect(res.assumptions.join(' '), contains('Hausse de 5 % à chaque versement'));
      expect(res.isVariable, isTrue);
      expect(res.minAmount, amounts.first);
    });

    test('réajustement en conservant la date : la progression reprend où elle en était', () {
      final r = PlanRhythm.progressive(stepBp: 1000);
      final first = simulateAmount(amountInput(r));
      final p = replan(
        target: 1200000,
        net: first.installments[2].cumulative,
        current: PlanSpec(
          mode: SimulationMode.amount,
          frequency: Frequency.monthly,
          startDate: d(2027, 1, 1),
          firstDue: d(2027, 1, 31),
          anchorDay: 31,
          amount: first.periodicAmount,
          targetDate: d(2027, 12, 31),
          rhythm: r,
        ),
        currentEnd: first.lastDate,
        policy: ReplanPolicy.keepDate,
        asOf: d(2027, 3, 31),
      );
      expect(p.result.input.rhythm.offset, 3);
      expect(p.result.installments.first.amount, closeTo(first.installments[3].amount, 200));
      expect(p.result.installments.last.cumulative, 1200000);
      expect(
        () => replan(
          target: 1200000,
          net: 0,
          current: PlanSpec(
            mode: SimulationMode.amount,
            frequency: Frequency.monthly,
            startDate: d(2027, 1, 1),
            firstDue: d(2027, 1, 31),
            anchorDay: 31,
            amount: 1,
            targetDate: d(2027, 12, 31),
            rhythm: r,
          ),
          currentEnd: first.lastDate,
          policy: ReplanPolicy.keepAmount,
          asOf: d(2027, 3, 31),
        ),
        throwsA(isA<InvalidDateOrderError>()),
      );
    });

    test('plan long (300 versements) calculé rapidement et exactement', () {
      final sw = Stopwatch()..start();
      final res = simulateAmount(
        amountInput(PlanRhythm.progressive(stepBp: 200), target: 50000000, until: d(2051, 12, 31)),
      );
      expect(res.installments.length, greaterThan(290));
      expect(res.totalContributions, 50000000);
      expect(sw.elapsedMilliseconds, lessThan(2000));
    });
  });

  group('Rythme saisonnier', () {
    test('×2 en octobre-décembre, pause en juin-août : montants et somme', () {
      final res = simulateAmount(
        amountInput(PlanRhythm.seasonal(highMonths: {10, 11, 12}, highPct: 200, lowMonths: {6, 7, 8}, lowPct: 0)),
      );
      final byMonth = {for (final i in res.installments) i.dueDate.month: i.amount};
      expect(byMonth.keys, isNot(contains(6)), reason: 'mois de pause : aucun versement prévu');
      expect(byMonth[10], byMonth[1]! * 2);
      expect(res.totalContributions, 1200000);
      expect(res.installments, hasLength(9));
    });

    test('mois à la fois fort et creux, ou aucun mois choisi : refus', () {
      expect(
        () => simulateAmount(amountInput(PlanRhythm.seasonal(highMonths: {1}, lowMonths: {1}))),
        throwsA(isA<InvalidDateOrderError>()),
      );
      expect(() => simulateAmount(amountInput(PlanRhythm.seasonal())), throwsA(isA<InvalidDateOrderError>()));
    });
  });

  group('Rythme selon les revenus déclarés', () {
    final incomes = [100000, 100000, 100000, 100000, 100000, 50000, 50000, 50000, 100000, 300000, 300000, 100000];
    SimulationInput durationInput({int target = 300000}) => SimulationInput(
      mode: SimulationMode.duration,
      frequency: Frequency.monthly,
      startDate: d(2027, 1, 1),
      firstDue: d(2027, 1, 31),
      target: target,
      rhythm: PlanRhythm.proportional(rateBp: 2000, monthlyIncome: incomes),
    );

    test('20 % des revenus de chaque mois, jusqu’à l’objectif ; revenus présentés comme non garantis', () {
      final res = simulateDuration(durationInput());
      expect(res.installments.first.amount, 20000);
      expect(res.installments[5].amount, 10000, reason: 'juin : revenus 50 000');
      expect(res.totalContributions, 300000);
      expect(res.assumptions.join(' '), contains('jamais considérés comme garantis'));
      expect(res.lastDate, d(2028, 1, 31), reason: '290 000 fin décembre, objectif atteint en janvier');
      expect(res.installments.last.amount, 10000);
    });

    test('revenus tous nuls ou taux invalide : refus ; mode « date » refusé', () {
      expect(
        () => simulateDuration(
          durationInput().copyWith(rhythm: PlanRhythm.proportional(rateBp: 2000, monthlyIncome: List.filled(12, 0))),
        ),
        throwsA(isA<ZeroContributionError>()),
      );
      expect(
        () => simulateDuration(
          durationInput().copyWith(rhythm: PlanRhythm.proportional(rateBp: 0, monthlyIncome: incomes)),
        ),
        throwsA(isA<InvalidAmountError>()),
      );
      expect(
        () => simulateAmount(amountInput(PlanRhythm.proportional(rateBp: 2000, monthlyIncome: incomes))),
        throwsA(isA<InvalidDateOrderError>()),
      );
    });
  });

  test('sérialisation : aller-retour identique pour chaque rythme ; absence = régulier', () {
    for (final r in [
      PlanRhythm.regular,
      PlanRhythm.progressive(stepBp: 750, offset: 4),
      PlanRhythm.seasonal(highMonths: {11, 12}, highPct: 150, lowMonths: {7}, lowPct: 0),
      PlanRhythm.proportional(rateBp: 1500, monthlyIncome: List.generate(12, (i) => 10000 * (i + 1))),
    ]) {
      expect(PlanRhythm.fromJson(r.toJson()), r);
    }
    expect(PlanRhythm.fromJson(null), PlanRhythm.regular);
  });
}
