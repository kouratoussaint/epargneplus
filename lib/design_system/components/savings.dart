import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/engine/engine.dart';
import '../../features/projects/domain/project.dart';
import '../theme.dart';
import '../tokens.dart';
import 'feedback.dart';

extension DisplayStatusUi on DisplayStatus {
  String get label => switch (this) {
    DisplayStatus.active => 'Actif',
    DisplayStatus.toReview => 'À revoir',
    DisplayStatus.paused => 'En pause',
    DisplayStatus.reached => 'Atteint',
    DisplayStatus.archived => 'Archivé',
  };
  IconData get icon => switch (this) {
    DisplayStatus.active => Icons.trending_up_rounded,
    DisplayStatus.toReview => Icons.tune_rounded,
    DisplayStatus.paused => Icons.pause_circle_outline_rounded,
    DisplayStatus.reached => Icons.emoji_events_outlined,
    DisplayStatus.archived => Icons.inventory_2_outlined,
  };
  ChipTone get tone => switch (this) {
    DisplayStatus.active => ChipTone.info,
    DisplayStatus.toReview => ChipTone.warning,
    DisplayStatus.paused => ChipTone.neutral,
    DisplayStatus.reached => ChipTone.success,
    DisplayStatus.archived => ChipTone.neutral,
  };
}

class StatusChipFor extends StatelessWidget {
  const StatusChipFor(this.status, {super.key});
  final DisplayStatus status;
  @override
  Widget build(BuildContext context) => StatusChip(label: status.label, icon: status.icon, tone: status.tone);
}

