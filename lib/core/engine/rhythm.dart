/// Rythmes de versements (lot P1) : régulier, progressif, saisonnier, proportionnel aux revenus déclarés.
///
/// Les montants restent des prévisions : somme exacte des versements prévus, aucun prélèvement. Le rythme
/// proportionnel ne s'appuie que sur des revenus renseignés volontairement et ne les tient jamais pour garantis.
library;

import 'dart:convert';

import '../dates/civil_date.dart';
import 'engine_errors.dart';

enum RhythmKind {
  regular('regular', 'Régulier'),
  progressive('progressive', 'Progressif'),
  seasonal('seasonal', 'Saisonnier'),
  proportional('proportional', 'Selon mes revenus');

  const RhythmKind(this.id, this.label);
  final String id;
  final String label;
  static RhythmKind byId(String id) => values.firstWhere((k) => k.id == id, orElse: () => regular);
}

const monthsShortFr = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

class PlanRhythm {
  const PlanRhythm._({
    required this.kind,
    this.stepBp = 0,
    this.offset = 0,
    this.highMonths = const {},
    this.highPct = 200,
    this.lowMonths = const {},
    this.lowPct = 50,
    this.rateBp = 0,
    this.monthlyIncome = const [],
  });

  static const regular = PlanRhythm._(kind: RhythmKind.regular);

  /// Hausse de [stepBp] points de base à chaque versement (500 = +5 %). [offset] : versements déjà passés
  /// lors d'un réajustement, pour que la progression reprenne là où elle en était.
  factory PlanRhythm.progressive({required int stepBp, int offset = 0}) =>
      PlanRhythm._(kind: RhythmKind.progressive, stepBp: stepBp, offset: offset);

  /// Mois forts (×[highPct] %) et mois creux (×[lowPct] %, 0 = pause), mois numérotés de 1 à 12.
  factory PlanRhythm.seasonal({
    Set<int> highMonths = const {},
    int highPct = 200,
    Set<int> lowMonths = const {},
    int lowPct = 50,
  }) => PlanRhythm._(
    kind: RhythmKind.seasonal,
    highMonths: Set.unmodifiable(highMonths),
    highPct: highPct,
    lowMonths: Set.unmodifiable(lowMonths),
    lowPct: lowPct,
  );

  /// [rateBp] des revenus déclarés pour chaque mois ([monthlyIncome] : 12 montants, janvier à décembre).
  factory PlanRhythm.proportional({required int rateBp, required List<int> monthlyIncome}) =>
      PlanRhythm._(kind: RhythmKind.proportional, rateBp: rateBp, monthlyIncome: List.unmodifiable(monthlyIncome));

  final RhythmKind kind;
  final int stepBp;
  final int offset;
  final Set<int> highMonths;
  final int highPct;
  final Set<int> lowMonths;
  final int lowPct;
  final int rateBp;
  final List<int> monthlyIncome;

  bool get isRegular => kind == RhythmKind.regular;

  /// Montants pondérés (progressif, saisonnier) : à calculer pour une date objectif.
  bool get isWeighted => kind == RhythmKind.progressive || kind == RhythmKind.seasonal;

  static const maxStepBp = 2000;

  void validate() {
    switch (kind) {
      case RhythmKind.regular:
        return;
      case RhythmKind.progressive:
        if (stepBp <= 0 || stepBp > maxStepBp) throw InvalidAmountError('hausse par versement', stepBp);
      case RhythmKind.seasonal:
        if (highMonths.intersection(lowMonths).isNotEmpty) {
          throw const InvalidDateOrderError('Un mois ne peut pas être à la fois fort et creux.');
        }
        if ([...highMonths, ...lowMonths].any((m) => m < 1 || m > 12)) {
          throw const InvalidDateOrderError('Mois invalide.');
        }
        if (highPct < 100 || highPct > 500) throw InvalidAmountError('coefficient des mois forts', highPct);
        if (lowPct < 0 || lowPct > 100) throw InvalidAmountError('coefficient des mois creux', lowPct);
        if (highMonths.isEmpty && lowMonths.isEmpty) {
          throw const InvalidDateOrderError('Choisissez au moins un mois fort ou un mois creux.');
        }
      case RhythmKind.proportional:
        if (rateBp <= 0 || rateBp > 10000) throw InvalidAmountError('part des revenus', rateBp);
        if (monthlyIncome.length != 12 || monthlyIncome.any((v) => v < 0)) {
          throw const InvalidDateOrderError('Indiquez vos revenus pour chaque mois (0 si aucun).');
        }
        if (monthlyIncome.every((v) => v == 0)) throw const ZeroContributionError();
    }
  }

  /// Poids (>= 0) du versement d'indice [k] de la version, dû le [due].
  BigInt weight(int k, CivilDate due) {
    switch (kind) {
      case RhythmKind.progressive:
        var w = BigInt.from(1000000);
        for (var i = 0; i < offset + k; i++) {
          w += w * BigInt.from(stepBp) ~/ BigInt.from(10000);
        }
        return w;
      case RhythmKind.seasonal:
        final m = due.month;
        final pct = highMonths.contains(m) ? highPct : (lowMonths.contains(m) ? lowPct : 100);
        return BigInt.from(pct);
      case RhythmKind.regular:
      case RhythmKind.proportional:
        return BigInt.one;
    }
  }

