import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/back_handling.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/feedback/feedback_service.dart';
import '../../../design_system/design_system.dart';
import '../../projects/data/project_repository.dart';
import '../../projects/domain/project.dart';
import 'celebration.dart';

/// Versement ou retrait déclaré : montant, date, note ; confirmation claire.
/// Aucun paiement n'est initié. Clé d'idempotence générée à l'ouverture.
class OperationScreen extends ConsumerStatefulWidget {
  const OperationScreen({super.key, required this.projectId, required this.type, this.initialAmount});
  final String projectId;
  final LedgerType type;

  /// Montant proposé (unités mineures), par exemple la part du budget restant à verser.
  final int? initialAmount;
  @override
  ConsumerState<OperationScreen> createState() => _OperationScreenState();
}

class _OperationScreenState extends ConsumerState<OperationScreen> {
  late final String _key = ref.read(projectRepositoryProvider).newId();
  final _amount = TextEditingController();
  bool _prefilled = false;
  final _note = TextEditingController();
  late CivilDate _date = ref.read(clockProvider).today();
  late int _minute = () {
    final n = ref.read(clockProvider).now();
    return n.hour * 60 + n.minute;
  }();

  /// Date et heure saisies ne doivent pas être dans le futur.
  bool get _inFuture {
    final now = ref.read(clockProvider).now();
    final today = CivilDate.fromDateTime(now);
    return _date > today || (_date == today && _minute > now.hour * 60 + now.minute);
  }

  bool _saving = false;
  String? _error;
  bool _showErrors = false;

