import '../../features/projects/domain/project.dart';
import '../engine/engine.dart';

/// Rappel local planifié (projection pure, testable sans plateforme).
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.projectId,
    required this.installmentId,
    required this.date,
    required this.hour,
    required this.minute,
    required this.title,
    required this.body,
  });
  final int id;
  final String projectId;
  final String installmentId;
  final CivilDate date;
  final int hour;
  final int minute;
  final String title;
  final String body;

  DateTime get localDateTime => date.toDateTimeLocal(hour: hour, minute: minute);
}

/// Créneaux par projet : identifiants stables = base × 8 + rang (0..slotsPerProject-1).
const slotsPerProject = 3;
const reminderIdStride = 8;

bool isReminderId(int id) => id >= reminderIdStride;

/// Calcule l'ensemble cible des rappels. Projets en pause, atteints, archivés
/// ou supprimés : aucun rappel. Contenu discret par défaut (sans montant).
List<PlannedReminder> planReminders(
  List<ProjectSnapshot> projects, {
  required DateTime now,
  required bool showAmounts,
}) {
  final out = <PlannedReminder>[];
  for (final s in projects) {
    final rule = s.reminder;
    if (rule == null || !rule.enabled) continue;
    if (s.project.status != ProjectStatus.active) continue;
    if (s.metrics.reached) continue;
    final upcoming = <InstallmentStatus>[];
    for (final st in s.metrics.installments) {
      if (st.state == InstallmentState.covered) continue;
      final at = st.installment.dueDate.addDays(-rule.leadDays).toDateTimeLocal(hour: rule.hour, minute: rule.minute);
      if (!at.isAfter(now)) continue;
      upcoming.add(st);
      if (upcoming.length == slotsPerProject) break;
    }
    for (var k = 0; k < upcoming.length; k++) {
      final st = upcoming[k];
      final amount = showAmounts ? ' (${MoneyFormat.format(st.remainder, s.currency)})' : '';
      out.add(
        PlannedReminder(
          id: rule.notificationId * reminderIdStride + k,
          projectId: s.id,
          installmentId: st.installment.id,
          date: st.installment.dueDate.addDays(-rule.leadDays),
          hour: rule.hour,
          minute: rule.minute,
          title: 'Rappel d’épargne',
          body: showAmounts
              ? 'Échéance prévue pour « ${s.project.name} »$amount. Votre plan peut être ajusté selon vos possibilités.'
              : 'Une échéance d’épargne est prévue aujourd’hui. Votre plan peut être ajusté selon vos possibilités.',
        ),
      );
    }
  }
  // Déduplication défensive par identifiant.
  final seen = <int>{};
  return [
    for (final r in out)
      if (seen.add(r.id)) r,
  ];
}

class ReminderDiff {
  const ReminderDiff(this.toCancel, this.toSchedule);
  final List<int> toCancel;
  final List<PlannedReminder> toSchedule;
}

/// Réconciliation : on annule les identifiants de l'application absents de la cible
/// et on (re)programme toute la cible (écrasement idempotent par identifiant).
ReminderDiff diffReminders(Iterable<int> pendingIds, List<PlannedReminder> desired) {
  final wanted = {for (final r in desired) r.id};
  return ReminderDiff([
    for (final id in pendingIds)
      if (isReminderId(id) && !wanted.contains(id)) id,
  ], desired);
}

/// Éléments de la boîte de réception : échéances passées non couvertes de projets actifs avec rappel.
List<(String projectId, String installmentId, CivilDate due)> dueInboxItems(
  List<ProjectSnapshot> projects,
  CivilDate today,
) {
  final out = <(String, String, CivilDate)>[];
  for (final s in projects) {
    final rule = s.reminder;
    if (rule == null || !rule.enabled || s.project.status != ProjectStatus.active) continue;
    for (final st in s.metrics.installments) {
      final d = st.installment.dueDate;
      if (d > today) break;
      if (st.state != InstallmentState.covered && today.daysUntil(d) >= -30) {
        out.add((s.id, st.installment.id, d));
      }
    }
  }
  return out;
}
