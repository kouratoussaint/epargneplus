import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/feedback/feedback_service.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../data/project_repository.dart';
import '../domain/project.dart';

/// Courbe réelle (cumul des opérations datées) et prévision (net actuel + échéances futures).
(List<ChartPoint>, List<ChartPoint>) chartSeries(ProjectSnapshot s, CivilDate today) {
  final actual = [for (final p in s.ledger.endOfDayBalances()) ChartPoint(p.date, p.balance)];
  if (actual.isNotEmpty && actual.last.date < today) actual.add(ChartPoint(today, s.net));
  final forecast = <ChartPoint>[];
  // Projet pas encore commencé : la prévision part de sa date de début.
  final from = CivilDate.max(today, s.project.initialDate);
  final future = s.metrics.installments.where(
    (i) => i.state != InstallmentState.covered && i.installment.dueDate >= from,
  );
  if (future.isNotEmpty && !s.metrics.reached) {
    var cum = s.net;
    forecast.add(ChartPoint(from, cum));
    for (final i in future) {
      cum += i.remainder;
      forecast.add(ChartPoint(i.installment.dueDate, cum));
    }
  }
  return (actual, forecast);
}

class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectProvider(id));
    final prefs = ref.watch(prefsProvider);
    return async.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => const Scaffold(body: Center(child: Text('Lecture locale impossible.'))),
      data: (s) {
        if (s == null) {
          return Scaffold(
            appBar: const SubPageBar(title: 'Projet'),
            body: EmptyState(
              title: 'Projet introuvable',
              message: 'Ce projet n’existe plus sur cet appareil.',
              action: AppButton(label: 'Retour aux projets', expand: false, onPressed: () => context.go('/projects')),
            ),
          );
        }
        return _Detail(s: s, hidden: prefs.hideAmounts);
      },
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.s, required this.hidden});
  final ProjectSnapshot s;
  final bool hidden;

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() action, String done) async {
    try {
      await action();
      await ref.read(afterCommitProvider)();
      if (context.mounted) showAppSnack(context, done);
    } on ValidationException catch (e) {
      if (context.mounted) showAppSnack(context, e.message, tone: ChipTone.danger);
    }
  }

  Future<void> _menu(BuildContext context, WidgetRef ref, String v) async {
    final repo = ref.read(projectRepositoryProvider);
    switch (v) {
      case 'edit':
        context.push('/projects/${s.id}/edit');
      case 'pause':
        if (await confirmDialog(
          context,
          title: 'Mettre en pause ?',
          message: 'Les rappels sont suspendus. L’historique est conservé. À la reprise, une date et un plan actualisés vous seront proposés.',
        )) {
          if (context.mounted) await _run(context, ref, () => repo.pause(s.id), 'Projet en pause');
        }
      case 'resume':
        context.push('/projects/${s.id}/replan?resume=1');
      case 'archive':
        if (await confirmDialog(
          context,
          title: 'Archiver ce projet ?',
          message: 'Il sera masqué de la vue active. Son historique reste disponible dans le filtre « Archivés ».',
        )) {
          if (context.mounted) await _run(context, ref, () => repo.archive(s.id), 'Projet archivé');
        }
      case 'unarchive':
        await _run(context, ref, () => repo.unarchive(s.id), 'Projet désarchivé');
      case 'delete':
        await _delete(context, ref);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Supprimer définitivement ?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '« ${s.project.name} », son plan et ses ${s.ledger.entries.length} opération(s) seront effacés de cet appareil. '
                'Cette action est irréversible. Pensez à exporter vos données avant (Suivi > Exporter).',
              ),
              const SizedBox(height: 12),
              const Text('Saisissez SUPPRIMER pour confirmer.'),
              TextField(controller: ctrl, onChanged: (_) => setS(() {})),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ctx.colors.error),
              onPressed: ctrl.text.trim() == 'SUPPRIMER' ? () => Navigator.pop(ctx, true) : null,
              child: const Text('Supprimer'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (ok != true || !context.mounted) return;
    await ref.read(projectRepositoryProvider).deletePermanently(s.id, confirmed: true);
    await ref.read(afterCommitProvider)();
    if (context.mounted) {
      showAppSnack(context, 'Projet supprimé');
      context.go('/projects');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final p = s.project;
    final m = s.metrics;
    final today = ref.watch(clockProvider).today();
    final status = s.displayStatus;
    final canOperate = p.status == ProjectStatus.active || p.status == ProjectStatus.reached;
    final notStarted = p.initialDate > today;
    final (actual, forecast) = chartSeries(s, today);
    final recent = s.ledger.chronological.reversed.take(5).toList();
    final motion = MotionPolicy.of(context, ref.watch(prefsProvider));
    return Scaffold(
      appBar: SubPageBar(
        title: p.name,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Plus d’actions',
            onSelected: (v) => _menu(context, ref, v),
            itemBuilder: (_) => [
              if (p.status != ProjectStatus.archived) const PopupMenuItem(value: 'edit', child: Text('Modifier')),
              if (p.status == ProjectStatus.active || p.status == ProjectStatus.reached)
                const PopupMenuItem(value: 'pause', child: Text('Mettre en pause')),
              if (p.status == ProjectStatus.paused) const PopupMenuItem(value: 'resume', child: Text('Reprendre')),
              if (p.status != ProjectStatus.archived) const PopupMenuItem(value: 'archive', child: Text('Archiver')),
              if (p.status == ProjectStatus.archived)
                const PopupMenuItem(value: 'unarchive', child: Text('Désarchiver')),
              const PopupMenuItem(value: 'delete', child: Text('Supprimer définitivement…')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xxl),
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.bannerGradient,
                borderRadius: BorderRadius.circular(Radii.card),
              ),
              padding: const EdgeInsets.all(Space.md),
              child: Row(
                children: [
                  HeroMode(
                    enabled: motion.hero,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Illustration('cat_${p.category.id}', size: 64),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.category.label, style: context.text.bodySmall?.copyWith(color: const Color(0xFFDCE8FF))),
                        Text('Net déclaré', style: context.text.titleSmall?.copyWith(color: Colors.white)),
                        AmountText(
                          m.net,
                          p.currency,
                          hidden: hidden,
                          style: amountStyle(context, size: 26, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hidden ? 'Objectif masqué' : 'sur ${MoneyFormat.format(p.target, p.currency)}',
                          style: context.text.bodySmall?.copyWith(color: const Color(0xFFDCE8FF)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChipFor(status),
                StatusChip(
                  label: 'Priorité ${p.priority.label.toLowerCase()}',
                  icon: Icons.flag_outlined,
                  tone: ChipTone.neutral,
                ),
                PercentPill(bp: m.progressBp),
              ],
            ),
            const SizedBox(height: Space.xs),
            SavingsProgressBar(bp: m.progressBp, height: 12, label: 'Progression de ${p.name}'),
            const SizedBox(height: Space.sm),
            if (status == DisplayStatus.reached)
              InlineMessage(
                tone: ChipTone.success,
                icon: Icons.emoji_events_outlined,
                text: m.excess > 0
                    ? 'Objectif atteint ! Dépassement déclaré : ${MoneyFormat.format(m.excess, p.currency)}.'
                    : 'Objectif atteint !',
              )
            else if (status == DisplayStatus.toReview)
              InlineMessage(
                tone: ChipTone.warning,
                text:
                    'Votre plan peut être ajusté selon vos possibilités'
                    '${m.overdueAmount > 0 && !hidden ? ' (reste prévu à date : ${MoneyFormat.format(m.overdueAmount, p.currency)})' : ''}.',
              )
            else if (status == DisplayStatus.paused)
              const InlineMessage(
                tone: ChipTone.neutral,
                text: 'Projet en pause : rappels suspendus, historique conservé.',
              )
            else if (status == DisplayStatus.archived)
              const InlineMessage(tone: ChipTone.neutral, text: 'Projet archivé : désarchivez-le pour le modifier.')
            else if (notStarted)
              InlineMessage(
                icon: Icons.event_outlined,
                text:
                    'Ce projet commence le ${DateFormatFr.dmy(p.initialDate)} : '
                    'les versements pourront être déclarés à partir de cette date.',
              ),
            const SizedBox(height: Space.sm),
            TileGrid(
              children: [
                StatTile(
                  label: 'Montant cible',
                  icon: Icons.track_changes_rounded,
                  value: hidden ? '••••' : MoneyFormat.format(p.target, p.currency),
                ),
                StatTile(
                  label: 'Reste',
                  icon: Icons.hourglass_bottom_rounded,
                  value: hidden ? '••••' : MoneyFormat.format(m.remaining, p.currency),
                  tint: c.turquoiseContainer,
                ),
                StatTile(
                  label: 'Fin prévue',
                  icon: Icons.event_available_outlined,
                  value: s.plannedEnd == null ? 'Libre' : DateFormatFr.dmy(s.plannedEnd!),
                  tint: c.limeContainer,
                ),
                StatTile(
                  label: 'Fin initiale',
                  icon: Icons.history_rounded,
                  value: s.initialEnd == null ? '—' : DateFormatFr.dmy(s.initialEnd!),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            if (canOperate)
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Versement',
                      icon: Icons.add_rounded,
                      onPressed: notStarted ? null : () => context.push('/projects/${s.id}/deposit'),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: AppButton(
                      label: 'Retrait',
                      icon: Icons.remove_rounded,
                      kind: ButtonKind.secondary,
                      onPressed: s.net > 0 && !notStarted ? () => context.push('/projects/${s.id}/withdraw') : null,
                    ),
                  ),
                ],
              )
            else if (p.status == ProjectStatus.paused)
              AppButton(
                label: 'Reprendre le projet',
                icon: Icons.play_arrow_rounded,
                onPressed: () => context.push('/projects/${s.id}/replan?resume=1'),
              )
            else
              AppButton(
                label: 'Désarchiver',
                icon: Icons.unarchive_outlined,
                kind: ButtonKind.secondary,
                onPressed: () =>
                    _run(context, ref, () => ref.read(projectRepositoryProvider).unarchive(s.id), 'Projet désarchivé'),
              ),
            const Padding(
              padding: EdgeInsets.only(top: Space.xs),
              child: Center(
                child: Text('Aucun paiement n’est initié : vous déclarez l’épargne que vous gardez vous-même.'),
              ),
            ),
            if (canOperate && s.plan != null && s.plan!.installments.isNotEmpty && !m.reached)
              Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: AppButton(
                  label: 'Réajuster le plan',
                  icon: Icons.tune_rounded,
                  kind: ButtonKind.subtle,
                  onPressed: () => context.push('/projects/${s.id}/replan'),
                ),
              ),
            const SizedBox(height: Space.md),
            SavingsChartCard(
              title: 'Évolution',
              currency: p.currency,
              actual: actual,
              forecast: forecast,
              target: p.target,
              animate: motion.animate,
            ),
            SectionTitle(
              'Calendrier des versements',
              action: s.plan?.installments.isNotEmpty ?? false ? 'Voir tout' : null,
              onAction: () => context.push('/projects/${s.id}/schedule'),
            ),
            if (s.plan != null && s.plan!.installments.isNotEmpty && !s.plan!.rhythm.isRegular)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: InlineMessage(
                  icon: Icons.stacked_line_chart_rounded,
                  text: 'Rythme ${s.plan!.rhythm.kind.label.toLowerCase()} : ${s.plan!.rhythm.describe()}.',
                ),
              ),
            if (s.plan == null || s.plan!.installments.isEmpty)
              const InlineMessage(
                text: 'Épargne libre : aucun calendrier de versements. Vous pouvez en définir un via « Réajuster le plan ».',
              )
            else
              SectionCard(
                padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
                child: Column(
                  children: [
                    for (final st in s.metrics.installments.where((i) => i.state != InstallmentState.covered).take(4))
                      InstallmentRow(status: st, currency: p.currency, today: today, hidden: hidden),
                    if (s.metrics.installments.every((i) => i.state == InstallmentState.covered))
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Tous les versements prévus sont couverts.'),
                      ),
                  ],
                ),
              ),
            SectionTitle(
              'Opérations récentes',
              action: s.ledger.entries.isNotEmpty ? 'Historique' : null,
              onAction: () => context.push('/tracking/history?project=${s.id}'),
            ),
            if (recent.isEmpty)
              const InlineMessage(text: 'Aucune opération déclarée pour l’instant.')
            else
              SectionCard(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 4),
                child: Column(
                  children: [
                    for (final e in recent)
                      TransactionRow(
                        entry: e,
                        signed: s.ledger.signedAmount(e),
                        currency: p.currency,
                        reversed: s.ledger.isReversed(e.id),
                        hidden: hidden,
                        onTap: e.type == LedgerType.reversal || s.ledger.isReversed(e.id) || !canOperate
                            ? null
                            : () => _reverse(context, ref, e),
                      ),
                  ],
                ),
              ),
            if (p.note != null) ...[
              const SectionTitle('Note'),
              SectionCard(child: Text(p.note!, style: context.text.bodyMedium)),
            ],
            if (s.versions.length > 1) ...[
              const SectionTitle('Versions du plan'),
              SectionCard(
                child: Column(
                  children: [
                    for (final v in s.versions.reversed)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: CircleAvatar(radius: 16, child: Text('${v.version}')),
                        title: Text(
                          v.installments.isEmpty
                              ? 'Sans calendrier de versements'
                              : '${MoneyFormat.format(v.amount, p.currency)} ${v.frequency.perPeriod}',
                        ),
                        subtitle: Text(
                          'Depuis le ${DateFormatFr.dmy(v.effectiveAt)} · fin ${v.plannedEnd == null ? '—' : DateFormatFr.dmy(v.plannedEnd!)}',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _reverse(BuildContext context, WidgetRef ref, LedgerEntry e) async {
    final ok = await confirmDialog(
      context,
      title: 'Annuler cette opération ?',
      message: 'Une opération d’annulation sera ajoutée. L’opération d’origine reste visible dans l’historique.',
      confirm: 'Annuler l’opération',
      cancel: 'Garder',
    );
    if (!ok || !context.mounted) return;
    try {
      await ref
          .read(projectRepositoryProvider)
          .reverseEntry(projectId: s.id, entryId: e.id, idempotencyKey: 'rev:${e.id}');
      await ref.read(afterCommitProvider)();
      if (context.mounted) showAppSnack(context, 'Opération annulée', detail: 'Le net a été recalculé.');
    } on LedgerError catch (err) {
      ref.read(feedbackProvider).emit(FeedbackEvent.error);
      if (context.mounted) showAppSnack(context, err.message, tone: ChipTone.danger);
    }
  }
}

class InstallmentRow extends StatelessWidget {
  const InstallmentRow({
    super.key,
    required this.status,
    required this.currency,
    required this.today,
    this.hidden = false,
  });
  final InstallmentStatus status;
  final Currency currency;
  final CivilDate today;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final i = status.installment;
    final (label, icon, tone) = switch (status.state) {
      InstallmentState.covered => ('Couverte', Icons.check_circle_outline_rounded, ChipTone.success),
      InstallmentState.partial => (
        status.overdue ? 'Partielle, passée' : 'Partielle',
        Icons.timelapse_rounded,
        ChipTone.warning,
      ),
      InstallmentState.unpaid =>
        status.overdue
            ? ('Passée', Icons.event_busy_outlined, ChipTone.warning)
            : ('À venir', Icons.schedule_rounded, ChipTone.info),
    };
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(Icons.event_outlined, color: c.primary, size: 20),
            const SizedBox(width: Space.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormatFr.dmy(i.dueDate), style: context.text.titleSmall),
                  Text('Versement prévu n°${i.sequence}', style: context.text.bodySmall),
                  if (status.state == InstallmentState.partial && !hidden)
                    Text('Reliquat : ${MoneyFormat.format(status.remainder, currency)}', style: context.text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: Space.xs),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    hidden ? '••••' : MoneyFormat.format(i.planned, currency),
                    textAlign: TextAlign.end,
                    style: amountStyle(context, size: 14, weight: FontWeight.w700),
                  ),
                  StatusChip(label: label, icon: icon, tone: tone),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