/// Carte projet : miniature, titre, cible, net, pourcentage, barre, échéance et statut.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.snapshot,
    required this.onTap,
    this.hidden = false,
    this.compact = false,
  });
  final ProjectSnapshot snapshot;
  final VoidCallback onTap;
  final bool hidden;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = snapshot.project;
    final m = snapshot.metrics;
    final c = context.colors;
    final end = snapshot.plannedEnd;
    return Semantics(
      button: true,
      label:
          '${p.name}, ${hidden ? 'montants masqués' : '${MoneyFormat.format(m.net, p.currency)} sur ${MoneyFormat.format(p.target, p.currency)}'}, '
          '${MoneyFormat.percentBp(m.progressBp, decimals: 0)}, ${snapshot.displayStatus.label}',
      excludeSemantics: true,
      child: SectionCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Illustration('cat_${p.category.id}', size: compact ? 44 : 52),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: context.text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      StatusChipFor(snapshot.displayStatus),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            Row(
              children: [
                Icon(Icons.track_changes_rounded, size: 16, color: c.successText),
                const SizedBox(width: 4),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'Objectif : ',
                      children: [
                        TextSpan(
                          text: hidden ? '••••••' : MoneyFormat.format(p.target, p.currency),
                          style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                        ),
                      ],
                    ),
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AmountText(
                    m.net,
                    p.currency,
                    hidden: hidden,
                    style: amountStyle(context, size: compact ? 16 : 17, weight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 6),
                PercentPill(bp: m.progressBp),
              ],
            ),
            const SizedBox(height: Space.xs),
            SavingsProgressBar(bp: m.progressBp, label: 'Progression de ${p.name}'),
            if (!compact && end != null) ...[
              const SizedBox(height: Space.xs),
              Row(
                children: [
                  Icon(Icons.event_outlined, size: 15, color: c.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(child: Text('Échéance prévue : ${DateFormatFr.short(end)}', style: context.text.bodySmall)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Grille responsive : 2 colonnes si la largeur et la taille de texte le permettent, sinon 1.
class ResponsiveCardGrid extends StatelessWidget {
  const ResponsiveCardGrid({super.key, required this.children, this.minCardWidth = 168});
  final List<Widget> children;
  final double minCardWidth;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, cons) {
        final cols = (cons.maxWidth >= minCardWidth * 2 + Space.sm && scale <= 1.15) ? 2 : 1;
        if (cols == 1) {
          return Column(
            children: [
              for (final w in children)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.sm),
                  child: w,
                ),
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          rows.add(
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: children[i]),
                    const SizedBox(width: Space.sm),
                    Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
                  ],
                ),
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

/// Action rapide : icône + verbe court.
class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.tint,
    required this.iconBg,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color tint;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: tint,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ligne d'opération : date, nature, montant signé (+/−) et texte, projet.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.entry,
    required this.signed,
    required this.currency,
    this.projectName,
    this.reversed = false,
    this.onTap,
    this.hidden = false,
  });
  final LedgerEntry entry;
  final int signed;
  final Currency currency;
  final String? projectName;
  final bool reversed;
  final VoidCallback? onTap;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (icon, color, label) = switch (entry.type) {
      LedgerType.deposit => (Icons.south_west_rounded, c.successText, 'Versement déclaré'),
      LedgerType.withdrawal => (Icons.north_east_rounded, c.warning, 'Retrait déclaré'),
      LedgerType.reversal => (Icons.undo_rounded, c.textSecondary, 'Annulation'),
    };
    final amount = hidden ? '••••••' : MoneyFormat.format(signed, currency, signed: true);
    return Semantics(
      label:
          '$label${reversed ? ', annulé' : ''}, $amount, le ${DateFormatFr.long(entry.effectiveDate)}'
          '${projectName != null ? ', projet $projectName' : ''}',
      button: onTap != null,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.text.titleSmall),
                    Text(
                      [
                        DateFormatFr.short(entry.effectiveDate),
                        ?projectName,
                        if (entry.note != null) entry.note!,
                      ].join(' · '),
                      style: context.text.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: amountStyle(
                      context,
                      size: 15,
                      weight: FontWeight.w800,
                      color: reversed ? c.textSecondary : color,
                    ).copyWith(decoration: reversed ? TextDecoration.lineThrough : null),
                  ),
                  if (reversed) const StatusChip(label: 'Annulé', icon: Icons.block_rounded, tone: ChipTone.neutral),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChartPoint {
  const ChartPoint(this.date, this.value);
  final CivilDate date;
  final int value;
}

/// Courbe réel / prévision avec légende, axes lisibles, résumé textuel et tableau accessible.
class SavingsChartCard extends StatefulWidget {
  const SavingsChartCard({
    super.key,
    required this.title,
    required this.currency,
    required this.actual,
    required this.forecast,
    this.target,
    this.animate = true,
  });
  final String title;
  final Currency currency;
  final List<ChartPoint> actual;
  final List<ChartPoint> forecast;
  final int? target;
  final bool animate;

  @override
  State<SavingsChartCard> createState() => _SavingsChartCardState();
}

class _SavingsChartCardState extends State<SavingsChartCard> {
  bool _table = false;

  String _compact(double v) {
    final c = widget.currency;
    final major = v / c.minorPerMajor;
    if (major.abs() >= 1e9) return '${(major / 1e9).toStringAsFixed(major % 1e9 == 0 ? 0 : 1).replaceAll('.', ',')} Md';
    if (major.abs() >= 1e6) return '${(major / 1e6).toStringAsFixed(major % 1e6 == 0 ? 0 : 1).replaceAll('.', ',')} M';
    if (major.abs() >= 1e3) return '${(major / 1e3).toStringAsFixed(0)} k';
    return major.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final all = [...widget.actual, ...widget.forecast];
    if (all.isEmpty) {
      return SectionCard(child: Text('Aucune donnée à afficher pour le moment.', style: context.text.bodyMedium));
    }
    final x0 = all.map((p) => p.date.epochDay).reduce((a, b) => a < b ? a : b);
    final x1 = all.map((p) => p.date.epochDay).reduce((a, b) => a > b ? a : b);
    var yMax = all.map((p) => p.value).reduce((a, b) => a > b ? a : b).toDouble();
    if (widget.target != null && widget.target! > yMax) yMax = widget.target!.toDouble();
    if (yMax <= 0) yMax = 1;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    List<FlSpot> spots(List<ChartPoint> pts) => [
      for (final p in pts) FlSpot((p.date.epochDay - x0).toDouble(), p.value.toDouble()),
    ];
    final lastActual = widget.actual.isEmpty ? null : widget.actual.last;
    final lastForecast = widget.forecast.isEmpty ? null : widget.forecast.last;
    final summary = StringBuffer('${widget.title}. ');
    if (lastActual != null) {
      summary.write(
        'Épargne réelle déclarée : ${MoneyFormat.format(lastActual.value, widget.currency)} au ${DateFormatFr.long(lastActual.date)}. ',
      );
    }
    if (lastForecast != null) {
      summary.write(
        'Prévision : ${MoneyFormat.format(lastForecast.value, widget.currency)} au ${DateFormatFr.long(lastForecast.date)}.',
      );
    }
    final span = (x1 - x0).toDouble();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart_rounded, color: c.primary),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Semantics(header: true, child: Text(widget.title, style: context.text.titleMedium)),
              ),
              TextButton(
                onPressed: () => setState(() => _table = !_table),
                child: Text(_table ? 'Graphique' : 'Tableau'),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Wrap(
            spacing: Space.md,
            runSpacing: 4,
            children: [
              _Legend(color: c.successText, label: 'Réel déclaré', dashed: false),
              if (widget.forecast.isNotEmpty) _Legend(color: c.primary, label: 'Prévision', dashed: true),
            ],
          ),
          const SizedBox(height: Space.sm),
          if (_table)
            _ChartTable(actual: widget.actual, forecast: widget.forecast, currency: widget.currency)
          else
            Semantics(
              label: summary.toString(),
              excludeSemantics: true,
              child: SizedBox(
                height: 190,
                child: LineChart(
                  duration: widget.animate && !reduced ? Motion.chart : Duration.zero,
                  LineChartData(
                    minX: 0,
                    maxX: span <= 0 ? 1 : span,
                    minY: 0,
                    maxY: yMax * 1.08,
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => c.brandNavy,
                        getTooltipItems: (spots) => [
                          for (final s in spots)
                            LineTooltipItem(
                              '${DateFormatFr.short(CivilDate.fromEpochDay(x0 + s.x.round()))}\n${MoneyFormat.format(s.y.round(), widget.currency)}',
                              const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                        ],
                      ),
                    ),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: yMax / 4,
                      getDrawingHorizontalLine: (_) => FlLine(color: c.outline.withValues(alpha: 0.6), strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
                    extraLinesData: widget.target == null
                        ? null
                        : ExtraLinesData(
                            horizontalLines: [
                              HorizontalLine(
                                y: widget.target!.toDouble(),
                                color: c.accentLime,
                                strokeWidth: 1.5,
                                dashArray: [4, 4],
                                label: HorizontalLineLabel(
                                  show: true,
                                  alignment: Alignment.topLeft,
                                  style: TextStyle(color: c.successText, fontSize: 11, fontWeight: FontWeight.w700),
                                  labelResolver: (_) => 'Objectif',
                                ),
                              ),
                            ],
                          ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 46,
                          interval: yMax / 4,
                          getTitlesWidget: (v, meta) => v >= meta.max && v != 0
                              ? const SizedBox.shrink()
                              : Text(_compact(v), style: context.text.bodySmall),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: span <= 0 ? 1 : span / 3,
                          getTitlesWidget: (v, meta) {
                            final d = CivilDate.fromEpochDay(x0 + v.round());
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '${DateFormatFr.monthsShort[d.month - 1]} ${d.year % 100}',
                                style: context.text.bodySmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      if (widget.actual.isNotEmpty)
                        LineChartBarData(
                          spots: spots(widget.actual),
                          isStepLineChart: true,
                          color: c.successText,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: true, color: c.accentLime.withValues(alpha: 0.18)),
                        ),
                      if (widget.forecast.isNotEmpty)
                        LineChartBarData(
                          spots: spots(widget.forecast),
                          color: c.primary,
                          barWidth: 2.5,
                          dashArray: [6, 4],
                          dotData: const FlDotData(show: false),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, required this.dashed});
  final Color color;
  final String label;
  final bool dashed;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: 22, height: 10, child: CustomPaint(painter: _LegendPainter(color, dashed))),
      const SizedBox(width: 6),
      Flexible(child: Text(label, style: context.text.labelMedium)),
    ],
  );
}

class _LegendPainter extends CustomPainter {
  _LegendPainter(this.color, this.dashed);
  final Color color;
  final bool dashed;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    if (!dashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    } else {
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, y), Offset((x + 4).clamp(0, size.width), y), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LegendPainter old) => old.color != color || old.dashed != dashed;
}

class _ChartTable extends StatelessWidget {
  const _ChartTable({required this.actual, required this.forecast, required this.currency});
  final List<ChartPoint> actual;
  final List<ChartPoint> forecast;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, ChartPoint)>[
      for (final p in actual) ('Réel', p),
      for (final p in forecast.skip(forecast.isEmpty ? 0 : 1)) ('Prévu', p),
    ];
    final shown = rows.length > 24 ? [...rows.take(12), ...rows.skip(rows.length - 12)] : rows;
    return Column(
      children: [
        for (final r in shown)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 56, child: Text(r.$1, style: context.text.labelMedium)),
                Expanded(child: Text(DateFormatFr.short(r.$2.date), style: context.text.bodyMedium)),
                Text(
                  MoneyFormat.format(r.$2.value, currency),
                  style: amountStyle(context, size: 14, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        if (rows.length > shown.length)
          Text('${rows.length - shown.length} lignes intermédiaires masquées', style: context.text.bodySmall),
      ],
    );
  }
}

/// Ligne de liste avec montant à droite qui peut passer à la ligne
/// (remplace ListTile + trailing, qui déborde avec les grands montants ou textes).
class AmountListRow extends StatelessWidget {
  const AmountListRow({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.onTap,
  });
  final Widget leading;
  final String title;
  final String subtitle;
  final String amount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              leading,
              const SizedBox(width: Space.sm),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(subtitle, style: context.text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              Flexible(
                flex: 2,
                child: Text(
                  amount,
                  textAlign: TextAlign.end,
                  style: amountStyle(context, size: 14, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
