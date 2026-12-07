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
import '../../projects/presentation/rhythm_editor.dart';
import '../../projects/data/project_repository.dart';
import '../../projects/domain/project.dart';
import 'simulation_form_screen.dart';

/// Validation : nom, catégorie, rappel, résumé ; confirmer et enregistrer une seule fois.
class SimulationSaveScreen extends ConsumerStatefulWidget {
  const SimulationSaveScreen({super.key});
  @override
  ConsumerState<SimulationSaveScreen> createState() => _SimulationSaveScreenState();
}

class _SimulationSaveScreenState extends ConsumerState<SimulationSaveScreen> {
  late final String _id = ref.read(projectRepositoryProvider).newId();
  final _name = TextEditingController();
  ProjectCategory _category = ProjectCategory.other;
  late bool _reminder = ref.read(prefsProvider).remindersDefault;
  bool _saving = false;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(simulationProvider);
    _name.text = s?.projectName ?? '';
    _category = s?.category ?? ProjectCategory.other;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(SimulationResult r) async {
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 80) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _saving = true);
    try {
      final prefs = ref.read(prefsProvider);
      var reminder = _reminder && r.installments.isNotEmpty;
      if (reminder) reminder = await ref.read(reminderServiceProvider).requestPermission();
      await ref
          .read(projectRepositoryProvider)
          .createProject(
            ProjectDraft(
              id: _id,
              name: name,
              category: _category,
              currency: Currency.byCode(prefs.currency),
              target: r.target,
              initial: r.initial,
              initialDate: r.input.startDate,
            ),
            plan: r.installments.isEmpty ? null : r,
            reminder: ReminderDraft(
              enabled: reminder,
              hour: prefs.reminderHour,
              minute: prefs.reminderMinute,
              timezone: ref.read(reminderServiceProvider).timezoneId,
            ),
          );
      ref.read(feedbackProvider).emit(FeedbackEvent.projectSaved);
      await ref.read(afterCommitProvider)();
      ref.read(simulationProvider.notifier).clear();
      if (!mounted) return;
      showAppSnack(context, 'Plan d’épargne enregistré', detail: 'Aucun transfert d’argent effectué.');
      context.go('/projects');
      context.push('/projects/$_id');
    } on ValidationException catch (e) {
      if (mounted) showAppSnack(context, e.message, tone: ChipTone.danger);
    } on Object {
      if (mounted) showAppSnack(context, 'Enregistrement impossible. Aucune donnée modifiée.', tone: ChipTone.danger);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(simulationProvider)?.result;
    final cur = Currency.byCode(ref.watch(prefsProvider).currency);
    if (r == null) {
      return const Scaffold(
        appBar: SubPageBar(title: 'Validation'),
        body: Center(child: Text('Aucune simulation à enregistrer.')),
      );
    }
    final c = context.colors;
    final today = ref.watch(clockProvider).today();
    final startsInFuture = r.input.startDate > today;
    return DirtyFormScope(
      dirty: _name.text.isNotEmpty,
      saving: _saving,
      child: Scaffold(
        appBar: const SubPageBar(title: 'Validation du projet'),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
                  children: [
                    const HeroBanner(
                      title: 'Validation',
                      subtitle: 'Personnalisez votre plan et enregistrez votre projet.',
                      illustration: 'onb_track',
                    ),
                    const SizedBox(height: Space.md),
                    FieldRow(
                      label: 'Nom du projet',
                      icon: Icons.edit_outlined,
                      required: true,
                      child: TextField(
                        controller: _name,
                        maxLength: 80,
                        onChanged: (_) => setState(() {}),
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Ex. Achat de véhicule',
                          counterText: '',
                          errorText: _showErrors && _name.text.trim().isEmpty ? 'Donnez un nom à votre projet.' : null,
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
                            onSelected: (_) => setState(() => _category = cat),
                          ),
                      ],
                    ),
                    const SizedBox(height: Space.md),
                    Container(
                      padding: const EdgeInsets.all(Space.md),
                      decoration: BoxDecoration(color: c.surfaceTint, borderRadius: BorderRadius.circular(Radii.card)),
                      child: MergeSemantics(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded, color: c.primary),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: Text(
                                r.installments.isEmpty
                                    ? 'Objectif ${MoneyFormat.format(r.target, cur)} déjà couvert par l’épargne initiale.'
                                    : 'Vous prévoyez ${planAmountLabel(r, cur)} '
                                          'pendant ${durationLabel(r)} (jusqu’au ${DateFormatFr.dmy(r.lastDate!)}) '
                                          'pour atteindre ${MoneyFormat.format(r.target, cur)}'
                                          '${r.initial > 0 ? ', dont ${MoneyFormat.format(r.initial, cur)} d’épargne initiale' : ''}.',
                                style: context.text.bodyMedium?.copyWith(color: c.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (startsInFuture)
                      Padding(
                        padding: const EdgeInsets.only(top: Space.xs),
                        child: InlineMessage(
                          text:
                              'Le projet commencera le ${DateFormatFr.dmy(r.input.startDate)} : les versements pourront être déclarés à partir de cette date.',
                        ),
                      ),
                    const SizedBox(height: Space.sm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _reminder,
                      onChanged: r.installments.isEmpty ? null : (v) => setState(() => _reminder = v),
                      secondary: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Rappel d’épargne'),
                      subtitle: const Text('Notification locale discrète aux dates prévues.'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.md),
                child: AppButton(
                  label: 'Enregistrer le plan d’épargne',
                  icon: Icons.check_circle_outline_rounded,
                  kind: ButtonKind.lime,
                  loading: _saving,
                  onPressed: () => _save(r),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
