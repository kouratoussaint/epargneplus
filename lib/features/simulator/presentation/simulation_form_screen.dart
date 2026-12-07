import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/feedback/feedback_service.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../../projects/presentation/rhythm_editor.dart';

String durationLabel(SimulationResult r) {
  final n = r.mode == SimulationMode.capital ? r.eligiblePeriods : r.periods;
  final f = r.input.frequency;
  if (f == Frequency.monthly) return DateFormatFr.months2(n);
  return '$n ${n > 1 ? f.unitPlural : f.unitSingular}';
}

/// Formulaires des trois simulateurs : épargne initiale partout, dates explicites,
/// validation immédiate, calcul par le moteur unique (aucun rendement).
class SimulationFormScreen extends ConsumerStatefulWidget {
  const SimulationFormScreen({super.key, required this.mode});
  final SimulationMode mode;
  @override
  ConsumerState<SimulationFormScreen> createState() => _SimulationFormScreenState();
}

class _SimulationFormScreenState extends ConsumerState<SimulationFormScreen> {
  late SimulationMode _mode = widget.mode;
  final _target = TextEditingController();
  final _initial = TextEditingController();
  final _periodic = TextEditingController();
  final _periods = TextEditingController(text: '12');
  late final CivilDate _today = ref.read(clockProvider).today();
  late CivilDate _start = _today;
  CivilDate? _firstDue;
  CivilDate? _targetDate;
  Frequency _freq = Frequency.monthly;
  bool _capitalByPeriods = true;
  late final Currency _currency = Currency.byCode(ref.read(prefsProvider).currency);
  PlanRhythm _rhythm = PlanRhythm.regular;

  /// Rythme compatible avec le mode : pondéré pour « montant », revenus pour « durée », régulier sinon.
  PlanRhythm get _effectiveRhythm => switch (_mode) {
    SimulationMode.amount => _rhythm.kind == RhythmKind.proportional ? PlanRhythm.regular : _rhythm,
    SimulationMode.duration => _rhythm.isWeighted ? PlanRhythm.regular : _rhythm,
    SimulationMode.capital => PlanRhythm.regular,
  };

  @override
  void initState() {
    super.initState();
    final s = ref.read(simulationProvider);
    if (s != null) {
      final i = s.input;
      _mode = widget.mode;
      _target.text = i.target > 0 ? MoneyField.textFor(i.target, _currency) : '';
      _initial.text = i.initial > 0 ? MoneyField.textFor(i.initial, _currency) : '';
      _periodic.text = i.periodic > 0 ? MoneyField.textFor(i.periodic, _currency) : '';
      _start = i.startDate;
      _firstDue = i.firstDue;
      _targetDate = i.targetDate;
      _freq = i.frequency;
      if (i.periods != null) _periods.text = '${i.periods}';
      _capitalByPeriods = i.periods != null || i.targetDate == null;
      _rhythm = i.rhythm;
    }
  }

  @override
  void dispose() {
    for (final c in [_target, _initial, _periodic, _periods]) {
      c.dispose();
    }
    super.dispose();
  }

  CivilDate get _fd => _firstDue ?? Schedule.defaultFirstDue(_start, _freq);

  SimulationInput _input() => SimulationInput(
    mode: _mode,
    frequency: _freq,
    startDate: _start,
    firstDue: _fd,
    target: MoneyField.valueOf(_target, _currency) ?? 0,
    initial: MoneyField.valueOf(_initial, _currency) ?? 0,
    periodic: MoneyField.valueOf(_periodic, _currency) ?? 0,
    targetDate: _mode == SimulationMode.duration || (_mode == SimulationMode.capital && _capitalByPeriods)
        ? null
        : _targetDate,
    periods: _mode == SimulationMode.capital && _capitalByPeriods ? int.tryParse(_periods.text.trim()) : null,
    rhythm: _effectiveRhythm,
  );

  /// Validation immédiate : messages précis par champ.
  Map<String, String> _errors() {
    final e = <String, String>{};
    final t = MoneyField.valueOf(_target, _currency);
    if (_mode != SimulationMode.capital && (t == null || t <= 0)) {
      e['target'] = 'Indiquez un objectif supérieur à zéro.';
    }
    if (_initial.text.trim().isNotEmpty && MoneyField.valueOf(_initial, _currency) == null) {
      e['initial'] = 'Montant invalide.';
    }
    final p = MoneyField.valueOf(_periodic, _currency);
    if (_mode == SimulationMode.duration && _effectiveRhythm.isRegular && (p == null || p <= 0)) {
      e['periodic'] = 'Le montant par période doit être supérieur à zéro.';
    }
    if (_mode == SimulationMode.capital && p == null) e['periodic'] = 'Indiquez un montant (0 accepté).';
    if (_mode == SimulationMode.amount && _targetDate == null) {
      e['date'] = 'Choisissez la date à laquelle vous voulez atteindre l’objectif.';
    }
    if (_mode == SimulationMode.capital) {
      if (_capitalByPeriods) {
        final n = int.tryParse(_periods.text.trim());
        if (n == null || n <= 0) e['periods'] = 'Indiquez un nombre de périodes.';
        if (n != null && n > EngineLimits.maxInstallments) e['periods'] = 'Maximum ${EngineLimits.maxInstallments}.';
      } else if (_targetDate == null) {
        e['date'] = 'Choisissez jusqu’à quand vous épargnez.';
      }
    }
    return e;
  }

