import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../design_system/design_system.dart';
import 'rhythm_editor.dart';
import '../data/project_repository.dart';
import '../domain/project.dart';

/// Réajustement : conserver la date, conserver le montant ou personnaliser.
/// Aperçu ancien / nouveau, confirmation atomique, historique de versions conservé.
class ReplanScreen extends ConsumerStatefulWidget {
  const ReplanScreen({super.key, required this.projectId, this.resume = false});
  final String projectId;
  final bool resume;
  @override
  ConsumerState<ReplanScreen> createState() => _ReplanScreenState();
}

class _ReplanScreenState extends ConsumerState<ReplanScreen> {
  ReplanPolicy? _policy;
  Frequency? _freq;
  bool _customByAmount = true;
  final _amount = TextEditingController();
  CivilDate? _customDate;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  (ReplanProposal?, String?) _compute(ProjectSnapshot s, ReplanPolicy policy, CivilDate today) {
    final plan = s.plan;
    final spec =
        plan?.toSpec() ??
        PlanSpec(
          mode: SimulationMode.duration,
          frequency: Frequency.monthly,
          startDate: today,
          firstDue: Schedule.defaultFirstDue(today, Frequency.monthly),
          anchorDay: today.day,
          amount: 0,
        );
    final effectiveSpec = (plan == null || plan.installments.isEmpty)
        ? PlanSpec(
            mode: spec.mode,
            frequency: spec.frequency == Frequency.custom ? Frequency.monthly : spec.frequency,
            startDate: today,
            firstDue: Schedule.defaultFirstDue(
              today,
              spec.frequency == Frequency.custom ? Frequency.monthly : spec.frequency,
            ),
            anchorDay: today.day,
            amount: spec.amount,
            targetDate: spec.targetDate,
            rhythm: spec.rhythm,
          )
        : spec;
    try {
      final p = replan(
        target: s.project.target,
        net: s.ledger.netAsOf(today),
        current: effectiveSpec,
        currentEnd: s.plannedEnd,
        policy: policy,
        asOf: today,
        customAmount: policy == ReplanPolicy.custom && _customByAmount
            ? MoneyField.valueOf(_amount, s.currency) ?? 0
            : null,
        customTargetDate: policy == ReplanPolicy.custom && !_customByAmount ? _customDate : null,
        customFrequency: policy == ReplanPolicy.custom ? (_freq ?? effectiveSpec.frequency) : null,
      );
      return (p, null);
    } on WindowTooShortError {
      return (
        null,
        'La date objectif est passée ou trop proche : choisissez « Personnaliser » avec une nouvelle date ou un montant.',
      );
    } on EngineError catch (e) {
      return (null, e.message);
    }
  }

