import '../dates/civil_date.dart';
import 'engine_errors.dart';

enum Frequency {
  daily('daily', 'Quotidienne', 'jour', 'jours'),
  weekly('weekly', 'Hebdomadaire', 'semaine', 'semaines'),
  biweekly('biweekly', 'Toutes les deux semaines', 'quinzaine', 'quinzaines'),
  monthly('monthly', 'Mensuelle', 'mois', 'mois'),
  quarterly('quarterly', 'Trimestrielle', 'trimestre', 'trimestres'),
  yearly('yearly', 'Annuelle', 'an', 'ans'),
  custom('custom', 'Dates personnalisées', 'versement', 'versements');

  const Frequency(this.id, this.label, this.unitSingular, this.unitPlural);
  final String id;
  final String label;
  final String unitSingular;
  final String unitPlural;

  static Frequency byId(String id) => values.firstWhere((f) => f.id == id, orElse: () => throw ArgumentError(id));

  /// « par mois », « par semaine »…
  String get perPeriod => switch (this) {
    Frequency.daily => 'par jour',
    Frequency.weekly => 'par semaine',
    Frequency.biweekly => 'toutes les deux semaines',
    Frequency.monthly => 'par mois',
    Frequency.quarterly => 'par trimestre',
    Frequency.yearly => 'par an',
    Frequency.custom => 'par versement',
  };

  bool get isMonthBased => this == Frequency.monthly || this == Frequency.quarterly || this == Frequency.yearly;

  int get monthsStep => switch (this) {
    Frequency.monthly => 1,
    Frequency.quarterly => 3,
    Frequency.yearly => 12,
    _ => 0,
  };

  int get daysStep => switch (this) {
    Frequency.daily => 1,
    Frequency.weekly => 7,
    Frequency.biweekly => 14,
    _ => 0,
  };
}

/// Calendrier d'échéances : la k-ième date est calculée depuis la première
/// échéance (jamais par itération), ce qui préserve le jour d'ancrage.
class Schedule {
  Schedule({required this.frequency, required this.firstDue, int? anchorDay, List<CivilDate>? customDates})
    : anchorDay = anchorDay ?? firstDue.day,
      customDates = customDates == null ? null : List.unmodifiable(customDates);

  final Frequency frequency;
  final CivilDate firstDue;

  /// Jour d'ancrage pour les fréquences mensuelles (31 -> 28/29 février -> 31 mars).
  final int anchorDay;
  final List<CivilDate>? customDates;

  /// Date de la k-ième échéance (k = 0 pour la première).
  CivilDate dateAt(int k) {
    if (frequency == Frequency.custom) return customDates![k];
    if (frequency.isMonthBased) {
      return firstDue.addMonthsAnchored(k * frequency.monthsStep, anchorDay: anchorDay);
    }
    return firstDue.addDays(k * frequency.daysStep);
  }

  /// Première date par défaut : une période après le départ.
  static CivilDate defaultFirstDue(CivilDate start, Frequency f) {
    if (f.isMonthBased) return start.addMonthsAnchored(f.monthsStep);
    if (f == Frequency.custom) return start;
    return start.addDays(f.daysStep);
  }

  Map<String, Object?> toJson() => {
    'frequency': frequency.id,
    'firstDue': firstDue.toIso(),
    'anchorDay': anchorDay,
    if (customDates != null) 'customDates': customDates!.map((d) => d.toIso()).toList(),
  };
}

/// Valide et trie des dates personnalisées.
/// [dedupe] = true : déduplication explicite (signalée par l'appelant).
List<CivilDate> normalizeCustomDates(List<CivilDate> dates, {bool dedupe = false}) {
  if (dates.isEmpty) throw const EmptyScheduleError();
  final sorted = [...dates]..sort();
  final dups = <CivilDate>[];
  final out = <CivilDate>[];
  for (final d in sorted) {
    if (out.isNotEmpty && out.last == d) {
      if (!dups.contains(d)) dups.add(d);
      continue;
    }
    out.add(d);
  }
  if (dups.isNotEmpty && !dedupe) throw DuplicateCustomDatesError(dups);
  if (out.length > EngineLimits.maxInstallments) {
    throw TooManyInstallmentsError(out.length);
  }
  return out;
}

/// Toutes les échéances <= [limit] (jour cible inclus), sans échéance inventée.
List<CivilDate> generateDates(Schedule schedule, CivilDate limit) {
  if (schedule.frequency == Frequency.custom) {
    final norm = normalizeCustomDates(schedule.customDates ?? const []);
    return List.unmodifiable(norm.where((d) => d <= limit));
  }
  final out = <CivilDate>[];
  for (var k = 0; ; k++) {
    final d = schedule.dateAt(k);
    if (d > limit) break;
    out.add(d);
    if (out.length > EngineLimits.maxInstallments) {
      throw TooManyInstallmentsError(out.length);
    }
  }
  return List.unmodifiable(out);
}

/// Les [count] premières échéances.
List<CivilDate> generateCount(Schedule schedule, int count) {
  if (count > EngineLimits.maxInstallments) throw TooManyInstallmentsError(count);
  if (schedule.frequency == Frequency.custom) {
    final norm = normalizeCustomDates(schedule.customDates ?? const []);
    if (count > norm.length) {
      throw InvalidDateOrderError('Il faut $count dates personnalisées, ${norm.length} fournies.');
    }
    return List.unmodifiable(norm.take(count));
  }
  return List.unmodifiable([for (var k = 0; k < count; k++) schedule.dateAt(k)]);
}

/// Échéances strictement postérieures à [after] et <= [limit].
List<CivilDate> datesAfter(Schedule schedule, CivilDate after, CivilDate limit) =>
    generateDates(schedule, limit).where((d) => d > after).toList(growable: false);

/// Index de la première échéance strictement postérieure à [after].
int firstIndexAfter(Schedule schedule, CivilDate after) {
  if (schedule.frequency == Frequency.custom) {
    final norm = normalizeCustomDates(schedule.customDates ?? const []);
    final i = norm.indexWhere((d) => d > after);
    return i < 0 ? norm.length : i;
  }
  var k = 0;
  // Saut approximatif puis ajustement exact (évite une boucle longue).
  if (schedule.frequency.daysStep > 0) {
    final diff = schedule.firstDue.daysUntil(after);
    if (diff > 0) k = diff ~/ schedule.frequency.daysStep;
  }
  while (k > 0 && schedule.dateAt(k - 1) > after) {
    k--;
  }
  while (schedule.dateAt(k) <= after) {
    k++;
    if (k > EngineLimits.maxInstallments * 4) throw TooManyInstallmentsError(k);
  }
  return k;
}
