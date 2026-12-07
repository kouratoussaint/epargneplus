import '../dates/civil_date.dart';
import '../dates/date_format_fr.dart';
import 'engine_errors.dart';
import 'rhythm.dart';
import 'schedule.dart';

enum SimulationMode {
  amount('amount', 'Montant à épargner'),
  duration('duration', 'Durée nécessaire'),
  capital('capital', 'Capital accumulé');

  const SimulationMode(this.id, this.label);
  final String id;
  final String label;
  static SimulationMode byId(String id) => values.firstWhere((m) => m.id == id);
}

/// Une échéance prévue (jamais un versement réel).
class PlannedInstallment {
  const PlannedInstallment({
    required this.sequence,
    required this.dueDate,
    required this.amount,
    required this.cumulative,
  });
  final int sequence; // 1..N
  final CivilDate dueDate;
  final int amount;

  /// Épargne cumulée prévue après cette échéance (épargne initiale incluse).
  final int cumulative;
}

enum SimulationWarning {
  alreadyReached,
  zeroContribution,
  lastInstallmentSmaller,
  fewerInstallmentsThanPeriods,
  customDatesDeduplicated,
}

/// Entrée normalisée commune aux trois simulateurs.
class SimulationInput {
  const SimulationInput({
    required this.mode,
    required this.frequency,
    required this.startDate,
    required this.firstDue,
    this.target = 0,
    this.initial = 0,
    this.periodic = 0,
    this.targetDate,
    this.periods,
    this.anchorDay,
    this.customDates,
    this.rhythm = PlanRhythm.regular,
  });

  final SimulationMode mode;
  final Frequency frequency;
  final CivilDate startDate;
  final CivilDate firstDue;
  final int target;
  final int initial;
  final int periodic;
  final CivilDate? targetDate;

  /// Mode capital : nombre d'échéances si la durée est saisie en périodes.
  final int? periods;
  final int? anchorDay;
  final List<CivilDate>? customDates;

  /// Rythme des versements (régulier par défaut). Progressif et saisonnier : mode « montant » ;
  /// proportionnel aux revenus : mode « durée ».
  final PlanRhythm rhythm;

  Schedule get schedule =>
      Schedule(frequency: frequency, firstDue: firstDue, anchorDay: anchorDay, customDates: customDates);

  SimulationInput copyWith({
    SimulationMode? mode,
    Frequency? frequency,
    CivilDate? startDate,
    CivilDate? firstDue,
    int? target,
    int? initial,
    int? periodic,
    CivilDate? targetDate,
    int? periods,
    PlanRhythm? rhythm,
  }) => SimulationInput(
    mode: mode ?? this.mode,
    frequency: frequency ?? this.frequency,
    startDate: startDate ?? this.startDate,
    firstDue: firstDue ?? this.firstDue,
    target: target ?? this.target,
    initial: initial ?? this.initial,
    periodic: periodic ?? this.periodic,
    targetDate: targetDate ?? this.targetDate,
    periods: periods ?? this.periods,
    anchorDay: anchorDay,
    customDates: customDates,
    rhythm: rhythm ?? this.rhythm,
  );
}

class SimulationResult {
  SimulationResult({
    required this.input,
    required List<PlannedInstallment> installments,
    required this.periodicAmount,
    required Set<SimulationWarning> warnings,
    required List<String> assumptions,
    int? eligiblePeriods,
  }) : eligiblePeriods = eligiblePeriods ?? installments.length,
       installments = List.unmodifiable(installments),
       warnings = Set.unmodifiable(warnings),
       assumptions = List.unmodifiable(assumptions);

  final SimulationInput input;
  final List<PlannedInstallment> installments;

  /// P : contribution par période (la dernière peut être inférieure).
  final int periodicAmount;
  final Set<SimulationWarning> warnings;
  final List<String> assumptions;

  /// N : nombre d'échéances admissibles (peut dépasser le nombre d'échéances non nulles).
  final int eligiblePeriods;

  SimulationMode get mode => input.mode;
  int get initial => input.initial;
  int get periods => installments.length;
  int get totalContributions => installments.fold(0, (s, i) => s + i.amount);
  int get finalCapital => initial + totalContributions;
  CivilDate? get lastDate => installments.isEmpty ? null : installments.last.dueDate;
  bool get alreadyReached => warnings.contains(SimulationWarning.alreadyReached);

