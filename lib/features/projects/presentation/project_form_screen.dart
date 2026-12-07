import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/back_handling.dart';
import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/feedback/feedback_service.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import 'rhythm_editor.dart';
import '../data/project_repository.dart';
import '../domain/project.dart';

enum PlanChoice {
  byDate('Fixer une date', 'L’application calcule le montant par période.'),
  byAmount('Fixer un montant', 'L’application calcule la durée et la date d’atteinte.'),
  free('Épargne libre', 'Sans calendrier : vous déclarez vos versements quand vous le souhaitez.');

  const PlanChoice(this.label, this.help);
  final String label;
  final String help;
}

/// Résultat de l'aperçu : plan calculé ou message d'erreur explicite.
class PlanPreview {
  const PlanPreview({this.result, this.error, this.suggestFirstDueToday = false});
  final SimulationResult? result;
  final String? error;
  final bool suggestFirstDueToday;
}

PlanPreview computePlanPreview({
  required PlanChoice choice,
  required int? target,
  required int initial,
  required CivilDate start,
  required CivilDate firstDue,
  required Frequency frequency,
  required CivilDate? targetDate,
  required int? periodic,
  PlanRhythm rhythm = PlanRhythm.regular,
}) {
  if (choice == PlanChoice.free) return const PlanPreview();
  if (target == null || target <= 0) return const PlanPreview(error: 'Indiquez un montant cible supérieur à zéro.');
  try {
    if (choice == PlanChoice.byDate) {
      if (targetDate == null) {
        return const PlanPreview(error: 'Choisissez la date à laquelle vous voulez atteindre l’objectif.');
      }
      return PlanPreview(
        result: simulateAmount(
          SimulationInput(
            mode: SimulationMode.amount,
            frequency: frequency,
            startDate: start,
            firstDue: firstDue,
            target: target,
            initial: initial,
            targetDate: targetDate,
            rhythm: rhythm,
          ),
        ),
      );
    }
    return PlanPreview(
      result: simulateDuration(
        SimulationInput(
          mode: SimulationMode.duration,
          frequency: frequency,
          startDate: start,
          firstDue: firstDue,
          target: target,
          initial: initial,
          periodic: periodic ?? 0,
          rhythm: rhythm,
        ),
      ),
    );
  } on WindowTooShortError catch (e) {
    return PlanPreview(error: e.message, suggestFirstDueToday: true);
  } on ZeroContributionError catch (e) {
    return PlanPreview(
      error: rhythm.kind == RhythmKind.proportional
          ? 'Indiquez vos revenus (au moins un mois supérieur à zéro).'
          : e.message,
    );
  } on EngineError catch (e) {
    return PlanPreview(error: e.message);
  }
}

/// Rythme compatible avec le choix : progressif et saisonnier pour une date, revenus pour un montant.
PlanRhythm rhythmFor(PlanChoice choice, PlanRhythm r) {
  if (choice == PlanChoice.byDate && r.kind == RhythmKind.proportional) return PlanRhythm.regular;
  if (choice == PlanChoice.byAmount && r.isWeighted) return PlanRhythm.regular;
  return r;
}

