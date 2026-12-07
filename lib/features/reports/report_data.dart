import '../../core/engine/engine.dart';
import '../projects/domain/project.dart';

enum ReportPeriodKind {
  month('Mois'),
  quarter('Trimestre'),
  year('Année');

  const ReportPeriodKind(this.label);
  final String label;
}

/// Période de rapport : mois, trimestre ou année civils.
class ReportPeriod {
  const ReportPeriod._(this.kind, this.start, this.end);

  factory ReportPeriod.containing(ReportPeriodKind kind, CivilDate d) => switch (kind) {
    ReportPeriodKind.month => ReportPeriod._(kind, CivilDate(d.year, d.month, 1), _monthEnd(d.year, d.month)),
    ReportPeriodKind.quarter => () {
      final first = ((d.month - 1) ~/ 3) * 3 + 1;
      return ReportPeriod._(kind, CivilDate(d.year, first, 1), _monthEnd(d.year, first + 2));
    }(),
    ReportPeriodKind.year => ReportPeriod._(kind, CivilDate(d.year, 1, 1), CivilDate(d.year, 12, 31)),
  };

  final ReportPeriodKind kind;
  final CivilDate start;
  final CivilDate end;

  static CivilDate _monthEnd(int y, int m) => CivilDate(y, m, CivilDate.daysInMonth(y, m));

  ReportPeriod shift(int n) => switch (kind) {
    ReportPeriodKind.month => ReportPeriod.containing(kind, start.addMonthsAnchored(n, anchorDay: 1)),
    ReportPeriodKind.quarter => ReportPeriod.containing(kind, start.addMonthsAnchored(3 * n, anchorDay: 1)),
    ReportPeriodKind.year => ReportPeriod.containing(kind, CivilDate(start.year + n, 1, 1)),
  };

  bool contains(CivilDate d) => d >= start && d <= end;

  /// Premiers jours des mois de la période.
  List<CivilDate> get months {
    final out = <CivilDate>[];
    var m = start;
    while (m <= end) {
      out.add(m);
      m = m.addMonthsAnchored(1, anchorDay: 1);
    }
    return out;
  }

  String get label => switch (kind) {
    ReportPeriodKind.month => DateFormatFr.monthYearCap(start),
    ReportPeriodKind.quarter =>
      '${start.month == 1 ? '1er' : '${(start.month - 1) ~/ 3 + 1}e'} trimestre ${start.year}',
    ReportPeriodKind.year => 'Année ${start.year}',
  };

  String get range => 'Du ${DateFormatFr.dmy(start)} au ${DateFormatFr.dmy(end)}';
}

/// Chiffres d'un projet (ou d'un total) sur la période.
class ReportFigures {
  const ReportFigures({
    this.opening = 0,
    this.initialInPeriod = 0,
    this.deposits = 0,
    this.withdrawals = 0,
    this.planned = 0,
    this.operations = 0,
  });

  /// Épargne déclarée la veille du début de la période.
  final int opening;

  /// Épargne initiale déclarée à une date de la période (projet commencé pendant la période).
  final int initialInPeriod;

  /// Versements de la période, annulations déduites.
  final int deposits;

  /// Retraits de la période, annulations déduites.
  final int withdrawals;

  /// Versements prévus dont l'échéance tombe dans la période (selon la version du plan alors en vigueur).
  final int planned;
  final int operations;

  int get closing => opening + initialInPeriod + deposits - withdrawals;

  /// Épargne nette déclarée pendant la période (hors épargne initiale).
  int get net => deposits - withdrawals;

  /// Réalisation du prévu, en points de base (null si rien n'était prévu).
  int? get realisationBp => planned <= 0 ? null : (net <= 0 ? 0 : net * 10000 ~/ planned);

  ReportFigures operator +(ReportFigures o) => ReportFigures(
    opening: opening + o.opening,
    initialInPeriod: initialInPeriod + o.initialInPeriod,
    deposits: deposits + o.deposits,
    withdrawals: withdrawals + o.withdrawals,
    planned: planned + o.planned,
    operations: operations + o.operations,
  );
}

