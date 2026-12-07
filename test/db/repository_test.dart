import 'dart:io';

import 'package:drift/native.dart';
import 'package:epargne_plus/core/clock.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/database/app_database.dart';
import 'package:epargne_plus/features/projects/data/project_repository.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:epargne_plus/features/budget/budget_data.dart';
import 'package:flutter_test/flutter_test.dart';

CivilDate d(String s) => CivilDate.parse(s);

SimulationResult monthlyPlan({
  int target = 600000,
  int initial = 0,
  String start = '2027-01-01',
  String end = '2028-01-01',
}) => simulateAmount(
  SimulationInput(
    mode: SimulationMode.amount,
    frequency: Frequency.monthly,
    startDate: d(start),
    firstDue: Schedule.defaultFirstDue(d(start), Frequency.monthly),
    target: target,
    initial: initial,
    targetDate: d(end),
  ),
);

void main() {
  late AppDatabase db;
  late FixedClock clock;
  late ProjectRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime(2027, 1, 1, 10));
    repo = ProjectRepository(db, clock);
  });
  tearDown(() => db.close());

  Future<String> create({int target = 600000, int initial = 0, String? id, SimulationResult? plan}) async {
    final pid = id ?? repo.newId();
    await repo.createProject(
      ProjectDraft(
        id: pid,
        name: 'Maison',
        category: ProjectCategory.house,
        currency: Currency.xof,
        target: target,
        initial: initial,
        initialDate: d('2027-01-01'),
      ),
      plan: plan ?? monthlyPlan(target: target, initial: initial),
    );
    return pid;
  }

  test('création idempotente : un second appui ne crée rien', () async {
    final id = repo.newId();
    await create(id: id);
    final again = await repo.createProject(
      ProjectDraft(
        id: id,
        name: 'Maison',
        category: ProjectCategory.house,
        currency: Currency.xof,
        target: 600000,
        initial: 0,
        initialDate: d('2027-01-01'),
      ),
      plan: monthlyPlan(),
    );
    expect(again, isFalse);
    final all = await repo.loadAll();
    expect(all.length, 1);
    expect(all.single.plan!.installments.length, 12);
    expect(all.single.plan!.amount, 50000);
  });

  test('validation : nom vide, cible nulle refusés avant écriture', () async {
    expect(
      () => repo.createProject(
        ProjectDraft(
          id: 'x',
          name: '   ',
          category: ProjectCategory.other,
          currency: Currency.xof,
          target: 100,
          initial: 0,
          initialDate: d('2027-01-01'),
        ),
        plan: null,
      ),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => repo.createProject(
        ProjectDraft(
          id: 'y',
          name: 'Test',
          category: ProjectCategory.other,
          currency: Currency.xof,
          target: 0,
          initial: 0,
          initialDate: d('2027-01-01'),
        ),
        plan: null,
      ),
      throwsA(isA<ValidationException>()),
    );
    expect(await repo.loadAll(), isEmpty);
  });

  test('T12 — versement doublé par double appui : une seule entrée', () async {
    final id = await create();
    clock.set(DateTime(2027, 2, 1, 9));
    final key = repo.newId();
    final results = await Future.wait([
      repo.addEntry(projectId: id, type: LedgerType.deposit, amount: 50000, date: d('2027-02-01'), idempotencyKey: key),
      repo.addEntry(projectId: id, type: LedgerType.deposit, amount: 50000, date: d('2027-02-01'), idempotencyKey: key),
    ]);
    expect(results.where((r) => r.duplicate).length, 1);
    final s = await repo.load(id);
    expect(s!.ledger.entries.length, 1);
    expect(s.net, 50000);
  });

  test('T13 — retrait > solde refusé, transaction intacte', () async {
    final id = await create(initial: 10000);
    clock.set(DateTime(2027, 2, 1));
    await expectLater(
      repo.addEntry(
        projectId: id,
        type: LedgerType.withdrawal,
        amount: 20000,
        date: d('2027-02-01'),
        idempotencyKey: 'k1',
      ),
      throwsA(isA<LedgerError>()),
    );
    final s = await repo.load(id);
    expect(s!.ledger.entries, isEmpty);
    expect(s.net, 10000);
  });

  test('T14 — annulation : historique conservé, net recalculé', () async {
    final id = await create();
    clock.set(DateTime(2027, 2, 1));
    final o = await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 50000,
      date: d('2027-02-01'),
      idempotencyKey: 'a',
    );
    await repo.reverseEntry(projectId: id, entryId: o.entryId, idempotencyKey: 'b');
    final s = await repo.load(id);
    expect(s!.ledger.entries.length, 2);
    expect(s.net, 0);
    await expectLater(
      repo.reverseEntry(projectId: id, entryId: o.entryId, idempotencyKey: 'c'),
      throwsA(isA<LedgerError>()),
    );
  });

  test('T15 — atteint, retrait, retour au seuil : statut correct, une seule célébration', () async {
    final id = await create(target: 100000, plan: monthlyPlan(target: 100000));
    clock.set(DateTime(2027, 3, 1));
    final o1 = await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 60000,
      date: d('2027-02-01'),
      idempotencyKey: '1',
    );
    expect(o1.celebrate, 50);
    final o2 = await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 40000,
      date: d('2027-03-01'),
      idempotencyKey: '2',
    );
    expect(o2.celebrate, 100);
    expect(o2.reachedNow, isTrue);
    expect((await repo.load(id))!.project.status, ProjectStatus.reached);
    final o3 = await repo.addEntry(
      projectId: id,
      type: LedgerType.withdrawal,
      amount: 30000,
      date: d('2027-03-01'),
      idempotencyKey: '3',
    );
    expect(o3.leftReached, isTrue);
    expect((await repo.load(id))!.project.status, ProjectStatus.active);
    final o4 = await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 30000,
      date: d('2027-03-01'),
      idempotencyKey: '4',
    );
    expect(o4.reachedNow, isTrue);
    expect(o4.celebrate, isNull, reason: 'pas de double célébration');
    final rows = await db.select(db.milestoneEvents).get();
    expect(rows.map((r) => r.threshold).toSet(), {25, 50, 75, 100});
  });

  test('paliers déjà franchis à la création : marqués sans célébration', () async {
    final id = await create(target: 100000, initial: 30000, plan: monthlyPlan(target: 100000, initial: 30000));
    final rows = await (db.select(db.milestoneEvents)..where((t) => t.projectId.equals(id))).get();
    expect(rows.single.threshold, 25);
    expect(rows.single.celebrated, isFalse);
  });

  test('T17 — pause, reprise, archivage : historique intact, opérations bloquées', () async {
    final id = await create();
    clock.set(DateTime(2027, 2, 10));
    await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 50000,
      date: d('2027-02-01'),
      idempotencyKey: 'p1',
    );
    await repo.pause(id);
    var s = await repo.load(id);
    expect(s!.displayStatus, DisplayStatus.paused);
    await expectLater(
      repo.addEntry(projectId: id, type: LedgerType.deposit, amount: 1, date: d('2027-02-10'), idempotencyKey: 'p2'),
      throwsA(isA<ValidationException>()),
    );
    // Reprise avec plan actualisé (conserver la date).
    final prop = replan(
      target: s.project.target,
      net: s.net,
      current: s.plan!.toSpec(),
      currentEnd: s.plannedEnd,
      policy: ReplanPolicy.keepDate,
      asOf: clock.today(),
    );
    await repo.applyReplan(id, prop, reason: 'resume');
    s = await repo.load(id);
    expect(s!.project.status, ProjectStatus.active);
    expect(s.versions.length, 2);
    expect(s.versions.first.installments.length, 12, reason: 'calendrier historique conservé');
    expect(s.plan!.installments.first.dueDate, d('2027-03-01'));
    expect(s.ledger.entries.length, 1);
    await repo.archive(id);
    await expectLater(repo.updateDetails(id, name: 'X'), throwsA(isA<ValidationException>()));
    await repo.unarchive(id);
    s = await repo.load(id);
    expect(s!.project.status, ProjectStatus.active);
    expect(s.ledger.entries.length, 1);
  });

  test('devise immuable après la première opération', () async {
    final id = await create();
    await repo.updateDetails(id, currency: Currency.eur);
    await repo.updateDetails(id, currency: Currency.xof);
    clock.set(DateTime(2027, 2, 1));
    await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 10,
      date: d('2027-02-01'),
      idempotencyKey: 'c1',
    );
    await expectLater(repo.updateDetails(id, currency: Currency.eur), throwsA(isA<ValidationException>()));
  });

  test('T31 — erreur base pendant un versement : rollback complet, aucun effet', () async {
    final id = await create(target: 100000, plan: monthlyPlan(target: 100000));
    clock.set(DateTime(2027, 2, 1));
    await db.customStatement(
      "CREATE TRIGGER fail_ins AFTER INSERT ON ledger_entries BEGIN SELECT RAISE(ABORT, 'disque plein'); END",
    );
    await expectLater(
      repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 100000,
        date: d('2027-02-01'),
        idempotencyKey: 'z',
      ),
      throwsA(isA<Exception>()),
    );
    final s = await repo.load(id);
    expect(s!.ledger.entries, isEmpty);
    expect(s.project.status, ProjectStatus.active);
    expect(await db.select(db.milestoneEvents).get(), isEmpty);
  });

  test('clés étrangères actives : opération orpheline refusée', () async {
    await expectLater(
      db
          .into(db.ledgerEntries)
          .insert(
            LedgerEntriesCompanion.insert(
              id: 'o',
              projectId: 'inexistant',
              type: 'deposit',
              amountMinor: 10,
              effectiveDate: '2027-01-01',
              createdAt: 0,
              idempotencyKey: 'o',
            ),
          ),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db
          .into(db.projects)
          .insert(
            ProjectsCompanion.insert(
              id: 'neg',
              name: 'n',
              category: 'other',
              illustration: 'other',
              currency: 'XOF',
              targetMinor: -5,
              initialMinor: 0,
              initialDate: '2027-01-01',
              priority: 'normal',
              status: 'active',
              createdAt: 0,
              updatedAt: 0,
            ),
          ),
      throwsA(isA<Exception>()),
      reason: 'CHECK target_minor > 0',
    );
  });

  test('suppression définitive : confirmation exigée, tout est retiré', () async {
    final id = await create();
    clock.set(DateTime(2027, 2, 1));
    final o = await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 5,
      date: d('2027-02-01'),
      idempotencyKey: 'del',
    );
    await repo.reverseEntry(projectId: id, entryId: o.entryId, idempotencyKey: 'del2');
    await expectLater(repo.deletePermanently(id, confirmed: false), throwsA(isA<ValidationException>()));
    await repo.deletePermanently(id, confirmed: true);
    expect(await repo.loadAll(), isEmpty);
    expect(await db.select(db.installments).get(), isEmpty);
    expect(await db.select(db.ledgerEntries).get(), isEmpty);
  });

  test('T20 — redémarrage après commit : données persistées, pas de double opération', () async {
    final dir = await Directory.systemTemp.createTemp('epargne');
    final file = File('${dir.path}/epargne.sqlite');
    var fdb = AppDatabase(NativeDatabase(file));
    var frepo = ProjectRepository(fdb, clock);
    final id = frepo.newId();
    await frepo.createProject(
      ProjectDraft(
        id: id,
        name: 'Voyage',
        category: ProjectCategory.travel,
        currency: Currency.xof,
        target: 300000,
        initial: 0,
        initialDate: d('2027-01-01'),
      ),
      plan: monthlyPlan(target: 300000),
    );
    clock.set(DateTime(2027, 2, 1));
    await frepo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 25000,
      date: d('2027-02-01'),
      idempotencyKey: 'r1',
    );
    await fdb.close();
    // « Redémarrage » : nouvelle connexion, même fichier, nouvelle tentative de la même opération.
    fdb = AppDatabase(NativeDatabase(file));
    frepo = ProjectRepository(fdb, clock);
    final retry = await frepo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 25000,
      date: d('2027-02-01'),
      idempotencyKey: 'r1',
    );
    expect(retry.duplicate, isTrue);
    final s = await frepo.load(id);
    expect(s!.net, 25000);
    expect(s.ledger.entries.length, 1);
    expect(await fdb.integrityProblems(), isEmpty);
    await fdb.close();
    await dir.delete(recursive: true);
  });

  test('heure des opérations : saisie, valeur par défaut, refus du futur, annulation', () async {
    final id = await create();
    clock.set(DateTime(2027, 2, 1, 14, 5));
    // Sans heure fournie, une opération du jour prend l'heure actuelle.
    final a = await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 10000,
      date: d('2027-02-01'),
      idempotencyKey: 'h1',
    );
    final b = await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 2000,
      date: d('2027-02-01'),
      minute: 9 * 60 + 30,
      idempotencyKey: 'h2',
    );
    await expectLater(
      repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 1,
        date: d('2027-02-01'),
        minute: 14 * 60 + 6,
        idempotencyKey: 'h3',
      ),
      throwsA(isA<LedgerError>().having((e) => e.code, 'c', LedgerErrorCode.futureDate)),
    );
    var s = await repo.load(id);
    final byId = {for (final e in s!.ledger.entries) e.id: e};
    expect(byId[a.entryId]!.effectiveMinute, 14 * 60 + 5);
    expect(byId[b.entryId]!.effectiveMinute, 9 * 60 + 30);
    expect(byId[b.entryId]!.when, '01/02/2027 à 09:30');
    // Ordre chronologique : 09:30 avant 14:05.
    expect([for (final e in s.ledger.chronological) e.id], [b.entryId, a.entryId]);
    final rows = await db.select(db.ledgerEntries).get();
    expect(rows.map((r) => r.effectiveTime).toSet(), {'14:05', '09:30'});

    // L'annulation reprend la date et l'heure de l'opération annulée.
    clock.set(DateTime(2027, 2, 3, 8));
    await repo.reverseEntry(projectId: id, entryId: b.entryId, idempotencyKey: 'h4');
    s = await repo.load(id);
    final rev = s!.ledger.entries.singleWhere((e) => e.type == LedgerType.reversal);
    expect(rev.effectiveDate, d('2027-02-01'));
    expect(rev.effectiveMinute, 9 * 60 + 30);
    expect(s.net, 10000);
  });

  test('migration v1 → v2 : heure ajoutée sans perte, retrouvée pour les saisies du jour', () async {
    final dir = await Directory.systemTemp.createTemp('epargne_mig');
    final file = File('${dir.path}/epargne.sqlite');
    var fdb = AppDatabase(NativeDatabase(file));
    var frepo = ProjectRepository(fdb, clock);
    final id = frepo.newId();
    await frepo.createProject(
      ProjectDraft(
        id: id,
        name: 'Voyage',
        category: ProjectCategory.travel,
        currency: Currency.xof,
        target: 300000,
        initial: 0,
        initialDate: d('2027-01-01'),
      ),
      plan: monthlyPlan(target: 300000),
    );
    clock.set(DateTime(2027, 2, 1, 16, 45));
    final sameDay = await frepo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 25000,
      date: d('2027-02-01'),
      idempotencyKey: 'm1',
    );
    final backdated = await frepo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: 5000,
      date: d('2027-01-15'),
      idempotencyKey: 'm2',
    );
    // Retour à une base au schéma 1 (sans colonne d'heure).
    await fdb.customStatement('ALTER TABLE plan_versions DROP COLUMN rhythm');
    await fdb.customStatement('DROP TABLE budget_allocations');
    await fdb.customStatement('DROP TABLE budgets');
    await fdb.customStatement('ALTER TABLE ledger_entries DROP COLUMN effective_time');
    await fdb.customStatement('PRAGMA user_version = 1');
    await fdb.close();

    fdb = AppDatabase(NativeDatabase(file));
    frepo = ProjectRepository(fdb, clock);
    final s = await frepo.load(id);
    expect(s!.net, 30000);
    final byId = {for (final e in s.ledger.entries) e.id: e};
    expect(byId[sameDay.entryId]!.effectiveMinute, 16 * 60 + 45, reason: 'heure de saisie le jour même');
    expect(byId[backdated.entryId]!.effectiveMinute, 0, reason: 'saisie rétrodatée : heure inconnue');
    expect(await fdb.integrityProblems(), isEmpty);
    await fdb.close();
    await dir.delete(recursive: true);
  });

  test('migration v2 → v3 : tables de budget créées, données conservées', () async {
    final dir = await Directory.systemTemp.createTemp('epargne_mig3');
    final file = File('${dir.path}/epargne.sqlite');
    var fdb = AppDatabase(NativeDatabase(file));
    var frepo = ProjectRepository(fdb, clock);
    final id = frepo.newId();
    await frepo.createProject(
      ProjectDraft(
        id: id,
        name: 'Moto',
        category: ProjectCategory.vehicle,
        currency: Currency.xof,
        target: 500000,
        initial: 20000,
        initialDate: d('2027-01-01'),
      ),
      plan: monthlyPlan(target: 500000),
    );
    await fdb.customStatement('ALTER TABLE plan_versions DROP COLUMN rhythm');
    await fdb.customStatement('DROP TABLE budget_allocations');
    await fdb.customStatement('DROP TABLE budgets');
    await fdb.customStatement('PRAGMA user_version = 2');
    await fdb.close();

    fdb = AppDatabase(NativeDatabase(file));
    frepo = ProjectRepository(fdb, clock);
    expect((await frepo.load(id))!.net, 20000);
    final budgets = BudgetRepository(fdb, clock);
    await budgets.save(
      MonthBudget(month: '2027-01', currency: Currency.xof, available: 50000, allocations: {id: 30000}),
    );
    expect((await budgets.load('2027-01'))!.allocations, {id: 30000});
    expect(await fdb.integrityProblems(), isEmpty);
    await fdb.close();
    await dir.delete(recursive: true);
  });

  test('rythme du plan : enregistré, relu, conservé au réajustement ; migration v3 → v4', () async {
    final dir = await Directory.systemTemp.createTemp('epargne_mig4');
    final file = File('${dir.path}/epargne.sqlite');
    var fdb = AppDatabase(NativeDatabase(file));
    var frepo = ProjectRepository(fdb, clock);
    final old = await (() async {
      final id = frepo.newId();
      await frepo.createProject(
        ProjectDraft(
          id: id,
          name: 'Ancien',
          category: ProjectCategory.other,
          currency: Currency.xof,
          target: 120000,
          initial: 0,
          initialDate: d('2027-01-01'),
        ),
        plan: monthlyPlan(target: 120000),
      );
      return id;
    })();
    await fdb.customStatement('ALTER TABLE plan_versions DROP COLUMN rhythm');
    await fdb.customStatement('PRAGMA user_version = 3');
    await fdb.close();

    fdb = AppDatabase(NativeDatabase(file));
    frepo = ProjectRepository(fdb, clock);
    expect((await frepo.load(old))!.plan!.rhythm, PlanRhythm.regular);

    final seasonal = PlanRhythm.seasonal(highMonths: {10, 11}, highPct: 200, lowMonths: {7}, lowPct: 0);
    final id = frepo.newId();
    await frepo.createProject(
      ProjectDraft(
        id: id,
        name: 'Récolte',
        category: ProjectCategory.business,
        currency: Currency.xof,
        target: 600000,
        initial: 0,
        initialDate: d('2027-01-01'),
      ),
      plan: simulateAmount(
        SimulationInput(
          mode: SimulationMode.amount,
          frequency: Frequency.monthly,
          startDate: d('2027-01-01'),
          firstDue: d('2027-01-31'),
          target: 600000,
          targetDate: d('2027-12-31'),
          rhythm: seasonal,
        ),
      ),
    );
    final s = (await frepo.load(id))!;
    expect(s.plan!.rhythm, seasonal);
    expect(s.plan!.toSpec().rhythm, seasonal);
    expect(s.plan!.installments.where((i) => i.dueDate.month == 7), isEmpty);
    expect(await fdb.integrityProblems(), isEmpty);
    await fdb.close();
    await dir.delete(recursive: true);
  });

  test('budget : enregistrement, remplacement de la répartition, refus au-delà du disponible', () async {
    final a = await create();
    final b = await create();
    final budgets = BudgetRepository(db, clock);
    await budgets.save(
      MonthBudget(
        month: '2027-02',
        currency: Currency.xof,
        available: 80000,
        income: 200000,
        essentials: 120000,
        allocations: {a: 50000, b: 30000},
      ),
    );
    var m = (await budgets.load('2027-02'))!;
    expect(m.allocated, 80000);
    expect(m.unallocated, 0);
    expect(m.income, 200000);
    await budgets.save(
      MonthBudget(month: '2027-02', currency: Currency.xof, available: 80000, allocations: {a: 20000, b: 0}),
    );
    m = (await budgets.load('2027-02'))!;
    expect(m.allocations, {a: 20000});
    expect(m.income, isNull);
    await expectLater(
      budgets.save(MonthBudget(month: '2027-02', currency: Currency.xof, available: 10000, allocations: {a: 20000})),
      throwsA(isA<BudgetError>().having((e) => e.code, 'code', BudgetErrorCode.overBudget)),
    );
    expect((await budgets.load('2027-02'))!.allocations, {a: 20000}, reason: 'rien n’est modifié en cas de refus');
    await budgets.delete('2027-02');
    expect(await budgets.load('2027-02'), isNull);
  });

  test('flux de surveillance : émet après chaque commit', () async {
    final stream = repo.watchAll();
    final events = <int>[];
    final sub = stream.listen((l) => events.add(l.length));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await create();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await sub.cancel();
    expect(events.first, 0);
    expect(events.last, 1);
  });
}