class ProjectFormScreen extends ConsumerStatefulWidget {
  const ProjectFormScreen({super.key, this.editId});
  final String? editId;
  @override
  ConsumerState<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends ConsumerState<ProjectFormScreen> {
  static const _draftName = 'new_project';
  late final String _id = ref.read(projectRepositoryProvider).newId();
  final _name = TextEditingController();
  final _note = TextEditingController();
  final _target = TextEditingController();
  final _initial = TextEditingController();
  final _periodic = TextEditingController();
  ProjectCategory _category = ProjectCategory.house;
  ProjectPriority _priority = ProjectPriority.normal;
  late Currency _currency = Currency.byCode(ref.read(prefsProvider).currency);
  late CivilDate _start = ref.read(clockProvider).today();
  PlanChoice _choice = PlanChoice.byDate;
  PlanRhythm _rhythm = PlanRhythm.regular;
  Frequency _frequency = Frequency.monthly;
  CivilDate? _firstDue;
  CivilDate? _targetDate;
  late bool _reminder = ref.read(prefsProvider).remindersDefault;
  int _step = 0;
  bool _dirty = false;
  bool _saving = false;
  bool _showErrors = false;
  bool _draftRestored = false;
  ProjectSnapshot? _editing;

  bool get _isEdit => widget.editId != null;
  CivilDate get _effectiveFirstDue => _firstDue ?? Schedule.defaultFirstDue(_start, _frequency);

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _note, _target, _initial, _periodic]) {
      c.addListener(_touch);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (_isEdit) {
      final s = await ref.read(projectRepositoryProvider).load(widget.editId!);
      if (s == null || !mounted) return;
      setState(() {
        _editing = s;
        _name.text = s.project.name;
        _note.text = s.project.note ?? '';
        _target.text = MoneyField.textFor(s.project.target, s.currency);
        _category = s.project.category;
        _priority = s.project.priority;
        _currency = s.currency;
        _dirty = false;
      });
      return;
    }
    if (!ref.read(prefsProvider).draftsEnabled) return;
    final d = await ref.read(draftStoreProvider).read(_draftName);
    if (d == null || !mounted) return;
    setState(() {
      _name.text = d['name'] as String? ?? '';
      _note.text = d['note'] as String? ?? '';
      _target.text = d['target'] as String? ?? '';
      _initial.text = d['initial'] as String? ?? '';
      _periodic.text = d['periodic'] as String? ?? '';
      _category = ProjectCategory.byId(d['category'] as String? ?? 'house');
      _priority = ProjectPriority.byId(d['priority'] as String? ?? 'normal');
      _choice = PlanChoice.values.firstWhere((c) => c.name == d['choice'], orElse: () => PlanChoice.byDate);
      _frequency = Frequency.values.firstWhere((f) => f.id == d['frequency'], orElse: () => Frequency.monthly);
      _targetDate = CivilDate.tryParse(d['targetDate'] as String?);
      try {
        _rhythm = PlanRhythm.fromJson(d['rhythm'] as String?);
      } on Object {
        _rhythm = PlanRhythm.regular;
      }
      _draftRestored = true;
      _dirty = true;
    });
  }

  void _touch() {
    if (!_dirty && mounted) setState(() => _dirty = true);
  }

  Future<void> _saveDraft() => ref.read(draftStoreProvider).save(_draftName, {
    'name': _name.text,
    'note': _note.text,
    'target': _target.text,
    'initial': _initial.text,
    'periodic': _periodic.text,
    'category': _category.id,
    'priority': _priority.id,
    'choice': _choice.name,
    'frequency': _frequency.id,
    'targetDate': _targetDate?.toIso(),
    'rhythm': _rhythm.toJson(),
  });

  Future<void> _discardDraft() => ref.read(draftStoreProvider).clear(_draftName);

  @override
  void dispose() {
    for (final c in [_name, _note, _target, _initial, _periodic]) {
      c.dispose();
    }
    super.dispose();
  }

  String? get _nameError {
    final n = _name.text.trim();
    if (n.isEmpty) return 'Donnez un nom à votre projet.';
    if (n.length > 80) return '80 caractères maximum.';
    return null;
  }

  int? get _targetValue => MoneyField.valueOf(_target, _currency);
  int get _initialValue => MoneyField.valueOf(_initial, _currency) ?? 0;

  String? get _targetError {
    final v = _targetValue;
    if (v == null || v <= 0) return 'Indiquez un montant cible supérieur à zéro.';
    if (v > EngineLimits.maxAmountMinor) return 'Montant trop élevé.';
    return null;
  }

  String? get _initialError {
    if (_initial.text.trim().isEmpty) return null;
    final v = MoneyField.valueOf(_initial, _currency);
    if (v == null) return 'Montant invalide.';
    if (v > EngineLimits.maxAmountMinor) return 'Montant trop élevé.';
    return null;
  }

  bool get _step1Valid =>
      _nameError == null && _targetError == null && _initialError == null && _note.text.length <= 500;

  PlanPreview get _preview => computePlanPreview(
    choice: _choice,
    target: _targetValue,
    initial: _initialValue,
    start: _start,
    firstDue: _effectiveFirstDue,
    frequency: _frequency,
    targetDate: _targetDate,
    periodic: MoneyField.valueOf(_periodic, _currency),
    rhythm: rhythmFor(_choice, _rhythm),
  );

  Future<void> _save() async {
    if (_saving) return;
    final repo = ref.read(projectRepositoryProvider);
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        final s = _editing!;
        await repo.updateDetails(
          s.id,
          name: _name.text,
          category: _category,
          priority: _priority,
          note: _note.text,
          currency: s.hasTransactions ? null : _currency,
        );
        final t = _targetValue!;
        final targetChanged = t != s.project.target;
        if (targetChanged) await repo.updateTarget(s.id, t);
        await ref.read(afterCommitProvider)();
        if (!mounted) return;
        setState(() => _dirty = false);
        showAppSnack(context, 'Projet mis à jour');
        if (targetChanged && s.plan != null && s.plan!.installments.isNotEmpty) {
          context.pushReplacement('/projects/${s.id}/replan');
        } else {
          context.pop();
        }
        return;
      }
      final preview = _preview;
      if (_choice != PlanChoice.free && preview.result == null) {
        setState(() => _showErrors = true);
        return;
      }
      final prefs = ref.read(prefsProvider);
      var reminder = _reminder && _choice != PlanChoice.free;
      if (reminder) reminder = await ref.read(reminderServiceProvider).requestPermission();
      await repo.createProject(
        ProjectDraft(
          id: _id,
          name: _name.text,
          category: _category,
          currency: _currency,
          target: _targetValue!,
          initial: _initialValue,
          initialDate: _start,
          priority: _priority,
          note: _note.text,
        ),
        plan: preview.result,
        strategy: _choice == PlanChoice.free ? PlanStrategy.free : PlanStrategy.fixed,
        reminder: ReminderDraft(
          enabled: reminder,
          hour: prefs.reminderHour,
          minute: prefs.reminderMinute,
          timezone: ref.read(reminderServiceProvider).timezoneId,
        ),
      );
      await _discardDraft();
      // Effets après commit uniquement.
      ref.read(feedbackProvider).emit(FeedbackEvent.projectSaved);
      await ref.read(afterCommitProvider)();
      if (!mounted) return;
      setState(() => _dirty = false);
      showAppSnack(context, 'Projet enregistré', detail: 'Aucun transfert d’argent effectué.');
      context.pushReplacement('/projects/$_id');
    } on ValidationException catch (e) {
      if (mounted) showAppSnack(context, e.message, tone: ChipTone.danger);
      ref.read(feedbackProvider).emit(FeedbackEvent.error);
    } on Object {
      if (mounted) {
        showAppSnack(context, 'Enregistrement impossible. Vos données n’ont pas été modifiées.', tone: ChipTone.danger);
      }
      ref.read(feedbackProvider).emit(FeedbackEvent.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final stepCount = _isEdit ? 1 : 2;
    // Étape 2 : le retour (système ou flèche) ramène à l'étape 1 sans quitter le formulaire.
    return PopScope<Object?>(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step == 1 && !_saving) setState(() => _step = 0);
      },
      child: DirtyFormScope(
        dirty: _dirty && _step == 0,
        saving: _saving,
        onSaveDraft: _isEdit || !ref.watch(prefsProvider).draftsEnabled ? null : _saveDraft,
        onDiscard: _isEdit ? null : _discardDraft,
        child: Scaffold(
          appBar: SubPageBar(
            title: _isEdit ? 'Modifier le projet' : 'Nouveau projet',
            onBack: () => Navigator.of(context).maybePop(),
            trailing: _isEdit
                ? null
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: c.surfaceTint, borderRadius: BorderRadius.circular(Radii.chip)),
                    child: Text(
                      'Étape ${_step + 1}/$stepCount',
                      style: context.text.labelMedium?.copyWith(color: c.primary, fontWeight: FontWeight.w700),
                    ),
                  ),
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                if (!_isEdit)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.screenH),
                    child: SavingsProgressBar(bp: (_step + 1) * 5000, height: 8, label: 'Étape du formulaire'),
                  ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(Space.screenH, Space.md, Space.screenH, Space.xl),
                    children: [
                      if (_draftRestored && _step == 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: Space.sm),
                          child: InlineMessage(text: 'Brouillon restauré. Vous pouvez le compléter ou l’abandonner.'),
                        ),
                      if (_step == 0) ..._infoStep(context) else ..._planStep(context),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.md),
                  child: _step == 0 && !_isEdit
                      ? AppButton(
                          label: 'Continuer',
                          trailingIcon: Icons.arrow_forward_rounded,
                          onPressed: () {
                            if (!_step1Valid) {
                              setState(() => _showErrors = true);
                              ref.read(feedbackProvider).emit(FeedbackEvent.error);
                              return;
                            }
                            setState(() {
                              _step = 1;
                              _showErrors = false;
                            });
                          },
                        )
                      : AppButton(
                          label: _isEdit ? 'Enregistrer les modifications' : 'Enregistrer le projet',
                          icon: Icons.check_rounded,
                          kind: _isEdit ? ButtonKind.primary : ButtonKind.lime,
                          loading: _saving,
                          onPressed: (_isEdit ? _step1Valid : (_choice == PlanChoice.free || _preview.result != null))
                              ? _save
                              : () => setState(() => _showErrors = true),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _infoStep(BuildContext context) {
    final lockCurrency = _editing?.hasTransactions ?? false;
    return [
      Semantics(header: true, child: Text('Informations du projet', style: context.text.titleLarge)),
      const SizedBox(height: Space.md),
      FieldRow(
        label: 'Nom du projet',
        icon: Icons.edit_outlined,
        required: true,
        child: TextField(
          controller: _name,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Ex. Ma maison',
            errorText: _showErrors ? _nameError : null,
            counterText: '',
          ),
        ),
      ),
      Text('Catégorie', style: context.text.titleSmall),
      const SizedBox(height: 6),
      Wrap(
        spacing: Space.xs,
        runSpacing: Space.xs,
        children: [
          for (final cat in ProjectCategory.values)
            ChoiceChip(
              avatar: Illustration('cat_${cat.id}', size: 24),
              label: Text(cat.label),
              selected: _category == cat,
              onSelected: (_) => setState(() {
                _category = cat;
                _dirty = true;
              }),
            ),
        ],
      ),
      const SizedBox(height: Space.md),
      FieldRow(
        label: 'Montant cible',
        icon: Icons.track_changes_rounded,
        required: true,
        child: MoneyField(
          controller: _target,
          currency: _currency,
          errorText: _showErrors ? _targetError : null,
          onChanged: (_) => setState(() {}),
        ),
      ),
      if (!_isEdit)
        FieldRow(
          label: 'Épargne initiale déjà disponible',
          icon: Icons.savings_outlined,
          child: MoneyField(
            controller: _initial,
            currency: _currency,
            hint: '0 (facultatif)',
            errorText: _initialError,
            onChanged: (_) => setState(() {}),
          ),
        ),
      FieldRow(
        label: 'Devise',
        icon: Icons.payments_outlined,
        child: DropdownButtonFormField<String>(
          initialValue: _currency.code,
          isExpanded: true,
          decoration: InputDecoration(
            helperText: lockCurrency
                ? 'Devise fixée après la première opération.'
                : 'Aucune conversion n’est effectuée.',
          ),
          items: [
            for (final cur in Currency.all)
              DropdownMenuItem(value: cur.code, child: Text('${cur.label} (${cur.symbol})')),
          ],
          onChanged: lockCurrency
              ? null
              : (v) => setState(() {
                  _currency = Currency.byCode(v ?? 'XOF');
                  _dirty = true;
                }),
        ),
      ),
      Text('Priorité', style: context.text.titleSmall),
      const SizedBox(height: 6),
      SegmentedButton<ProjectPriority>(
        segments: [for (final p in ProjectPriority.values) ButtonSegment(value: p, label: Text(p.label))],
        selected: {_priority},
        onSelectionChanged: (s) => setState(() {
          _priority = s.first;
          _dirty = true;
        }),
      ),
      const SizedBox(height: Space.md),
      if (!_isEdit)
        FieldRow(
          label: 'Je commence à épargner le',
          icon: Icons.flag_outlined,
          hint: 'Le jour où le projet démarre (aujourd’hui, passé ou futur) : l’épargne initiale est comptée à cette date.',
          child: DateField(
            value: _start,
            first: ref.read(clockProvider).today().addDays(-366),
            last: ref.read(clockProvider).today().addDays(3650),
            semanticLabel: 'Début de l’épargne',
            onChanged: (d) => setState(() {
              _start = d;
              _firstDue = null;
              _dirty = true;
            }),
          ),
        ),
      FieldRow(
        label: 'Note (facultative)',
        icon: Icons.notes_rounded,
        child: TextField(
          controller: _note,
          maxLength: 500,
          maxLines: 3,
          minLines: 1,
          decoration: const InputDecoration(hintText: 'Détails utiles pour vous'),
        ),
      ),
    ];
  }

  List<Widget> _planStep(BuildContext context) {
    final preview = _preview;
    final r = preview.result;
    final today = ref.read(clockProvider).today();
    return [
      Semantics(header: true, child: Text('Plan d’épargne', style: context.text.titleLarge)),
      const SizedBox(height: Space.xs),
      Text(
        'Choisissez ce que vous fixez ; le reste est calculé sur le calendrier réel, sans intérêt.',
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: Space.md),
      RadioGroup<PlanChoice>(
        groupValue: _choice,
        onChanged: (v) => setState(() {
          _choice = v ?? _choice;
          _dirty = true;
        }),
        child: Column(
          children: [
            for (final pc in PlanChoice.values)
              RadioListTile<PlanChoice>(
                value: pc,
                contentPadding: EdgeInsets.zero,
                title: Text(pc.label, style: context.text.titleSmall),
                subtitle: Text(pc.help, style: context.text.bodySmall),
              ),
          ],
        ),
      ),
      if (_choice != PlanChoice.free) ...[
        const SizedBox(height: Space.sm),
        FieldRow(
          label: 'Fréquence d’épargne',
          icon: Icons.autorenew_rounded,
          child: FrequencySelector(
            value: _frequency,
            onChanged: (f) => setState(() {
              _frequency = f;
              _firstDue = null;
              _dirty = true;
            }),
          ),
        ),
        FieldRow(
          label: '1er versement prévu le',
          icon: Icons.event_outlined,
          hint: 'La date du premier versement ; les suivants tombent à la même date à chaque période.',
          child: DateField(
            value: _effectiveFirstDue,
            first: _start,
            last: _start.addDays(400),
            semanticLabel: 'Premier versement prévu',
            onChanged: (d) => setState(() {
              _firstDue = d;
              _dirty = true;
            }),
          ),
        ),
        if (_choice == PlanChoice.byDate)
          FieldRow(
            label: 'Je veux atteindre mon objectif le',
            icon: Icons.calendar_month_outlined,
            hint: 'Le jour où vous voulez avoir réuni le montant de l’objectif.',
            required: true,
            child: DateField(
              value: _targetDate,
              first: _start,
              last: today.addDays(365 * 30),
              semanticLabel: 'Date objectif',
              errorText: _showErrors && _targetDate == null
                  ? 'Choisissez la date à laquelle vous voulez atteindre l’objectif.'
                  : null,
              onChanged: (d) => setState(() {
                _targetDate = d;
                _dirty = true;
              }),
            ),
          )
        else if (rhythmFor(_choice, _rhythm).kind != RhythmKind.proportional)
          FieldRow(
            label: 'Montant par période',
            icon: Icons.account_balance_wallet_outlined,
            required: true,
            child: MoneyField(controller: _periodic, currency: _currency, onChanged: (_) => setState(() {})),
          ),
        RhythmEditor(
          key: ValueKey(_choice),
          forTargetDate: _choice == PlanChoice.byDate,
          value: rhythmFor(_choice, _rhythm),
          currency: _currency,
          onChanged: (r) => setState(() {
            _rhythm = r;
            _dirty = true;
          }),
        ),
        if (r != null) _PlanPreviewCard(result: r, currency: _currency, choice: _choice),
        if (preview.error != null && (_showErrors || _targetDate != null || _periodic.text.isNotEmpty)) ...[
          InlineMessage(text: preview.error!, tone: ChipTone.warning),
          if (preview.suggestFirstDueToday)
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
                    onPressed: () => setState(() => _targetDate = _effectiveFirstDue),
                    child: const Text('Reporter la date objectif'),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: Space.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _reminder,
          onChanged: (v) => setState(() => _reminder = v),
          secondary: const Icon(Icons.notifications_active_outlined),
          title: const Text('Rappel d’épargne'),
          subtitle: const Text('Notification locale discrète aux dates prévues. Désactivable à tout moment.'),
        ),
      ] else
        const InlineMessage(
          text: 'Sans calendrier de versements, aucun rappel n’est programmé. Vous pourrez définir un plan plus tard.',
        ),
    ];
  }
}

