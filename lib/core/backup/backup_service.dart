import 'dart:io';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../clock.dart';
import '../engine/engine.dart';
import 'backup_codec.dart';

class BackupPreview {
  const BackupPreview({
    required this.projects,
    required this.operations,
    required this.planVersions,
    required this.createdAt,
  });
  final int projects;
  final int operations;
  final int planVersions;
  final String? createdAt;
}

/// Export / restauration de la base. La restauration remplace intégralement les
/// données (pas de fusion dans le MVP) dans une transaction unique : en cas
/// d'échec, la base actuelle reste intacte.
class BackupService {
  BackupService(this.db, this.clock);
  final AppDatabase db;
  final Clock clock;

  Future<Map<String, dynamic>> exportPayload() async {
    List<Map<String, dynamic>> rows<T extends DataClass>(List<T> l) => [for (final r in l) r.toJson()];
    return {
      'payloadVersion': BackupFormat.payloadVersion,
      'schemaVersion': AppDatabase.currentSchemaVersion,
      'exportedAt': clock.now().toUtc().toIso8601String(),
      'tables': {
        'projects': rows(await db.select(db.projects).get()),
        'plan_versions': rows(await db.select(db.planVersions).get()),
        'installments': rows(await db.select(db.installments).get()),
        'ledger_entries': rows(await db.select(db.ledgerEntries).get()),
        'reminder_rules': rows(await db.select(db.reminderRules).get()),
        'milestone_events': rows(await db.select(db.milestoneEvents).get()),
        'budgets': rows(await db.select(db.budgets).get()),
        'budget_allocations': rows(await db.select(db.budgetAllocations).get()),
      },
    };
  }

  /// Met une charge utile d'un schéma antérieur au format courant (sans perte).
  static Map<String, dynamic> upgradePayload(Map<String, dynamic> payload) {
    var schema = payload['schemaVersion'];
    if (schema is! int || payload['tables'] is! Map) return payload;
    final tables = Map<String, dynamic>.from(payload['tables'] as Map);
    if (schema < 2) {
      // v2 : heure des opérations inconnue avant cette version.
      tables['ledger_entries'] = [
        for (final r in (tables['ledger_entries'] as List))
          {...(r as Map<String, dynamic>), 'effectiveTime': r['effectiveTime'] ?? '00:00'},
      ];
      schema = 2;
    }
    if (schema < 3) {
      // v3 : pas de budget avant cette version.
      tables['budgets'] = tables['budgets'] ?? <dynamic>[];
      tables['budget_allocations'] = tables['budget_allocations'] ?? <dynamic>[];
      schema = 3;
    }
    if (schema < 4) {
      // v4 : rythme facultatif (absent = régulier).
      schema = 4;
    }
    return {...payload, 'schemaVersion': schema, 'tables': tables};
  }

