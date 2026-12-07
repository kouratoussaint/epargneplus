import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Projects,
    PlanVersions,
    Installments,
    LedgerEntries,
    ReminderRules,
    MilestoneEvents,
    InboxItems,
    AppSettings,
    Budgets,
    BudgetAllocations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Version du schéma. Toute évolution ajoute une étape dans [migration]
  /// et un test de migration ; aucune donnée n'est jamais recréée à vide.
  static const currentSchemaVersion = 4;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from > to) {
        throw StateError('Base plus récente que l’application ($from > $to).');
      }
      // v2 : heure locale des opérations. Les opérations existantes reçoivent l'heure de saisie
      // lorsqu'elles ont été saisies le jour même de leur date, sinon 00:00.
      if (from < 2) {
        await m.addColumn(ledgerEntries, ledgerEntries.effectiveTime);
        await customStatement(
          "UPDATE ledger_entries SET effective_time = strftime('%H:%M', created_at / 1000, 'unixepoch', 'localtime') "
          "WHERE effective_date = date(created_at / 1000, 'unixepoch', 'localtime')",
        );
      }
      // v3 : budget mensuel et répartition entre projets (lot P1).
      if (from < 3) {
        await m.createTable(budgets);
        await m.createTable(budgetAllocations);
      }
      // v4 : rythme des versements (progressif, saisonnier, selon les revenus) ; existant = régulier.
      if (from < 4) {
        await m.addColumn(planVersions, planVersions.rhythm);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      final fk = await customSelect('PRAGMA foreign_keys').getSingle();
      if (fk.data.values.first != 1) {
        throw StateError('Contraintes de clés étrangères inactives.');
      }
    },
  );

  /// Contrôle d'intégrité utilisé après une restauration.
  Future<List<String>> integrityProblems() async {
    final problems = <String>[];
    final ic = await customSelect('PRAGMA integrity_check').get();
    final first = ic.isEmpty ? 'ok' : ic.first.data.values.first.toString();
    if (first != 'ok') problems.add('integrity_check: $first');
    final fk = await customSelect('PRAGMA foreign_key_check').get();
    if (fk.isNotEmpty) problems.add('foreign_key_check: ${fk.length} violation(s)');
    return problems;
  }
}