class _PlanPreviewCard extends StatelessWidget {
  const _PlanPreviewCard({required this.result, required this.currency, required this.choice});
  final SimulationResult result;
  final Currency currency;
  final PlanChoice choice;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final f = result.input.frequency;
    String text;
    if (result.alreadyReached) {
      text = 'Votre épargne initiale couvre déjà l’objectif. Objectif atteint !';
    } else if (result.isVariable) {
      text =
          'De ${MoneyFormat.format(result.minAmount, currency)} à ${MoneyFormat.format(result.maxAmount, currency)} '
          'par versement (${result.input.rhythm.describe().toLowerCase()}), en ${result.periods} versement(s), '
          'objectif atteint le ${DateFormatFr.dmy(result.lastDate!)}.';
    } else if (choice == PlanChoice.byDate) {
      text =
          'Pour atteindre votre objectif, prévoyez ${MoneyFormat.format(result.periodicAmount, currency)} ${f.perPeriod} '
          'en ${result.periods} versement(s), jusqu’au ${DateFormatFr.dmy(result.lastDate!)}.';
    } else {
      text =
          'Avec ${MoneyFormat.format(result.periodicAmount, currency)} ${f.perPeriod}, l’objectif serait atteint '
          'le ${DateFormatFr.dmy(result.lastDate!)} (${result.periods} versement(s)).';
    }
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.sm),
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: c.limeContainer, borderRadius: BorderRadius.circular(Radii.card)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.calculate_outlined, color: c.primary),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Aperçu du plan', style: context.text.titleSmall),
                  const SizedBox(height: 4),
                  Text(text, style: context.text.bodyMedium?.copyWith(color: c.textPrimary)),
                  if (result.warnings.contains(SimulationWarning.lastInstallmentSmaller))
                    Text('Le dernier versement est ajusté pour tomber juste.', style: context.text.bodySmall),
                  if (result.isVariable) ...[
                    const SizedBox(height: Space.xs),
                    InstallmentBars(amounts: [for (final i in result.installments) i.amount]),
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
