import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../../projects/domain/project.dart';
import '../budget_data.dart';

/// Budget du mois : disponible, part prévue par projet et épargne réellement déclarée ce mois.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key, this.month});
  final String? month;
  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  late String _month = widget.month ?? monthKey(ref.read(clockProvider).today());

  @override
  Widget build(BuildContext context) {
    final current = monthKey(ref.watch(clockProvider).today());
    final budget = ref.watch(budgetProvider(_month));
    final projects = ref.watch(projectsProvider).value ?? const <ProjectSnapshot>[];
    final hidden = ref.watch(prefsProvider).hideAmounts;
    final cur = Currency.byCode(ref.watch(prefsProvider).currency);
    String m(int v, [Currency? c]) => hidden ? '••••' : MoneyFormat.format(v, c ?? cur);

    return Scaffold(
      appBar: const SubPageBar(title: 'Budget du mois'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xxl),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mois précédent',
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(() => _month = shiftMonth(_month, -1)),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      DateFormatFr.monthYearCap(monthStart(_month)),
                      textAlign: TextAlign.center,
                      style: context.text.titleLarge,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Mois suivant',
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () => setState(() => _month = shiftMonth(_month, 1)),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            ...switch (budget) {
              AsyncValue(:final value?) => _content(context, value, projects, m),
              AsyncValue(isLoading: true) => const [Center(child: CircularProgressIndicator())],
              _ => [
                EmptyState(
                  illustration: 'empty_projects',
                  title: _month == current ? 'Pas encore de budget ce mois-ci' : 'Aucun budget pour ce mois',
                  message:
                      'Indiquez ce qui vous reste pour épargner après vos dépenses essentielles, '
                      'puis répartissez-le entre vos projets. Rien n’est prélevé : vous déclarez vos versements vous-même.',
                  action: AppButton(
                    label: 'Définir mon budget',
                    icon: Icons.account_balance_wallet_outlined,
                    onPressed: () => context.push('/budget/edit/$_month'),
                  ),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    MonthBudget b,
    List<ProjectSnapshot> projects,
    String Function(int, [Currency?]) m,
  ) {
    final c = context.colors;
    final hidden = ref.read(prefsProvider).hideAmounts;
    final byId = {for (final s in projects) s.id: s};
    final rows = [
      for (final e in b.allocations.entries)
        if (byId[e.key] != null) (byId[e.key]!, e.value),
    ]..sort((x, y) => y.$2.compareTo(x.$2));
    final declared = rows.fold<int>(0, (t, r) => t + declaredInMonth(r.$1, b.month).clamp(0, r.$2));
    return [
      SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Disponible pour épargner', style: context.text.labelLarge),
            const SizedBox(height: 2),
            AmountText(b.available, b.currency, hidden: hidden, style: context.text.headlineSmall),
            if (b.income != null && b.essentials != null)
              Text(
                'Revenus ${m(b.income!, b.currency)} − dépenses essentielles ${m(b.essentials!, b.currency)}',
                style: context.text.bodySmall,
              ),
            const SizedBox(height: Space.sm),
            SavingsProgressBar(
              bp: b.allocated == 0 ? 0 : (declared * 10000 ~/ b.allocated),
              height: 10,
              label: 'Versements déclarés sur la part répartie',
            ),
            const SizedBox(height: Space.xs),
            Text(
              'Versé ${m(declared, b.currency)} sur ${m(b.allocated, b.currency)} réparti'
              '${b.unallocated > 0 ? ' · ${m(b.unallocated, b.currency)} non réparti' : ''}',
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
      const SizedBox(height: Space.md),
      const SectionTitle('Répartition'),
      if (rows.isEmpty)
        const InlineMessage(text: 'Aucune part prévue pour vos projets ce mois-ci.')
      else
        for (final (s, planned) in rows) ...[
          _AllocationTile(snapshot: s, planned: planned, month: b.month, money: m),
          const SizedBox(height: Space.sm),
        ],
      const SizedBox(height: Space.sm),
      AppButton(
        label: 'Modifier le budget',
        icon: Icons.edit_outlined,
        kind: ButtonKind.secondary,
        onPressed: () => context.push('/budget/edit/${b.month}'),
      ),
      const SizedBox(height: Space.sm),
      Text(
        'Une part est une intention : elle ne déplace aucun argent. Seuls les versements que vous déclarez comptent '
        'dans votre épargne.',
        style: context.text.bodySmall?.copyWith(color: c.textSecondary),
      ),
    ];
  }
}

class _AllocationTile extends StatelessWidget {
  const _AllocationTile({required this.snapshot, required this.planned, required this.month, required this.money});
  final ProjectSnapshot snapshot;
  final int planned;
  final String month;
  final String Function(int, [Currency?]) money;

  @override
  Widget build(BuildContext context) {
    final s = snapshot;
    final done = declaredInMonth(s, month).clamp(0, planned);
    final rest = planned - done;
    final canDeposit = rest > 0 && s.project.status == ProjectStatus.active;
    return SectionCard(
      onTap: () => context.push('/projects/${s.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Illustration('cat_${s.project.category.id}', size: 40),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.project.name, style: context.text.titleMedium),
                    Text(
                      'Prévu ${money(planned, s.currency)} · versé ${money(done, s.currency)}',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          SavingsProgressBar(
            bp: planned == 0 ? 0 : done * 10000 ~/ planned,
            height: 8,
            label: 'Part versée de ${s.project.name}',
          ),
          if (canDeposit) ...[
            const SizedBox(height: Space.sm),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton(
                label: 'Verser ${money(rest, s.currency)}',
                icon: Icons.add_rounded,
                kind: ButtonKind.subtle,
                expand: false,
                onPressed: () => context.push('/projects/${s.id}/deposit?amount=$rest'),
              ),
            ),
          ] else if (rest == 0)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Text(
                'Part du mois versée ✓',
                style: context.text.labelMedium?.copyWith(color: context.colors.successText),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte d'accueil : budget du mois en cours (ou invitation à le définir).
class BudgetHomeCard extends ConsumerWidget {
  const BudgetHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = monthKey(ref.watch(clockProvider).today());
    final b = ref.watch(budgetProvider(month)).value;
    final projects = ref.watch(projectsProvider).value ?? const <ProjectSnapshot>[];
    final hidden = ref.watch(prefsProvider).hideAmounts;
    final c = context.colors;
    final title = 'Budget de ${DateFormatFr.monthYear(monthStart(month))}';
    String subtitle;
    if (b == null) {
      subtitle = 'Définissez ce que vous pouvez épargner ce mois et répartissez-le.';
    } else {
      final byId = {for (final s in projects) s.id: s};
      var done = 0;
      for (final e in b.allocations.entries) {
        final s = byId[e.key];
        if (s != null) done += declaredInMonth(s, month).clamp(0, e.value);
      }
      String m(int v) => hidden ? '••••' : MoneyFormat.format(v, b.currency);
      subtitle = 'Versé ${m(done)} sur ${m(b.allocated)} réparti';
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: SectionCard(
        onTap: () => context.push('/budget'),
        padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.sm, Space.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.limeContainer, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.account_balance_wallet_outlined, color: c.primary),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  Text(subtitle, style: context.text.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
