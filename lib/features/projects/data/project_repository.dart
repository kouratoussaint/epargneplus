import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/clock.dart';
import '../../../core/engine/engine.dart';
import '../../../database/app_database.dart';
import '../domain/project.dart';

class ProjectDraft {
  const ProjectDraft({
    required this.id,
    required this.name,
    required this.category,
    required this.currency,
    required this.target,
    required this.initial,
    required this.initialDate,
    this.priority = ProjectPriority.normal,
    this.note,
    String? illustration,
  }) : illustration = illustration ?? '';

  /// Identifiant généré à l'ouverture du formulaire : un second appui
  /// sur « Enregistrer » ne crée jamais un second projet.
  final String id;
  final String name;
  final ProjectCategory category;
  final Currency currency;
  final int target;
  final int initial;
  final CivilDate initialDate;
  final ProjectPriority priority;
  final String? note;
  final String illustration;
}

class ReminderDraft {
  const ReminderDraft({required this.enabled, this.hour = 9, this.minute = 0, this.timezone = 'Africa/Ouagadougou'});
  final bool enabled;
  final int hour;
  final int minute;
  final String timezone;
}

class OperationOutcome {
  const OperationOutcome({
    required this.entryId,
    required this.duplicate,
    required this.celebrate,
    required this.reachedNow,
    required this.leftReached,
    required this.netAfter,
  });
  final String entryId;

  /// Vrai si la même clé d'idempotence avait déjà été enregistrée (double appui).
  final bool duplicate;
  final int? celebrate;
  final bool reachedNow;
  final bool leftReached;
  final int netAfter;
}

class ValidationException implements Exception {
  const ValidationException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Accès aux projets. Toutes les écritures sont atomiques ; les effets
/// (son, notification) sont déclenchés par l'appelant après le commit.
class ProjectRepository {
  ProjectRepository(this.db, this.clock, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final Clock clock;
  final Uuid _uuid;

  String newId() => _uuid.v4();
  int _nowMs() => clock.now().toUtc().millisecondsSinceEpoch;

  // ---------------------------------------------------------------- lecture

  Stream<List<ProjectSnapshot>> watchAll() {
    final controller = StreamController<List<ProjectSnapshot>>();
    StreamSubscription<Set<TableUpdate>>? sub;
    Future<void> emit() async {
      try {
        final s = await loadAll();
        if (!controller.isClosed) controller.add(s);
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      }
    }

    controller.onListen = () {
      emit();
      sub = db
          .tableUpdates(
            TableUpdateQuery.onAllTables([
              db.projects,
              db.planVersions,
              db.installments,
              db.ledgerEntries,
              db.reminderRules,
              db.milestoneEvents,
            ]),
          )
          .listen((_) => emit());
    };
    controller.onCancel = () async {
      await sub?.cancel();
    };
    return controller.stream;
  }

  Future<List<ProjectSnapshot>> loadAll() async {
    final projects = await db.select(db.projects).get();
    final versions = await (db.select(db.planVersions)..orderBy([(t) => OrderingTerm.asc(t.version)])).get();
    final inst =
        await (db.select(db.installments)
              ..where((t) => t.cancelledAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.sequence)]))
            .get();
    final ledger = await db.select(db.ledgerEntries).get();
    final rules = await db.select(db.reminderRules).get();
    final ms = await db.select(db.milestoneEvents).get();
    final today = clock.today();

    final instByPlan = <String, List<PlanInstallment>>{};
    for (final i in inst) {
      (instByPlan[i.planId] ??= []).add(
        PlanInstallment(id: i.id, sequence: i.sequence, dueDate: CivilDate.parse(i.dueDate), planned: i.plannedMinor),
      );
    }
    final versionsByProject = <String, List<PlanVersion>>{};
    for (final v in versions) {
      (versionsByProject[v.projectId] ??= []).add(_mapVersion(v, instByPlan[v.id] ?? const []));
    }
    final ledgerByProject = <String, List<LedgerEntry>>{};
    for (final l in ledger) {
      (ledgerByProject[l.projectId] ??= []).add(_mapEntry(l));
    }
    final rulesByProject = {for (final r in rules) r.projectId: _mapRule(r)};
    final msByProject = <String, Set<int>>{};
    for (final m in ms) {
      (msByProject[m.projectId] ??= <int>{}).add(m.threshold);
    }
    return [
      for (final p in projects)
        () {
          final proj = _mapProject(p);
          final vs = versionsByProject[p.id] ?? const <PlanVersion>[];
          return ProjectSnapshot(
            project: proj,
            plan: vs.isEmpty ? null : vs.last,
            versions: vs,
            ledger: Ledger(
              initial: proj.initial,
              initialDate: proj.initialDate,
              entries: ledgerByProject[p.id] ?? const [],
            ),
            reminder: rulesByProject[p.id],
            milestones: msByProject[p.id] ?? const {},
            asOf: today,
          );
        }(),
    ];
  }

