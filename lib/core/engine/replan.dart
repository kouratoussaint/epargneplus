import '../dates/civil_date.dart';
import 'engine_errors.dart';
import 'rhythm.dart';
import 'schedule.dart';
import 'simulation.dart';

/// Spécification d'un plan (version courante d'un projet).
class PlanSpec {
  const PlanSpec({
    required this.mode,
    required this.frequency,
    required this.startDate,
    required this.firstDue,
    required this.anchorDay,
    required this.amount,
    this.targetDate,
    this.customDates,
    this.rhythm = PlanRhythm.regular,
  });

  final SimulationMode mode;
  final Frequency frequency;
  final CivilDate startDate;
  final CivilDate firstDue;
  final int anchorDay;

  /// P : contribution par période de la version.
  final int amount;
  final CivilDate? targetDate;
  final List<CivilDate>? customDates;

  /// Rythme de la version : conservé par les réajustements (progression reprise où elle en était).
  final PlanRhythm rhythm;

  Schedule get schedule =>
      Schedule(frequency: frequency, firstDue: firstDue, anchorDay: anchorDay, customDates: customDates);
}

enum ReplanPolicy {
  keepDate('Conserver la date'),
  keepAmount('Conserver le montant'),
  custom('Personnaliser');

  const ReplanPolicy(this.label);
  final String label;
}

class ReplanProposal {
  const ReplanProposal({
    required this.policy,
    required this.result,
    required this.oldAmount,
    required this.oldEnd,
    required this.netAtReplan,
  });

  final ReplanPolicy policy;
  final SimulationResult result;
  final int oldAmount;
  final CivilDate? oldEnd;

  /// Net déclaré au moment du réajustement : base de la nouvelle version.
  final int netAtReplan;

  int get newAmount => result.periodicAmount;
  CivilDate? get newEnd => result.lastDate;
  int get amountDifference => newAmount - oldAmount;
  int? get daysDifference => (oldEnd == null || newEnd == null) ? null : oldEnd!.daysUntil(newEnd!);
  bool get reached => result.alreadyReached;
}

/// Réajuste un plan après opérations. Le calendrier historique n'est jamais réécrit :
/// la nouvelle version ne contient que des échéances strictement postérieures à [asOf].
ReplanProposal replan({
  required int target,
  required int net,
  required PlanSpec current,
  required CivilDate? currentEnd,
  required ReplanPolicy policy,
  required CivilDate asOf,
  int? customAmount,
  CivilDate? customTargetDate,
  Frequency? customFrequency,
}) {
  checkAmount('montant cible', target);
  final safeNet = net < 0 ? 0 : net;
  SimulationResult result;
  switch (policy) {
    case ReplanPolicy.keepDate:
      final td = current.targetDate ?? currentEnd;
      if (td == null) {
        throw const InvalidDateOrderError('Ce plan n’a pas de date objectif à conserver.');
      }
      final idx = firstIndexAfter(current.schedule, asOf);
      final firstDue = current.frequency == Frequency.custom
          ? (idx < current.customDates!.length ? current.customDates![idx] : td.addDays(1))
          : current.schedule.dateAt(idx);
      if (td <= asOf && net < target) {
        // Date cible dépassée : proposer une nouvelle date, jamais imposer un effort.
        throw WindowTooShortError(firstDue: firstDue, targetDate: td);
      }
      final rhythm = current.rhythm.kind == RhythmKind.proportional ? PlanRhythm.regular : current.rhythm.shifted(idx);
      result = simulateAmount(
        SimulationInput(
          mode: SimulationMode.amount,
          frequency: current.frequency,
          startDate: asOf,
          firstDue: firstDue,
          anchorDay: current.anchorDay,
          customDates: current.customDates?.where((d) => d > asOf).toList(),
          target: target,
          initial: safeNet,
          targetDate: td,
          rhythm: rhythm,
        ),
      );
    case ReplanPolicy.keepAmount:
      if (current.rhythm.isWeighted) {
        throw const InvalidDateOrderError('Ce rythme se réajuste en conservant la date ou en personnalisant.');
      }
      final idx = firstIndexAfter(current.schedule, asOf);
      final freq = current.frequency == Frequency.custom ? Frequency.monthly : current.frequency;
      final firstDue = current.frequency == Frequency.custom
          ? Schedule.defaultFirstDue(asOf, freq)
          : current.schedule.dateAt(idx);
      result = simulateDuration(
        SimulationInput(
          mode: SimulationMode.duration,
          frequency: freq,
          startDate: asOf,
          firstDue: firstDue,
          anchorDay: current.frequency == Frequency.custom ? null : current.anchorDay,
          target: target,
          initial: safeNet,
          periodic: current.amount,
          rhythm: current.rhythm.kind == RhythmKind.proportional ? current.rhythm : PlanRhythm.regular,
        ),
      );
    case ReplanPolicy.custom:
      final freq = customFrequency ?? current.frequency;
      if (freq == Frequency.custom) {
        throw const InvalidDateOrderError('Choisissez une fréquence régulière pour personnaliser.');
      }
      final sameRhythm = freq == current.frequency;
      final firstDue = sameRhythm
          ? current.schedule.dateAt(firstIndexAfter(current.schedule, asOf))
          : Schedule.defaultFirstDue(asOf, freq);
      final anchor = sameRhythm ? current.anchorDay : null;
      if (customAmount != null) {
        result = simulateDuration(
          SimulationInput(
            mode: SimulationMode.duration,
            frequency: freq,
            startDate: asOf,
            firstDue: firstDue,
            anchorDay: anchor,
            target: target,
            initial: safeNet,
            periodic: customAmount,
          ),
        );
      } else {
        final td = customTargetDate ?? current.targetDate ?? currentEnd;
        if (td == null) throw const InvalidDateOrderError('Indiquez un montant ou une date objectif.');
        if (td <= asOf && net < target) throw WindowTooShortError(firstDue: firstDue, targetDate: td);
        final rhythm = !current.rhythm.isWeighted
            ? PlanRhythm.regular
            : (sameRhythm ? current.rhythm.shifted(firstIndexAfter(current.schedule, asOf)) : current.rhythm);
        result = simulateAmount(
          SimulationInput(
            mode: SimulationMode.amount,
            frequency: freq,
            startDate: asOf,
            firstDue: firstDue,
            anchorDay: anchor,
            target: target,
            initial: safeNet,
            targetDate: td,
            rhythm: rhythm,
          ),
        );
      }
  }
  return ReplanProposal(
    policy: policy,
    result: result,
    oldAmount: current.amount,
    oldEnd: currentEnd,
    netAtReplan: safeNet,
  );
}
