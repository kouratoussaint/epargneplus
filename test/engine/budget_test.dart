import 'dart:math';

import 'package:epargne_plus/core/engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

BudgetNeed need(String id, {int rank = 1, int due = 0, int remaining = 1000000, CivilDate? next}) => BudgetNeed(
  projectId: id,
  name: id,
  priorityRank: rank,
  dueThisMonth: due,
  remainingToTarget: remaining,
  nextDue: next,
);

void main() {
  group('Budget — répartition assistée', () {
    test('couvre d’abord les versements prévus, par priorité puis échéance la plus proche', () {
      final needs = [
        need('faible', rank: 0, due: 30000),
        need('haute', rank: 2, due: 40000),
        need('normale-tard', rank: 1, due: 20000, next: CivilDate(2027, 3, 28)),
        need('normale-tot', rank: 1, due: 20000, next: CivilDate(2027, 3, 10)),
      ];
      final s = BudgetPlanner.assist(70000, needs, spreadSurplus: false);
      expect(s.allocations, {'haute': 40000, 'normale-tot': 20000, 'normale-tard': 10000});
      expect(s.unallocated, 0);
    });

    test('surplus réparti selon les poids de priorité, par multiples de 100, sans dépasser les objectifs', () {
      final needs = [need('a', rank: 2, due: 10000), need('b', rank: 0, due: 0, remaining: 5000)];
      final s = BudgetPlanner.assist(50000, needs);
      // Prévu : a 10 000 ; surplus 40 000 : a 3/4 = 30 000, b 1/4 = 10 000 plafonné à 5 000 ; puis a reçoit le reste.
      expect(s.allocations['b'], 5000);
      expect(s.allocations['a'], 45000);
      expect(s.unallocated, 0);
      expect(s.allocations.values.every((v) => v % 100 == 0), isTrue);
    });

    test('budget insuffisant : rien au-delà du disponible ; budget nul : aucune allocation', () {
      final s = BudgetPlanner.assist(15000, [need('a', rank: 2, due: 10000), need('b', due: 10000)]);
      expect(s.allocations, {'a': 10000, 'b': 5000});
      expect(BudgetPlanner.assist(0, [need('a', due: 10000)]).allocations, isEmpty);
    });

    test('tous les objectifs atteints : le budget reste non réparti', () {
      final s = BudgetPlanner.assist(20000, [need('a', remaining: 0), need('b', remaining: 0)]);
      expect(s.allocated, 0);
      expect(s.unallocated, 20000);
    });

    test('propriétés sur 2 000 cas aléatoires : total <= budget, plafonds respectés, déterminisme', () {
      final r = Random(7);
      for (var k = 0; k < 2000; k++) {
        final needs = [
          for (var i = 0; i < 1 + r.nextInt(6); i++)
            need(
              'p$i',
              rank: r.nextInt(3),
              due: r.nextInt(5) * 5000,
              remaining: r.nextInt(8) * 7300,
              next: r.nextBool() ? CivilDate(2027, 3, 1 + r.nextInt(28)) : null,
            ),
        ];
        final budget = r.nextInt(30) * 3700;
        final s = BudgetPlanner.assist(budget, needs);
        expect(s.allocated, lessThanOrEqualTo(budget));
        for (final n in needs) {
          expect(s.allocations[n.projectId] ?? 0, lessThanOrEqualTo(n.remainingToTarget));
        }
        BudgetPlanner.validate(budget, s.allocations, needs);
        expect(BudgetPlanner.assist(budget, needs).allocations, s.allocations);
        // Le reliquat n'excède un pas que si aucun projet ne peut plus recevoir.
        final room = needs.fold<int>(0, (t, n) => t + n.remainingToTarget) - s.allocated;
        if (room > 0) expect(s.unallocated < 100 || room == 0, isTrue);
      }
    });
  });

  group('Budget — contrôles de saisie', () {
    final needs = [need('a', remaining: 10000), need('b')];
    test('dépassement du budget, de l’objectif, montant négatif ou projet inconnu refusés', () {
      void bad(int available, Map<String, int> a, BudgetErrorCode code) => expect(
        () => BudgetPlanner.validate(available, a, needs),
        throwsA(isA<BudgetError>().having((e) => e.code, 'code', code)),
      );
      bad(10000, {'a': 6000, 'b': 5000}, BudgetErrorCode.overBudget);
      bad(50000, {'a': 10001}, BudgetErrorCode.overTarget);
      bad(50000, {'b': -1}, BudgetErrorCode.negativeAllocation);
      bad(50000, {'z': 1}, BudgetErrorCode.unknownProject);
      bad(-1, {}, BudgetErrorCode.negativeBudget);
      BudgetPlanner.validate(11000, {'a': 6000, 'b': 5000}, needs);
    });

    test('disponible = revenus − dépenses essentielles, jamais négatif', () {
      expect(BudgetPlanner.availableFrom(income: 150000, essentials: 110000), 40000);
      expect(BudgetPlanner.availableFrom(income: 50000, essentials: 80000), 0);
    });
  });
}
