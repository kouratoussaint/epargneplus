// Les contraintes CHECK de Drift référencent la colonne dans sa propre définition (motif documenté).
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

/// Montants en unités monétaires minimales (INTEGER 64 bits), dates civiles ISO,
/// horodatages UTC en millisecondes. Clés étrangères RESTRICT : la suppression
/// en cascade est faite explicitement, uniquement après confirmation.
@DataClassName('ProjectRow')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get category => text()();
  TextColumn get illustration => text()();
  TextColumn get note => text().withLength(max: 500).nullable()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();
  IntColumn get targetMinor => integer().check(targetMinor.isBiggerThanValue(0))();
  IntColumn get initialMinor => integer().check(initialMinor.isBiggerOrEqualValue(0))();
  TextColumn get initialDate => text()();
  TextColumn get priority => text()();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get pausedAt => integer().nullable()();
  IntColumn get archivedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlanVersionRow')
@TableIndex(name: 'idx_plan_project', columns: {#projectId, #version}, unique: true)
class PlanVersions extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.restrict)();
  IntColumn get version => integer()();
  TextColumn get mode => text()();
  TextColumn get strategy => text()();
  TextColumn get frequency => text()();
  IntColumn get anchorDay => integer()();
  TextColumn get startDate => text()();
  TextColumn get firstDueDate => text().nullable()();
  TextColumn get targetDate => text().nullable()();
  IntColumn get amountMinor => integer().check(amountMinor.isBiggerOrEqualValue(0))();
  IntColumn get baselineMinor => integer().check(baselineMinor.isBiggerOrEqualValue(0))();
  TextColumn get effectiveAt => text()();
  IntColumn get createdAt => integer()();
  TextColumn get reason => text()();

  /// Rythme des versements (JSON, schéma v4) ; absent = régulier.
  TextColumn get rhythm => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InstallmentRow')
@TableIndex(name: 'idx_installments_plan_date', columns: {#planId, #dueDate})
class Installments extends Table {
  TextColumn get id => text()();
  TextColumn get planId => text().references(PlanVersions, #id, onDelete: KeyAction.restrict)();
  TextColumn get dueDate => text()();
  IntColumn get plannedMinor => integer().check(plannedMinor.isBiggerThanValue(0))();
  IntColumn get sequence => integer()();
  IntColumn get cancelledAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LedgerRow')
@TableIndex(name: 'idx_ledger_project_date', columns: {#projectId, #effectiveDate})
class LedgerEntries extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.restrict)();
  TextColumn get type => text()();
  IntColumn get amountMinor => integer().check(amountMinor.isBiggerThanValue(0))();
  TextColumn get effectiveDate => text()();

  /// Heure locale de l'opération « HH:MM » (schéma v2).
  TextColumn get effectiveTime => text().withLength(min: 5, max: 5).withDefault(const Constant('00:00'))();
  IntColumn get createdAt => integer()();
  TextColumn get note => text().withLength(max: 500).nullable()();
  TextColumn get reversesId =>
      text().nullable().unique().references(LedgerEntries, #id, onDelete: KeyAction.restrict)();
  TextColumn get idempotencyKey => text().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ReminderRuleRow')
class ReminderRules extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().unique().references(Projects, #id, onDelete: KeyAction.restrict)();
  BoolColumn get enabled => boolean()();
  TextColumn get localTime => text()();
  TextColumn get timezone => text()();
  IntColumn get leadDays => integer().withDefault(const Constant(0))();
  IntColumn get notificationId => integer().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MilestoneRow')
class MilestoneEvents extends Table {
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.restrict)();
  IntColumn get threshold => integer()();
  IntColumn get awardedAt => integer()();

  /// 0 = palier marqué sans célébration (ex. déjà franchi à la création).
  BoolColumn get celebrated => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {projectId, threshold};
}

/// Rappels locaux affichés dans l'écran Notifications (lus / non lus).
@DataClassName('InboxRow')
class InboxItems extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.restrict)();
  TextColumn get kind => text()();
  TextColumn get dueDate => text()();
  IntColumn get createdAt => integer()();
  IntColumn get readAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Budget mensuel déclaré (lot P1, schéma v3) : une ligne par mois « AAAA-MM ».
@DataClassName('BudgetRow')
class Budgets extends Table {
  TextColumn get month => text().withLength(min: 7, max: 7)();
  TextColumn get currency => text().withLength(min: 3, max: 3)();

  /// Disponible pour épargner après les dépenses essentielles (déclaré ou calculé).
  IntColumn get availableMinor => integer().check(availableMinor.isBiggerOrEqualValue(0))();

  /// Facultatifs : revenus et dépenses essentielles saisis pour calculer le disponible.
  IntColumn get incomeMinor => integer().nullable()();
  IntColumn get essentialsMinor => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {month};
}

/// Part du budget mensuel prévue pour un projet (intention, jamais un versement).
@DataClassName('BudgetAllocationRow')
class BudgetAllocations extends Table {
  TextColumn get month => text().references(Budgets, #month, onDelete: KeyAction.cascade)();
  TextColumn get projectId => text().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get amountMinor => integer().check(amountMinor.isBiggerThanValue(0))();

  @override
  Set<Column> get primaryKey => {month, projectId};
}
