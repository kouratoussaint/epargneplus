import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../budget/presentation/budget_screen.dart';
import '../../update/presentation/update_screen.dart';
import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../../projects/domain/project.dart';

/// Ensemble de l'accueil : projets non archivés. Les totaux portent sur ce même ensemble.
List<ProjectSnapshot> homeSet(List<ProjectSnapshot> all) =>
    all.where((s) => s.project.status != ProjectStatus.archived).toList();

int _sortKey(ProjectSnapshot a, ProjectSnapshot b) {
  final p = b.project.priority.rank.compareTo(a.project.priority.rank);
  if (p != 0) return p;
  final ea = a.plannedEnd?.epochDay ?? 1 << 30;
  final eb = b.plannedEnd?.epochDay ?? 1 << 30;
  return ea.compareTo(eb);
}

Future<void> pickProjectForDeposit(BuildContext context, List<ProjectSnapshot> all) async {
  final eligible =
      all.where((s) => s.project.status == ProjectStatus.active || s.project.status == ProjectStatus.reached).toList()
        ..sort(_sortKey);
  if (eligible.isEmpty) {
    showAppSnack(context, 'Aucun projet actif', detail: 'Créez un projet pour enregistrer un versement.');
    return;
  }
  if (eligible.length == 1) {
    context.push('/projects/${eligible.first.id}/deposit');
    return;
  }
  final id = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
          children: [
            Semantics(header: true, child: Text('Pour quel projet ?', style: ctx.text.titleLarge)),
            const SizedBox(height: Space.xs),
            for (final s in eligible)
              ListTile(
                leading: Illustration('cat_${s.project.category.id}', size: 40),
                title: Text(s.project.name),
                subtitle: Text(
                  '${MoneyFormat.format(s.net, s.currency)} sur ${MoneyFormat.format(s.project.target, s.currency)}',
                ),
                onTap: () => Navigator.pop(ctx, s.id),
              ),
          ],
        ),
      ),
    ),
  );
  if (id != null && context.mounted) context.push('/projects/$id/deposit');
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider);
    final async = ref.watch(projectsProvider);
    final unread = ref.watch(unreadCountProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: EmptyState(
              title: 'Données locales indisponibles',
              message: 'Une erreur locale empêche la lecture de vos projets. Vos données ne sont pas modifiées.',
              action: AppButton(label: 'Réessayer', expand: false, onPressed: () => ref.invalidate(projectsProvider)),
            ),
          ),
          data: (all) {
            final set = homeSet(all);
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: BrandHeader(
                    unread: unread,
                    initial: prefs.firstName,
                    onNotifications: () => context.push('/notifications'),
                    onProfile: () => context.go('/profile'),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xxl),
                  sliver: SliverList.list(
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          prefs.firstName == null ? 'Bonjour' : 'Bonjour, ${prefs.firstName}',
                          style: context.text.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Vos projets d’épargne en un coup d’œil.', style: context.text.bodyMedium),
                      const SizedBox(height: Space.md),
                      const UpdateBanner(),
                      if (set.isEmpty) ...[
                        _QuickActions(all: all),
                        SectionCard(
                          child: EmptyState(
                            title: 'Quel projet souhaitez-vous réaliser ?',
                            message:
                                'Fixez un objectif, choisissez votre rythme et suivez votre épargne déclarée, '
                                'même sans connexion.',
                            action: AppButton(
                              label: 'Créer un projet',
                              icon: Icons.add_rounded,
                              expand: false,
                              onPressed: () => context.push('/projects/new'),
                            ),
                          ),
                        ),
                      ] else ...[
                        _SummaryCard(set: set, hidden: prefs.hideAmounts),
                        const SizedBox(height: Space.md),
                        const BudgetHomeCard(),
                        _QuickActions(all: all),
                        SectionTitle('Mes projets', action: 'Voir tout', onAction: () => context.go('/projects')),
                        ResponsiveCardGrid(
                          children: [
                            for (final s in ([...set]..sort(_sortKey)).take(4))
                              ProjectCard(
                                snapshot: s,
                                hidden: prefs.hideAmounts,
                                compact: true,
                                onTap: () => context.push('/projects/${s.id}'),
                              ),
                          ],
                        ),
                        const SizedBox(height: Space.xs),
                        _BottomCards(set: set, hidden: prefs.hideAmounts),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.all});
  final List<ProjectSnapshot> all;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: QuickAction(
                icon: Icons.add_rounded,
                label: 'Nouveau projet',
                tint: c.limeContainer,
                iconBg: const Color(0xFF4E9A00),
                onTap: () => context.push('/projects/new'),
              ),
            ),
            const SizedBox(width: Space.xs),
            Expanded(
              child: QuickAction(
                icon: Icons.calculate_outlined,
                label: 'Simuler',
                tint: c.surfaceTint,
                iconBg: c.primary,
                onTap: () => context.go('/simulate'),
              ),
            ),
            const SizedBox(width: Space.xs),
            Expanded(
              child: QuickAction(
                icon: Icons.savings_outlined,
                label: 'Ajouter un versement',
                tint: c.turquoiseContainer,
                iconBg: const Color(0xFF00838C),
                onTap: () => pickProjectForDeposit(context, all),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard({required this.set, required this.hidden});
  final List<ProjectSnapshot> set;
  final bool hidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = computeGlobal(
      set.map((s) => ProjectAmounts(currency: s.currency.code, net: s.net, target: s.project.target)),
    );
    final active = set.where((s) => s.project.status == ProjectStatus.active).length;
    return Container(
      decoration: BoxDecoration(gradient: AppColors.bannerGradient, borderRadius: BorderRadius.circular(Radii.card)),
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.md, Space.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Épargne déclarée',
                        style: context.text.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      tooltip: hidden ? 'Afficher les montants' : 'Masquer les montants',
                      onPressed: () => ref.read(prefsProvider.notifier).update((p) => p.copyWith(hideAmounts: !hidden)),
                      icon: Icon(
                        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                for (final t in totals)
                  AmountText(
                    t.sumNet,
                    Currency.byCode(t.currency),
                    hidden: hidden,
                    style: amountStyle(context, size: totals.length > 1 ? 22 : 30, color: Colors.white),
                  ),
                const SizedBox(height: 2),
                Text(
                  '${set.length} projet${set.length > 1 ? 's' : ''} hors archives · montants déclarés, aucun argent détenu',
                  style: context.text.bodySmall?.copyWith(color: const Color(0xFFDCE8FF)),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 64,
            color: Colors.white24,
            margin: const EdgeInsets.symmetric(horizontal: Space.sm),
          ),
          MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.event_available_outlined, color: Colors.white),
                const SizedBox(height: 2),
                Text('Actifs', style: context.text.bodySmall?.copyWith(color: Colors.white)),
                Text('$active', style: amountStyle(context, size: 26, color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomCards extends StatelessWidget {
  const _BottomCards({required this.set, required this.hidden});
  final List<ProjectSnapshot> set;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Prochaine échéance non couverte parmi les projets actifs.
    (ProjectSnapshot, InstallmentStatus)? next;
    for (final s in set.where((s) => s.project.status == ProjectStatus.active)) {
      final n = s.metrics.nextDue;
      if (n == null) continue;
      if (next == null || n.installment.dueDate < next.$2.installment.dueDate) next = (s, n);
    }
    final totals = computeGlobal(
      set.map((s) => ProjectAmounts(currency: s.currency.code, net: s.net, target: s.project.target)),
    );
    final nextCard = SectionCard(
      color: c.surfaceTint,
      onTap: next == null ? null : () => context.push('/projects/${next!.$1.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_note_outlined, color: c.primary),
              const SizedBox(width: 6),
              Expanded(child: Text('Prochain versement prévu', style: context.text.titleSmall)),
            ],
          ),
          const SizedBox(height: Space.xs),
          if (next == null)
            Text('Aucun versement prévu à venir.', style: context.text.bodyMedium)
          else ...[
            AmountText(next.$2.remainder, next.$1.currency, hidden: hidden, style: amountStyle(context, size: 22)),
            const SizedBox(height: 4),
            Text(
              'Le ${DateFormatFr.dmy(next.$2.installment.dueDate)} · ${next.$1.project.name}',
              style: context.text.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
    final progressCard = SectionCard(
      color: c.limeContainer,
      onTap: () => GoRouter.of(context).go('/tracking'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.track_changes_rounded, color: c.successText),
              const SizedBox(width: 6),
              Expanded(child: Text('Progression globale', style: context.text.titleSmall)),
            ],
          ),
          const SizedBox(height: Space.xs),
          for (final t in totals)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  _Donut(bp: t.percentBp, size: 64),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(
                      hidden
                          ? 'Montants masqués'
                          : '${MoneyFormat.format(t.sumNet, Currency.byCode(t.currency))} déclarés sur ${MoneyFormat.format(t.sumTarget, Currency.byCode(t.currency))} '
                                '(${MoneyFormat.percentBp(t.percentBp)})',
                      style: context.text.bodySmall?.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, cons) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (cons.maxWidth >= 360 && scale <= 1.15) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: nextCard),
                const SizedBox(width: Space.sm),
                Expanded(child: progressCard),
              ],
            ),
          );
        }
        return Column(
          children: [
            nextCard,
            const SizedBox(height: Space.sm),
            progressCard,
          ],
        );
      },
    );
  }
}

class _Donut extends StatelessWidget {
  const _Donut({required this.bp, this.size = 64});
  final int bp;
  final double size;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: 'Progression globale ${MoneyFormat.percentBp(bp)}',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: (bp.clamp(0, 10000)) / 10000),
        duration: reduced ? Duration.zero : Motion.progress,
        curve: Motion.enter,
        builder: (context, v, _) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _DonutPainter(v, c.progressTrack, c.successText),
            child: Center(
              child: Text(
                MoneyFormat.percentBp(bp, decimals: 0),
                style: amountStyle(context, size: 14, weight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.v, this.track, this.edge);
  final double v;
  final Color track;
  final Color edge;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(5, 5, size.width - 10, size.height - 10);
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    final fg = Paint()
      ..shader = const SweepGradient(colors: [Color(0xFF6DB800), Color(0xFF91D600)]).createShader(r)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, fg);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter o) => o.v != v || o.track != track;
}