  /// Plus petit et plus grand versement prévu (égaux pour un rythme régulier hors dernier versement).
  int get minAmount => installments.isEmpty ? 0 : installments.map((i) => i.amount).reduce((a, b) => a < b ? a : b);
  int get maxAmount => installments.isEmpty ? 0 : installments.map((i) => i.amount).reduce((a, b) => a > b ? a : b);
  bool get isVariable => !input.rhythm.isRegular;

  /// Montant cible du plan (mode capital : capital final).
  int get target => mode == SimulationMode.capital ? finalCapital : input.target;
}

void _checkCommon(SimulationInput i) {
  checkAmount('épargne initiale', i.initial, allowZero: true);
  i.rhythm.validate();
  if (i.firstDue < i.startDate) {
    throw const InvalidDateOrderError('Le 1er versement ne peut pas être prévu avant le début de l’épargne.');
  }
}

List<PlannedInstallment> _build(
  List<CivilDate> dates,
  int initial,
  int Function(int k, int remainingToPlace) amountAt, {
  int? cap,
}) {
  final out = <PlannedInstallment>[];
  var cumulative = initial;
  var placed = 0;
  for (var k = 0; k < dates.length; k++) {
    final remaining = cap == null ? -1 : cap - placed;
    if (cap != null && remaining <= 0) break;
    final a = amountAt(k, remaining);
    if (a <= 0) continue; // on omet les échéances nulles
    placed += a;
    cumulative += a;
    out.add(PlannedInstallment(sequence: out.length + 1, dueDate: dates[k], amount: a, cumulative: cumulative));
  }
  return out;
}

int ceilDiv(int a, int b) => (a + b - 1) ~/ b;

List<String> _assumptions(SimulationInput i) => [
  'Aucun intérêt, frais ni rendement n’est pris en compte.',
  'Versements prévus selon une fréquence ${i.frequency.label.toLowerCase()}, sur le calendrier réel.',
  'Début de l’épargne le ${DateFormatFr.dmy(i.startDate)} ; 1er versement prévu le ${DateFormatFr.dmy(i.firstDue)}.',
  if (!i.rhythm.isRegular) 'Rythme : ${i.rhythm.describe()}.',
  if (i.rhythm.kind == RhythmKind.proportional)
    'Prévision fondée sur les revenus que vous avez indiqués : ils ne sont jamais considérés comme garantis.',
  if (i.initial > 0) 'L’épargne initiale est comptée une seule fois.',
  'Simulation indicative : aucun argent n’est déplacé.',
];

/// Mode 1 : combien épargner par période pour atteindre G à la date limite.
SimulationResult simulateAmount(SimulationInput input) {
  _checkCommon(input);
  checkAmount('montant cible', input.target);
  final targetDate = input.targetDate;
  if (targetDate == null) {
    throw const InvalidDateOrderError('Indiquez la date à laquelle vous voulez atteindre l’objectif.');
  }
  final remaining = input.target - input.initial;
  final warnings = <SimulationWarning>{};
  if (remaining <= 0) {
    warnings.add(SimulationWarning.alreadyReached);
    return SimulationResult(
      input: input,
      installments: const [],
      periodicAmount: 0,
      warnings: warnings,
      assumptions: _assumptions(input),
    );
  }
  if (targetDate < input.startDate) {
    throw const InvalidDateOrderError('La date objectif doit suivre le début de l’épargne.');
  }
  if (input.rhythm.kind == RhythmKind.proportional) {
    throw const InvalidDateOrderError('Le rythme selon vos revenus fixe le montant : choisissez « Fixer un montant ».');
  }
  final dates = generateDates(input.schedule, targetDate);
  final n = dates.length;
  if (n == 0) throw WindowTooShortError(firstDue: input.firstDue, targetDate: targetDate);
  if (input.rhythm.isWeighted) {
    final amounts = distributeByWeight(remaining, [for (var k = 0; k < n; k++) input.rhythm.weight(k, dates[k])]);
    final inst = _build(dates, input.initial, (k, _) => amounts[k]);
    if (inst.length < n) warnings.add(SimulationWarning.fewerInstallmentsThanPeriods);
    return SimulationResult(
      input: input,
      installments: inst,
      periodicAmount: inst.isEmpty ? 0 : inst.first.amount,
      warnings: warnings,
      assumptions: _assumptions(input),
      eligiblePeriods: n,
    );
  }
  final p = ceilDiv(remaining, n);
  final inst = _build(dates, input.initial, (k, rem) => rem < p ? rem : p, cap: remaining);
  if (inst.isNotEmpty && inst.last.amount < p) warnings.add(SimulationWarning.lastInstallmentSmaller);
  if (inst.length < n) warnings.add(SimulationWarning.fewerInstallmentsThanPeriods);
  return SimulationResult(
    input: input,
    installments: inst,
    periodicAmount: p,
    warnings: warnings,
    assumptions: _assumptions(input),
    eligiblePeriods: n,
  );
}

