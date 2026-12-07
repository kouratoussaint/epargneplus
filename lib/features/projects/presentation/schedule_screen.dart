import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import 'project_detail_screen.dart';

/// Échéancier complet : affectation FIFO des montants déclarés, reliquats, versions antérieures.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(projectProvider(projectId)).value;
    final hidden = ref.watch(prefsProvider).hideAmounts;
    final today = ref.watch(clockProvider).today();
    if (s == null) {
      return const Scaffold(
        appBar: SubPageBar(title: 'Échéancier'),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final m = s.metrics;
    final covered = m.installments.where((i) => i.state == InstallmentState.covered).length;
    return Scaffold(
      appBar: const SubPageBar(title: 'Échéancier'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
          children: [
            InlineMessage(
              text:
                  'Les échéances sont des prévisions, jamais des versements réels. Vos versements déclarés '
                  'couvrent les échéances dans l’ordre (premières d’abord).',
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                StatusChip(
                  label: '$covered / ${m.installments.length} couvertes',
                  icon: Icons.check_circle_outline,
                  tone: ChipTone.success,
                ),
                if (m.overdue.isNotEmpty)
                  StatusChip(
                    label: '${m.overdue.length} passée(s) non couverte(s)',
                    icon: Icons.event_busy_outlined,
                    tone: ChipTone.warning,
                  ),
                if (!hidden)
                  StatusChip(
                    label: 'Prévu à date : ${MoneyFormat.format(m.plannedToDate, s.currency)}',
                    icon: Icons.timeline,
                    tone: ChipTone.info,
                  ),
              ],
            ),
            const SizedBox(height: Space.sm),
            SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
              child: Column(
                children: [
                  for (final st in m.installments)
                    InstallmentRow(status: st, currency: s.currency, today: today, hidden: hidden),
                  if (m.installments.isEmpty)
                    const Padding(padding: EdgeInsets.all(8), child: Text('Aucune échéance planifiée.')),
                ],
              ),
            ),
            if (s.versions.length > 1) ...[
              const SectionTitle('Versions précédentes (historique)'),
              for (final v in s.versions.reversed.skip(1))
                ExpansionTile(
                  title: Text('Version ${v.version} — depuis le ${DateFormatFr.short(v.effectiveAt)}'),
                  subtitle: Text(
                    v.installments.isEmpty
                        ? 'Sans échéancier'
                        : '${v.installments.length} échéance(s), ${MoneyFormat.format(v.amount, s.currency)} ${v.frequency.perPeriod}',
                  ),
                  children: [
                    for (final i in v.installments.take(120))
                      ListTile(
                        dense: true,
                        title: Text(DateFormatFr.short(i.dueDate)),
                        trailing: Text(hidden ? '••••' : MoneyFormat.format(i.planned, s.currency)),
                      ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
