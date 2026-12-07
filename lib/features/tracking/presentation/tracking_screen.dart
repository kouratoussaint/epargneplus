import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../../projects/domain/project.dart';
import '../data/export_service.dart';

/// Séries agrégées (une devise) : réel = cumul des opérations datées ; prévision = net + échéances futures.
(List<ChartPoint>, List<ChartPoint>) aggregateSeries(List<ProjectSnapshot> set, CivilDate today) {
  if (set.isEmpty) return (const [], const []);
  final deltas = <CivilDate, int>{};
  for (final s in set) {
    deltas[s.project.initialDate] = (deltas[s.project.initialDate] ?? 0) + s.project.initial;
    for (final e in s.ledger.entries) {
      deltas[e.effectiveDate] = (deltas[e.effectiveDate] ?? 0) + s.ledger.signedAmount(e);
    }
  }
  final dates = deltas.keys.toList()..sort();
  var cum = 0;
  final actual = <ChartPoint>[];
  for (final d in dates) {
    if (d > today) break;
    cum += deltas[d]!;
    actual.add(ChartPoint(d, cum));
  }
  if (actual.isNotEmpty && actual.last.date < today) actual.add(ChartPoint(today, cum));
  final fut = <CivilDate, int>{};
  for (final s in set.where((s) => s.project.status == ProjectStatus.active)) {
    for (final i in s.metrics.installments) {
      if (i.state == InstallmentState.covered || i.installment.dueDate < today) continue;
      fut[i.installment.dueDate] = (fut[i.installment.dueDate] ?? 0) + i.remainder;
    }
  }
  final forecast = <ChartPoint>[];
  if (fut.isNotEmpty) {
    var f = cum;
    forecast.add(ChartPoint(today, f));
    for (final d in fut.keys.toList()..sort()) {
      f += fut[d]!;
      forecast.add(ChartPoint(d, f));
    }
  }
  return (actual, forecast);
}