  /// Poids de chaque versement de la version (calcul linéaire).
  List<BigInt> weightsFor(List<CivilDate> dates) {
    if (kind != RhythmKind.progressive) return [for (var k = 0; k < dates.length; k++) weight(k, dates[k])];
    var w = weight(0, dates.isEmpty ? CivilDate(2000, 1, 1) : dates.first);
    final out = <BigInt>[];
    for (var k = 0; k < dates.length; k++) {
      if (k > 0) w += w * BigInt.from(stepBp) ~/ BigInt.from(10000);
      out.add(w);
    }
    return out;
  }

  /// Rythme proportionnel : montant prévu pour un versement dû le [due].
  int proportionalAmount(CivilDate due) => monthlyIncome[due.month - 1] * rateBp ~/ 10000;

  /// Même rythme après [passed] versements écoulés (réajustement).
  PlanRhythm shifted(int passed) =>
      kind == RhythmKind.progressive ? PlanRhythm.progressive(stepBp: stepBp, offset: offset + passed) : this;

  String describe() {
    String months(Set<int> s) => ([...s]..sort()).map((m) => monthsShortFr[m - 1]).join(', ');
    String pct(int bp) => '${(bp / 100).toStringAsFixed(bp % 100 == 0 ? 0 : 1).replaceAll('.', ',')} %';
    return switch (kind) {
      RhythmKind.regular => 'Même montant à chaque versement',
      RhythmKind.progressive => 'Hausse de ${pct(stepBp)} à chaque versement',
      RhythmKind.seasonal => [
        if (highMonths.isNotEmpty)
          '×${(highPct / 100).toStringAsFixed(highPct % 100 == 0 ? 0 : 1).replaceAll('.', ',')} en ${months(highMonths)}',
        if (lowMonths.isNotEmpty) '${lowPct == 0 ? 'pause' : '$lowPct %'} en ${months(lowMonths)}',
      ].join(' ; '),
      RhythmKind.proportional => '${pct(rateBp)} de vos revenus déclarés (non garantis)',
    };
  }

  String toJson() => jsonEncode({
    'kind': kind.id,
    if (kind == RhythmKind.progressive) ...{'stepBp': stepBp, 'offset': offset},
    if (kind == RhythmKind.seasonal) ...{
      'high': ([...highMonths]..sort()),
      'highPct': highPct,
      'low': ([...lowMonths]..sort()),
      'lowPct': lowPct,
    },
    if (kind == RhythmKind.proportional) ...{'rateBp': rateBp, 'income': monthlyIncome},
  });

  static PlanRhythm fromJson(String? s) {
    if (s == null || s.isEmpty) return regular;
    final m = jsonDecode(s) as Map<String, dynamic>;
    final r = switch (RhythmKind.byId(m['kind'] as String? ?? '')) {
      RhythmKind.regular => regular,
      RhythmKind.progressive => PlanRhythm.progressive(stepBp: m['stepBp'] as int, offset: m['offset'] as int? ?? 0),
      RhythmKind.seasonal => PlanRhythm.seasonal(
        highMonths: {...(m['high'] as List).cast<int>()},
        highPct: m['highPct'] as int,
        lowMonths: {...(m['low'] as List).cast<int>()},
        lowPct: m['lowPct'] as int,
      ),
      RhythmKind.proportional => PlanRhythm.proportional(
        rateBp: m['rateBp'] as int,
        monthlyIncome: (m['income'] as List).cast<int>(),
      ),
    };
    r.validate();
    return r;
  }

  @override
  bool operator ==(Object other) => other is PlanRhythm && other.toJson() == toJson();

  @override
  int get hashCode => toJson().hashCode;
}

/// Répartit exactement [total] selon des poids entiers, par multiples de [unit] (si possible) ;
/// méthode du plus fort reste ; le reliquat inférieur à [unit] va au dernier versement de poids non nul.
List<int> distributeByWeight(int total, List<BigInt> weights, {int unit = 100}) {
  final w = weights.fold<BigInt>(BigInt.zero, (a, b) => a + b);
  if (w == BigInt.zero) throw const ZeroContributionError();
  final positive = weights.where((x) => x > BigInt.zero).length;
  final u = total >= unit * positive ? unit : 1;
  final units = BigInt.from(total ~/ u);
  final leftover = total - (total ~/ u) * u;
  final base = <BigInt>[];
  final rem = <BigInt>[];
  for (final x in weights) {
    base.add(units * x ~/ w);
    rem.add(units * x % w);
  }
  var missing = units - base.fold<BigInt>(BigInt.zero, (a, b) => a + b);
  final order = [for (var i = 0; i < weights.length; i++) i]
    ..sort((a, b) {
      final c = rem[b].compareTo(rem[a]);
      return c != 0 ? c : a.compareTo(b);
    });
  for (final i in order) {
    if (missing == BigInt.zero) break;
    if (weights[i] == BigInt.zero) continue;
    base[i] += BigInt.one;
    missing -= BigInt.one;
  }
  final out = [for (final b in base) b.toInt() * u];
  final last = weights.lastIndexWhere((x) => x > BigInt.zero);
  out[last] += leftover;
  return out;
}