  /// Valide schéma, clés étrangères et cohérence du registre ; retourne un aperçu.
  BackupPreview validate(Map<String, dynamic> payload, {String? createdAt}) {
    payload = upgradePayload(payload);
    try {
      final schema = payload['schemaVersion'];
      if (schema is! int || schema > AppDatabase.currentSchemaVersion || schema < 1) {
        throw BackupVersionError('Schéma de données inconnu ($schema).');
      }
      final t = payload['tables'] as Map<String, dynamic>;
      final projects = [for (final m in t['projects'] as List) ProjectRow.fromJson(m as Map<String, dynamic>)];
      final versions = [for (final m in t['plan_versions'] as List) PlanVersionRow.fromJson(m as Map<String, dynamic>)];
      final inst = [for (final m in t['installments'] as List) InstallmentRow.fromJson(m as Map<String, dynamic>)];
      final ledger = [for (final m in t['ledger_entries'] as List) LedgerRow.fromJson(m as Map<String, dynamic>)];
      final rules = [for (final m in t['reminder_rules'] as List) ReminderRuleRow.fromJson(m as Map<String, dynamic>)];
      final ms = [for (final m in t['milestone_events'] as List) MilestoneRow.fromJson(m as Map<String, dynamic>)];
      final budgets = [for (final m in t['budgets'] as List) BudgetRow.fromJson(m as Map<String, dynamic>)];
      final allocs = [
        for (final m in t['budget_allocations'] as List) BudgetAllocationRow.fromJson(m as Map<String, dynamic>),
      ];

      void unique(Iterable<String> ids, String what) {
        final s = <String>{};
        for (final id in ids) {
          if (!s.add(id)) throw BackupIntegrityError('Identifiant en double dans $what.');
        }
      }

      unique(projects.map((p) => p.id), 'projets');
      unique(versions.map((v) => v.id), 'plans');
      unique(inst.map((i) => i.id), 'échéances');
      unique(ledger.map((l) => l.id), 'opérations');
      unique(ledger.map((l) => l.idempotencyKey), 'clés d’opérations');
      final pids = {for (final p in projects) p.id};
      final vids = {for (final v in versions) v.id};
      for (final p in projects) {
        Currency.byCode(p.currency);
        CivilDate.parse(p.initialDate);
        if (p.targetMinor <= 0 || p.initialMinor < 0 || p.name.trim().isEmpty || p.name.length > 80) {
          throw const BackupIntegrityError('Projet invalide.');
        }
      }
      for (final v in versions) {
        if (!pids.contains(v.projectId)) throw const BackupIntegrityError('Plan sans projet.');
        Frequency.byId(v.frequency);
        CivilDate.parse(v.startDate);
        PlanRhythm.fromJson(v.rhythm);
      }
      for (final i in inst) {
        if (!vids.contains(i.planId) || i.plannedMinor <= 0) throw const BackupIntegrityError('Échéance invalide.');
        CivilDate.parse(i.dueDate);
      }
      for (final r in rules) {
        if (!pids.contains(r.projectId)) throw const BackupIntegrityError('Rappel sans projet.');
      }
      for (final m in ms) {
        if (!pids.contains(m.projectId)) throw const BackupIntegrityError('Palier sans projet.');
      }
      unique(budgets.map((b) => b.month), 'budgets');
      final budgetByMonth = {for (final b in budgets) b.month: b};
      final allocatedByMonth = <String, int>{};
      for (final b in budgets) {
        if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(b.month) || b.availableMinor < 0) {
          throw const BackupIntegrityError('Budget invalide.');
        }
        Currency.byCode(b.currency);
      }
      unique(allocs.map((a) => '${a.month}/${a.projectId}'), 'répartitions');
      for (final a in allocs) {
        if (!budgetByMonth.containsKey(a.month) || !pids.contains(a.projectId) || a.amountMinor <= 0) {
          throw const BackupIntegrityError('Répartition de budget invalide.');
        }
        allocatedByMonth[a.month] = (allocatedByMonth[a.month] ?? 0) + a.amountMinor;
      }
      for (final e in allocatedByMonth.entries) {
        if (e.value > budgetByMonth[e.key]!.availableMinor) {
          throw const BackupIntegrityError('Répartition supérieure au budget.');
        }
      }
      final byProject = <String, List<LedgerRow>>{};
      for (final l in ledger) {
        if (!pids.contains(l.projectId)) throw const BackupIntegrityError('Opération sans projet.');
        (byProject[l.projectId] ??= []).add(l);
      }
      for (final p in projects) {
        final rows = byProject[p.id] ?? const [];
        final ids = {for (final r in rows) r.id};
        final reversed = <String>{};
        final entries = <LedgerEntry>[];
        for (final r in rows) {
          final type = LedgerType.byId(r.type);
          if (r.amountMinor <= 0) throw const BackupIntegrityError('Montant d’opération invalide.');
          if (type == LedgerType.reversal) {
            if (r.reversesId == null || !ids.contains(r.reversesId) || !reversed.add(r.reversesId!)) {
              throw const BackupIntegrityError('Annulation incohérente.');
            }
          }
          final minute = DateFormatFr.parseTime(r.effectiveTime);
          if (minute == null) throw const BackupIntegrityError('Heure d’opération invalide.');
          entries.add(
            LedgerEntry(
              id: r.id,
              type: type,
              amount: r.amountMinor,
              effectiveDate: CivilDate.parse(r.effectiveDate),
              effectiveMinute: minute,
              createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt, isUtc: true),
              reversesId: r.reversesId,
            ),
          );
        }
        final l = Ledger(initial: p.initialMinor, initialDate: CivilDate.parse(p.initialDate), entries: entries);
        for (final pt in l.timeline()) {
          if (pt.balance < 0) throw const BackupIntegrityError('Solde négatif dans l’historique importé.');
        }
      }
      return BackupPreview(
        projects: projects.length,
        operations: ledger.length,
        planVersions: versions.length,
        createdAt: createdAt,
      );
    } on BackupError {
      rethrow;
    } on Object {
      throw const BackupIntegrityError('Contenu de sauvegarde invalide.');
    }
  }

  /// Copie de sécurité de la base actuelle avant import (VACUUM INTO).
  Future<File?> snapshotCurrent(Directory dir) async {
    final f = File('${dir.path}/avant-restauration-${clock.now().millisecondsSinceEpoch}.sqlite');
    try {
      await db.customStatement('VACUUM INTO ?', [f.path]);
      return f;
    } on Object {
      return null;
    }
  }

  /// Remplacement transactionnel ; tout ou rien.
  Future<void> restore(Map<String, dynamic> payload) async {
    payload = upgradePayload(payload);
    validate(payload);
    final t = payload['tables'] as Map<String, dynamic>;
    await db.transaction(() async {
      await db.delete(db.budgetAllocations).go();
      await db.delete(db.budgets).go();
      await db.delete(db.inboxItems).go();
      await db.delete(db.milestoneEvents).go();
      await db.delete(db.reminderRules).go();
      await db.customStatement('DELETE FROM ledger_entries WHERE reverses_id IS NOT NULL');
      await db.delete(db.ledgerEntries).go();
      await db.delete(db.installments).go();
      await db.delete(db.planVersions).go();
      await db.delete(db.projects).go();
      await db.batch((b) {
        b.insertAll(db.projects, [
          for (final m in t['projects'] as List) ProjectRow.fromJson(m as Map<String, dynamic>),
        ]);
        b.insertAll(db.planVersions, [
          for (final m in t['plan_versions'] as List) PlanVersionRow.fromJson(m as Map<String, dynamic>),
        ]);
        b.insertAll(db.installments, [
          for (final m in t['installments'] as List) InstallmentRow.fromJson(m as Map<String, dynamic>),
        ]);
      });
      // Opérations d'origine avant leurs annulations (clé étrangère reverses_id).
      final ledger = [for (final m in t['ledger_entries'] as List) LedgerRow.fromJson(m as Map<String, dynamic>)];
      await db.batch((b) {
        b.insertAll(db.ledgerEntries, ledger.where((l) => l.reversesId == null).toList());
        b.insertAll(db.ledgerEntries, ledger.where((l) => l.reversesId != null).toList());
        b.insertAll(db.reminderRules, [
          for (final m in t['reminder_rules'] as List) ReminderRuleRow.fromJson(m as Map<String, dynamic>),
        ]);
        b.insertAll(db.milestoneEvents, [
          for (final m in t['milestone_events'] as List) MilestoneRow.fromJson(m as Map<String, dynamic>),
        ]);
        b.insertAll(db.budgets, [for (final m in t['budgets'] as List) BudgetRow.fromJson(m as Map<String, dynamic>)]);
        b.insertAll(db.budgetAllocations, [
          for (final m in t['budget_allocations'] as List) BudgetAllocationRow.fromJson(m as Map<String, dynamic>),
        ]);
      });
      final problems = await db.integrityProblems();
      if (problems.isNotEmpty) throw BackupIntegrityError('Intégrité : ${problems.join(', ')}');
    });
  }
}