Future<void> exportData(
  BuildContext context,
  WidgetRef ref,
  List<ProjectSnapshot> projects, {
  required bool pdf,
}) async {
  final ok = await confirmDialog(
    context,
    title: pdf ? 'Exporter un rapport PDF ?' : 'Exporter les opérations (CSV) ?',
    message:
        'Les fichiers exportés peuvent contenir des données personnelles (noms de projets, montants, notes). '
        'Ils sont partagés uniquement via l’application que vous choisirez. Aucun envoi automatique.',
    confirm: 'Exporter',
  );
  if (!ok || !context.mounted) return;
  final dir = await getTemporaryDirectory();
  final stamp = DateTime.now().toIso8601String().substring(0, 10);
  final file = File('${dir.path}/epargne-plus-$stamp.${pdf ? 'pdf' : 'csv'}');
  try {
    if (pdf) {
      final bytes = await buildReportPdf(
        projects,
        regular: await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'),
        bold: await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'),
        generatedAt: ref.read(clockProvider).now(),
        logo: (await rootBundle.load('assets/brand/logo_lockup.png')).buffer.asUint8List(),
      );
      await file.writeAsBytes(bytes, flush: true);
    } else {
      await file.writeAsString(buildOperationsCsv(projects), flush: true);
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: pdf ? 'application/pdf' : 'text/csv')],
        subject: 'Épargne+ — export du $stamp',
      ),
    );
  } on Object {
    if (context.mounted) showAppSnack(context, 'Export impossible.', tone: ChipTone.danger);
  } finally {
    // Fichier temporaire supprimé après le partage.
    try {
      if (await file.exists()) await file.delete();
    } on Object {
      // ignoré
    }
  }
}

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});
  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  String? _currency;
  bool _includeArchived = false;

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final hidden = prefs.hideAmounts;
    final all = ref.watch(projectsProvider).value ?? const <ProjectSnapshot>[];
    final today = ref.watch(clockProvider).today();
    final motion = MotionPolicy.of(context, prefs);
    final currencies = {for (final s in all) s.currency.code}.toList()
      ..sort((a, b) => a == 'XOF' ? -1 : (b == 'XOF' ? 1 : a.compareTo(b)));
    final cur = _currency != null && currencies.contains(_currency)
        ? _currency!
        : (currencies.isEmpty ? prefs.currency : currencies.first);
    final currency = Currency.byCode(cur);
    final set = all
        .where((s) => s.currency.code == cur && (_includeArchived || s.project.status != ProjectStatus.archived))
        .toList();
    final (actual, forecast) = aggregateSeries(set, today);
    final totals = computeGlobal(set.map((s) => ProjectAmounts(currency: cur, net: s.net, target: s.project.target)));
    final deposits = set.fold<int>(0, (a, s) => a + s.ledger.totalDeposits);
    final withdrawals = set.fold<int>(0, (a, s) => a + s.ledger.totalWithdrawals);
    final upcoming = <(ProjectSnapshot, InstallmentStatus)>[
      for (final s in set.where((s) => s.project.status == ProjectStatus.active))
        for (final i in s.metrics.installments)
          if (i.state != InstallmentState.covered && i.installment.dueDate >= today) (s, i),
    ]..sort((a, b) => a.$2.installment.dueDate.compareTo(b.$2.installment.dueDate));
    final recent =
        <(ProjectSnapshot, LedgerEntry)>[
          for (final s in set)
            for (final e in s.ledger.entries) (s, e),
        ]..sort((a, b) {
          final c = b.$2.effectiveDate.compareTo(a.$2.effectiveDate);
          return c != 0 ? c : b.$2.createdAt.compareTo(a.$2.createdAt);
        });
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            BrandHeader(
              unread: ref.watch(unreadCountProvider),
              initial: prefs.firstName,
              onNotifications: () => context.push('/notifications'),
              onProfile: () => context.go('/profile'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screenH),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(header: true, child: Text('Suivi', style: context.text.headlineMedium)),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Exporter',
                        icon: const Icon(Icons.ios_share_rounded),
                        enabled: all.isNotEmpty,
                        onSelected: (v) => exportData(context, ref, all, pdf: v == 'pdf'),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'csv', child: Text('Exporter les opérations (CSV)')),
                          PopupMenuItem(value: 'pdf', child: Text('Exporter un rapport (PDF)')),
                        ],
                      ),
                    ],
                  ),
                  if (all.isEmpty)
                    const EmptyState(
                      title: 'Rien à suivre pour l’instant',
                      message: 'Vos courbes et votre historique apparaîtront après la création d’un projet.',
                      illustration: 'tracking_empty',
                    )
                  else ...[
                    Wrap(
                      spacing: Space.xs,
                      runSpacing: Space.xs,
                      children: [
                        if (currencies.length > 1)
                          for (final code in currencies)
                            ChoiceChip(
                              label: Text(code),
                              selected: code == cur,
                              onSelected: (_) => setState(() => _currency = code),
                            ),
                        FilterChip(
                          label: const Text('Inclure les archives'),
                          selected: _includeArchived,
                          onSelected: (v) => setState(() => _includeArchived = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      'Ensemble : ${set.length} projet(s) en $cur${_includeArchived ? ', archives incluses' : ', hors archives'}.',
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: Space.sm),
                    if (totals.isNotEmpty)
                      TileGrid(
                        children: [
                          StatTile(
                            label: 'Net déclaré',
                            icon: Icons.savings_outlined,
                            value: hidden ? '••••' : MoneyFormat.format(totals.first.sumNet, currency),
                          ),
                          StatTile(
                            label: 'Progression',
                            icon: Icons.track_changes_rounded,
                            value: MoneyFormat.percentBp(totals.first.percentBp),
                            tint: c.limeContainer,
                          ),
                          StatTile(
                            label: 'Versements',
                            icon: Icons.south_west_rounded,
                            value: hidden ? '••••' : MoneyFormat.format(deposits, currency),
                            tint: c.turquoiseContainer,
                          ),
                          StatTile(
                            label: 'Retraits',
                            icon: Icons.north_east_rounded,
                            value: hidden ? '••••' : MoneyFormat.format(withdrawals, currency),
                          ),
                        ],
                      ),
                    const SizedBox(height: Space.sm),
                    SavingsChartCard(
                      title: 'Réel et prévision',
                      currency: currency,
                      actual: actual,
                      forecast: forecast,
                      animate: motion.animate,
                    ),
                    const SizedBox(height: Space.sm),
                    SectionCard(
                      onTap: () => context.push('/reports'),
                      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.sm, Space.sm),
                      child: Row(
                        children: [
                          Icon(Icons.assessment_outlined, color: context.colors.primary),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Rapports détaillés', style: context.text.titleSmall),
                                Text(
                                  'Bilan du mois, du trimestre ou de l’année : prévu et réalisé, par projet.',
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const SectionTitle('Répartition par projet'),
                    SectionCard(
                      child: Column(
                        children: [
                          for (final s in ([...set]..sort((a, b) => b.net.compareTo(a.net))))
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: MergeSemantics(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            s.project.name,
                                            style: context.text.titleSmall,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          totals.isEmpty || totals.first.sumNet == 0
                                              ? '0 %'
                                              : MoneyFormat.percentBp(
                                                  progressBasisPoints(s.net, totals.first.sumNet, cap: false),
                                                  decimals: 0,
                                                ),
                                          style: context.text.labelMedium,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    SavingsProgressBar(
                                      bp: totals.isEmpty || totals.first.sumNet == 0
                                          ? 0
                                          : progressBasisPoints(s.net, totals.first.sumNet),
                                      height: 8,
                                      label: 'Part de ${s.project.name}',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SectionTitle(
                      'Versements prévus à venir',
                      action: 'Calendrier',
                      onAction: () => context.push('/tracking/calendar'),
                    ),
                    if (upcoming.isEmpty)
                      const InlineMessage(text: 'Aucun versement prévu à venir.')
                    else
                      SectionCard(
                        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
                        child: Column(
                          children: [
                            for (final (s, i) in upcoming.take(5))
                              AmountListRow(
                                leading: Illustration('cat_${s.project.category.id}', size: 36),
                                title: s.project.name,
                                subtitle: DateFormatFr.dmy(i.installment.dueDate),
                                amount: hidden ? '••••' : MoneyFormat.format(i.remainder, currency),
                                onTap: () => context.push('/projects/${s.id}'),
                              ),
                          ],
                        ),
                      ),
                    SectionTitle('Historique', action: 'Tout voir', onAction: () => context.push('/tracking/history')),
                    if (recent.isEmpty)
                      const InlineMessage(text: 'Aucune opération déclarée.')
                    else
                      SectionCard(
                        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 4),
                        child: Column(
                          children: [
                            for (final (s, e) in recent.take(6))
                              TransactionRow(
                                entry: e,
                                signed: s.ledger.signedAmount(e),
                                currency: s.currency,
                                projectName: s.project.name,
                                reversed: s.ledger.isReversed(e.id),
                                hidden: hidden,
                                onTap: () => context.push('/projects/${s.id}'),
                              ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Historique filtrable (projet, nature).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.projectId});
  final String? projectId;
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late String? _project = widget.projectId;
  LedgerType? _type;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(projectsProvider).value ?? const <ProjectSnapshot>[];
    final hidden = ref.watch(prefsProvider).hideAmounts;
    final rows =
        <(ProjectSnapshot, LedgerEntry)>[
          for (final s in all)
            if (_project == null || s.id == _project)
              for (final e in s.ledger.entries)
                if (_type == null || e.type == _type) (s, e),
        ]..sort((a, b) {
          final c = b.$2.effectiveDate.compareTo(a.$2.effectiveDate);
          return c != 0 ? c : b.$2.createdAt.compareTo(a.$2.createdAt);
        });
    return Scaffold(
      appBar: SubPageBar(
        title: 'Historique',
        actions: [
          IconButton(
            tooltip: 'Exporter (CSV)',
            onPressed: all.isEmpty ? null : () => exportData(context, ref, all, pdf: false),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
          children: [
            DropdownButtonFormField<String?>(
              initialValue: _project,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Projet'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Tous les projets')),
                for (final s in all)
                  DropdownMenuItem(
                    value: s.id,
                    child: Text(s.project.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _project = v),
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.xs,
              children: [
                ChoiceChip(
                  label: const Text('Toutes'),
                  selected: _type == null,
                  onSelected: (_) => setState(() => _type = null),
                ),
                for (final t in LedgerType.values)
                  ChoiceChip(label: Text(t.label), selected: _type == t, onSelected: (_) => setState(() => _type = t)),
              ],
            ),
            const SizedBox(height: Space.sm),
            if (rows.isEmpty)
              const EmptyState(
                title: 'Aucune opération',
                message: 'Aucune opération ne correspond à ces filtres.',
                illustration: 'tracking_empty',
              )
            else
              SectionCard(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 4),
                child: Column(
                  children: [
                    for (final (s, e) in rows)
                      TransactionRow(
                        entry: e,
                        signed: s.ledger.signedAmount(e),
                        currency: s.currency,
                        projectName: s.project.name,
                        reversed: s.ledger.isReversed(e.id),
                        hidden: hidden,
                        onTap: () => context.push('/projects/${s.id}'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Calendrier des échéances à venir, groupées par mois.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(projectsProvider).value ?? const <ProjectSnapshot>[];
    final hidden = ref.watch(prefsProvider).hideAmounts;
    final today = ref.watch(clockProvider).today();
    final items = <(ProjectSnapshot, InstallmentStatus)>[
      for (final s in all.where((s) => s.project.status == ProjectStatus.active))
        for (final i in s.metrics.installments)
          if (i.state != InstallmentState.covered) (s, i),
    ]..sort((a, b) => a.$2.installment.dueDate.compareTo(b.$2.installment.dueDate));
    final byMonth = <String, List<(ProjectSnapshot, InstallmentStatus)>>{};
    for (final it in items.take(240)) {
      byMonth.putIfAbsent(DateFormatFr.monthYearCap(it.$2.installment.dueDate), () => []).add(it);
    }
    return Scaffold(
      appBar: const SubPageBar(title: 'Calendrier'),
      body: SafeArea(
        top: false,
        child: items.isEmpty
            ? const EmptyState(
                title: 'Aucun versement prévu',
                message: 'Vos versements prévus apparaîtront ici.',
                illustration: 'sim_amount',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
                children: [
                  for (final m in byMonth.entries) ...[
                    SectionTitle(m.key),
                    SectionCard(
                      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
                      child: Column(
                        children: [
                          for (final (s, i) in m.value)
                            AmountListRow(
                              leading: CircleAvatar(
                                backgroundColor: i.overdue
                                    ? (context.isDark ? const Color(0xFF3D2F14) : const Color(0xFFFFF1DB))
                                    : context.colors.surfaceTint,
                                child: Text(
                                  '${i.installment.dueDate.day}',
                                  style: TextStyle(fontWeight: FontWeight.w800, color: context.colors.textPrimary),
                                ),
                              ),
                              title: s.project.name,
                              subtitle: i.overdue
                                  ? 'Passée · votre plan peut être ajusté'
                                  : (i.installment.dueDate == today
                                        ? 'Aujourd’hui'
                                        : DateFormatFr.dmy(i.installment.dueDate)),
                              amount: hidden ? '••••' : MoneyFormat.format(i.remainder, s.currency),
                              onTap: () => context.push('/projects/${s.id}'),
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
}