class ProjectReportLine {
  const ProjectReportLine(this.snapshot, this.figures);
  final ProjectSnapshot snapshot;
  final ReportFigures figures;
}

class MonthReport {
  const MonthReport(this.month, this.figures);
  final CivilDate month;
  final ReportFigures figures;
}

class PeriodReport {
  const PeriodReport({
    required this.period,
    required this.currency,
    required this.lines,
    required this.total,
    required this.months,
    required this.otherCurrencyProjects,
  });

  final ReportPeriod period;
  final Currency currency;
  final List<ProjectReportLine> lines;
  final ReportFigures total;
  final List<MonthReport> months;

  /// Projets tenus dans une autre devise : listés à part, jamais additionnés.
  final int otherCurrencyProjects;

  bool get isEmpty => lines.isEmpty;
}

/// Chiffres d'un projet entre [from] et [to] inclus.
ReportFigures figuresFor(ProjectSnapshot s, CivilDate from, CivilDate to) {
  final p = s.project;
  if (p.initialDate > to) return const ReportFigures();
  final byId = {for (final e in s.ledger.entries) e.id: e};
  var before = p.initialDate < from ? p.initial : 0;
  final initialIn = p.initialDate >= from && p.initialDate <= to ? p.initial : 0;
  var dep = 0, wd = 0, ops = 0;
  for (final e in s.ledger.entries) {
    final signed = s.ledger.signedAmount(e);
    if (e.effectiveDate < from) {
      before += signed;
      continue;
    }
    if (e.effectiveDate > to) continue;
    ops++;
    final kind = e.type == LedgerType.reversal ? byId[e.reversesId]?.type : e.type;
    if (kind == LedgerType.deposit) dep += signed;
    if (kind == LedgerType.withdrawal) wd -= signed;
  }
  return ReportFigures(
    opening: before,
    initialInPeriod: initialIn,
    deposits: dep,
    withdrawals: wd,
    planned: plannedBetween(s, from, to),
    operations: ops,
  );
}

/// Somme des versements prévus entre [from] et [to], chaque échéance étant lue dans la version du plan en
/// vigueur à sa date : un réajustement ne réécrit pas ce qui était prévu pour les périodes passées.
int plannedBetween(ProjectSnapshot s, CivilDate from, CivilDate to) {
  final versions = [...s.versions]..sort((a, b) => a.version.compareTo(b.version));
  var total = 0;
  for (var i = 0; i < versions.length; i++) {
    final until = i + 1 < versions.length ? versions[i + 1].effectiveAt : null;
    for (final inst in versions[i].installments) {
      final d = inst.dueDate;
      if (d < from || d > to) continue;
      if (until != null && d > until) continue;
      total += inst.planned;
    }
  }
  return total;
}

/// Rapport de la période pour les projets tenus dans [currency].
PeriodReport buildPeriodReport(List<ProjectSnapshot> projects, ReportPeriod period, Currency currency) {
  final lines = <ProjectReportLine>[];
  var other = 0;
  for (final s in projects) {
    if (s.project.initialDate > period.end) continue;
    if (s.currency.code != currency.code) {
      other++;
      continue;
    }
    final f = figuresFor(s, period.start, period.end);
    if (f.opening == 0 && f.closing == 0 && f.planned == 0 && f.operations == 0) continue;
    lines.add(ProjectReportLine(s, f));
  }
  lines.sort((a, b) => b.figures.closing.compareTo(a.figures.closing));
  final total = lines.fold(const ReportFigures(), (t, l) => t + l.figures);
  final months = period.kind == ReportPeriodKind.month
      ? <MonthReport>[]
      : [
          for (final m in period.months)
            MonthReport(
              m,
              lines.fold(
                const ReportFigures(),
                (t, l) =>
                    t + figuresFor(l.snapshot, m, CivilDate(m.year, m.month, CivilDate.daysInMonth(m.year, m.month))),
              ),
            ),
        ];
  return PeriodReport(
    period: period,
    currency: currency,
    lines: lines,
    total: total,
    months: months,
    otherCurrencyProjects: other,
  );
}
