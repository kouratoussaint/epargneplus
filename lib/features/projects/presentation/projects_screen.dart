import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';
import '../domain/project.dart';

enum ProjectFilter {
  all('Tous'),
  active('Actifs'),
  paused('En pause'),
  reached('Atteints'),
  archived('Archivés');

  const ProjectFilter(this.label);
  final String label;

  bool accepts(ProjectSnapshot s) => switch (this) {
    // « Tous » = vue active : les archives sont masquées mais conservées.
    ProjectFilter.all => s.project.status != ProjectStatus.archived,
    ProjectFilter.active => s.project.status == ProjectStatus.active,
    ProjectFilter.paused => s.project.status == ProjectStatus.paused,
    ProjectFilter.reached => s.project.status == ProjectStatus.reached,
    ProjectFilter.archived => s.project.status == ProjectStatus.archived,
  };
}

enum ProjectSort {
  due('Date de fin'),
  priority('Priorité'),
  progress('Progression');

  const ProjectSort(this.label);
  final String label;
}

List<ProjectSnapshot> filterAndSort(List<ProjectSnapshot> all, ProjectFilter f, ProjectSort sort, String query) {
  final q = query.trim().toLowerCase();
  final out = all
      .where(
        (s) =>
            f.accepts(s) &&
            (q.isEmpty ||
                s.project.name.toLowerCase().contains(q) ||
                s.project.category.label.toLowerCase().contains(q)),
      )
      .toList();
  int byDue(ProjectSnapshot a, ProjectSnapshot b) =>
      (a.plannedEnd?.epochDay ?? 1 << 30).compareTo(b.plannedEnd?.epochDay ?? 1 << 30);
  switch (sort) {
    case ProjectSort.due:
      out.sort(byDue);
    case ProjectSort.priority:
      out.sort((a, b) {
        final c = b.project.priority.rank.compareTo(a.project.priority.rank);
        return c != 0 ? c : byDue(a, b);
      });
    case ProjectSort.progress:
      out.sort((a, b) => b.metrics.progressBp.compareTo(a.metrics.progressBp));
  }
  return out;
}

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});
  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _search = TextEditingController();
  ProjectFilter _filter = ProjectFilter.all;
  ProjectSort _sort = ProjectSort.due;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final async = ref.watch(projectsProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_project',
        onPressed: () => context.push('/projects/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau projet'),
      ),
      body: SafeArea(
        bottom: false,
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => const Center(child: Text('Lecture locale impossible.')),
          data: (all) {
            final list = filterAndSort(all, _filter, _sort, _search.text);
            return CustomScrollView(
              key: const PageStorageKey('projects_list'),
              slivers: [
                SliverToBoxAdapter(
                  child: BrandHeader(
                    unread: ref.watch(unreadCountProvider),
                    initial: prefs.firstName,
                    onNotifications: () => context.push('/notifications'),
                    onProfile: () => context.go('/profile'),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, 0),
                  sliver: SliverList.list(
                    children: [
                      Semantics(header: true, child: Text('Mes projets', style: context.text.headlineMedium)),
                      const SizedBox(height: Space.sm),
                      TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Rechercher un projet',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Effacer la recherche',
                                  onPressed: () => setState(_search.clear),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                      const SizedBox(height: Space.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final f in ProjectFilter.values)
                              Padding(
                                padding: const EdgeInsets.only(right: Space.xs),
                                child: ChoiceChip(
                                  label: Text('${f.label} (${all.where(f.accepts).length})'),
                                  selected: _filter == f,
                                  onSelected: (_) => setState(() => _filter = f),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Row(
                        children: [
                          Text('Trier par', style: context.text.labelMedium),
                          const SizedBox(width: Space.xs),
                          Flexible(
                            child: DropdownButton<ProjectSort>(
                              isExpanded: true,
                              value: _sort,
                              underline: const SizedBox(),
                              borderRadius: BorderRadius.circular(Radii.field),
                              items: [
                                for (final s in ProjectSort.values) DropdownMenuItem(value: s, child: Text(s.label)),
                              ],
                              onChanged: (s) => setState(() => _sort = s ?? _sort),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.xs),
                    ],
                  ),
                ),
                if (list.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyState(
                      title: all.isEmpty ? 'Quel projet souhaitez-vous réaliser ?' : 'Aucun projet dans cette vue',
                      message: all.isEmpty
                          ? 'Créez votre premier projet pour planifier votre épargne.'
                          : 'Modifiez la recherche ou le filtre pour retrouver vos projets.',
                      action: all.isEmpty
                          ? AppButton(
                              label: 'Créer un projet',
                              icon: Icons.add_rounded,
                              expand: false,
                              onPressed: () => context.push('/projects/new'),
                            )
                          : null,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(Space.screenH, 0, Space.screenH, 96),
                    sliver: SliverToBoxAdapter(
                      child: ResponsiveCardGrid(
                        minCardWidth: 220,
                        children: [
                          for (final s in list)
                            ProjectCard(
                              snapshot: s,
                              hidden: prefs.hideAmounts,
                              onTap: () => context.push('/projects/${s.id}'),
                            ),
                        ],
                      ),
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
