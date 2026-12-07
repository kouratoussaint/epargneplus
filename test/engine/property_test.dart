import 'dart:math';

import 'package:epargne_plus/core/engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests de propriétés (générateur pseudo-aléatoire à graine fixe, reproductible).
void main() {
  final rnd = Random(20261206);
  const iterations = 1500;
  final base = CivilDate(2027, 1, 1);
  final freqs = Frequency.values.where((f) => f != Frequency.custom).toList();

  CivilDate randDate(int maxDays) => base.addDays(rnd.nextInt(maxDays));

  void checkInvariants(SimulationResult r, {required int expectedTotal}) {
    expect(r.totalContributions, expectedTotal, reason: 'somme exacte');
    var cumul = r.initial;
    CivilDate? prev;
    for (final i in r.installments) {
      expect(i.amount, greaterThan(0), reason: 'aucun montant nul ou négatif');
      expect(i.amount, lessThanOrEqualTo(r.periodicAmount), reason: 'contribution <= P');
      if (prev != null) expect(i.dueDate.isAfter(prev), isTrue, reason: 'échéances strictement croissantes');
      prev = i.dueDate;
      cumul += i.amount;
      expect(i.cumulative, cumul);
    }
    // Seule la dernière échéance peut être inférieure à P.
    for (var k = 0; k < r.installments.length - 1; k++) {
      expect(r.installments[k].amount, r.periodicAmount);
    }
  }

  test('mode montant : somme exacte, dates croissantes <= cible, dernière <= P', () {
    var checked = 0;
    for (var it = 0; it < iterations; it++) {
      final f = freqs[rnd.nextInt(freqs.length)];
      final start = randDate(800);
      final target = 1 + rnd.nextInt(50000000);
      final initial = rnd.nextBool() ? 0 : rnd.nextInt(target + 1000);
      final td = start.addDays(1 + rnd.nextInt(f == Frequency.daily ? 3000 : 4000));
      final input = SimulationInput(
        mode: SimulationMode.amount,
        frequency: f,
        startDate: start,
        firstDue: Schedule.defaultFirstDue(start, f),
        target: target,
        initial: initial,
        targetDate: td,
      );
      try {
        final r = simulateAmount(input);
        final rem = max(0, target - initial);
        checkInvariants(r, expectedTotal: rem);
        if (r.installments.isNotEmpty) expect(r.lastDate! <= td, isTrue);
        expect(r.finalCapital, max(target, initial));
        checked++;
      } on WindowTooShortError {
        expect(Schedule.defaultFirstDue(start, f) > td, isTrue);
      } on TooManyInstallmentsError {
        expect(f, Frequency.daily);
      }
    }
    expect(checked, greaterThan(iterations ~/ 2));
  });

  test('mode durée : N = ceil(R/P), somme exacte', () {
    for (var it = 0; it < iterations; it++) {
      final f = freqs[rnd.nextInt(freqs.length)];
      final start = randDate(800);
      final target = 1 + rnd.nextInt(10000000);
      final initial = rnd.nextInt(target);
      final p = 1 + rnd.nextInt(max(1, target ~/ 3));
      final input = SimulationInput(
        mode: SimulationMode.duration,
        frequency: f,
        startDate: start,
        firstDue: Schedule.defaultFirstDue(start, f),
        target: target,
        initial: initial,
        periodic: p,
      );
      final rem = target - initial;
      final n = (rem + p - 1) ~/ p;
      if (n > EngineLimits.maxInstallments) {
        expect(() => simulateDuration(input), throwsA(isA<TooManyInstallmentsError>()));
        continue;
      }
      final r = simulateDuration(input);
      expect(r.periods, n);
      checkInvariants(r, expectedTotal: rem);
    }
  });

  test('mode capital : A + N×P exact', () {
    for (var it = 0; it < iterations; it++) {
      final f = freqs[rnd.nextInt(freqs.length)];
      final start = randDate(800);
      final n = rnd.nextInt(400);
      final p = rnd.nextInt(2000000);
      final a = rnd.nextInt(5000000);
      final r = simulateCapital(
        SimulationInput(
          mode: SimulationMode.capital,
          frequency: f,
          startDate: start,
          firstDue: Schedule.defaultFirstDue(start, f),
          initial: a,
          periodic: p,
          periods: n,
        ),
      );
      expect(r.finalCapital, a + n * p);
      expect(r.eligiblePeriods, n);
    }
  });

  test('registre : le solde n’est jamais négatif après une opération acceptée', () {
    for (var it = 0; it < 300; it++) {
      final initial = rnd.nextInt(100000);
      final start = randDate(100);
      final today = start.addDays(400);
      var entries = <LedgerEntry>[];
      for (var k = 0; k < 40; k++) {
        final ledger = Ledger(initial: initial, initialDate: start, entries: entries);
        final roll = rnd.nextInt(10);
        LedgerEntry e;
        final created = DateTime.utc(2027).add(Duration(minutes: it * 100 + k));
        if (roll < 2 && entries.isNotEmpty) {
          final target = entries[rnd.nextInt(entries.length)];
          if (target.type == LedgerType.reversal) continue;
          e = ledger.buildReversal(target.id, newId: 'r$it-$k', createdAt: created);
        } else {
          e = LedgerEntry(
            id: 'e$it-$k',
            type: roll < 6 ? LedgerType.deposit : LedgerType.withdrawal,
            amount: rnd.nextInt(60000) - 100,
            effectiveDate: start.addDays(rnd.nextInt(420) - 10),
            createdAt: created,
          );
        }
        try {
          ledger.validateNew(e, today: today);
          entries = [...entries, e];
        } on LedgerError {
          // Refus : le registre reste inchangé.
        }
        final after = Ledger(initial: initial, initialDate: start, entries: entries);
        for (final pnt in after.endOfDayBalances()) {
          expect(pnt.balance, greaterThanOrEqualTo(0));
        }
        expect(after.net, greaterThanOrEqualTo(0));
      }
    }
  });

  test('réajustement « conserver la date » : total = reste, dernière date <= cible', () {
    for (var it = 0; it < 400; it++) {
      final f = [Frequency.weekly, Frequency.monthly, Frequency.biweekly][rnd.nextInt(3)];
      final start = randDate(300);
      final fd = Schedule.defaultFirstDue(start, f);
      final td = fd.addDays(60 + rnd.nextInt(900));
      final target = 10000 + rnd.nextInt(5000000);
      final spec = PlanSpec(
        mode: SimulationMode.amount,
        frequency: f,
        startDate: start,
        firstDue: fd,
        anchorDay: fd.day,
        amount: 1000,
        targetDate: td,
      );
      final asOf = start.addDays(rnd.nextInt(fd.daysUntil(td)));
      final net = rnd.nextInt(target);
      try {
        final p = replan(
          target: target,
          net: net,
          current: spec,
          currentEnd: td,
          policy: ReplanPolicy.keepDate,
          asOf: asOf,
        );
        expect(p.result.totalContributions, target - net);
        for (final i in p.result.installments) {
          expect(i.dueDate > asOf, isTrue, reason: 'aucune échéance historique réécrite');
          expect(i.dueDate <= td, isTrue);
        }
      } on WindowTooShortError {
        // Aucune échéance future avant la cible : proposition de nouvelle date.
      }
    }
  });
}
