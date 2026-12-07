import '../dates/civil_date.dart';
import 'ledger.dart';

/// Échéance planifiée d'une version de plan (issue de la base).
class PlanInstallment {
  const PlanInstallment({required this.id, required this.sequence, required this.dueDate, required this.planned});
  final String id;
  final int sequence;
  final CivilDate dueDate;
  final int planned;
}

enum InstallmentState { covered, partial, unpaid }

/// Affectation FIFO (projection dérivée, non stockée) des montants réels aux échéances.
class InstallmentStatus {
  const InstallmentStatus({
    required this.installment,
    required this.allocated,
    required this.state,
    required this.overdue,
  });
  final PlanInstallment installment;
  final int allocated;
  final InstallmentState state;

  /// Échéance passée non couverte (retard mesuré en montant cumulé, pas en clics).
  final bool overdue;
  int get remainder => installment.planned - allocated;
}

enum PlanStatus { noPlan, onTrack, ahead, behind, reached }

class ProjectMetrics {
  const ProjectMetrics({
    required this.net,
    required this.target,
    required this.plannedToDate,
    required this.installments,
    required this.status,
    required this.asOf,
  });

  final int net;
  final int target;

  /// Épargne prévue à date (base de la version + échéances passées).
  final int plannedToDate;
  final List<InstallmentStatus> installments;
  final PlanStatus status;
  final CivilDate asOf;

  int get remaining => net >= target ? 0 : target - net;
  int get excess => net > target ? net - target : 0;
  bool get reached => net >= target;

  /// Progression en points de base (100 % = 10 000), plafonnée pour la barre.
  int get progressBp => progressBasisPoints(net, target, cap: true);
  int get rawProgressBp => progressBasisPoints(net, target, cap: false);
  double get progressFraction => progressBp / 10000.0;

  int get deltaVsPlan => net - plannedToDate;

  InstallmentStatus? get nextDue {
    for (final s in installments) {
      if (s.state != InstallmentState.covered) return s;
    }
    return null;
  }

  List<InstallmentStatus> get overdue => installments.where((s) => s.overdue).toList();
  int get overdueAmount => overdue.fold(0, (s, i) => s + i.remainder);
  CivilDate? get plannedEnd => installments.isEmpty ? null : installments.last.installment.dueDate;
}

/// Progression = net / cible en points de base, arrondie au plus proche (BigInt).
int progressBasisPoints(int net, int target, {bool cap = true}) {
  if (target <= 0) return 0;
  if (net <= 0) return 0;
  final n = BigInt.from(net) * BigInt.from(20000) + BigInt.from(target);
  var bp = (n ~/ (BigInt.from(target) * BigInt.two)).toInt();
  // Jamais « 100 % » affiché tant que l'objectif n'est pas réellement atteint.
  if (net < target && bp >= 10000) bp = 9999;
  if (cap && bp > 10000) return 10000;
  return bp;
}

/// Indicateurs d'un projet à la date [asOf].
/// [baseline] : net déclaré au moment où la version courante du plan est entrée en vigueur.
ProjectMetrics computeMetrics({
  required Ledger ledger,
  required int target,
  required List<PlanInstallment> plan,
  required int baseline,
  required CivilDate asOf,
}) {
  final net = ledger.netAsOf(asOf);
  final sorted = [...plan]..sort((a, b) => a.sequence.compareTo(b.sequence));
  var pool = net - baseline;
  if (pool < 0) pool = 0;
  final statuses = <InstallmentStatus>[];
  var plannedPast = 0;
  for (final i in sorted) {
    final alloc = pool >= i.planned ? i.planned : pool;
    pool -= alloc;
    final state = alloc == i.planned
        ? InstallmentState.covered
        : (alloc > 0 ? InstallmentState.partial : InstallmentState.unpaid);
    final overdue = i.dueDate < asOf && state != InstallmentState.covered;
    if (i.dueDate < asOf) plannedPast += i.planned;
    statuses.add(InstallmentStatus(installment: i, allocated: alloc, state: state, overdue: overdue));
  }
  final plannedToDate = baseline + plannedPast;
  final PlanStatus status;
  if (net >= target) {
    status = PlanStatus.reached;
  } else if (sorted.isEmpty) {
    status = PlanStatus.noPlan;
  } else if (net < plannedToDate) {
    status = PlanStatus.behind;
  } else if (net > plannedToDate) {
    status = PlanStatus.ahead;
  } else {
    status = PlanStatus.onTrack;
  }
  return ProjectMetrics(
    net: net,
    target: target,
    plannedToDate: plannedToDate,
    installments: List.unmodifiable(statuses),
    status: status,
    asOf: asOf,
  );
}

/// Totaux par devise sur un ensemble explicite de projets (jamais de mélange).
class CurrencyTotals {
  const CurrencyTotals({required this.currency, required this.sumNet, required this.sumTarget, required this.count});
  final String currency;
  final int sumNet;
  final int sumTarget;
  final int count;

  /// Somme des nets / somme des cibles (pas une moyenne de pourcentages).
  int get percentBp => progressBasisPoints(sumNet, sumTarget, cap: false);
}

class ProjectAmounts {
  const ProjectAmounts({required this.currency, required this.net, required this.target});
  final String currency;
  final int net;
  final int target;
}

List<CurrencyTotals> computeGlobal(Iterable<ProjectAmounts> projects) {
  final net = <String, int>{};
  final target = <String, int>{};
  final count = <String, int>{};
  for (final p in projects) {
    net[p.currency] = (net[p.currency] ?? 0) + p.net;
    target[p.currency] = (target[p.currency] ?? 0) + p.target;
    count[p.currency] = (count[p.currency] ?? 0) + 1;
  }
  final codes = net.keys.toList()..sort((a, b) => a == 'XOF' ? -1 : (b == 'XOF' ? 1 : a.compareTo(b)));
  return [for (final c in codes) CurrencyTotals(currency: c, sumNet: net[c]!, sumTarget: target[c]!, count: count[c]!)];
}

/// Paliers de célébration.
const milestoneThresholds = [25, 50, 75, 100];

class MilestoneDecision {
  const MilestoneDecision(this.newlyCrossed, this.celebrate);
  final List<int> newlyCrossed;

  /// Seul le palier le plus haut franchi est célébré.
  final int? celebrate;
}

MilestoneDecision evaluateMilestones({required int net, required int target, required Set<int> alreadyAwarded}) {
  final bp = progressBasisPoints(net, target, cap: false);
  // Seuils exacts : net*100 >= t*target (sans arrondi favorable).
  final crossed = [
    for (final t in milestoneThresholds)
      if (!alreadyAwarded.contains(t) && BigInt.from(net) * BigInt.from(100) >= BigInt.from(t) * BigInt.from(target)) t,
  ];
  assert(bp >= 0);
  return MilestoneDecision(crossed, crossed.isEmpty ? null : crossed.last);
}