  Future<ProjectSnapshot?> load(String id) async {
    final all = await loadAll();
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }

  // ---------------------------------------------------------------- création

  void _validateDraft(ProjectDraft d) {
    final name = d.name.trim();
    if (name.isEmpty || name.length > 80) {
      throw const ValidationException('Le nom doit contenir entre 1 et 80 caractères.');
    }
    if ((d.note?.length ?? 0) > 500) throw const ValidationException('La note est limitée à 500 caractères.');
    if (d.target <= 0) throw const ValidationException('Le montant cible doit être supérieur à zéro.');
    if (d.initial < 0) throw const ValidationException('L’épargne initiale ne peut pas être négative.');
    if (d.target > EngineLimits.maxAmountMinor || d.initial > EngineLimits.maxAmountMinor) {
      throw const ValidationException('Montant trop élevé.');
    }
  }

  /// Crée le projet et sa première version de plan en une seule transaction.
  /// Retourne false si le projet existait déjà (appui répété).
  Future<bool> createProject(
    ProjectDraft draft, {
    required SimulationResult? plan,
    PlanStrategy strategy = PlanStrategy.fixed,
    ReminderDraft reminder = const ReminderDraft(enabled: false),
  }) async {
    _validateDraft(draft);
    final now = _nowMs();
    return db.transaction(() async {
      final existing = await (db.select(db.projects)..where((t) => t.id.equals(draft.id))).getSingleOrNull();
      if (existing != null) return false;
      final reached = draft.initial >= draft.target;
      await db
          .into(db.projects)
          .insert(
            ProjectsCompanion.insert(
              id: draft.id,
              name: draft.name.trim(),
              category: draft.category.id,
              illustration: draft.illustration.isEmpty ? draft.category.id : draft.illustration,
              note: Value(draft.note?.trim().isEmpty ?? true ? null : draft.note!.trim()),
              currency: draft.currency.code,
              targetMinor: draft.target,
              initialMinor: draft.initial,
              initialDate: draft.initialDate.toIso(),
              priority: draft.priority.id,
              status: reached ? ProjectStatus.reached.id : ProjectStatus.active.id,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _insertVersion(
        projectId: draft.id,
        version: 1,
        result: plan,
        strategy: plan == null ? PlanStrategy.free : strategy,
        baseline: draft.initial,
        effectiveAt: draft.initialDate,
        reason: 'creation',
        fallbackStart: draft.initialDate,
      );
      await _upsertReminder(draft.id, reminder);
      // Paliers déjà franchis par l'épargne initiale : marqués sans célébration.
      final dec = evaluateMilestones(net: draft.initial, target: draft.target, alreadyAwarded: const {});
      for (final t in dec.newlyCrossed) {
        await db
            .into(db.milestoneEvents)
            .insert(
              MilestoneEventsCompanion.insert(
                projectId: draft.id,
                threshold: t,
                awardedAt: now,
                celebrated: const Value(false),
              ),
            );
      }
      return true;
    });
  }

  Future<void> _insertVersion({
    required String projectId,
    required int version,
    required SimulationResult? result,
    required PlanStrategy strategy,
    required int baseline,
    required CivilDate effectiveAt,
    required String reason,
    required CivilDate fallbackStart,
  }) async {
    final vid = newId();
    final input = result?.input;
    await db
        .into(db.planVersions)
        .insert(
          PlanVersionsCompanion.insert(
            id: vid,
            projectId: projectId,
            version: version,
            mode: (input?.mode ?? SimulationMode.duration).id,
            strategy: strategy.id,
            frequency: (input?.frequency ?? Frequency.monthly).id,
            anchorDay: input?.schedule.anchorDay ?? fallbackStart.day,
            startDate: (input?.startDate ?? fallbackStart).toIso(),
            firstDueDate: Value(input?.firstDue.toIso()),
            targetDate: Value(input?.targetDate?.toIso() ?? result?.lastDate?.toIso()),
            amountMinor: result?.periodicAmount ?? 0,
            baselineMinor: baseline,
            effectiveAt: effectiveAt.toIso(),
            createdAt: _nowMs(),
            reason: reason,
            rhythm: Value(input == null || input.rhythm.isRegular ? null : input.rhythm.toJson()),
          ),
        );
    if (result != null) {
      await db.batch((b) {
        b.insertAll(db.installments, [
          for (final i in result.installments)
            InstallmentsCompanion.insert(
              id: newId(),
              planId: vid,
              dueDate: i.dueDate.toIso(),
              plannedMinor: i.amount,
              sequence: i.sequence,
            ),
        ]);
      });
    }
  }

  Future<void> _upsertReminder(String projectId, ReminderDraft r) async {
    final existing = await (db.select(db.reminderRules)..where((t) => t.projectId.equals(projectId))).getSingleOrNull();
    if (existing != null) {
      await (db.update(db.reminderRules)..where((t) => t.id.equals(existing.id))).write(
        ReminderRulesCompanion(
          enabled: Value(r.enabled),
          localTime: Value('${r.hour.toString().padLeft(2, '0')}:${r.minute.toString().padLeft(2, '0')}'),
          timezone: Value(r.timezone),
        ),
      );
      return;
    }
    final maxRow = await db
        .customSelect('SELECT COALESCE(MAX(notification_id), 0) AS m FROM reminder_rules')
        .getSingle();
    final next = (maxRow.data['m'] as int) + 1;
    await db
        .into(db.reminderRules)
        .insert(
          ReminderRulesCompanion.insert(
            id: newId(),
            projectId: projectId,
            enabled: r.enabled,
            localTime: '${r.hour.toString().padLeft(2, '0')}:${r.minute.toString().padLeft(2, '0')}',
            timezone: r.timezone,
            notificationId: next,
          ),
        );
  }

  Future<void> setReminder(String projectId, ReminderDraft r) => db.transaction(() => _upsertReminder(projectId, r));

  // ---------------------------------------------------------------- opérations

  Future<OperationOutcome> addEntry({
    required String projectId,
    required LedgerType type,
    required int amount,
    required CivilDate date,
    required String idempotencyKey,
    int? minute,
    String? note,
    bool confirmOnReached = true,
  }) async {
    // Heure de l'opération : fournie par l'écran ; à défaut, l'heure actuelle si l'opération est du jour.
    final now = clock.now();
    final nowMinute = now.hour * 60 + now.minute;
    final at = minute ?? (date == clock.today() ? nowMinute : 12 * 60);
    if (at < 0 || at >= 1440) throw const ValidationException('Heure invalide.');
    if (type == LedgerType.reversal) throw ArgumentError('utiliser reverseEntry');
    if ((note?.length ?? 0) > 500) throw const ValidationException('La note est limitée à 500 caractères.');
    return db.transaction(() async {
      final dup = await (db.select(
        db.ledgerEntries,
      )..where((t) => t.idempotencyKey.equals(idempotencyKey))).getSingleOrNull();
      if (dup != null) {
        final snap = await _snapshotInTx(projectId);
        return OperationOutcome(
          entryId: dup.id,
          duplicate: true,
          celebrate: null,
          reachedNow: false,
          leftReached: false,
          netAfter: snap.net,
        );
      }
      final snap = await _snapshotInTx(projectId);
      _assertOperable(snap.project);
      final entry = LedgerEntry(
        id: newId(),
        type: type,
        amount: amount,
        effectiveDate: date,
        effectiveMinute: at,
        createdAt: clock.now().toUtc(),
        note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      );
      snap.ledger.validateNew(entry, today: clock.today(), nowMinute: nowMinute);
      await db
          .into(db.ledgerEntries)
          .insert(
            LedgerEntriesCompanion.insert(
              id: entry.id,
              projectId: projectId,
              type: type.id,
              amountMinor: amount,
              effectiveDate: date.toIso(),
              effectiveTime: Value(DateFormatFr.time(at)),
              createdAt: entry.createdAt.millisecondsSinceEpoch,
              note: Value(entry.note),
              idempotencyKey: idempotencyKey,
            ),
          );
      return _afterEntry(snap, entry.id, snap.ledger.net + snap.ledger.signedAmount(entry));
    });
  }

  Future<OperationOutcome> reverseEntry({
    required String projectId,
    required String entryId,
    required String idempotencyKey,
    String? note,
  }) async {
    return db.transaction(() async {
      final dup = await (db.select(
        db.ledgerEntries,
      )..where((t) => t.idempotencyKey.equals(idempotencyKey))).getSingleOrNull();
      if (dup != null) {
        final snap = await _snapshotInTx(projectId);
        return OperationOutcome(
          entryId: dup.id,
          duplicate: true,
          celebrate: null,
          reachedNow: false,
          leftReached: false,
          netAfter: snap.net,
        );
      }
      final snap = await _snapshotInTx(projectId);
      _assertOperable(snap.project);
      final rev = snap.ledger.buildReversal(entryId, newId: newId(), createdAt: clock.now().toUtc(), note: note);
      snap.ledger.validateNew(rev, today: clock.today());
      await db
          .into(db.ledgerEntries)
          .insert(
            LedgerEntriesCompanion.insert(
              id: rev.id,
              projectId: projectId,
              type: LedgerType.reversal.id,
              amountMinor: rev.amount,
              effectiveDate: rev.effectiveDate.toIso(),
              effectiveTime: Value(DateFormatFr.time(rev.effectiveMinute)),
              createdAt: rev.createdAt.millisecondsSinceEpoch,
              note: Value(note),
              reversesId: Value(entryId),
              idempotencyKey: idempotencyKey,
            ),
          );
      return _afterEntry(snap, rev.id, snap.ledger.net + snap.ledger.signedAmount(rev));
    });
  }

  void _assertOperable(Project p) {
    if (p.status == ProjectStatus.paused) {
      throw const ValidationException('Projet en pause : reprenez-le avant d’enregistrer une opération.');
    }
    if (p.status == ProjectStatus.archived) {
      throw const ValidationException('Projet archivé : désarchivez-le avant toute modification.');
    }
  }

  Future<OperationOutcome> _afterEntry(ProjectSnapshot before, String entryId, int netAfter) async {
    final p = before.project;
    final wasReached = p.status == ProjectStatus.reached;
    final isReached = netAfter >= p.target;
    var newStatus = p.status;
    if (isReached && p.status == ProjectStatus.active) newStatus = ProjectStatus.reached;
    if (!isReached && wasReached) newStatus = ProjectStatus.active;
    final now = _nowMs();
    await (db.update(
      db.projects,
    )..where((t) => t.id.equals(p.id))).write(ProjectsCompanion(status: Value(newStatus.id), updatedAt: Value(now)));
    final dec = evaluateMilestones(net: netAfter, target: p.target, alreadyAwarded: before.milestones);
    for (final t in dec.newlyCrossed) {
      await db
          .into(db.milestoneEvents)
          .insert(
            MilestoneEventsCompanion.insert(
              projectId: p.id,
              threshold: t,
              awardedAt: now,
              celebrated: Value(t == dec.celebrate),
            ),
          );
    }
    return OperationOutcome(
      entryId: entryId,
      duplicate: false,
      celebrate: dec.celebrate,
      reachedNow: !wasReached && newStatus == ProjectStatus.reached,
      leftReached: wasReached && newStatus == ProjectStatus.active,
      netAfter: netAfter,
    );
  }

  Future<ProjectSnapshot> _snapshotInTx(String projectId) async {
    final s = await load(projectId);
    if (s == null) throw const ValidationException('Projet introuvable.');
    return s;
  }

  // ---------------------------------------------------------------- plan

  /// Applique un réajustement confirmé : nouvelle version, historique intact.
  Future<void> applyReplan(String projectId, ReplanProposal proposal, {String reason = 'replan'}) async {
    await db.transaction(() async {
      final snap = await _snapshotInTx(projectId);
      if (snap.project.status == ProjectStatus.archived) {
        throw const ValidationException('Désarchivez le projet avant de modifier son plan.');
      }
      final next = (snap.plan?.version ?? 0) + 1;
      await _insertVersion(
        projectId: projectId,
        version: next,
        result: proposal.result,
        strategy: snap.plan?.strategy ?? PlanStrategy.fixed,
        baseline: snap.ledger.netAsOf(clock.today()),
        effectiveAt: clock.today(),
        reason: '$reason:${proposal.policy.name}',
        fallbackStart: clock.today(),
      );
      final status = snap.project.status == ProjectStatus.paused ? ProjectStatus.active : snap.project.status;
      await (db.update(db.projects)..where((t) => t.id.equals(projectId))).write(
        ProjectsCompanion(status: Value(status.id), pausedAt: const Value(null), updatedAt: Value(_nowMs())),
      );
    });
  }

  Future<void> updateDetails(
    String projectId, {
    String? name,
    ProjectCategory? category,
    ProjectPriority? priority,
    String? note,
    Currency? currency,
  }) async {
    await db.transaction(() async {
      final snap = await _snapshotInTx(projectId);
      if (snap.project.status == ProjectStatus.archived) {
        throw const ValidationException('Désarchivez le projet avant de le modifier.');
      }
      if (name != null && (name.trim().isEmpty || name.trim().length > 80)) {
        throw const ValidationException('Le nom doit contenir entre 1 et 80 caractères.');
      }
      if ((note?.length ?? 0) > 500) throw const ValidationException('La note est limitée à 500 caractères.');
      if (currency != null && currency != snap.currency && snap.hasTransactions) {
        throw const ValidationException('La devise ne peut plus changer après la première opération.');
      }
      await (db.update(db.projects)..where((t) => t.id.equals(projectId))).write(
        ProjectsCompanion(
          name: name == null ? const Value.absent() : Value(name.trim()),
          category: category == null ? const Value.absent() : Value(category.id),
          illustration: category == null ? const Value.absent() : Value(category.id),
          priority: priority == null ? const Value.absent() : Value(priority.id),
          note: note == null ? const Value.absent() : Value(note.trim().isEmpty ? null : note.trim()),
          currency: currency == null ? const Value.absent() : Value(currency.code),
          updatedAt: Value(_nowMs()),
        ),
      );
    });
  }

  /// Change la cible : le plan doit être réajusté ensuite (confirmé par l'utilisateur).
  Future<void> updateTarget(String projectId, int target) async {
    if (target <= 0 || target > EngineLimits.maxAmountMinor) {
      throw const ValidationException('Montant cible invalide.');
    }
    await db.transaction(() async {
      final snap = await _snapshotInTx(projectId);
      final reached = snap.net >= target;
      var status = snap.project.status;
      if (status == ProjectStatus.active && reached) status = ProjectStatus.reached;
      if (status == ProjectStatus.reached && !reached) status = ProjectStatus.active;
      await (db.update(db.projects)..where((t) => t.id.equals(projectId))).write(
        ProjectsCompanion(targetMinor: Value(target), status: Value(status.id), updatedAt: Value(_nowMs())),
      );
    });
  }

  // ---------------------------------------------------------------- cycle de vie

  Future<void> pause(String projectId) => _setStatus(
    projectId,
    ProjectStatus.paused,
    allowedFrom: {ProjectStatus.active, ProjectStatus.reached},
    pausedAt: Value(_nowMs()),
  );

  Future<void> archive(String projectId) => _setStatus(
    projectId,
    ProjectStatus.archived,
    allowedFrom: {ProjectStatus.active, ProjectStatus.reached, ProjectStatus.paused},
    archivedAt: Value(_nowMs()),
  );

  Future<void> unarchive(String projectId) async {
    await db.transaction(() async {
      final snap = await _snapshotInTx(projectId);
      if (snap.project.status != ProjectStatus.archived) return;
      final s = snap.net >= snap.project.target ? ProjectStatus.reached : ProjectStatus.active;
      await (db.update(db.projects)..where((t) => t.id.equals(projectId))).write(
        ProjectsCompanion(status: Value(s.id), archivedAt: const Value(null), updatedAt: Value(_nowMs())),
      );
    });
  }

  /// Reprise sans changer le plan (si l'utilisateur ne souhaite pas réajuster).
  Future<void> resumeWithoutReplan(String projectId) async {
    await db.transaction(() async {
      final snap = await _snapshotInTx(projectId);
      if (snap.project.status != ProjectStatus.paused) return;
      final s = snap.net >= snap.project.target ? ProjectStatus.reached : ProjectStatus.active;
      await (db.update(db.projects)..where((t) => t.id.equals(projectId))).write(
        ProjectsCompanion(status: Value(s.id), pausedAt: const Value(null), updatedAt: Value(_nowMs())),
      );
    });
  }

  Future<void> _setStatus(
    String id,
    ProjectStatus to, {
    required Set<ProjectStatus> allowedFrom,
    Value<int?> pausedAt = const Value.absent(),
    Value<int?> archivedAt = const Value.absent(),
  }) async {
    await db.transaction(() async {
      final snap = await _snapshotInTx(id);
      if (!allowedFrom.contains(snap.project.status)) {
        throw ValidationException('Transition impossible depuis « ${snap.project.status.label} ».');
      }
      await (db.update(db.projects)..where((t) => t.id.equals(id))).write(
        ProjectsCompanion(status: Value(to.id), pausedAt: pausedAt, archivedAt: archivedAt, updatedAt: Value(_nowMs())),
      );
    });
  }

  /// Suppression définitive, uniquement après confirmation explicite.
  Future<void> deletePermanently(String projectId, {required bool confirmed}) async {
    if (!confirmed) throw const ValidationException('Confirmation requise.');
    await db.transaction(() async {
      await (db.delete(db.inboxItems)..where((t) => t.projectId.equals(projectId))).go();
      await (db.delete(db.milestoneEvents)..where((t) => t.projectId.equals(projectId))).go();
      await (db.delete(db.reminderRules)..where((t) => t.projectId.equals(projectId))).go();
      // Annulations d'abord (elles référencent les opérations d'origine).
      await (db.delete(db.ledgerEntries)..where((t) => t.projectId.equals(projectId) & t.reversesId.isNotNull())).go();
      await (db.delete(db.ledgerEntries)..where((t) => t.projectId.equals(projectId))).go();
      final planIds =
          await (db.selectOnly(db.planVersions)
                ..addColumns([db.planVersions.id])
                ..where(db.planVersions.projectId.equals(projectId)))
              .map((r) => r.read(db.planVersions.id)!)
              .get();
      if (planIds.isNotEmpty) {
        await (db.delete(db.installments)..where((t) => t.planId.isIn(planIds))).go();
      }
      await (db.delete(db.planVersions)..where((t) => t.projectId.equals(projectId))).go();
      await (db.delete(db.projects)..where((t) => t.id.equals(projectId))).go();
    });
  }

  // ---------------------------------------------------------------- mapping

  Project _mapProject(ProjectRow r) => Project(
    id: r.id,
    name: r.name,
    category: ProjectCategory.byId(r.category),
    illustration: r.illustration,
    note: r.note,
    currency: Currency.byCode(r.currency),
    target: r.targetMinor,
    initial: r.initialMinor,
    initialDate: CivilDate.parse(r.initialDate),
    priority: ProjectPriority.byId(r.priority),
    status: ProjectStatus.byId(r.status),
    createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt, isUtc: true),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(r.updatedAt, isUtc: true),
    pausedAt: r.pausedAt == null ? null : DateTime.fromMillisecondsSinceEpoch(r.pausedAt!, isUtc: true),
    archivedAt: r.archivedAt == null ? null : DateTime.fromMillisecondsSinceEpoch(r.archivedAt!, isUtc: true),
  );

  PlanVersion _mapVersion(PlanVersionRow v, List<PlanInstallment> inst) => PlanVersion(
    id: v.id,
    projectId: v.projectId,
    version: v.version,
    mode: SimulationMode.byId(v.mode),
    strategy: PlanStrategy.byId(v.strategy),
    frequency: Frequency.byId(v.frequency),
    anchorDay: v.anchorDay,
    startDate: CivilDate.parse(v.startDate),
    firstDue: CivilDate.tryParse(v.firstDueDate),
    targetDate: CivilDate.tryParse(v.targetDate),
    amount: v.amountMinor,
    baseline: v.baselineMinor,
    effectiveAt: CivilDate.parse(v.effectiveAt),
    createdAt: DateTime.fromMillisecondsSinceEpoch(v.createdAt, isUtc: true),
    reason: v.reason,
    installments: List.unmodifiable(inst),
    rhythm: PlanRhythm.fromJson(v.rhythm),
  );

  LedgerEntry _mapEntry(LedgerRow l) => LedgerEntry(
    id: l.id,
    type: LedgerType.byId(l.type),
    amount: l.amountMinor,
    effectiveDate: CivilDate.parse(l.effectiveDate),
    effectiveMinute: DateFormatFr.parseTime(l.effectiveTime) ?? 0,
    createdAt: DateTime.fromMillisecondsSinceEpoch(l.createdAt, isUtc: true),
    note: l.note,
    reversesId: l.reversesId,
  );

  ReminderRule _mapRule(ReminderRuleRow r) {
    final parts = r.localTime.split(':');
    return ReminderRule(
      id: r.id,
      projectId: r.projectId,
      enabled: r.enabled,
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
      timezone: r.timezone,
      leadDays: r.leadDays,
      notificationId: r.notificationId,
    );
  }
}
