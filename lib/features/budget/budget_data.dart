import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../core/engine/engine.dart';
import '../../database/app_database.dart';
import '../projects/domain/project.dart';

/// Mois « AAAA-MM ».
String monthKey(CivilDate d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

CivilDate monthStart(String key) => CivilDate(int.parse(key.substring(0, 4)), int.parse(key.substring(5, 7)), 1);

CivilDate monthEnd(String key) {
  final s = monthStart(key);
  return CivilDate(s.year, s.month, CivilDate.daysInMonth(s.year, s.month));
}

String shiftMonth(String key, int months) => monthKey(monthStart(key).addMonthsAnchored(months));

/// Budget d'un mois, tel que déclaré par l'utilisateur.
class MonthBudget {
  const MonthBudget({
    required this.month,
    required this.currency,
    required this.available,
    required this.allocations,
    this.income,
    this.essentials,
    this.updatedAt,
  });

  final String month;
  final Currency currency;
  final int available;
  final int? income;
  final int? essentials;

  /// Projet → part prévue (> 0).
  final Map<String, int> allocations;
  final DateTime? updatedAt;

  int get allocated => allocations.values.fold(0, (a, b) => a + b);
  int get unallocated => available - allocated;
}

/// Besoins du mois pour chaque projet actif qui n'a pas atteint son objectif.
List<BudgetNeed> budgetNeeds(List<ProjectSnapshot> projects, String month) {
  final end = monthEnd(month);
  final out = <BudgetNeed>[];
  for (final s in projects) {
    if (s.project.status != ProjectStatus.active || s.metrics.remaining <= 0) continue;
    var due = 0;
    CivilDate? next;
    for (final i in s.metrics.installments) {
      if (i.state == InstallmentState.covered) continue;
      next ??= i.installment.dueDate;
      if (i.installment.dueDate <= end) due += i.remainder;
    }
    out.add(
      BudgetNeed(
        projectId: s.id,
        name: s.project.name,
        priorityRank: s.project.priority.rank,
        dueThisMonth: due,
        remainingToTarget: s.metrics.remaining,
        nextDue: next,
      ),
    );
  }
  return BudgetPlanner.ordered(out);
}

/// Épargne réellement déclarée pendant le mois (versements − retraits, annulations comprises).
int declaredInMonth(ProjectSnapshot s, String month) {
  final end = monthEnd(month);
  final before = monthStart(month).addDays(-1);
  return s.ledger.netAsOf(end) - s.ledger.netAsOf(before);
}

class BudgetRepository {
  BudgetRepository(this._db, this._clock);
  final AppDatabase _db;
  final Clock _clock;

  MonthBudget _map(BudgetRow b, List<BudgetAllocationRow> a) => MonthBudget(
    month: b.month,
    currency: Currency.byCode(b.currency),
    available: b.availableMinor,
    income: b.incomeMinor,
    essentials: b.essentialsMinor,
    allocations: {for (final r in a) r.projectId: r.amountMinor},
    updatedAt: DateTime.fromMillisecondsSinceEpoch(b.updatedAt, isUtc: true),
  );

  Future<MonthBudget?> load(String month) async {
    final b = await (_db.select(_db.budgets)..where((t) => t.month.equals(month))).getSingleOrNull();
    if (b == null) return null;
    final a = await (_db.select(_db.budgetAllocations)..where((t) => t.month.equals(month))).get();
    return _map(b, a);
  }

  /// Toute modification des parts met aussi à jour la ligne du budget : ce flux suffit.
  Stream<MonthBudget?> watch(String month) =>
      (_db.select(_db.budgets)..where((t) => t.month.equals(month))).watchSingleOrNull().asyncMap((_) => load(month));

  /// Enregistre le budget et remplace sa répartition (transaction). Contrôles : montants, total, projets.
  Future<void> save(MonthBudget b) async {
    if (b.available < 0) throw const BudgetError(BudgetErrorCode.negativeBudget, 'Le budget ne peut pas être négatif.');
    for (final e in b.allocations.entries) {
      if (e.value < 0) {
        throw BudgetError(BudgetErrorCode.negativeAllocation, 'Un montant ne peut pas être négatif.', projectId: e.key);
      }
    }
    if (b.allocated > b.available) {
      throw const BudgetError(BudgetErrorCode.overBudget, 'La répartition dépasse le budget disponible.');
    }
    await _db.transaction(() async {
      await _db
          .into(_db.budgets)
          .insertOnConflictUpdate(
            BudgetsCompanion.insert(
              month: b.month,
              currency: b.currency.code,
              availableMinor: b.available,
              incomeMinor: Value(b.income),
              essentialsMinor: Value(b.essentials),
              updatedAt: _clock.now().toUtc().millisecondsSinceEpoch,
            ),
          );
      await (_db.delete(_db.budgetAllocations)..where((t) => t.month.equals(b.month))).go();
      for (final e in b.allocations.entries) {
        if (e.value == 0) continue;
        await _db
            .into(_db.budgetAllocations)
            .insert(BudgetAllocationsCompanion.insert(month: b.month, projectId: e.key, amountMinor: e.value));
      }
    });
  }

  Future<void> delete(String month) async {
    await _db.transaction(() async {
      await (_db.delete(_db.budgetAllocations)..where((t) => t.month.equals(month))).go();
      await (_db.delete(_db.budgets)..where((t) => t.month.equals(month))).go();
    });
  }
}

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => BudgetRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final budgetProvider = StreamProvider.family<MonthBudget?, String>(
  (ref, month) => ref.watch(budgetRepositoryProvider).watch(month),
);