/// Mode 2 : combien de temps avec P par période.
SimulationResult simulateDuration(SimulationInput input) {
  _checkCommon(input);
  checkAmount('montant cible', input.target);
  checkAmount('montant par période', input.periodic, allowZero: true);
  final remaining = input.target - input.initial;
  final warnings = <SimulationWarning>{};
  if (remaining <= 0) {
    warnings.add(SimulationWarning.alreadyReached);
    return SimulationResult(
      input: input,
      installments: const [],
      periodicAmount: input.periodic,
      warnings: warnings,
      assumptions: _assumptions(input),
    );
  }
  if (input.rhythm.isWeighted) {
    throw const InvalidDateOrderError('Ce rythme se calcule pour une date objectif : choisissez « Fixer une date ».');
  }
  if (input.rhythm.kind == RhythmKind.proportional) {
    final dates = generateCount(input.schedule, EngineLimits.maxInstallments);
    final inst = _build(dates, input.initial, (k, rem) {
      final a = input.rhythm.proportionalAmount(dates[k]);
      return a < rem ? a : rem;
    }, cap: remaining);
    final placed = inst.fold<int>(0, (s, i) => s + i.amount);
    if (placed < remaining) throw TooManyInstallmentsError(EngineLimits.maxInstallments + 1);
    return SimulationResult(
      input: input,
      installments: inst,
      periodicAmount: inst.isEmpty ? 0 : inst.first.amount,
      warnings: warnings,
      assumptions: _assumptions(input),
    );
  }
  if (input.periodic <= 0) throw const ZeroContributionError();
  final n = ceilDiv(remaining, input.periodic);
  if (n > EngineLimits.maxInstallments) throw TooManyInstallmentsError(n);
  final dates = generateCount(input.schedule, n);
  final p = input.periodic;
  final inst = _build(dates, input.initial, (k, rem) => rem < p ? rem : p, cap: remaining);
  if (inst.isNotEmpty && inst.last.amount < p) warnings.add(SimulationWarning.lastInstallmentSmaller);
  return SimulationResult(
    input: input,
    installments: inst,
    periodicAmount: p,
    warnings: warnings,
    assumptions: _assumptions(input),
  );
}

/// Mode 3 : capital = A + N × P, sans aucun rendement.
SimulationResult simulateCapital(SimulationInput input) {
  _checkCommon(input);
  checkAmount('montant par période', input.periodic, allowZero: true);
  final List<CivilDate> dates;
  if (input.periods != null) {
    if (input.periods! < 0) throw InvalidAmountError('nombre de périodes', input.periods!);
    dates = generateCount(input.schedule, input.periods!);
  } else {
    final td = input.targetDate;
    if (td == null) throw const InvalidDateOrderError('Indiquez jusqu’à quand vous épargnez, ou une durée.');
    if (td < input.startDate) {
      throw const InvalidDateOrderError('La date de fin doit suivre le début de l’épargne.');
    }
    dates = generateDates(input.schedule, td);
  }
  final warnings = <SimulationWarning>{};
  if (input.periodic == 0) warnings.add(SimulationWarning.zeroContribution);
  final total = BigInt.from(dates.length) * BigInt.from(input.periodic) + BigInt.from(input.initial);
  if (total > BigInt.from(EngineLimits.maxAmountMinor)) {
    throw AmountOutOfBoundsError('capital final', total > BigInt.from(1 << 62) ? -1 : total.toInt());
  }
  final p = input.periodic;
  final inst = _build(dates, input.initial, (k, _) => p);
  return SimulationResult(
    input: input,
    installments: inst,
    periodicAmount: p,
    warnings: warnings,
    assumptions: _assumptions(input),
    eligiblePeriods: dates.length,
  );
}

SimulationResult simulate(SimulationInput input) => switch (input.mode) {
  SimulationMode.amount => simulateAmount(input),
  SimulationMode.duration => simulateDuration(input),
  SimulationMode.capital => simulateCapital(input),
};
