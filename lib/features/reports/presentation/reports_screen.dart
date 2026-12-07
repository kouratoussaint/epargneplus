import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../../budget/budget_data.dart';
import '../../projects/domain/project.dart';
import '../report_data.dart';
import 'report_export.dart';

/// Rapports étendus : bilan par mois, trimestre ou année ; prévu comparé au réalisé ; détail par projet.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});
  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriodKind _kind = ReportPeriodKind.month;
  late ReportPeriod _period = ReportPeriod.containing(_kind, ref.read(clockProvider).today());

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider).value ?? const <ProjectSnapshot>[];
    final prefs = ref.watch(prefsProvider);
    final cur = Currency.byCode(prefs.currency);
    final hidden = prefs.hideAmounts;
    final report = buildPeriodReport(projects, _period, cur);
    var budgeted = 0;
    var hasBudget = false;
    for (final m in _period.months) {
      final b = ref.watch(budgetProvider(monthKey(m))).value;
      if (b != null) {
        hasBudget = true;
        budgeted += b.allocated;
      }
    }
    String money(int v, {bool signed = false}) => hidden ? '••••' : MoneyFormat.format(v, cur, signed: signed);
    final t = report.total;
    final c = context.colors;

    return Scaffold(
      appBar: SubPageBar(
        title: 'Rapports',
        actions: [
          IconButton(
            tooltip: 'Exporter ce rapport (PDF)',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: report.isEmpty
                ? null
                : () => exportPeriodReport(context, ref, report, budgeted: hasBudget ? budgeted : null),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xxl),
          children: [
            SegmentedButton<ReportPeriodKind>(
              segments: [for (final k in ReportPeriodKind.values) ButtonSegment(value: k, label: Text(k.label))],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() {
                _kind = s.first;
                _period = ReportPeriod.containing(_kind, _period.start);
              }),
            ),
            const SizedBox(height: Space.sm),
            Row(
              children: [
                IconButton(
                  tooltip: 'Période précédente',
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(() => _period = _period.shift(-1)),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        header: true,
                        child: Text(_period.label, style: context.text.titleLarge, textAlign: TextAlign.center),
                      ),
                      Text(_period.range, style: context.text.bodySmall, textAlign: TextAlign.center),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Période suivante',
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () => setState(() => _period = _period.shift(1)),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            if (report.isEmpty)
              const InlineMessage(text: 'Aucune épargne déclarée ni prévue sur cette période.')
            else ...[
              TileGrid(
                children: [
                  StatTile(label: 'Au début', icon: Icons.first_page_rounded, value: money(t.opening)),
                  StatTile(
                    label: 'Versements',
                    icon: Icons.south_west_rounded,
                    value: money(t.deposits),
                    tint: c.limeContainer,
                  ),
                  StatTile(label: 'Retraits', icon: Icons.north_east_rounded, value: money(t.withdrawals)),
                  StatTile(
                    label: 'À la fin',
                    icon: Icons.last_page_rounded,
                    value: money(t.closing),
                    tint: c.turquoiseContainer,
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Prévu et réalisé', style: context.text.titleSmall),
                    const SizedBox(height: 4),
                    _Line(label: 'Versements prévus sur la période', value: money(t.planned)),
                    _Line(label: 'Épargne nette déclarée', value: money(t.net, signed: true), bold: true),
                    if (t.initialInPeriod > 0)
                      _Line(label: 'Épargne initiale (projets commencés)', value: money(t.initialInPeriod)),
                    if (hasBudget) _Line(label: 'Budget réparti sur la période', value: money(budgeted)),
                    const SizedBox(height: Space.xs),
                    if (t.realisationBp != null) ...[
                      SavingsProgressBar(
                        bp: t.realisationBp!.clamp(0, 10000),
                        height: 10,
                        label: 'Réalisation du prévu',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t.realisationBp! >= 10000
                            ? 'Prévu atteint (${_pct(t.realisationBp!)}).'
                            : '${_pct(t.realisationBp!)} du prévu réalisé.',
                        style: context.text.bodySmall,
                      ),
                    ] else
                      Text('Aucun versement n’était prévu sur cette période.', style: context.text.bodySmall),
                    if (t.operations > 0)
                      Text('${t.operations} opération(s) déclarée(s).', style: context.text.bodySmall),
                  ],
                ),
              ),
              if (report.months.isNotEmpty) ...[
                const SectionTitle('Mois par mois'),
                _MonthsChart(report: report, hidden: hidden),
              ],
              const SectionTitle('Par projet'),
              for (final l in report.lines) ...[_ProjectLine(line: l, money: money), const SizedBox(height: Space.sm)],
              if (report.otherCurrencyProjects > 0)
                InlineMessage(
                  text:
                      '${report.otherCurrencyProjects} projet(s) tenu(s) dans une autre devise : non additionné(s) '
                      'à ce rapport en ${cur.code}.',
                ),
              const SizedBox(height: Space.sm),
              Text(
                'Le prévu de chaque mois est celui du plan en vigueur à cette date : un réajustement ne réécrit pas le passé. '
                'Seuls les montants que vous avez déclarés sont comptés comme épargne.',
                style: context.text.bodySmall?.copyWith(color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _pct(int bp) => '${(bp / 100).round()} %';

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label, style: context.text.bodyMedium)),
        const SizedBox(width: Space.sm),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: (bold ? context.text.titleSmall : context.text.bodyMedium)?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ProjectLine extends StatelessWidget {
  const _ProjectLine({required this.line, required this.money});
  final ProjectReportLine line;
  final String Function(int, {bool signed}) money;

  @override
  Widget build(BuildContext context) {
    final s = line.snapshot;
    final f = line.figures;
    return SectionCard(
      onTap: () => context.push('/projects/${s.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Illustration('cat_${s.project.category.id}', size: 36),
              const SizedBox(width: Space.sm),
              Expanded(child: Text(s.project.name, style: context.text.titleMedium)),
            ],
          ),
          const SizedBox(height: Space.xs),
          _Line(label: 'Au début', value: money(f.opening + f.initialInPeriod)),
          _Line(label: 'À la fin', value: money(f.closing)),
          _Line(label: 'Versements / retraits', value: '${money(f.deposits)} / ${money(f.withdrawals)}'),
          _Line(label: 'Prévu', value: money(f.planned)),
          if (f.realisationBp != null) ...[
            const SizedBox(height: 4),
            SavingsProgressBar(
              bp: f.realisationBp!.clamp(0, 10000),
              height: 8,
              label: 'Réalisation du prévu pour ${s.project.name}',
            ),
            const SizedBox(height: 2),
            Text('${_pct(f.realisationBp!)} du prévu', style: context.text.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Barres mensuelles : épargne nette déclarée (pleine) et prévu (claire), avec tableau accessible.
class _MonthsChart extends StatelessWidget {
  const _MonthsChart({required this.report, required this.hidden});
  final PeriodReport report;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cur = report.currency;
    final months = report.months;
    var maxY = 0;
    for (final m in months) {
      maxY = [maxY, m.figures.net, m.figures.planned].reduce((a, b) => a > b ? a : b);
    }
    final summary = StringBuffer('Mois par mois. ');
    for (final m in months) {
      summary.write(
        '${DateFormatFr.monthYear(m.month)} : déclaré ${MoneyFormat.format(m.figures.net, cur)}, '
        'prévu ${MoneyFormat.format(m.figures.planned, cur)}. ',
      );
    }
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Space.md,
            runSpacing: 4,
            children: [
              _Key(color: c.primary, label: 'Épargne nette déclarée'),
              _Key(color: c.primary.withValues(alpha: 0.25), label: 'Prévu'),
            ],
          ),
          const SizedBox(height: Space.sm),
          Semantics(
            label: hidden ? 'Graphique masqué' : summary.toString(),
            excludeSemantics: true,
            child: SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: maxY <= 0 ? 1 : maxY * 1.1,
                  minY: 0,
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(color: c.progressTrack, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: !hidden),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    topTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (v, meta) {
                          final i = v.toInt();
                          if (i < 0 || i >= months.length) return const SizedBox.shrink();
                          if (months.length > 6 && i.isOdd) return const SizedBox.shrink();
                          return Text(
                            '${months[i].month.month.toString().padLeft(2, '0')}/${months[i].month.year % 100}',
                            style: context.text.labelSmall,
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < months.length; i++)
                      BarChartGroupData(
                        x: i,
                        barsSpace: 2,
                        barRods: [
                          BarChartRodData(
                            toY: hidden ? 0 : months[i].figures.net.clamp(0, 1 << 52).toDouble(),
                            color: c.primary,
                            width: months.length > 6 ? 7 : 14,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          BarChartRodData(
                            toY: hidden ? 0 : months[i].figures.planned.toDouble(),
                            color: c.primary.withValues(alpha: 0.25),
                            width: months.length > 6 ? 7 : 14,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ],
                      ),
                  ],
                ),
                duration: MediaQuery.of(context).disableAnimations ? Duration.zero : Motion.chart,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
      ),
      const SizedBox(width: 6),
      Text(label, style: context.text.labelMedium),
    ],
  );
}
