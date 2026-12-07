import 'package:epargne_plus/core/engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

CivilDate d(String s) => CivilDate.parse(s);

SimulationInput amountInput({
  required int target,
  int initial = 0,
  required String start,
  String? firstDue,
  required String targetDate,
  Frequency f = Frequency.monthly,
}) {
  final s = d(start);
  return SimulationInput(
    mode: SimulationMode.amount,
    frequency: f,
    startDate: s,
    firstDue: firstDue != null ? d(firstDue) : Schedule.defaultFirstDue(s, f),
    target: target,
    initial: initial,
    targetDate: d(targetDate),
  );
}

void main() {
  group('Acceptation T01–T10', () {
    test('T01 — 600 000 sur 12 périodes : 50 000, somme exacte', () {
      final r = simulateAmount(amountInput(target: 600000, start: '2027-01-01', targetDate: '2028-01-01'));
      expect(r.eligiblePeriods, 12);
      expect(r.periodicAmount, 50000);
      expect(r.installments.map((i) => i.amount).toSet(), {50000});
      expect(r.totalContributions, 600000);
      expect(r.lastDate, d('2028-01-01'));
      expect(r.installments.first.dueDate, d('2027-02-01'));
    });

    test('T02 — 1 000 sur 3 périodes : 334 + 334 + 332', () {
      final r = simulateAmount(amountInput(target: 1000, start: '2027-01-10', targetDate: '2027-04-10'));
      expect(r.installments.map((i) => i.amount).toList(), [334, 334, 332]);
      expect(r.totalContributions, 1000);
      expect(r.warnings, contains(SimulationWarning.lastInstallmentSmaller));
    });

    test('T03 — cible 450 000, initial 50 000, P 25 000 : 16 échéances datées', () {
      final r = simulateDuration(
        SimulationInput(
          mode: SimulationMode.duration,
          frequency: Frequency.monthly,
          startDate: d('2027-01-15'),
          firstDue: d('2027-02-15'),
          target: 450000,
          initial: 50000,
          periodic: 25000,
        ),
      );
      expect(r.periods, 16);
      expect(r.totalContributions, 400000);
      expect(r.finalCapital, 450000);
      expect(r.lastDate, d('2028-05-15'));
    });

    test('T04 — initial 100 000 + 24 × 75 000 = 1 900 000 sans intérêt', () {
      final r = simulateCapital(
        SimulationInput(
          mode: SimulationMode.capital,
          frequency: Frequency.monthly,
          startDate: d('2027-01-01'),
          firstDue: d('2027-02-01'),
          initial: 100000,
          periodic: 75000,
          periods: 24,
        ),
      );
      expect(r.finalCapital, 1900000);
      expect(r.totalContributions, 1800000);
      expect(r.assumptions.first, contains('Aucun intérêt'));
    });

    test('T05 — initial >= cible : reste zéro, objectif déjà atteint (montant et durée)', () {
      final a = simulateAmount(
        amountInput(target: 500000, initial: 500000, start: '2027-01-01', targetDate: '2027-06-01'),
      );
      expect(a.alreadyReached, isTrue);
      expect(a.periodicAmount, 0);
      expect(a.installments, isEmpty);
      final b = simulateDuration(
        SimulationInput(
          mode: SimulationMode.duration,
          frequency: Frequency.weekly,
          startDate: d('2027-01-01'),
          firstDue: d('2027-01-08'),
          target: 500000,
          initial: 600000,
          periodic: 0,
        ),
      );
      expect(b.alreadyReached, isTrue);
      expect(b.periods, 0);
    });

    test('T06 — durée avec P = 0 et reste > 0 : erreur explicite', () {
      expect(
        () => simulateDuration(
          SimulationInput(
            mode: SimulationMode.duration,
            frequency: Frequency.monthly,
            startDate: d('2027-01-01'),
            firstDue: d('2027-02-01'),
            target: 100000,
            periodic: 0,
          ),
        ),
        throwsA(isA<ZeroContributionError>()),
      );
    });

    test('T07 — aucune échéance avant la date cible : validation et proposition', () {
      expect(
        () => simulateAmount(amountInput(target: 100000, start: '2027-01-01', targetDate: '2027-01-20')),
        throwsA(
          isA<WindowTooShortError>()
              .having((e) => e.firstDue, 'firstDue', d('2027-02-01'))
              .having((e) => e.message, 'message', contains('premier versement')),
        ),
      );
      // Proposition : premier versement immédiat explicite.
      final r = simulateAmount(
        amountInput(target: 100000, start: '2027-01-01', firstDue: '2027-01-01', targetDate: '2027-01-20'),
      );
      expect(r.installments.single.amount, 100000);
    });

    test('T08 — ancrage 31 janvier 2028 : 29 février, 31 mars', () {
      final s = Schedule(frequency: Frequency.monthly, firstDue: d('2028-01-31'));
      final dates = generateCount(s, 4);
      expect(dates, [d('2028-01-31'), d('2028-02-29'), d('2028-03-31'), d('2028-04-30')]);
      final s2 = Schedule(frequency: Frequency.monthly, firstDue: d('2027-01-31'));
      expect(generateCount(s2, 3), [d('2027-01-31'), d('2027-02-28'), d('2027-03-31')]);
      final q = Schedule(frequency: Frequency.quarterly, firstDue: d('2027-11-30'));
      expect(generateCount(q, 2), [d('2027-11-30'), d('2028-02-29')]);
      final y = Schedule(frequency: Frequency.yearly, firstDue: d('2028-02-29'));
      expect(generateCount(y, 3), [d('2028-02-29'), d('2029-02-28'), d('2030-02-28')]);
    });

    test('T09 — jour cible inclus', () {
      final s = Schedule(frequency: Frequency.weekly, firstDue: d('2027-03-01'));
      expect(generateDates(s, d('2027-03-15')), [d('2027-03-01'), d('2027-03-08'), d('2027-03-15')]);
      expect(generateDates(s, d('2027-03-14')).length, 2);
    });

    test('T10 — dates personnalisées en double : erreur ou déduplication explicite', () {
      final dates = [d('2027-05-01'), d('2027-03-01'), d('2027-05-01')];
      expect(() => normalizeCustomDates(dates), throwsA(isA<DuplicateCustomDatesError>()));
      expect(normalizeCustomDates(dates, dedupe: true), [d('2027-03-01'), d('2027-05-01')]);
      final s = Schedule(frequency: Frequency.custom, firstDue: d('2027-03-01'), customDates: dates);
      expect(() => generateDates(s, d('2027-12-31')), throwsA(isA<DuplicateCustomDatesError>()));
    });
  });

  group('Calendrier', () {
    test('quotidien, bimensuel, première échéance par défaut', () {
      expect(Schedule.defaultFirstDue(d('2027-01-31'), Frequency.monthly), d('2027-02-28'));
      expect(Schedule.defaultFirstDue(d('2027-01-01'), Frequency.biweekly), d('2027-01-15'));
      final daily = generateDates(Schedule(frequency: Frequency.daily, firstDue: d('2027-12-30')), d('2028-01-02'));
      expect(daily.length, 4);
      expect(daily.last, d('2028-01-02'));
    });

    test('borne 3 660 échéances : erreur explicite', () {
      final s = Schedule(frequency: Frequency.daily, firstDue: d('2027-01-01'));
      expect(generateDates(s, d('2027-01-01').addDays(3659)).length, 3660);
      expect(() => generateDates(s, d('2027-01-01').addDays(3660)), throwsA(isA<TooManyInstallmentsError>()));
    });

    test('firstIndexAfter cohérent avec dateAt', () {
      final s = Schedule(frequency: Frequency.weekly, firstDue: d('2027-01-04'));
      final i = firstIndexAfter(s, d('2027-02-01'));
      expect(s.dateAt(i), d('2027-02-08'));
      expect(s.dateAt(i - 1), d('2027-02-01'));
      final m = Schedule(frequency: Frequency.monthly, firstDue: d('2027-01-31'));
      expect(m.dateAt(firstIndexAfter(m, d('2027-02-28'))), d('2027-03-31'));
    });

    test('CivilDate : jours juliens, bissextiles, analyse stricte', () {
      expect(d('2028-02-28').addDays(1), d('2028-02-29'));
      expect(d('2027-12-31').addDays(1), d('2028-01-01'));
      expect(d('2027-03-01').daysUntil(d('2028-03-01')), 366);
      expect(d('2026-12-07').weekday, 1); // lundi
      expect(() => CivilDate.parse('2027-02-30'), throwsArgumentError);
      expect(() => CivilDate.parse('30/06/2027'), throwsFormatException);
      for (var z = -1000; z < 80000; z += 37) {
        expect(CivilDate.fromEpochDay(z).epochDay, z);
      }
    });
  });

  group('Erreurs et bornes', () {
    test('montants négatifs, nuls ou hors bornes refusés', () {
      expect(
        () => simulateAmount(amountInput(target: 0, start: '2027-01-01', targetDate: '2028-01-01')),
        throwsA(isA<InvalidAmountError>()),
      );
      expect(
        () => simulateAmount(amountInput(target: 100, initial: -1, start: '2027-01-01', targetDate: '2028-01-01')),
        throwsA(isA<InvalidAmountError>()),
      );
      expect(
        () => simulateAmount(
          amountInput(target: EngineLimits.maxAmountMinor + 1, start: '2027-01-01', targetDate: '2028-01-01'),
        ),
        throwsA(isA<AmountOutOfBoundsError>()),
      );
    });

    test('capital au-delà de la borne : erreur, pas de troncature', () {
      expect(
        () => simulateCapital(
          SimulationInput(
            mode: SimulationMode.capital,
            frequency: Frequency.daily,
            startDate: d('2027-01-01'),
            firstDue: d('2027-01-02'),
            periodic: EngineLimits.maxAmountMinor,
            periods: 3000,
          ),
        ),
        throwsA(isA<AmountOutOfBoundsError>()),
      );
    });

    test('capital avec P = 0 admis en simulation, avertissement', () {
      final r = simulateCapital(
        SimulationInput(
          mode: SimulationMode.capital,
          frequency: Frequency.monthly,
          startDate: d('2027-01-01'),
          firstDue: d('2027-02-01'),
          initial: 1000,
          periodic: 0,
          periods: 12,
        ),
      );
      expect(r.finalCapital, 1000);
      expect(r.warnings, contains(SimulationWarning.zeroContribution));
      expect(r.eligiblePeriods, 12);
    });

    test('première échéance avant le départ refusée', () {
      expect(
        () => simulateAmount(
          amountInput(target: 1000, start: '2027-01-10', firstDue: '2027-01-05', targetDate: '2027-06-01'),
        ),
        throwsA(isA<InvalidDateOrderError>()),
      );
    });
  });
}
