import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../../projects/presentation/rhythm_editor.dart';
import 'simulation_form_screen.dart';

/// Scénarios gardés pour comparaison (session uniquement, jamais persistés).
class ScenarioList extends Notifier<List<SimulationResult>> {
  @override
  List<SimulationResult> build() => const [];
  void add(SimulationResult r) => state = [...state, r].length > 3 ? [...state.skip(1), r] : [...state, r];
  void remove(int i) => state = [...state]..removeAt(i);
}

final scenariosProvider = NotifierProvider<ScenarioList, List<SimulationResult>>(ScenarioList.new);

class SimulationResultScreen extends ConsumerStatefulWidget {
  const SimulationResultScreen({super.key});
  @override
  ConsumerState<SimulationResultScreen> createState() => _SimulationResultScreenState();
}

class _SimulationResultScreenState extends ConsumerState<SimulationResultScreen> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(simulationProvider);
    final r = session?.result;
    if (r == null) {
      return Scaffold(
        appBar: const SubPageBar(title: 'Résultats'),
        body: EmptyState(
          title: 'Aucune simulation en cours',
          message: 'Lancez une simulation pour voir son résultat.',
          illustration: 'sim_amount',
          action: AppButton(label: 'Simuler', expand: false, onPressed: () => context.go('/simulate')),
        ),
      );
    }
    final c = context.colors;
    final cur = Currency.byCode(ref.watch(prefsProvider).currency);
    final motion = MotionPolicy.of(context, ref.watch(prefsProvider));
    final scenarios = ref.watch(scenariosProvider);
    final pts = <ChartPoint>[
      ChartPoint(r.input.startDate, r.initial),
      for (final i in r.installments) ChartPoint(i.dueDate, i.cumulative),
    ];
    final rows = _all || r.installments.length <= 6
        ? r.installments
        : [...r.installments.take(3), ...r.installments.skip(r.installments.length - 2)];
    return Scaffold(
      appBar: const SubPageBar(title: 'Résultats de simulation'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.bannerGradient,
                borderRadius: BorderRadius.circular(Radii.card),
              ),
              padding: const EdgeInsets.all(Space.md),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: Illustration(
                      session!.category == null ? 'sim_banner' : 'cat_${session.category!.id}',
                      size: 52,
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Projet simulé', style: context.text.bodySmall?.copyWith(color: const Color(0xFFDCE8FF))),
                        Text(
                          session.projectName ?? r.mode.label,
                          style: context.text.titleLarge?.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            if (r.alreadyReached)
              const InlineMessage(tone: ChipTone.success, text: 'Objectif déjà atteint avec votre épargne initiale.'),
            TileGrid(
              maxColumns: 3,
              minTileWidth: 104,
              children: [
                StatTile(
                  label: 'Objectif',
                  icon: Icons.track_changes_rounded,
                  value: MoneyFormat.format(r.target, cur),
                ),
                StatTile(
                  label: r.isVariable ? 'Par versement' : 'Épargne ${r.input.frequency.perPeriod}',
                  icon: Icons.savings_outlined,
                  value: r.isVariable && r.minAmount != r.maxAmount
                      ? '${MoneyFormat.format(r.minAmount, cur)} à ${MoneyFormat.format(r.maxAmount, cur)}'
                      : MoneyFormat.format(r.periodicAmount, cur),
                  tint: c.limeContainer,
                ),
                StatTile(
                  label: 'Durée',
                  icon: Icons.event_outlined,
                  value: r.lastDate == null ? '—' : durationLabel(r),
                  tint: c.turquoiseContainer,
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Récapitulatif', style: context.text.titleSmall),
                  const SizedBox(height: 4),
                  _kv(context, 'Épargne initiale', MoneyFormat.format(r.initial, cur)),
                  _kv(context, 'Total des versements prévus', MoneyFormat.format(r.totalContributions, cur)),
                  _kv(context, 'Total à la fin', MoneyFormat.format(r.finalCapital, cur), bold: true),
                  if (r.lastDate != null) _kv(context, 'Dernier versement prévu', DateFormatFr.dmy(r.lastDate!)),
                  if (r.isVariable) _kv(context, 'Rythme', r.input.rhythm.describe()),
                  if (!r.isVariable && r.installments.isNotEmpty && r.installments.last.amount != r.periodicAmount)
                    _kv(context, 'Montant du dernier versement', MoneyFormat.format(r.installments.last.amount, cur)),
                  if (r.isVariable) ...[
                    const SizedBox(height: Space.xs),
                    InstallmentBars(amounts: [for (final i in r.installments) i.amount]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            if (pts.length > 1)
              SavingsChartCard(
                title: 'Évolution prévue',
                currency: cur,
                actual: const [],
                forecast: pts,
                target: r.mode == SimulationMode.capital ? null : r.target,
                animate: motion.animate,
              ),
            SectionTitle(
              'Calendrier des versements',
              action: r.installments.length > 6 ? (_all ? 'Réduire' : 'Voir tout') : null,
              onAction: () => setState(() => _all = !_all),
            ),
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Date', style: context.text.labelMedium)),
                      Expanded(
                        child: Text('Versement', style: context.text.labelMedium, textAlign: TextAlign.end),
                      ),
                      Expanded(
                        child: Text('Cumul', style: context.text.labelMedium, textAlign: TextAlign.end),
                      ),
                    ],
                  ),
                  const Divider(),
                  for (var k = 0; k < rows.length; k++) ...[
                    if (!_all && r.installments.length > 6 && k == 3)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('… ${r.installments.length - 5} versements …', style: context.text.bodySmall),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: MergeSemantics(
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${rows[k].sequence}. ${DateFormatFr.dmy(rows[k].dueDate)}',
                                style: context.text.bodyMedium,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                MoneyFormat.format(rows[k].amount, cur),
                                textAlign: TextAlign.end,
                                style: amountStyle(context, size: 13, weight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                MoneyFormat.format(rows[k].cumulative, cur),
                                textAlign: TextAlign.end,
                                style: amountStyle(context, size: 13, weight: FontWeight.w700, color: c.successText),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (r.installments.isEmpty)
                    const Padding(padding: EdgeInsets.all(8), child: Text('Aucun versement nécessaire.')),
                ],
              ),
            ),
            const SectionTitle('Hypothèses'),
            for (final a in r.assumptions)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_rounded, size: 18, color: c.successText),
                    const SizedBox(width: 6),
                    Expanded(child: Text(a, style: context.text.bodyMedium)),
                  ],
                ),
              ),
            if (scenarios.isNotEmpty) ...[
              const SectionTitle('Comparaison de scénarios'),
              for (var i = 0; i < scenarios.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.xs),
                  child: SectionCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Scénario ${i + 1} · ${scenarios[i].mode.label}', style: context.text.titleSmall),
                              Text(
                                '${MoneyFormat.format(scenarios[i].periodicAmount, cur)} ${scenarios[i].input.frequency.perPeriod} · '
                                '${scenarios[i].lastDate == null ? '—' : 'fin ${DateFormatFr.dmy(scenarios[i].lastDate!)}'} · '
                                'total ${MoneyFormat.format(scenarios[i].finalCapital, cur)}',
                                style: context.text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Retirer',
                          onPressed: () => ref.read(scenariosProvider.notifier).remove(i),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            const SizedBox(height: Space.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Modifier',
                    icon: Icons.edit_outlined,
                    kind: ButtonKind.secondary,
                    onPressed: () => context.pop(),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: AppButton(
                    label: 'Comparer',
                    icon: Icons.compare_arrows_rounded,
                    kind: ButtonKind.subtle,
                    onPressed: () {
                      ref.read(scenariosProvider.notifier).add(r);
                      showAppSnack(
                        context,
                        'Scénario ajouté à la comparaison',
                        detail: 'Modifiez la simulation pour en créer un autre.',
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            AppButton(
              label: 'Créer ce projet',
              icon: Icons.add_rounded,
              kind: ButtonKind.lime,
              onPressed: r.target <= 0 ? null : () => context.push('/simulate/save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: MergeSemantics(
      child: Row(
        children: [
          Expanded(child: Text(k, style: context.text.bodyMedium)),
          Text(v, style: amountStyle(context, size: 14, weight: bold ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    ),
  );
}
