import '../../../core/engine/engine.dart';

enum ProjectCategory {
  house('house', 'Maison'),
  vehicle('vehicle', 'Véhicule'),
  education('education', 'Études'),
  travel('travel', 'Voyage'),
  business('business', 'Activité'),
  health('health', 'Santé'),
  family('family', 'Famille / événement'),
  equipment('equipment', 'Équipement'),
  emergency('emergency', 'Urgence'),
  other('other', 'Autre');

  const ProjectCategory(this.id, this.label);
  final String id;
  final String label;
  String get illustrationAsset => 'assets/illustrations/cat_$id.svg';
  static ProjectCategory byId(String id) => values.firstWhere((c) => c.id == id, orElse: () => ProjectCategory.other);
}

enum ProjectPriority {
  low('low', 'Faible', 0),
  normal('normal', 'Normale', 1),
  high('high', 'Haute', 2);

  const ProjectPriority(this.id, this.label, this.rank);
  final String id;
  final String label;
  final int rank;
  static ProjectPriority byId(String id) => values.firstWhere((p) => p.id == id, orElse: () => normal);
}

enum ProjectStatus {
  active('active', 'Actif'),
  paused('paused', 'En pause'),
  reached('reached', 'Atteint'),
  archived('archived', 'Archivé');

  const ProjectStatus(this.id, this.label);
  final String id;
  final String label;
  static ProjectStatus byId(String id) => values.firstWhere((s) => s.id == id);
}

/// Statut affiché : « à revoir » est dérivé (retard), jamais stocké.
enum DisplayStatus { active, toReview, paused, reached, archived }

enum PlanStrategy {
  fixed('fixed', 'Fixe'),
  free('free', 'Libre'),
  custom('custom', 'Personnalisé');

  const PlanStrategy(this.id, this.label);
  final String id;
  final String label;
  static PlanStrategy byId(String id) => values.firstWhere((s) => s.id == id, orElse: () => fixed);
}

class Project {
  const Project({
    required this.id,
    required this.name,
    required this.category,
    required this.illustration,
    required this.note,
    required this.currency,
    required this.target,
    required this.initial,
    required this.initialDate,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.pausedAt,
    this.archivedAt,
  });

  final String id;
  final String name;
  final ProjectCategory category;
  final String illustration;
  final String? note;
  final Currency currency;
  final int target;
  final int initial;
  final CivilDate initialDate;
  final ProjectPriority priority;
  final ProjectStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? pausedAt;
  final DateTime? archivedAt;
}

class PlanVersion {
  const PlanVersion({
    required this.id,
    required this.projectId,
    required this.version,
    required this.mode,
    required this.strategy,
    required this.frequency,
    required this.anchorDay,
    required this.startDate,
    required this.firstDue,
    required this.targetDate,
    required this.amount,
    required this.baseline,
    required this.effectiveAt,
    required this.createdAt,
    required this.reason,
    required this.installments,
    this.rhythm = PlanRhythm.regular,
  });

  final String id;
  final String projectId;
  final int version;
  final SimulationMode mode;
  final PlanStrategy strategy;
  final Frequency frequency;
  final int anchorDay;
  final CivilDate startDate;
  final CivilDate? firstDue;
  final CivilDate? targetDate;
  final int amount;
  final int baseline;
  final CivilDate effectiveAt;
  final DateTime createdAt;
  final String reason;
  final List<PlanInstallment> installments;
  final PlanRhythm rhythm;

  CivilDate? get plannedEnd => installments.isEmpty ? null : installments.last.dueDate;

  PlanSpec toSpec() => PlanSpec(
    mode: mode,
    frequency: frequency,
    startDate: startDate,
    firstDue: firstDue ?? startDate,
    anchorDay: anchorDay,
    amount: amount,
    targetDate: targetDate,
    customDates: frequency == Frequency.custom ? installments.map((i) => i.dueDate).toList() : null,
    rhythm: rhythm,
  );
}

class ReminderRule {
  const ReminderRule({
    required this.id,
    required this.projectId,
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.timezone,
    required this.leadDays,
    required this.notificationId,
  });
  final String id;
  final String projectId;
  final bool enabled;
  final int hour;
  final int minute;
  final String timezone;
  final int leadDays;
  final int notificationId;

  String get localTime => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Vue complète d'un projet à une date : toutes les valeurs dérivées
/// proviennent du moteur unique (aucun solde redondant stocké).
class ProjectSnapshot {
  ProjectSnapshot({
    required this.project,
    required this.plan,
    required this.versions,
    required this.ledger,
    required this.reminder,
    required this.milestones,
    required this.asOf,
  }) : metrics = computeMetrics(
         ledger: ledger,
         target: project.target,
         plan: plan?.installments ?? const [],
         baseline: plan?.baseline ?? project.initial,
         asOf: asOf,
       );

  final Project project;
  final PlanVersion? plan;
  final List<PlanVersion> versions;
  final Ledger ledger;
  final ReminderRule? reminder;
  final Set<int> milestones;
  final CivilDate asOf;
  final ProjectMetrics metrics;

  String get id => project.id;
  Currency get currency => project.currency;
  int get net => ledger.net;
  bool get hasTransactions => ledger.entries.isNotEmpty;

  DisplayStatus get displayStatus {
    switch (project.status) {
      case ProjectStatus.paused:
        return DisplayStatus.paused;
      case ProjectStatus.archived:
        return DisplayStatus.archived;
      case ProjectStatus.reached:
        return DisplayStatus.reached;
      case ProjectStatus.active:
        if (metrics.reached) return DisplayStatus.reached;
        final end = plan?.plannedEnd;
        if (metrics.overdue.isNotEmpty || (end != null && end < asOf)) return DisplayStatus.toReview;
        return DisplayStatus.active;
    }
  }

  /// Date d'échéance prévue (fin du plan courant) et initiale (version 1).
  CivilDate? get plannedEnd => plan?.plannedEnd ?? plan?.targetDate;
  CivilDate? get initialEnd {
    if (versions.isEmpty) return null;
    final v1 = versions.first;
    return v1.plannedEnd ?? v1.targetDate;
  }
}