  Future<void> _apply(ProjectSnapshot s, ReplanProposal p) async {
    final cur = s.currency;
    final ok = await confirmDialog(
      context,
      title: 'Appliquer ce nouveau plan ?',
      message: p.reached
          ? 'Votre épargne couvre l’objectif : aucun versement ne sera plus prévu.'
          : 'Nouveau plan : ${planAmountLabel(p.result, cur)}, '
                '${p.result.periods} versement(s) prévu(s), fin le ${DateFormatFr.dmy(p.newEnd!)}.\n'
                'L’historique et les versions précédentes sont conservés ; les rappels seront reprogrammés.',
      confirm: 'Appliquer',
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(projectRepositoryProvider).applyReplan(s.id, p, reason: widget.resume ? 'resume' : 'replan');
      await ref.read(afterCommitProvider)();
      if (!mounted) return;
      showAppSnack(context, widget.resume ? 'Projet repris avec un plan actualisé' : 'Plan réajusté');
      context.pop();
    } on ValidationException catch (e) {
      if (mounted) showAppSnack(context, e.message, tone: ChipTone.danger);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(projectProvider(widget.projectId)).value;
    final today = ref.watch(clockProvider).today();
    if (s == null) {
      return const Scaffold(
        appBar: SubPageBar(title: 'Réajuster'),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final c = context.colors;
    final cur = s.currency;
    final hasPlan = s.plan != null && s.plan!.installments.isNotEmpty;
    final rhythm = s.plan?.rhythm ?? PlanRhythm.regular;
    final policies = !hasPlan
        ? [ReplanPolicy.custom]
        : [
            for (final p in ReplanPolicy.values)
              if (!(p == ReplanPolicy.keepAmount && rhythm.isWeighted)) p,
          ];
    final selected = _policy ?? policies.first;
    final (proposal, error) = _compute(s, selected, today);
    return Scaffold(
      appBar: SubPageBar(title: widget.resume ? 'Reprendre le projet' : 'Réajuster le plan'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
                children: [
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.project.name, style: context.text.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Net déclaré : ${MoneyFormat.format(s.net, cur)} · Reste : ${MoneyFormat.format(s.metrics.remaining, cur)}',
                          style: context.text.bodyMedium,
                        ),
                        if (hasPlan)
                          Text(
                            'Plan actuel : ${versionAmountLabel(s.plan!.amount, s.plan!.frequency, [for (final i in s.plan!.installments) i.planned], s.plan!.rhythm, cur)}, fin ${DateFormatFr.dmy(s.plannedEnd!)}',
                            style: context.text.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  const InlineMessage(
                    text: 'Votre plan peut être ajusté selon vos possibilités. Rien n’est modifié sans votre confirmation.',
                  ),
                  const SizedBox(height: Space.md),
                  RadioGroup<ReplanPolicy>(
                    groupValue: selected,
                    onChanged: (v) => setState(() => _policy = v),
                    child: Column(
                      children: [
                        for (final pol in policies)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Space.xs),
                            child: SectionCard(
                              color: pol == selected ? c.surfaceTint : null,
                              padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 4),
                              onTap: () => setState(() => _policy = pol),
                              child: RadioListTile<ReplanPolicy>(
                                value: pol,
                                contentPadding: EdgeInsets.zero,
                                title: Text(pol.label, style: context.text.titleSmall),
                                subtitle: Text(switch (pol) {
                                  ReplanPolicy.keepDate =>
                                    rhythm.isWeighted
                                        ? 'Même date de fin, même rythme (${rhythm.describe().toLowerCase()}), montants recalculés.'
                                        : 'Même date de fin, montant recalculé sur les versements restants.',
                                  ReplanPolicy.keepAmount =>
                                    rhythm.kind == RhythmKind.proportional
                                        ? 'Même part de vos revenus déclarés, durée et date recalculées.'
                                        : 'Même montant par période, durée et date recalculées.',
                                  ReplanPolicy.custom => 'Choisissez la fréquence et un montant ou une nouvelle date.',
                                }, style: context.text.bodySmall),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (selected == ReplanPolicy.custom) ...[
                    const SizedBox(height: Space.xs),
                    FieldRow(
                      label: 'Fréquence',
                      icon: Icons.autorenew_rounded,
                      child: FrequencySelector(
                        value:
                            _freq ??
                            (s.plan?.frequency == Frequency.custom || s.plan == null
                                ? Frequency.monthly
                                : s.plan!.frequency),
                        onChanged: (f) => setState(() => _freq = f),
                      ),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('Fixer un montant')),
                        ButtonSegment(value: false, label: Text('Fixer une date')),
                      ],
                      selected: {_customByAmount},
                      onSelectionChanged: (v) => setState(() => _customByAmount = v.first),
                    ),
                    const SizedBox(height: Space.sm),
                    if (_customByAmount)
                      FieldRow(
                        label: 'Montant par période',
                        icon: Icons.account_balance_wallet_outlined,
                        child: MoneyField(controller: _amount, currency: cur, onChanged: (_) => setState(() {})),
                      )
                    else
                      FieldRow(
                        label: 'Nouvelle date objectif',
                        icon: Icons.calendar_month_outlined,
                        child: DateField(
                          value: _customDate,
                          first: today.addDays(1),
                          last: today.addDays(365 * 30),
                          semanticLabel: 'Nouvelle date objectif',
                          onChanged: (d) => setState(() => _customDate = d),
                        ),
                      ),
                  ],
                  const SizedBox(height: Space.sm),
                  if (error != null)
                    InlineMessage(text: error, tone: ChipTone.warning)
                  else if (proposal != null)
                    _Comparison(p: proposal, currency: cur, hasPlan: hasPlan),
                  if (widget.resume) ...[
                    const SizedBox(height: Space.md),
                    TextButton(
                      onPressed: () async {
                        await ref.read(projectRepositoryProvider).resumeWithoutReplan(s.id);
                        await ref.read(afterCommitProvider)();
                        if (context.mounted) {
                          showAppSnack(context, 'Projet repris');
                          context.pop();
                        }
                      },
                      child: const Text('Reprendre sans modifier le plan'),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.md),
              child: AppButton(
                label: widget.resume ? 'Reprendre avec ce plan' : 'Appliquer le nouveau plan',
                icon: Icons.check_rounded,
                loading: _saving,
                onPressed: proposal == null ? null : () => _apply(s, proposal),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.p, required this.currency, required this.hasPlan});
  final ReplanProposal p;
  final Currency currency;
  final bool hasPlan;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (p.reached) {
      return const InlineMessage(
        tone: ChipTone.success,
        text: 'Objectif atteint ! Aucun versement supplémentaire n’est nécessaire.',
      );
    }
    String diff(int d) => d == 0 ? 'identique' : MoneyFormat.format(d, currency, signed: true);
    final days = p.daysDifference;
    Widget col(String title, String amount, String end, String count, {bool highlight = false}) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(Space.sm),
        decoration: BoxDecoration(
          color: highlight ? c.limeContainer : c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.outline),
        ),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.labelMedium),
              const SizedBox(height: 4),
              Text(amount, style: amountStyle(context, size: 16)),
              Text(end, style: context.text.bodySmall),
              Text(count, style: context.text.bodySmall),
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Aperçu', style: context.text.titleSmall),
        const SizedBox(height: Space.xs),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasPlan) ...[
                col(
                  'Ancien plan',
                  '${MoneyFormat.format(p.oldAmount, currency)} ${p.result.input.frequency.perPeriod}',
                  p.oldEnd == null ? '—' : 'Fin ${DateFormatFr.dmy(p.oldEnd!)}',
                  '',
                ),
                const SizedBox(width: Space.xs),
              ],
              col(
                'Nouveau plan',
                planAmountLabel(p.result, currency),
                'Fin ${DateFormatFr.dmy(p.newEnd!)}',
                '${p.result.periods} versement(s) prévu(s)',
                highlight: true,
              ),
            ],
          ),
        ),
        if (hasPlan && !p.result.isVariable) ...[
          const SizedBox(height: Space.xs),
          Text(
            'Différence : ${diff(p.amountDifference)} par période'
            '${days == null || days == 0 ? '' : ', fin ${days > 0 ? 'reportée' : 'avancée'} de ${days.abs()} jour(s)'}.',
            style: context.text.bodyMedium,
          ),
        ],
      ],
    );
  }
}
