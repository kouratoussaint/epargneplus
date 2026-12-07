import 'package:material_ui/material_ui.dart';

import '../../../core/engine/engine.dart';
import '../../../design_system/design_system.dart';

const _monthLetters = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
const _monthNames = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

/// Choix et réglages du rythme des versements.
/// [forTargetDate] : « Fixer une date » (régulier, progressif, saisonnier) ;
/// sinon « Fixer un montant » (montant fixe ou selon les revenus déclarés).
class RhythmEditor extends StatefulWidget {
  const RhythmEditor({
    super.key,
    required this.forTargetDate,
    required this.value,
    required this.currency,
    required this.onChanged,
  });

  final bool forTargetDate;
  final PlanRhythm value;
  final Currency currency;
  final ValueChanged<PlanRhythm> onChanged;

  @override
  State<RhythmEditor> createState() => _RhythmEditorState();
}

class _RhythmEditorState extends State<RhythmEditor> {
  // Réglages conservés quand on change de rythme (pour revenir sans tout ressaisir).
  late int _stepBp = widget.value.kind == RhythmKind.progressive ? widget.value.stepBp : 500;
  late Set<int> _high = {...widget.value.highMonths};
  late int _highPct = widget.value.kind == RhythmKind.seasonal ? widget.value.highPct : 200;
  late Set<int> _low = {...widget.value.lowMonths};
  late int _lowPct = widget.value.kind == RhythmKind.seasonal ? widget.value.lowPct : 50;
  late int _rateBp = widget.value.kind == RhythmKind.proportional ? widget.value.rateBp : 2000;
  late bool _byMonth = widget.value.kind == RhythmKind.proportional && widget.value.monthlyIncome.toSet().length > 1;
  late final TextEditingController _usual = TextEditingController(
    text: widget.value.kind == RhythmKind.proportional
        ? MoneyField.textFor(widget.value.monthlyIncome.first, widget.currency)
        : '',
  );
  late final List<TextEditingController> _months = [
    for (var m = 0; m < 12; m++)
      TextEditingController(
        text: widget.value.kind == RhythmKind.proportional
            ? MoneyField.textFor(widget.value.monthlyIncome[m], widget.currency)
            : '',
      ),
  ];

  @override
  void dispose() {
    _usual.dispose();
    for (final c in _months) {
      c.dispose();
    }
    super.dispose();
  }

  RhythmKind get _kind => widget.value.kind;

  void _emit(RhythmKind kind) {
    final r = switch (kind) {
      RhythmKind.regular => PlanRhythm.regular,
      RhythmKind.progressive => PlanRhythm.progressive(stepBp: _stepBp),
      RhythmKind.seasonal => PlanRhythm.seasonal(
        highMonths: _high,
        highPct: _highPct,
        lowMonths: _low,
        lowPct: _lowPct,
      ),
      RhythmKind.proportional => PlanRhythm.proportional(
        rateBp: _rateBp,
        monthlyIncome: [
          for (var m = 0; m < 12; m++)
            (_byMonth
                    ? MoneyField.valueOf(_months[m], widget.currency)
                    : MoneyField.valueOf(_usual, widget.currency)) ??
                0,
        ],
      ),
    };
    widget.onChanged(r);
  }