  (SimulationResult?, String?) _compute() {
    if (_errors().isNotEmpty) return (null, null);
    try {
      return (simulate(_input()), null);
    } on WindowTooShortError catch (e) {
      return (null, e.message);
    } on ZeroContributionError catch (e) {
      return (
        null,
        _effectiveRhythm.kind == RhythmKind.proportional
            ? 'Indiquez vos revenus (au moins un mois supérieur à zéro).'
            : e.message,
      );
    } on EngineError catch (e) {
      return (null, e.message);
    }
  }

  void _showResult(SimulationResult r) {
    ref.read(feedbackProvider).emit(FeedbackEvent.simulation);
    final prev = ref.read(simulationProvider);
    ref
        .read(simulationProvider.notifier)
        .set(SimulationSession(input: r.input, result: r, projectName: prev?.projectName, category: prev?.category));
    context.push('/simulate/result');
  }

  @override
  Widget build(BuildContext context) {
    final errs = _errors();
    final (result, engineError) = _compute();
    final touched = _target.text.isNotEmpty || _periodic.text.isNotEmpty;
    String titleFor(SimulationMode m) => switch (m) {
      SimulationMode.amount => 'Montant à épargner',
      SimulationMode.duration => 'Durée nécessaire',
      SimulationMode.capital => 'Capital accumulé',
    };
    return Scaffold(
      appBar: SubPageBar(title: titleFor(_mode)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
                children: [
                  SegmentedButton<SimulationMode>(
                    segments: const [
                      ButtonSegment(
                        value: SimulationMode.amount,
                        label: Text('Montant'),
                        icon: Icon(Icons.payments_outlined),
                      ),
                      ButtonSegment(
                        value: SimulationMode.duration,
                        label: Text('Durée'),
                        icon: Icon(Icons.event_outlined),
                      ),
                      ButtonSegment(
                        value: SimulationMode.capital,
                        label: Text('Capital'),
                        icon: Icon(Icons.bar_chart_rounded),
                      ),
                    ],
                    selected: {_mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                  const SizedBox(height: Space.md),
                  SectionCard(
                    child: Column(
                      children: [
                        if (_mode != SimulationMode.capital)
                          FieldRow(
                            label: 'Mon objectif',
                            icon: Icons.track_changes_rounded,
                            required: true,
                            child: MoneyField(
                              controller: _target,
                              currency: _currency,
                              errorText: touched ? errs['target'] : null,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        FieldRow(
                          label: 'Épargne initiale',
                          icon: Icons.savings_outlined,
                          child: MoneyField(
                            controller: _initial,
                            currency: _currency,
                            hint: '0 (facultatif)',
                            errorText: errs['initial'],
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        if (_mode == SimulationMode.capital ||
                            (_mode == SimulationMode.duration && _effectiveRhythm.isRegular))
                          FieldRow(
                            label: 'Montant à épargner par période',
                            icon: Icons.account_balance_wallet_outlined,
                            required: true,
                            child: MoneyField(
                              controller: _periodic,
                              currency: _currency,
                              errorText: touched ? errs['periodic'] : null,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        FieldRow(
                          label: 'Fréquence d’épargne',
                          icon: Icons.autorenew_rounded,
                          child: FrequencySelector(
                            value: _freq,
                            onChanged: (f) => setState(() {
                              _freq = f;
                              _firstDue = null;
                            }),
                          ),
                        ),
                        FieldRow(
                          label: 'Je commence à épargner le',
                          icon: Icons.flag_outlined,
                          hint: 'Le jour où l’épargne démarre (épargne initiale comprise).',
                          child: DateField(
                            value: _start,
                            first: _today.addDays(-366),
                            last: _today.addDays(3650),
                            semanticLabel: 'Début de l’épargne',
                            onChanged: (d) => setState(() {
                              _start = d;
                              _firstDue = null;
                            }),
                          ),
                        ),
                        FieldRow(
                          label: '1er versement prévu le',
                          icon: Icons.event_outlined,
                          hint: 'Les versements suivants tombent à la même date à chaque période.',
                          child: DateField(
                            value: _fd,
                            first: _start,
                            last: _start.addDays(400),
                            semanticLabel: 'Premier versement prévu',
                            onChanged: (d) => setState(() => _firstDue = d),
                          ),
                        ),
                        if (_mode == SimulationMode.capital)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Space.sm),
                            child: SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(value: true, label: Text('Durée en périodes')),
                                ButtonSegment(value: false, label: Text('Date de fin')),
                              ],
                              selected: {_capitalByPeriods},
                              onSelectionChanged: (v) => setState(() => _capitalByPeriods = v.first),
                            ),
                          ),
                        if (_mode == SimulationMode.capital && _capitalByPeriods)
                          FieldRow(
                            label: 'Nombre de ${_freq.unitPlural}',
                            icon: Icons.timelapse_rounded,
                            child: TextField(
                              controller: _periods,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(errorText: errs['periods']),
                            ),
                          ),
                        if (_mode == SimulationMode.amount || (_mode == SimulationMode.capital && !_capitalByPeriods))
                          FieldRow(
                            label: _mode == SimulationMode.amount
                                ? 'Je veux atteindre mon objectif le'
                                : 'J’épargne jusqu’au',
                            icon: Icons.calendar_month_outlined,
                            required: true,
                            hint: _mode == SimulationMode.amount
                                ? 'Le jour où vous voulez avoir réuni le montant.'
                                : 'Le dernier versement aura lieu au plus tard à cette date.',
                            child: DateField(
                              value: _targetDate,
                              first: _start,
                              last: _today.addDays(365 * 30),
                              semanticLabel: _mode == SimulationMode.amount ? 'Date objectif' : 'Date de fin',
                              errorText: touched ? errs['date'] : null,
                              onChanged: (d) => setState(() => _targetDate = d),
                            ),
                          ),
                        if (_mode != SimulationMode.capital)
                          RhythmEditor(
                            key: ValueKey(_mode),
                            forTargetDate: _mode == SimulationMode.amount,
                            value: _effectiveRhythm,
                            currency: _currency,
                            onChanged: (r) => setState(() => _rhythm = r),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  if (engineError != null) ...[
                    InlineMessage(text: engineError, tone: ChipTone.warning),
                    if (_mode == SimulationMode.amount)
                      Padding(
                        padding: const EdgeInsets.only(top: Space.xs),
                        child: Wrap(
                          spacing: Space.xs,
                          children: [
                            OutlinedButton(
                              onPressed: () => setState(() => _firstDue = _start),
                              child: const Text('Premier versement immédiat'),
                            ),
                            OutlinedButton(
                              onPressed: () => setState(() => _targetDate = _fd),
                              child: const Text('Reporter la date objectif'),
                            ),
                          ],
                        ),
                      ),
                  ] else if (result != null)
                    _QuickResult(result: result, currency: _currency),
                  const SizedBox(height: Space.sm),
                  Text(
                    'Simulation indicative : aucun intérêt, frais ni rendement ; aucune donnée enregistrée.',
                    style: context.text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.md),
              child: AppButton(
                label: 'Voir le résultat détaillé',
                icon: Icons.calculate_outlined,
                kind: ButtonKind.lime,
                onPressed: result == null ? null : () => _showResult(result),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickResult extends StatelessWidget {
  const _QuickResult({required this.result, required this.currency});
  final SimulationResult result;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final r = result;
    final f = r.input.frequency;
    final (headline, unit, line) = switch (r.mode) {
      SimulationMode.amount =>
        r.alreadyReached
            ? ('0', currency.symbol, 'Votre épargne initiale couvre déjà l’objectif.')
            : (
                r.isVariable && r.minAmount != r.maxAmount
                    ? '${MoneyFormat.format(r.minAmount, currency, withSymbol: false)} – '
                          '${MoneyFormat.format(r.maxAmount, currency, withSymbol: false)}'
                    : MoneyFormat.format(r.periodicAmount, currency, withSymbol: false),
                r.isVariable ? '${currency.symbol} par versement' : '${currency.symbol} ${f.perPeriod}',
                'Pour ${MoneyFormat.format(r.input.target, currency)} d’ici le ${DateFormatFr.dmy(r.input.targetDate!)}, '
                    'en ${r.periods} versement(s).',
              ),
      SimulationMode.duration =>
        r.alreadyReached
            ? ('0', f.unitPlural, 'Votre épargne initiale couvre déjà l’objectif.')
            : (
                DateFormatFr.dmy(r.lastDate!),
                '',
                'Atteinte estimée le ${DateFormatFr.dmy(r.lastDate!)}, soit ${durationLabel(r)}.',
              ),
      SimulationMode.capital => (
        MoneyFormat.format(r.finalCapital, currency, withSymbol: false),
        currency.symbol,
        '${MoneyFormat.format(r.initial, currency)} initiale + ${r.eligiblePeriods} × ${MoneyFormat.format(r.periodicAmount, currency)}.',
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: c.limeContainer, borderRadius: BorderRadius.circular(Radii.card)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Résultat de la simulation', style: context.text.titleMedium),
            const SizedBox(height: Space.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: Space.sm, horizontal: Space.md),
              decoration: BoxDecoration(color: c.brandNavy, borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: amountStyle(context, size: 30, color: const Color(0xFFB5EE3A)),
                  ),
                  if (unit.isNotEmpty) Text(unit, style: context.text.titleSmall?.copyWith(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(line, style: context.text.bodyMedium?.copyWith(color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}
