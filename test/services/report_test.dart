import 'package:drift/native.dart';
import 'package:epargne_plus/core/clock.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/database/app_database.dart';
import 'package:epargne_plus/features/projects/data/project_repository.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:epargne_plus/features/reports/report_data.dart';
import 'package:epargne_plus/features/reports/presentation/report_export.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

CivilDate d(String s) => CivilDate.parse(s);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late FixedClock clock;
  late ProjectRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime(2027, 1, 1, 10));
    repo = ProjectRepository(db, clock);
  });
  tearDown(() => db.close());

  Future<String> project({int target = 120000, int initial = 0, String start = '2027-01-01'}) async {
    final id = repo.newId();
    await repo.createProject(
      ProjectDraft(
        id: id,
        name: 'P$id',
        category: ProjectCategory.other,
        currency: Currency.xof,
        target: target,
        initial: initial,
        initialDate: d(start),
      ),
      plan: simulateAmount(
        SimulationInput(
          mode: SimulationMode.amount,
          frequency: Frequency.monthly,
          startDate: d(start),
          firstDue: d(start).addMonthsAnchored(1),
          target: target,
          initial: initial,
          targetDate: d(start).addMonthsAnchored(12),
        ),
      ),
    );
    return id;
  }

  Future<String> op(String id, LedgerType t, int amount, String date) async {
    clock.set(DateTime.parse('${date}T12:00:00'));
    final r = await repo.addEntry(
      projectId: id,
      type: t,
      amount: amount,
      date: d(date),
      idempotencyKey: '$id$date$t$amount',
    );
    return r.entryId;
  }

  test('périodes : libellés, bornes, décalages', () {
    final q = ReportPeriod.containing(ReportPeriodKind.quarter, d('2027-05-17'));
    expect(q.start, d('2027-04-01'));
    expect(q.end, d('2027-06-30'));
    expect(q.label, '2e trimestre 2027');
    expect(q.shift(-1).label, '1er trimestre 2027');
    expect(q.shift(3).label, '1er trimestre 2028');
    expect(ReportPeriod.containing(ReportPeriodKind.month, d('2027-02-10')).end, d('2027-02-28'));
    expect(ReportPeriod.containing(ReportPeriodKind.year, d('2027-02-10')).months, hasLength(12));
    expect(ReportPeriod.containing(ReportPeriodKind.month, d('2027-01-31')).shift(1).label, 'Février 2027');
  });

  test('chiffres du mois : début, versements, retraits, annulations, fin ; prévu et réalisation', () async {
    final id = await project(initial: 20000);
    await op(id, LedgerType.deposit, 15000, '2027-01-20');
    await op(id, LedgerType.deposit, 12000, '2027-02-05');
    final wrong = await op(id, LedgerType.deposit, 5000, '2027-02-06');
    await op(id, LedgerType.withdrawal, 2000, '2027-02-20');
    clock.set(DateTime(2027, 2, 21, 9));
    await repo.reverseEntry(projectId: id, entryId: wrong, idempotencyKey: 'rev');
    await op(id, LedgerType.deposit, 9000, '2027-03-02');

    final snaps = await repo.loadAll();
    final feb = buildPeriodReport(
      snaps,
      ReportPeriod.containing(ReportPeriodKind.month, d('2027-02-01')),
      Currency.xof,
    );
    final f = feb.total;
    expect(f.opening, 35000, reason: '20 000 initiale + 15 000 en janvier');
    expect(f.deposits, 12000, reason: 'versement annulé déduit');
    expect(f.withdrawals, 2000);
    expect(f.closing, 45000);
    expect(f.planned, 8334, reason: '100 000 sur 12 versements prévus (arrondi supérieur) : un en février');
    expect(f.realisationBp, 10000 * 10000 ~/ 8334, reason: '10 000 nets pour 8 334 prévus');
    expect(f.operations, 4);

    final jan = buildPeriodReport(
      snaps,
      ReportPeriod.containing(ReportPeriodKind.month, d('2027-01-01')),
      Currency.xof,
    );
    expect(jan.total.opening, 0);
    expect(jan.total.initialInPeriod, 20000, reason: 'épargne initiale déclarée dans la période');
    expect(jan.total.closing, 35000);
  });

  test('trimestre : détail par mois cohérent avec le total', () async {
    final id = await project();
    await op(id, LedgerType.deposit, 10000, '2027-01-15');
    await op(id, LedgerType.deposit, 10000, '2027-02-15');
    await op(id, LedgerType.deposit, 30000, '2027-03-15');
    final r = buildPeriodReport(
      await repo.loadAll(),
      ReportPeriod.containing(ReportPeriodKind.quarter, d('2027-02-01')),
      Currency.xof,
    );
    expect(r.months.map((m) => m.figures.deposits), [10000, 10000, 30000]);
    expect(r.months.fold<int>(0, (t, m) => t + m.figures.planned), r.total.planned);
    expect(r.total.deposits, 50000);
  });

  test('le prévu des périodes passées ne change pas après un réajustement', () async {
    final id = await project(target: 120000);
    final before = plannedBetween((await repo.load(id))!, d('2027-01-01'), d('2027-03-31'));
    await op(id, LedgerType.deposit, 60000, '2027-03-31');
    final s = (await repo.load(id))!;
    final p = replan(
      target: 120000,
      net: s.net,
      current: s.plan!.toSpec(),
      currentEnd: s.plannedEnd,
      policy: ReplanPolicy.keepDate,
      asOf: d('2027-03-31'),
    );
    await repo.applyReplan(id, p);
    final after = (await repo.load(id))!;
    expect(plannedBetween(after, d('2027-01-01'), d('2027-03-31')), before);
    expect(
      plannedBetween(after, d('2027-04-01'), d('2028-12-31')),
      60000,
      reason: 'reste réparti par la nouvelle version',
    );
  });

  test('projet commencé après la période ou autre devise : exclu des totaux', () async {
    await project(start: '2027-06-01');
    final eur = repo.newId();
    await repo.createProject(
      ProjectDraft(
        id: eur,
        name: 'Euro',
        category: ProjectCategory.other,
        currency: Currency.byCode('EUR'),
        target: 100000,
        initial: 5000,
        initialDate: d('2027-01-01'),
      ),
      plan: null,
    );
    final r = buildPeriodReport(
      await repo.loadAll(),
      ReportPeriod.containing(ReportPeriodKind.month, d('2027-02-01')),
      Currency.xof,
    );
    expect(r.isEmpty, isTrue);
    expect(r.otherCurrencyProjects, 1);
  });

  test('PDF du rapport trimestriel : document valide', () async {
    final id = await project();
    await op(id, LedgerType.deposit, 10000, '2027-02-05');
    await op(id, LedgerType.withdrawal, 2000, '2027-03-05');
    final report = buildPeriodReport(
      await repo.loadAll(),
      ReportPeriod.containing(ReportPeriodKind.quarter, d('2027-03-01')),
      Currency.xof,
    );
    expect(report.months, hasLength(3));
    final bytes = await buildPeriodReportPdf(
      report,
      regular: await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'),
      bold: await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'),
      generatedAt: DateTime(2027, 3, 15, 10),
      budgeted: 50000,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(2000));
  });
}