  @override
  Widget build(BuildContext context) {
    final kinds = widget.forTargetDate
        ? [RhythmKind.regular, RhythmKind.progressive, RhythmKind.seasonal]
        : [RhythmKind.regular, RhythmKind.proportional];
    String label(RhythmKind k) => k == RhythmKind.regular && !widget.forTargetDate ? 'Montant fixe' : k.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldRow(
          label: 'Rythme des versements',
          icon: Icons.stacked_line_chart_rounded,
          hint: switch (_kind) {
            RhythmKind.regular =>
              widget.forTargetDate
                  ? 'Le même montant à chaque versement.'
                  : 'Vous choisissez le montant de chaque versement.',
            RhythmKind.progressive => 'Des versements plus petits au début, qui augmentent un peu à chaque fois.',
            RhythmKind.seasonal =>
              'Plus pendant vos mois forts (récolte, activité…), moins ou rien pendant les mois creux.',
            RhythmKind.proportional => 'Chaque versement est une part des revenus que vous indiquez ; ils ne sont jamais considérés comme garantis.',
          },
          child: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final k in kinds)
                ChoiceChip(label: Text(label(k)), selected: _kind == k, onSelected: (_) => _emit(k)),
            ],
          ),
        ),
        if (_kind == RhythmKind.progressive)
          _ChipsRow(
            title: 'Hausse à chaque versement',
            options: const {200: '+2 %', 500: '+5 %', 1000: '+10 %'},
            value: _stepBp,
            onChanged: (v) {
              _stepBp = v;
              _emit(RhythmKind.progressive);
            },
          ),
        if (_kind == RhythmKind.seasonal) ...[
          _MonthPicker(
            title: 'Mois forts',
            selected: _high,
            disabled: _low,
            onChanged: (s) {
              _high = s;
              _emit(RhythmKind.seasonal);
            },
          ),
          _ChipsRow(
            title: 'Pendant les mois forts',
            options: const {150: '×1,5', 200: '×2', 300: '×3'},
            value: _highPct,
            onChanged: (v) {
              _highPct = v;
              _emit(RhythmKind.seasonal);
            },
          ),
          _MonthPicker(
            title: 'Mois creux',
            selected: _low,
            disabled: _high,
            onChanged: (s) {
              _low = s;
              _emit(RhythmKind.seasonal);
            },
          ),
          _ChipsRow(
            title: 'Pendant les mois creux',
            options: const {50: 'Moitié', 0: 'Pause'},
            value: _lowPct,
            onChanged: (v) {
              _lowPct = v;
              _emit(RhythmKind.seasonal);
            },
          ),
        ],
        if (_kind == RhythmKind.proportional) ...[
          _ChipsRow(
            title: 'Part de mes revenus à épargner',
            options: const {1000: '10 %', 2000: '20 %', 3000: '30 %', 5000: '50 %'},
            value: _rateBp,
            onChanged: (v) {
              _rateBp = v;
              _emit(RhythmKind.proportional);
            },
          ),
          if (!_byMonth)
            FieldRow(
              label: 'Mon revenu habituel par mois',
              icon: Icons.south_west_rounded,
              required: true,
              child: MoneyField(
                controller: _usual,
                currency: widget.currency,
                semanticLabel: 'Revenu habituel par mois',
                onChanged: (_) => _emit(RhythmKind.proportional),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _byMonth,
            title: const Text('Mes revenus varient selon les mois'),
            subtitle: const Text('Indiquez un montant pour chaque mois (0 si aucun revenu).'),
            onChanged: (v) {
              setState(() {
                _byMonth = v;
                if (v) {
                  for (final c in _months) {
                    if (c.text.isEmpty) c.text = _usual.text;
                  }
                }
              });
              _emit(RhythmKind.proportional);
            },
          ),
          if (_byMonth)
            LayoutBuilder(
              builder: (context, cons) {
                final cols = cons.maxWidth >= 520 ? 3 : 2;
                final w = (cons.maxWidth - Space.sm * (cols - 1)) / cols;
                return Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  children: [
                    for (var m = 0; m < 12; m++)
                      SizedBox(
                        width: w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _monthNames[m][0].toUpperCase() + _monthNames[m].substring(1),
                              style: context.text.labelMedium,
                            ),
                            MoneyField(
                              controller: _months[m],
                              currency: widget.currency,
                              semanticLabel: 'Revenus de ${_monthNames[m]}',
                              onChanged: (_) => _emit(RhythmKind.proportional),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ],
    );
  }
}

class _ChipsRow extends StatelessWidget {
  const _ChipsRow({required this.title, required this.options, required this.value, required this.onChanged});
  final String title;
  final Map<int, String> options;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.text.labelLarge),
        const SizedBox(height: 4),
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            for (final e in options.entries)
              ChoiceChip(label: Text(e.value), selected: value == e.key, onSelected: (_) => onChanged(e.key)),
          ],
        ),
      ],
    ),
  );
}

/// Sélection de mois : 12 pastilles (initiale visible, nom complet annoncé).
class _MonthPicker extends StatelessWidget {
  const _MonthPicker({required this.title, required this.selected, required this.disabled, required this.onChanged});
  final String title;
  final Set<int> selected;
  final Set<int> disabled;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.labelLarge),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var m = 1; m <= 12; m++)
                Semantics(
                  button: true,
                  selected: selected.contains(m),
                  enabled: !disabled.contains(m),
                  label: '$title : ${_monthNames[m - 1]}',
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: disabled.contains(m)
                        ? null
                        : () => onChanged(selected.contains(m) ? ({...selected}..remove(m)) : {...selected, m}),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected.contains(m)
                            ? c.primary
                            : (disabled.contains(m) ? c.progressTrack.withValues(alpha: 0.5) : c.surface),
                        border: Border.all(color: selected.contains(m) ? c.primary : c.progressTrack),
                      ),
                      child: Text(
                        _monthLetters[m - 1],
                        style: context.text.labelLarge?.copyWith(
                          color: selected.contains(m)
                              ? Colors.white
                              : (disabled.contains(m) ? c.textSecondary.withValues(alpha: 0.5) : c.textPrimary),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mini-histogramme des versements prévus (aperçu du rythme), au plus 36 barres.
class InstallmentBars extends StatelessWidget {
  const InstallmentBars({super.key, required this.amounts});
  final List<int> amounts;

  @override
  Widget build(BuildContext context) {
    if (amounts.length < 2) return const SizedBox.shrink();
    final shown = amounts.take(36).toList();
    final max = shown.reduce((a, b) => a > b ? a : b);
    final c = context.colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: 40,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final a in shown)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Container(
                    height: max == 0 ? 2 : (4 + 36 * a / max),
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// « 25 000 FCFA par mois » ou, pour un rythme variable, « de 18 000 à 41 000 FCFA par versement ».
String planAmountLabel(SimulationResult r, Currency c) {
  if (r.isVariable && r.minAmount != r.maxAmount) {
    return 'de ${MoneyFormat.format(r.minAmount, c)} à ${MoneyFormat.format(r.maxAmount, c)} par versement';
  }
  return '${MoneyFormat.format(r.periodicAmount, c)} ${r.input.frequency.perPeriod}';
}

/// Même libellé pour une version de plan enregistrée (montants de ses versements prévus).
String versionAmountLabel(int amount, Frequency f, List<int> amounts, PlanRhythm rhythm, Currency c) {
  if (!rhythm.isRegular && amounts.length > 1) {
    final lo = amounts.reduce((a, b) => a < b ? a : b);
    final hi = amounts.reduce((a, b) => a > b ? a : b);
    if (lo != hi) return 'de ${MoneyFormat.format(lo, c)} à ${MoneyFormat.format(hi, c)} par versement';
  }
  return '${MoneyFormat.format(amount, c)} ${f.perPeriod}';
}