  bool get _deposit => widget.type == LedgerType.deposit;
  bool get _dirty => _amount.text.isNotEmpty || _note.text.isNotEmpty;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit(ProjectSnapshot s) async {
    final v = MoneyField.valueOf(_amount, s.currency);
    if (v == null || v <= 0) {
      setState(() => _showErrors = true);
      ref.read(feedbackProvider).emit(FeedbackEvent.error);
      return;
    }
    final ok = await confirmDialog(
      context,
      title: _deposit ? 'Enregistrer ce versement ?' : 'Enregistrer ce retrait ?',
      message:
          '${MoneyFormat.format(v, s.currency)} le ${DateFormatFr.dateTime(_date, _minute)} pour « ${s.project.name} ».\n'
          'Il s’agit d’une déclaration : aucun transfert d’argent n’est effectué.',
      confirm: 'Enregistrer',
    );
    if (!ok || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final out = await ref
          .read(projectRepositoryProvider)
          .addEntry(
            projectId: s.id,
            type: widget.type,
            amount: v,
            date: _date,
            minute: _minute,
            note: _note.text,
            idempotencyKey: _key,
          );
      // Effets uniquement après commit réussi.
      final fb = ref.read(feedbackProvider);
      if (!out.duplicate) {
        if (out.celebrate == 100) {
          fb.emit(FeedbackEvent.goalReached);
        } else if (out.celebrate != null) {
          fb.emit(FeedbackEvent.milestone);
        } else {
          fb.emit(_deposit ? FeedbackEvent.deposit : FeedbackEvent.withdrawal);
        }
      }
      await ref.read(afterCommitProvider)();
      if (!mounted) return;
      _amount.clear();
      _note.clear();
      final messenger = ScaffoldMessenger.of(context);
      context.pop();
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_deposit ? 'Épargne enregistrée' : 'Retrait enregistré'),
              const Text(
                'Aucun transfert d’argent effectué',
                style: TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
              ),
            ],
          ),
        ),
      );
      if (out.celebrate != null && !out.duplicate) {
        final nav = ref.read(rootNavigatorKeyProvider).currentContext;
        if (nav != null && nav.mounted) showMilestoneCelebration(nav, ref, out.celebrate!, s.project.name);
      }
    } on LedgerError catch (e) {
      ref.read(feedbackProvider).emit(FeedbackEvent.error);
      setState(() => _error = e.message);
    } on ValidationException catch (e) {
      ref.read(feedbackProvider).emit(FeedbackEvent.error);
      setState(() => _error = e.message);
    } on Object {
      ref.read(feedbackProvider).emit(FeedbackEvent.error);
      setState(() => _error = 'Enregistrement impossible. Aucune donnée n’a été modifiée.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectProvider(widget.projectId));
    final today = ref.watch(clockProvider).today();
    final s = async.value;
    if (s == null) {
      return Scaffold(
        appBar: SubPageBar(title: _deposit ? 'Versement' : 'Retrait'),
        body: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const Center(child: Text('Projet introuvable.')),
      );
    }
    final c = context.colors;
    if (!_prefilled) {
      _prefilled = true;
      final a = widget.initialAmount;
      if (a != null && a > 0 && _amount.text.isEmpty) _amount.text = MoneyField.textFor(a, s.currency);
    }
    final v = MoneyField.valueOf(_amount, s.currency);
    final after = v == null ? null : (s.net + (_deposit ? v : -v));
    final notStarted = s.project.initialDate > today;
    final blocked =
        s.project.status == ProjectStatus.paused || s.project.status == ProjectStatus.archived || notStarted;
    return DirtyFormScope(
      dirty: _dirty,
      saving: _saving,
      child: Scaffold(
        appBar: SubPageBar(title: _deposit ? 'Ajouter un versement' : 'Déclarer un retrait'),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
                  children: [
                    SectionCard(
                      child: Row(
                        children: [
                          Illustration('cat_${s.project.category.id}', size: 48),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.project.name, style: context.text.titleMedium),
                                Text(
                                  'Net déclaré : ${MoneyFormat.format(s.net, s.currency)}',
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    if (notStarted)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Space.md),
                        child: InlineMessage(
                          tone: ChipTone.warning,
                          icon: Icons.event_outlined,
                          text:
                              'Ce projet commence le ${DateFormatFr.dmy(s.project.initialDate)} : '
                              'vous pourrez déclarer des opérations à partir de cette date.',
                        ),
                      )
                    else if (blocked)
                      const Padding(
                        padding: EdgeInsets.only(bottom: Space.md),
                        child: InlineMessage(
                          tone: ChipTone.warning,
                          text: 'Reprenez ou désarchivez ce projet avant d’enregistrer une opération.',
                        ),
                      ),
                    FieldRow(
                      label: 'Montant',
                      icon: _deposit ? Icons.south_west_rounded : Icons.north_east_rounded,
                      required: true,
                      child: MoneyField(
                        controller: _amount,
                        currency: s.currency,
                        autofocus: true,
                        errorText: _showErrors && (v == null || v <= 0)
                            ? 'Indiquez un montant supérieur à zéro.'
                            : null,
                        onChanged: (_) => setState(() => _error = null),
                      ),
                    ),
                    FieldRow(
                      label: 'Date',
                      icon: Icons.event_outlined,
                      child: DateField(
                        value: _date,
                        first: CivilDate.min(s.project.initialDate, today),
                        last: today,
                        semanticLabel: 'Date de l’opération',
                        helpText: 'Les opérations réelles ne peuvent pas être datées dans le futur',
                        onChanged: (d) => setState(() => _date = d),
                      ),
                    ),
                    FieldRow(
                      label: 'Heure',
                      icon: Icons.schedule_rounded,
                      child: TimeField(
                        minuteOfDay: _minute,
                        semanticLabel: 'Heure de l’opération',
                        errorText: _inFuture ? 'L’heure ne peut pas être dans le futur.' : null,
                        onChanged: (m) => setState(() => _minute = m),
                      ),
                    ),
                    FieldRow(
                      label: 'Note (facultative)',
                      icon: Icons.notes_rounded,
                      child: TextField(
                        controller: _note,
                        maxLength: 500,
                        maxLines: 2,
                        minLines: 1,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(hintText: 'Ex. épargne de la tontine'),
                      ),
                    ),
                    if (after != null && v != null && v > 0)
                      Container(
                        padding: const EdgeInsets.all(Space.md),
                        decoration: BoxDecoration(
                          color: c.surfaceTint,
                          borderRadius: BorderRadius.circular(Radii.card),
                        ),
                        child: MergeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Résumé', style: context.text.titleSmall),
                              const SizedBox(height: 4),
                              Text(
                                '${_deposit ? 'Versement' : 'Retrait'} de ${MoneyFormat.format(v, s.currency)} le ${DateFormatFr.dateTime(_date, _minute)}.',
                              ),
                              Text(
                                'Net déclaré après opération : ${MoneyFormat.format(after, s.currency)}',
                                style: TextStyle(
                                  color: after < 0 ? c.error : c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (_error != null) ...[
                      const SizedBox(height: Space.sm),
                      InlineMessage(text: _error!, tone: ChipTone.danger),
                    ],
                    const SizedBox(height: Space.sm),
                    const InlineMessage(
                      text: 'Épargne+ ne détient ni ne transfère d’argent : vous déclarez ce que vous avez réellement mis de côté.',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.md),
                child: AppButton(
                  label: _deposit ? 'Enregistrer le versement' : 'Enregistrer le retrait',
                  icon: Icons.check_rounded,
                  loading: _saving,
                  onPressed: blocked ? null : () => _submit(s),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
