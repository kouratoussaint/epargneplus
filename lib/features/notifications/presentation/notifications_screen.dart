import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../design_system/design_system.dart';

/// Rappels locaux : lus / non lus, accès au projet, paramètres. Contenu discret.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(inboxProvider).value ?? const [];
    final projects = {for (final p in ref.watch(projectsProvider).value ?? const []) p.id: p};
    final c = context.colors;
    return Scaffold(
      appBar: SubPageBar(
        title: 'Notifications',
        actions: [
          if (items.any((i) => !i.read))
            TextButton(
              onPressed: () => ref.read(inboxRepositoryProvider).markAllRead(),
              child: const Text('Tout lire'),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
          children: [
            const InlineMessage(
              text:
                  'Rappels locaux uniquement, sans montant par défaut. Sous les restrictions de batterie d’Android, '
                  'ils peuvent arriver avec un léger décalage.',
            ),
            const SizedBox(height: Space.sm),
            if (items.isEmpty)
              const EmptyState(
                title: 'Aucun rappel',
                message: 'Les rappels des échéances que vous avez choisi de suivre apparaîtront ici.',
                illustration: 'notifications_empty',
              )
            else
              SectionCard(
                padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 4),
                child: Column(
                  children: [
                    for (final i in items)
                      ListTile(
                        leading: Stack(
                          children: [
                            CircleAvatar(
                              backgroundColor: c.surfaceTint,
                              child: Icon(Icons.event_note_outlined, color: c.primary),
                            ),
                            if (!i.read)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(color: c.error, shape: BoxShape.circle),
                                ),
                              ),
                          ],
                        ),
                        title: Text(
                          projects[i.projectId]?.project.name ?? 'Projet',
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: i.read ? FontWeight.w500 : FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          'Échéance prévue le ${DateFormatFr.long(i.dueDate)}${i.read ? '' : ' · non lu'}\n'
                          'Votre plan peut être ajusté selon vos possibilités.',
                        ),
                        isThreeLine: true,
                        onTap: () async {
                          await ref.read(inboxRepositoryProvider).markRead(i.id);
                          if (!context.mounted) return;
                          if (projects.containsKey(i.projectId)) {
                            context.push('/projects/${i.projectId}');
                          } else {
                            showAppSnack(context, 'Ce projet n’est plus disponible.');
                          }
                        },
                      ),
                  ],
                ),
              ),
            const SizedBox(height: Space.md),
            AppButton(
              label: 'Paramètres des rappels',
              icon: Icons.settings_outlined,
              kind: ButtonKind.secondary,
              onPressed: () => context.push('/profile/experience'),
            ),
          ],
        ),
      ),
    );
  }
}
