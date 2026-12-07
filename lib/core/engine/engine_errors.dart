import '../dates/civil_date.dart';
import '../dates/date_format_fr.dart';

/// Bornes métier : au-delà, erreur explicite, jamais de troncature.
abstract final class EngineLimits {
  static const int maxAmountMinor = 1000000000000; // 1 000 000 000 000
  static const int maxInstallments = 3660;
}

/// Erreurs typées du moteur de calcul.
sealed class EngineError implements Exception {
  const EngineError();
  String get message;
  @override
  String toString() => '$runtimeType: $message';
}

class InvalidAmountError extends EngineError {
  const InvalidAmountError(this.field, this.value);
  final String field;
  final int value;
  @override
  String get message => 'Montant invalide pour « $field » : $value';
}

class AmountOutOfBoundsError extends EngineError {
  const AmountOutOfBoundsError(this.field, this.value);
  final String field;
  final int value;
  @override
  String get message => 'Montant hors bornes pour « $field » (max ${EngineLimits.maxAmountMinor}).';
}

class TooManyInstallmentsError extends EngineError {
  const TooManyInstallmentsError(this.count);
  final int count;
  @override
  String get message => 'Plan trop long : $count échéances (max ${EngineLimits.maxInstallments}).';
}

/// Aucune échéance admissible avant la date cible alors qu'il reste à épargner.
class WindowTooShortError extends EngineError {
  const WindowTooShortError({required this.firstDue, required this.targetDate});
  final CivilDate firstDue;
  final CivilDate targetDate;
  @override
  String get message =>
      'Aucun versement possible avant la date objectif : choisissez une date objectif plus lointaine '
      'ou un 1er versement plus tôt.';
}

class ZeroContributionError extends EngineError {
  const ZeroContributionError();
  @override
  String get message => 'Le montant par période doit être supérieur à zéro pour atteindre l’objectif.';
}

class InvalidDateOrderError extends EngineError {
  const InvalidDateOrderError(this.detail);
  final String detail;
  @override
  String get message => detail;
}

class DuplicateCustomDatesError extends EngineError {
  const DuplicateCustomDatesError(this.duplicates);
  final List<CivilDate> duplicates;
  @override
  String get message => 'Dates personnalisées en double : ${duplicates.map(DateFormatFr.dmy).join(', ')}';
}

class EmptyScheduleError extends EngineError {
  const EmptyScheduleError();
  @override
  String get message => 'Aucune date personnalisée fournie.';
}

/// Erreurs du registre d'opérations.
class LedgerError extends EngineError {
  const LedgerError(this.code, this.message);
  final LedgerErrorCode code;
  @override
  final String message;
}

enum LedgerErrorCode {
  nonPositiveAmount,
  futureDate,
  beforeProjectStart,
  insufficientBalance,
  negativeBalanceInHistory,
  alreadyReversed,
  reversalOfReversal,
  unknownEntry,
  amountOutOfBounds,
}

void checkAmount(String field, int v, {bool allowZero = false}) {
  if (v < 0 || (!allowZero && v == 0)) throw InvalidAmountError(field, v);
  if (v > EngineLimits.maxAmountMinor) throw AmountOutOfBoundsError(field, v);
}
