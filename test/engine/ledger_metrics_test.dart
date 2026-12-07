import 'package:epargne_plus/core/engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

CivilDate d(String s) => CivilDate.parse(s);
var _seq = 0;
LedgerEntry dep(int a, String date, {String? id, int minute = 0}) => LedgerEntry(
  id: id ?? 'e${_seq++}',
  type: LedgerType.deposit,
  amount: a,
  effectiveDate: d(date),
  effectiveMinute: minute,
  createdAt: DateTime.utc(2027, 1, 1).add(Duration(seconds: _seq)),
);
LedgerEntry wd(int a, String date, {String? id, int minute = 0}) => LedgerEntry(
  id: id ?? 'e${_seq++}',
  type: LedgerType.withdrawal,
  amount: a,
  effectiveDate: d(date),
  effectiveMinute: minute,
  createdAt: DateTime.utc(2027, 1, 1).add(Duration(seconds: _seq)),
);

List<PlanInstallment> planFrom(SimulationResult r) => [
  for (final i in r.installments)
    PlanInstallment(id: 'i${i.sequence}', sequence: i.sequence, dueDate: i.dueDate, planned: i.amount),
];

void main() {
  group('Registre (T13, T14)', () {
    test('T13 — retrait supérieur au solde refusé, registre intact', () {
      final l = Ledger(initial: 10000, initialDate: d('2027-01-01'), entries: [dep(5000, '2027-01-10')]);
      expect(
        () => l.validateNew(wd(20000, '2027-01-12'), today: d('2027-02-01')),
        throwsA(isA<LedgerError>().having((e) => e.code, 'code', LedgerErrorCode.insufficientBalance)),
      );
      expect(l.net, 15000);
      expect(l.entries.length, 1);
    });

    test('T13 — retrait rétrodaté avant le versement qui le couvre refusé', () {
      final l = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: [dep(5000, '2027-01-20')]);
      expect(
        () => l.validateNew(wd(3000, '2027-01-10'), today: d('2027-02-01')),
        throwsA(
          isA<LedgerError>()
              .having((e) => e.code, 'code', LedgerErrorCode.insufficientBalance)
              .having((e) => e.message, 'message', contains('10/01/2027 à 00:00')),
        ),
      );
      // Même retrait daté après le versement : accepté.
      l.validateNew(wd(3000, '2027-01-21'), today: d('2027-02-01'));
    });

    test('T13 — retrait rétrodaté rendant négatif un solde ultérieur refusé', () {
      final l = Ledger(
        initial: 0,
        initialDate: d('2027-01-01'),
        entries: [dep(5000, '2027-01-05'), wd(4000, '2027-01-20')],
      );
      expect(
        () => l.validateNew(wd(3000, '2027-01-10'), today: d('2027-02-01')),
        throwsA(
          isA<LedgerError>()
              .having((e) => e.code, 'code', LedgerErrorCode.negativeBalanceInHistory)
              .having((e) => e.message, 'message', contains('20/01/2027')),
        ),
      );
    });

    test('heure : ordre chronologique dans la journée', () {
      // Versement à 14:00 ; un retrait du même jour à 09:00 le précède donc et n'est pas couvert.
      final l = Ledger(
        initial: 0,
        initialDate: d('2027-01-01'),
        entries: [dep(5000, '2027-01-10', minute: 14 * 60)],
      );
      expect(
        () => l.validateNew(wd(3000, '2027-01-10', minute: 9 * 60), today: d('2027-02-01')),
        throwsA(isA<LedgerError>().having((e) => e.code, 'code', LedgerErrorCode.insufficientBalance)),
      );
      l.validateNew(wd(3000, '2027-01-10', minute: 15 * 60), today: d('2027-02-01'));
      final l2 = Ledger(
        initial: 0,
        initialDate: d('2027-01-01'),
        entries: [
          wd(1000, '2027-01-10', minute: 16 * 60, id: 'w'),
          dep(5000, '2027-01-10', minute: 8 * 60, id: 'a'),
          dep(2000, '2027-01-10', minute: 12 * 60 + 30, id: 'b'),
        ],
      );
      expect([for (final p in l2.timeline()) p.entry.id], ['a', 'b', 'w']);
      expect([for (final p in l2.timeline()) p.balance], [5000, 7000, 6000]);
      expect(l2.timeline().last.entry.when, '10/01/2027 à 16:00');
    });

    test('heure : une opération du jour ne peut pas être postérieure à l’heure actuelle', () {
      final l = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: const []);
      final today = d('2027-02-01');
      expect(
        () => l.validateNew(
          dep(10, '2027-02-01', minute: 10 * 60 + 1),
          today: today,
          nowMinute: 10 * 60,
        ),
        throwsA(isA<LedgerError>().having((e) => e.code, 'c', LedgerErrorCode.futureDate)),
      );
      l.validateNew(
        dep(10, '2027-02-01', minute: 10 * 60),
        today: today,
        nowMinute: 10 * 60,
      );
      // Un jour passé accepte n'importe quelle heure.
      l.validateNew(dep(10, '2027-01-31', minute: 23 * 60 + 59), today: today, nowMinute: 0);
    });

    test('montant nul, date future et date antérieure au projet refusés', () {
      final l = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: const []);
      final today = d('2027-02-01');
      expect(
        () => l.validateNew(dep(0, '2027-01-10'), today: today),
        throwsA(isA<LedgerError>().having((e) => e.code, 'c', LedgerErrorCode.nonPositiveAmount)),
      );
      expect(
        () => l.validateNew(dep(-5, '2027-01-10'), today: today),
        throwsA(isA<LedgerError>().having((e) => e.code, 'c', LedgerErrorCode.nonPositiveAmount)),
      );
      expect(
        () => l.validateNew(dep(10, '2027-02-02'), today: today),
        throwsA(isA<LedgerError>().having((e) => e.code, 'c', LedgerErrorCode.futureDate)),
      );
      expect(
        () => l.validateNew(dep(10, '2026-12-31'), today: today),
        throwsA(
          isA<LedgerError>()
              .having((e) => e.code, 'c', LedgerErrorCode.beforeProjectStart)
              .having((e) => e.message, 'm', contains('Le projet commence le')),
        ),
      );
    });

    test('T14 — annulation : historique conservé, net recalculé, pas de double annulation', () {
      final a = dep(50000, '2027-01-05', id: 'a');
      final l = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: [a, dep(5000, '2027-01-06')]);
      final rev = l.buildReversal('a', newId: 'r1', createdAt: DateTime.utc(2027, 1, 20));
      l.validateNew(rev, today: d('2027-01-20'));
      final l2 = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: [...l.entries, rev]);
      expect(l2.net, 5000);
      expect(l2.entries.length, 3); // l'opération d'origine reste visible
      expect(l2.isReversed('a'), isTrue);
      expect(l2.totalDeposits, 5000);
      final rev2 = l2.buildReversal('a', newId: 'r2', createdAt: DateTime.utc(2027, 1, 21));
      expect(
        () => l2.validateNew(rev2, today: d('2027-01-21')),
        throwsA(isA<LedgerError>().having((e) => e.code, 'c', LedgerErrorCode.alreadyReversed)),
      );
      final revRev = l2.buildReversal('r1', newId: 'r3', createdAt: DateTime.utc(2027, 1, 21));
      expect(
        () => l2.validateNew(revRev, today: d('2027-01-21')),
        throwsA(isA<LedgerError>().having((e) => e.code, 'c', LedgerErrorCode.reversalOfReversal)),
      );
    });

    test('annuler un versement dont dépend un retrait ultérieur : refusé', () {
      final a = dep(10000, '2027-01-05', id: 'a');
      final l = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: [a, wd(8000, '2027-01-10')]);
      final rev = l.buildReversal('a', newId: 'r', createdAt: DateTime.utc(2027, 1, 20));
      expect(() => l.validateNew(rev, today: d('2027-01-20')), throwsA(isA<LedgerError>()));
    });

    test('annuler un retrait restaure le solde', () {
      final w = wd(4000, '2027-01-10', id: 'w');
      final l = Ledger(initial: 10000, initialDate: d('2027-01-01'), entries: [w]);
      final rev = l.buildReversal('w', newId: 'r', createdAt: DateTime.utc(2027, 1, 20));
      final l2 = Ledger(initial: 10000, initialDate: d('2027-01-01'), entries: [w, rev]);
      expect(l.net, 6000);
      expect(l2.net, 10000);
    });
  });

  group('Indicateurs', () {
    test('T18 — accueil 14,7 M / 37 M = 39,73 % (~40 %), pas 44 %', () {
      final totals = computeGlobal(const [
        ProjectAmounts(currency: 'XOF', net: 6000000, target: 20000000),
        ProjectAmounts(currency: 'XOF', net: 4000000, target: 10000000),
        ProjectAmounts(currency: 'XOF', net: 3500000, target: 5000000),
        ProjectAmounts(currency: 'XOF', net: 1200000, target: 2000000),
      ]);
      expect(totals.single.sumNet, 14700000);
      expect(totals.single.sumTarget, 37000000);
      expect(totals.single.percentBp, 3973);
      expect(MoneyFormat.percentBp(totals.single.percentBp), '39,73 %');
      expect(MoneyFormat.percentBp(totals.single.percentBp, decimals: 0), '40 %');
    });

    test('T16 — plusieurs devises : totaux distincts, jamais mélangés', () {
      final totals = computeGlobal(const [
        ProjectAmounts(currency: 'EUR', net: 10000, target: 50000),
        ProjectAmounts(currency: 'XOF', net: 300000, target: 1000000),
        ProjectAmounts(currency: 'XOF', net: 200000, target: 1000000),
      ]);
      expect(totals.map((t) => t.currency).toList(), ['XOF', 'EUR']);
      expect(totals[0].sumNet, 500000);
      expect(totals[1].sumNet, 10000);
      expect(totals[1].percentBp, 2000);
    });

    test('progression plafonnée, excédent séparé, jamais 100 % avant la cible', () {
      expect(progressBasisPoints(999999, 1000000), 9999);
      expect(progressBasisPoints(1200000, 1000000), 10000);
      expect(progressBasisPoints(1200000, 1000000, cap: false), 12000);
      final m = computeMetrics(
        ledger: Ledger(initial: 1200, initialDate: d('2027-01-01'), entries: const []),
        target: 1000,
        plan: const [],
        baseline: 1200,
        asOf: d('2027-01-02'),
      );
      expect(m.excess, 200);
      expect(m.remaining, 0);
      expect(m.status, PlanStatus.reached);
    });

    test('affectation FIFO, reliquat et retard par montant cumulé', () {
      final sim = simulateAmount(
        SimulationInput(
          mode: SimulationMode.amount,
          frequency: Frequency.monthly,
          startDate: d('2027-01-01'),
          firstDue: d('2027-02-01'),
          target: 600000,
          targetDate: d('2028-01-01'),
        ),
      );
      final plan = planFrom(sim);
      // Un seul versement de 75 000 couvre l'échéance 1 et la moitié de la 2.
      final l = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: [dep(75000, '2027-02-01')]);
      final m = computeMetrics(ledger: l, target: 600000, plan: plan, baseline: 0, asOf: d('2027-03-15'));
      expect(m.installments[0].state, InstallmentState.covered);
      expect(m.installments[1].state, InstallmentState.partial);
      expect(m.installments[1].remainder, 25000);
      expect(m.installments[1].overdue, isTrue);
      expect(m.nextDue!.installment.sequence, 2);
      expect(m.plannedToDate, 100000);
      expect(m.status, PlanStatus.behind);
      expect(m.overdueAmount, 25000);
      // Aucun clic requis : un versement couvrant deux échéances met à jour.
      final l2 = Ledger(initial: 0, initialDate: d('2027-01-01'), entries: [dep(100000, '2027-03-10')]);
      final m2 = computeMetrics(ledger: l2, target: 600000, plan: plan, baseline: 0, asOf: d('2027-03-15'));
      expect(m2.status, PlanStatus.onTrack);
      expect(m2.overdue, isEmpty);
    });
  });

  group('Réajustement (T11)', () {
    final current = PlanSpec(
      mode: SimulationMode.amount,
      frequency: Frequency.monthly,
      startDate: d('2027-01-01'),
      firstDue: d('2027-02-01'),
      anchorDay: 1,
      amount: 50000,
      targetDate: d('2028-01-01'),
    );

    test('T11 — 150 000 / 600 000 après 4 mois, 8 restants : 56 250 / mois', () {
      final p = replan(
        target: 600000,
        net: 150000,
        current: current,
        currentEnd: d('2028-01-01'),
        policy: ReplanPolicy.keepDate,
        asOf: d('2027-05-01'),
      );
      expect(p.result.eligiblePeriods, 8);
      expect(p.newAmount, 56250);
      expect(p.result.installments.first.dueDate, d('2027-06-01'));
      expect(p.newEnd, d('2028-01-01'));
      expect(p.amountDifference, 6250);
      expect(p.result.totalContributions, 450000);
    });

    test('T11 — ou 9 mois à 50 000 (fin reportée d’un mois)', () {
      final p = replan(
        target: 600000,
        net: 150000,
        current: current,
        currentEnd: d('2028-01-01'),
        policy: ReplanPolicy.keepAmount,
        asOf: d('2027-05-01'),
      );
      expect(p.result.periods, 9);
      expect(p.newAmount, 50000);
      expect(p.newEnd, d('2028-02-01'));
      expect(p.daysDifference, 31);
    });

    test('personnalisé : nouvelle fréquence et nouveau montant', () {
      final p = replan(
        target: 600000,
        net: 150000,
        current: current,
        currentEnd: d('2028-01-01'),
        policy: ReplanPolicy.custom,
        asOf: d('2027-05-01'),
        customFrequency: Frequency.weekly,
        customAmount: 30000,
      );
      expect(p.result.periods, 15);
      expect(p.result.installments.first.dueDate, d('2027-05-08'));
      expect(p.result.installments.last.amount, 30000);
    });

    test('reste nul : aucun plan, objectif atteint', () {
      final p = replan(
        target: 600000,
        net: 650000,
        current: current,
        currentEnd: d('2028-01-01'),
        policy: ReplanPolicy.keepDate,
        asOf: d('2027-05-01'),
      );
      expect(p.reached, isTrue);
      expect(p.result.installments, isEmpty);
    });

    test('date cible dépassée : fenêtre trop courte signalée', () {
      expect(
        () => replan(
          target: 600000,
          net: 100000,
          current: current,
          currentEnd: d('2028-01-01'),
          policy: ReplanPolicy.keepDate,
          asOf: d('2028-01-02'),
        ),
        throwsA(isA<WindowTooShortError>()),
      );
    });
  });

  group('Paliers (T15)', () {
    test('seul le plus haut palier franchi est célébré, une seule fois', () {
      var awarded = <int>{};
      var dec = evaluateMilestones(net: 800, target: 1000, alreadyAwarded: awarded);
      expect(dec.newlyCrossed, [25, 50, 75]);
      expect(dec.celebrate, 75);
      awarded = {...awarded, ...dec.newlyCrossed};
      dec = evaluateMilestones(net: 1000, target: 1000, alreadyAwarded: awarded);
      expect(dec.celebrate, 100);
      awarded = {...awarded, ...dec.newlyCrossed};
      // Retrait puis retour au seuil : aucune nouvelle célébration.
      dec = evaluateMilestones(net: 900, target: 1000, alreadyAwarded: awarded);
      expect(dec.celebrate, isNull);
      dec = evaluateMilestones(net: 1000, target: 1000, alreadyAwarded: awarded);
      expect(dec.celebrate, isNull);
    });

    test('seuil exact sans arrondi favorable', () {
      expect(evaluateMilestones(net: 2499, target: 10000, alreadyAwarded: {}).celebrate, isNull);
      expect(evaluateMilestones(net: 2500, target: 10000, alreadyAwarded: {}).celebrate, 25);
    });
  });

  group('Formatage', () {
    test('montants FCFA groupés, insécables, sans troncature', () {
      expect(MoneyFormat.format(1250000, Currency.xof), '1 250 000 FCFA');
      expect(MoneyFormat.format(999999999999, Currency.xof), '999 999 999 999 FCFA');
      expect(MoneyFormat.format(1250, Currency.eur), '12,50 €');
      expect(MoneyFormat.format(-5000, Currency.xof), '−5 000 FCFA');
      expect(MoneyFormat.format(5000, Currency.xof, signed: true), '+5 000 FCFA');
    });

    test('saisie', () {
      expect(MoneyFormat.parse('1 250 000', Currency.xof), 1250000);
      expect(MoneyFormat.parse('1.250.000 FCFA', Currency.xof), 1250000);
      expect(MoneyFormat.parse('12,5', Currency.eur), 1250);
      expect(MoneyFormat.parse('12,555', Currency.eur), isNull);
      expect(MoneyFormat.parse('abc', Currency.xof), isNull);
      expect(MoneyFormat.parse('', Currency.xof), isNull);
      expect(MoneyFormat.parse('-5', Currency.xof), isNull);
    });

    test('dates françaises', () {
      expect(DateFormatFr.dmy(d('2027-06-30')), '30/06/2027');
      expect(DateFormatFr.dmy(d('2027-01-05')), '05/01/2027');
      expect(DateFormatFr.monthNumeric(d('2027-06-30')), '06/2027');
      expect(DateFormatFr.time(0), '00:00');
      expect(DateFormatFr.time(14 * 60 + 5), '14:05');
      expect(DateFormatFr.dateTime(d('2027-06-30'), 14 * 60 + 5), '30/06/2027 à 14:05');
      expect(DateFormatFr.parseTime('23:59'), 1439);
      expect(DateFormatFr.parseTime('24:00'), isNull);
      expect(DateFormatFr.parseTime('7:5'), isNull);
      expect(DateFormatFr.monthYearCap(d('2028-05-15')), 'Mai 2028');
      expect(DateFormatFr.months2(40), '40 mois (3 ans et 4 mois)');
      expect(DateFormatFr.months2(12), '12 mois (1 an)');
    });
  });
}
