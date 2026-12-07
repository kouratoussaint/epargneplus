import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/back_handling.dart';
import '../../../app/providers.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../../projects/domain/project.dart';
import '../budget_data.dart';

/// Saisie du budget d'un mois : disponible (direct ou revenus − dépenses essentielles), puis
/// répartition manuelle ou proposée selon les priorités. Rien n'est enregistré sans confirmation.
class BudgetEditScreen extends ConsumerStatefulWidget {
  const BudgetEditScreen({super.key, required this.month});
  final String month;
  @override
  ConsumerState<BudgetEditScreen> createState() => _BudgetEditScreenState();
}

class _BudgetEditScreenState extends ConsumerState<BudgetEditScreen> {
  final _available = TextEditingController();
  final _income = TextEditingController();
  final _essentials = TextEditingController();
  final _shares = <String, TextEditingController>{};
  bool _fromIncome = false;
  bool _loaded = false;
  bool _dirty = false;
  bool _saving = false;
  bool _showErrors = false;
  String? _error;

  Currency get _cur => Currency.byCode(ref.read(prefsProvider).currency);

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final b = await ref.read(budgetRepositoryProvider).load(widget.month);
    if (!mounted) return;
    setState(() {
      if (b != null) {
        _fromIncome = b.income != null && b.essentials != null;
        _available.text = MoneyField.textFor(b.available, b.currency);
        _income.text = MoneyField.textFor(b.income, b.currency);
        _essentials.text = MoneyField.textFor(b.essentials, b.currency);
        for (final e in b.allocations.entries) {
          _share(e.key).text = MoneyField.textFor(e.value, b.currency);
        }
      }
      _loaded = true;
    });
  }

  TextEditingController _share(String id) => _shares.putIfAbsent(id, TextEditingController.new);

  @override
  void dispose() {
    for (final c in [_available, _income, _essentials, ..._shares.values]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _availableValue {
    if (!_fromIncome) return MoneyField.valueOf(_available, _cur);
    final i = MoneyField.valueOf(_income, _cur);
    final e = MoneyField.valueOf(_essentials, _cur) ?? 0;
    return i == null ? null : BudgetPlanner.availableFrom(income: i, essentials: e);
  }

  Map<String, int> _allocations(List<BudgetNeed> needs) => {
    for (final n in needs)
      if ((MoneyField.valueOf(_share(n.projectId), _cur) ?? 0) > 0)
        n.projectId: MoneyField.valueOf(_share(n.projectId), _cur)!,
  };

  void _changed() => setState(() {
    _dirty = true;
    _error = null;
  });

  void _propose(List<BudgetNeed> needs) {
    final available = _availableValue;
    if (available == null) {
      setState(() => _showErrors = true);
      return;
    }
    final split = BudgetPlanner.assist(available, needs);
    setState(() {
      for (final n in needs) {
        _share(n.projectId).text = MoneyField.textFor(
          split.allocations[n.projectId],
          _cur,
        ).replaceAll(RegExp(r'^0$'), '');
      }
      _dirty = true;
      _error = null;
    });
  }

  Future<void> _save(List<BudgetNeed> needs, Map<String, String> names) async {
    setState(() => _showErrors = true);
    final available = _availableValue;
    if (available == null) return;
    final alloc = _allocations(needs);
    try {
      BudgetPlanner.validate(available, alloc, needs);
    } on BudgetError catch (e) {
      setState(() => _error = e.message);
      return;
    }
    final cur = _cur;
    final total = alloc.values.fold<int>(0, (a, b) => a + b);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Budget de ${DateFormatFr.monthYear(monthStart(widget.month))}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Disponible : ${MoneyFormat.format(available, cur)}'),
              const SizedBox(height: Space.xs),
              for (final e in alloc.entries) Text('• ${names[e.key]} : ${MoneyFormat.format(e.value, cur)}'),
              const SizedBox(height: Space.xs),
              Text('Non réparti : ${MoneyFormat.format(available - total, cur)}'),
              const SizedBox(height: Space.sm),
              const Text('Aucun argent n’est déplacé : vous déclarerez vos versements vous-même.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Modifier')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(budgetRepositoryProvider)
          .save(
            MonthBudget(
              month: widget.month,
              currency: cur,
              available: available,
              income: _fromIncome ? MoneyField.valueOf(_income, cur) : null,
              essentials: _fromIncome ? (MoneyField.valueOf(_essentials, cur) ?? 0) : null,
              allocations: alloc,
            ),
          );
      _dirty = false;
      if (mounted) context.pop();
    } on BudgetError catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider).value ?? const <ProjectSnapshot>[];
    final needs = budgetNeeds(projects, widget.month);
    final names = {for (final s in projects) s.id: s.project.name};
    final cur = _cur;
    final available = _availableValue;
    final allocated = _allocations(needs).values.fold<int>(0, (a, b) => a + b);
    final rest = (available ?? 0) - allocated;
    final over = available != null && rest < 0;

    return DirtyFormScope(
      dirty: _dirty,
      saving: _saving,
      child: Scaffold(
        appBar: SubPageBar(title: 'Budget de ${DateFormatFr.monthYear(monthStart(widget.month))}'),
        body: SafeArea(
          top: false,
          child: !_loaded
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
                        children: [
                          const SectionTitle('Mon disponible pour épargner'),
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(value: false, label: Text('Montant'), icon: Icon(Icons.payments_outlined)),
                              ButtonSegment(
                                value: true,
                                label: Text('Revenus − dépenses'),
                                icon: Icon(Icons.calculate_outlined),
                              ),
                            ],
                            selected: {_fromIncome},
                            onSelectionChanged: (v) => setState(() {
                              _fromIncome = v.first;
                              _dirty = true;
                            }),
                          ),
                          const SizedBox(height: Space.sm),
                          if (!_fromIncome)
                            FieldRow(
                              label: 'Ce qu’il me reste ce mois pour épargner',
                              icon: Icons.savings_outlined,
                              required: true,
                              hint: 'Après vos dépenses essentielles (logement, nourriture, transport, santé…).',
                              child: MoneyField(
                                controller: _available,
                                currency: cur,
                                semanticLabel: 'Disponible pour épargner',
                                errorText: _showErrors && available == null ? 'Indiquez un montant.' : null,
                                onChanged: (_) => _changed(),
                              ),
                            )
                          else ...[
                            FieldRow(
                              label: 'Mes revenus du mois',
                              icon: Icons.south_west_rounded,
                              required: true,
                              hint: 'Montant que vous indiquez vous-même ; il n’est jamais considéré comme garanti.',
                              child: MoneyField(
                                controller: _income,
                                currency: cur,
                                semanticLabel: 'Revenus du mois',
                                errorText: _showErrors && MoneyField.valueOf(_income, cur) == null
                                    ? 'Indiquez vos revenus.'
                                    : null,
                                onChanged: (_) => _changed(),
                              ),
                            ),
                            FieldRow(
                              label: 'Mes dépenses essentielles',
                              icon: Icons.north_east_rounded,
                              hint: 'Logement, nourriture, transport, santé, école…',
                              child: MoneyField(
                                controller: _essentials,
                                currency: cur,
                                semanticLabel: 'Dépenses essentielles',
                                onChanged: (_) => _changed(),
                              ),
                            ),
                            if (available != null)
                              InlineMessage(
                                tone: ChipTone.success,
                                icon: Icons.savings_outlined,
                                text: 'Disponible pour épargner : ${MoneyFormat.format(available, cur)}',
                              ),
                          ],
                          SectionTitle(
                            'Répartition entre mes projets',
                            action: needs.isEmpty ? null : 'Proposer',
                            onAction: needs.isEmpty ? null : () => _propose(needs),
                          ),
                          if (needs.isEmpty)
                            const InlineMessage(text: 'Aucun projet actif à compléter : le budget restera non réparti.')
                          else ...[
                            Text(
                              '« Proposer » couvre d’abord les versements prévus d’ici la fin du mois (retards compris), '
                              'par ordre de priorité, '
                              'puis partage le reste selon les priorités. Vous pouvez tout modifier.',
                              style: context.text.bodySmall,
                            ),
                            const SizedBox(height: Space.sm),
                            for (final n in needs)
                              _ShareRow(
                                need: n,
                                controller: _share(n.projectId),
                                currency: cur,
                                onChanged: (_) => _changed(),
                              ),
                          ],
                        ],
                      ),
                    ),
                    _Footer(
                      currency: cur,
                      available: available,
                      allocated: allocated,
                      over: over,
                      error: _error,
                      saving: _saving,
                      onSave: () => _save(needs, names),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({required this.need, required this.controller, required this.currency, required this.onChanged});
  final BudgetNeed need;
  final TextEditingController controller;
  final Currency currency;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final priority = switch (need.priorityRank) {
      2 => ('Priorité haute', ChipTone.warning, Icons.keyboard_double_arrow_up_rounded),
      0 => ('Priorité faible', ChipTone.neutral, Icons.keyboard_arrow_down_rounded),
      _ => ('Priorité normale', ChipTone.info, Icons.drag_handle_rounded),
    };
    final v = MoneyField.valueOf(controller, currency) ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Space.xs,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(need.name, style: context.text.titleSmall),
              StatusChip(label: priority.$1, tone: priority.$2, icon: priority.$3),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            need.dueThisMonth > 0
                ? 'Prévu d’ici la fin du mois : ${MoneyFormat.format(need.dueThisMonth, currency)} · reste à épargner '
                      '${MoneyFormat.format(need.remainingToTarget, currency)}'
                : 'Rien de prévu d’ici la fin du mois · reste à épargner '
                      '${MoneyFormat.format(need.remainingToTarget, currency)}',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 4),
          MoneyField(
            controller: controller,
            currency: currency,
            semanticLabel: 'Part pour ${need.name}',
            errorText: v > need.remainingToTarget ? 'Plus que le reste à épargner.' : null,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.currency,
    required this.available,
    required this.allocated,
    required this.over,
    required this.error,
    required this.saving,
    required this.onSave,
  });
  final Currency currency;
  final int? available;
  final int allocated;
  final bool over;
  final String? error;
  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rest = (available ?? 0) - allocated;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.progressTrack)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.screenH, Space.sm, Space.screenH, Space.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                available == null
                    ? 'Réparti : ${MoneyFormat.format(allocated, currency)}'
                    : over
                    ? 'Réparti ${MoneyFormat.format(allocated, currency)} : '
                          '${MoneyFormat.format(-rest, currency)} de plus que le disponible'
                    : 'Réparti ${MoneyFormat.format(allocated, currency)} sur ${MoneyFormat.format(available!, currency)}'
                          ' · reste ${MoneyFormat.format(rest, currency)}',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: over ? c.error : c.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: Space.xs),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(color: c.error),
              ),
            ],
            const SizedBox(height: Space.sm),
            AppButton(label: 'Enregistrer le budget', icon: Icons.check_rounded, loading: saving, onPressed: onSave),
          ],
        ),
      ),
    );
  }
}
