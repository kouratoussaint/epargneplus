/// Budget mensuel et répartition entre projets (lot P1).
///
/// Règles (spécification 02-calculs) : budget disponible déclaré volontairement après les dépenses
/// essentielles ; somme des allocations <= budget ; priorités choisies ; confirmation de l'utilisateur ;
/// aucun plan imposé, aucun prélèvement : une allocation est une intention, seuls les versements déclarés
/// constituent l'épargne réelle. Montants en unités mineures (entiers), sommes exactes.
library;

import '../dates/civil_date.dart';

/// Ce dont un projet a besoin pour le mois.
class BudgetNeed {
  const BudgetNeed({
    required this.projectId,
    required this.name,
    required this.priorityRank,
    required this.dueThisMonth,
    required this.remainingToTarget,
    this.nextDue,
  }) : assert(dueThisMonth >= 0 && remainingToTarget >= 0);

  final String projectId;
  final String name;

  /// 2 = haute, 1 = normale, 0 = faible.
  final int priorityRank;

  /// Reste prévu jusqu'à la fin du mois (versements prévus en retard compris), non encore couvert.
  final int dueThisMonth;

  /// Reste à épargner pour atteindre l'objectif : plafond de toute allocation.
  final int remainingToTarget;

  /// Prochain versement prévu (départage à priorité égale : le plus proche d'abord).
  final CivilDate? nextDue;
}

enum BudgetErrorCode { negativeBudget, negativeAllocation, overBudget, overTarget, unknownProject }

class BudgetError implements Exception {
  const BudgetError(this.code, this.message, {this.projectId});
  final BudgetErrorCode code;
  final String message;
  final String? projectId;
  @override
  String toString() => 'BudgetError($code): $message';
}

/// Répartition proposée ou saisie : montant par projet, total, reste non réparti.
class BudgetSplit {
  BudgetSplit(this.available, Map<String, int> allocations) : allocations = Map.unmodifiable(allocations);
  final int available;
  final Map<String, int> allocations;
  int get allocated => allocations.values.fold(0, (a, b) => a + b);
  int get unallocated => available - allocated;
}

abstract final class BudgetPlanner {
  /// Poids de priorité pour répartir le surplus (haute 3, normale 2, faible 1).
  static int weight(int rank) => rank.clamp(0, 2) + 1;

  /// Disponible = revenus − dépenses essentielles (jamais négatif).
  static int availableFrom({required int income, required int essentials}) =>
      income - essentials < 0 ? 0 : income - essentials;

  /// Ordre de service : priorité décroissante, prochain versement le plus proche, puis nom et identifiant.
  static List<BudgetNeed> ordered(Iterable<BudgetNeed> needs) {
    final l = [...needs];
    l.sort((a, b) {
      final p = b.priorityRank.compareTo(a.priorityRank);
      if (p != 0) return p;
      final ad = a.nextDue, bd = b.nextDue;
      if (ad != null && bd != null && ad != bd) return ad.compareTo(bd);
      if (ad == null && bd != null) return 1;
      if (ad != null && bd == null) return -1;
      final n = a.name.compareTo(b.name);
      return n != 0 ? n : a.projectId.compareTo(b.projectId);
    });
    return l;
  }

  /// Répartition assistée :
  /// 1. couvre les versements prévus du mois, projet par projet dans l'ordre des priorités ;
  /// 2. s'il reste de l'argent et que [spreadSurplus] est vrai, le répartit au prorata des poids de priorité
  ///    entre les projets qui n'ont pas atteint leur objectif, par multiples de [step] (arrondi vers le bas) ;
  ///    le reliquat inférieur à [step] reste non réparti.
  /// Le résultat respecte toujours : total <= disponible et allocation <= reste à épargner.
  static BudgetSplit assist(int available, List<BudgetNeed> needs, {bool spreadSurplus = true, int step = 100}) {
    if (available < 0) throw const BudgetError(BudgetErrorCode.negativeBudget, 'Le budget ne peut pas être négatif.');
    assert(step > 0);
    final alloc = <String, int>{for (final n in needs) n.projectId: 0};
    final cap = <String, int>{for (final n in needs) n.projectId: n.remainingToTarget};
    var left = available;

    for (final n in ordered(needs)) {
      if (left == 0) break;
      final give = _min3(n.dueThisMonth, cap[n.projectId]!, left);
      alloc[n.projectId] = alloc[n.projectId]! + give;
      cap[n.projectId] = cap[n.projectId]! - give;
      left -= give;
    }

    if (spreadSurplus) {
      // Tours successifs : un projet plafonné libère sa part pour les suivants.
      while (left >= step) {
        final open = ordered(needs).where((n) => cap[n.projectId]! > 0).toList();
        if (open.isEmpty) break;
        final totalWeight = open.fold<int>(0, (s, n) => s + weight(n.priorityRank));
        var distributed = 0;
        for (final n in open) {
          final share = (left * weight(n.priorityRank)) ~/ totalWeight;
          final rounded = share - share % step;
          final give = rounded < cap[n.projectId]! ? rounded : cap[n.projectId]!;
          if (give <= 0) continue;
          alloc[n.projectId] = alloc[n.projectId]! + give;
          cap[n.projectId] = cap[n.projectId]! - give;
          distributed += give;
        }
        left -= distributed;
        if (distributed == 0) {
          // Parts trop petites pour un pas entier : un pas au premier projet ouvert dans l'ordre.
          final n = open.first;
          final give = _min3(step, cap[n.projectId]!, left);
          alloc[n.projectId] = alloc[n.projectId]! + give;
          cap[n.projectId] = cap[n.projectId]! - give;
          left -= give;
          if (give == 0) break;
        }
      }
    }
    alloc.removeWhere((_, v) => v == 0);
    return BudgetSplit(available, alloc);
  }

  /// Contrôle d'une répartition saisie ou modifiée par l'utilisateur.
  static void validate(int available, Map<String, int> allocations, List<BudgetNeed> needs) {
    if (available < 0) throw const BudgetError(BudgetErrorCode.negativeBudget, 'Le budget ne peut pas être négatif.');
    final byId = {for (final n in needs) n.projectId: n};
    var total = 0;
    for (final e in allocations.entries) {
      final n = byId[e.key];
      if (n == null) {
        throw BudgetError(BudgetErrorCode.unknownProject, 'Projet inconnu dans la répartition.', projectId: e.key);
      }
      if (e.value < 0) {
        throw BudgetError(BudgetErrorCode.negativeAllocation, 'Un montant ne peut pas être négatif.', projectId: e.key);
      }
      if (e.value > n.remainingToTarget) {
        throw BudgetError(
          BudgetErrorCode.overTarget,
          'Montant supérieur à ce qu’il reste à épargner pour « ${n.name} ».',
          projectId: e.key,
        );
      }
      total += e.value;
    }
    if (total > available) {
      throw const BudgetError(BudgetErrorCode.overBudget, 'La répartition dépasse le budget disponible.');
    }
  }

  static int _min3(int a, int b, int c) => a < b ? (a < c ? a : c) : (b < c ? b : c);
}
