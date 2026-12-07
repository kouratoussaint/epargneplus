import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../update/update_controller.dart';
import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';

class SettingsTile extends StatelessWidget {
  const SettingsTile({super.key, required this.icon, required this.title, this.subtitle, this.onTap, this.trailing});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: context.colors.surfaceTint, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: context.colors.primary, size: 22),
    ),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right_rounded)),
    onTap: onTap,
  );
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionTitle(title),
      SectionCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(children: children),
      ),
    ],
  );
}

/// Profil : nom facultatif, devise, thème, expérience, sécurité, données, aide, confidentialité, à propos.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, WidgetRef ref, String? current) async {
    final ctrl = TextEditingController(text: current ?? '');
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Prénom'),
        content: TextField(
          controller: ctrl,
          maxLength: 40,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Facultatif'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Enregistrer')),
        ],
      ),
    );
    ctrl.dispose();
    if (v == null) return;
    await ref
        .read(prefsProvider.notifier)
        .update((p) => v.isEmpty ? p.copyWith(clearFirstName: true) : p.copyWith(firstName: v));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(prefsProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            BrandHeader(
              unread: ref.watch(unreadCountProvider),
              initial: p.firstName,
              onNotifications: () => context.push('/notifications'),
              onProfile: () {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screenH),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(header: true, child: Text('Profil', style: context.text.headlineMedium)),
                  SettingsGroup(
                    title: 'Vous',
                    children: [
                      SettingsTile(
                        icon: Icons.person_outline_rounded,
                        title: 'Prénom',
                        subtitle: p.firstName ?? 'Non renseigné (facultatif)',
                        onTap: () => _editName(context, ref, p.firstName),
                      ),
                      SettingsTile(
                        icon: Icons.payments_outlined,
                        title: 'Devise par défaut',
                        subtitle: '${Currency.byCode(p.currency).label} — ne convertit aucun projet existant',
                        trailing: DropdownButton<String>(
                          value: p.currency,
                          underline: const SizedBox(),
                          items: [for (final c in Currency.all) DropdownMenuItem(value: c.code, child: Text(c.code))],
                          onChanged: (v) => ref.read(prefsProvider.notifier).update((x) => x.copyWith(currency: v)),
                        ),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Apparence',
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(Space.sm),
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('Système'),
                              icon: Icon(Icons.brightness_auto_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Clair'),
                              icon: Icon(Icons.light_mode_outlined),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Sombre'),
                              icon: Icon(Icons.dark_mode_outlined),
                            ),
                          ],
                          selected: {p.themeMode},
                          onSelectionChanged: (s) =>
                              ref.read(prefsProvider.notifier).update((x) => x.copyWith(themeMode: s.first)),
                        ),
                      ),
                      SwitchListTile(
                        value: p.hideAmounts,
                        onChanged: (v) => ref.read(prefsProvider.notifier).update((x) => x.copyWith(hideAmounts: v)),
                        title: const Text('Masquer les montants'),
                        subtitle: const Text('Utile en public ; touchez l’œil de l’accueil pour basculer.'),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Préférences',
                    children: [
                      SettingsTile(
                        icon: Icons.auto_awesome_outlined,
                        title: 'Expérience et rappels',
                        subtitle: 'Animations, sons, vibrations, notifications',
                        onTap: () => context.push('/profile/experience'),
                      ),
                      SettingsTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Sécurité',
                        subtitle: p.lockEnabled ? 'Verrou actif' : 'Verrou désactivé',
                        onTap: () => context.push('/profile/security'),
                      ),
                      SettingsTile(
                        icon: Icons.backup_outlined,
                        title: 'Données et sauvegarde',
                        subtitle: 'Sauvegarde chiffrée, restauration, export',
                        onTap: () => context.push('/profile/backup'),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Aide et informations',
                    children: [
                      const UpdateTile(),
                      SettingsTile(icon: Icons.help_outline_rounded, title: 'Aide', onTap: () => context.push('/help')),
                      SettingsTile(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Confidentialité',
                        onTap: () => context.push('/help?section=privacy'),
                      ),
                      SettingsTile(
                        icon: Icons.info_outline_rounded,
                        title: 'À propos',
                        onTap: () => context.push('/help?section=about'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Expérience : réglages persistés indépendamment et appliqués immédiatement.
class ExperienceScreen extends ConsumerWidget {
  const ExperienceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(prefsProvider);
    final n = ref.read(prefsProvider.notifier);
    final systemReduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    Widget sw(String t, String? s, bool v, AppPrefs Function(AppPrefs, bool) f) => SwitchListTile(
      value: v,
      onChanged: (x) => n.update((pp) => f(pp, x)),
      title: Text(t),
      subtitle: s == null ? null : Text(s),
    );
    return Scaffold(
      appBar: const SubPageBar(title: 'Expérience et rappels'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, 0, Space.screenH, Space.xl),
          children: [
            if (systemReduced)
              const InlineMessage(
                text: 'La réduction des animations d’Android est active : elle prime sur ces réglages.',
              ),
            SettingsGroup(
              title: 'Mouvement',
              children: [
                sw('Animations', null, p.animations, (x, v) => x.copyWith(animations: v)),
                sw('Transitions entre écrans', null, p.transitions, (x, v) => x.copyWith(transitions: v)),
                sw(
                  'Célébrations visuelles',
                  'Uniquement aux étapes réelles (25, 50, 75, 100 %).',
                  p.celebrations,
                  (x, v) => x.copyWith(celebrations: v),
                ),
                sw(
                  'Mode performances',
                  'Supprime les effets décoratifs et confettis.',
                  p.performanceMode,
                  (x, v) => x.copyWith(performanceMode: v),
                ),
              ],
            ),
            SettingsGroup(
              title: 'Sons et vibrations',
              children: [
                sw(
                  'Effets sonores',
                  'Courts, à volume bas, après une opération confirmée. Respecte le mode silencieux.',
                  p.soundEffects,
                  (x, v) => x.copyWith(soundEffects: v),
                ),
                sw('Son de démarrage', null, p.startupSound, (x, v) => x.copyWith(startupSound: v)),
                sw('Sons de célébration', null, p.celebrationSounds, (x, v) => x.copyWith(celebrationSounds: v)),
                sw(
                  'Vibrations',
                  'Retour haptique léger, selon les réglages du système.',
                  p.haptics,
                  (x, v) => x.copyWith(haptics: v),
                ),
              ],
            ),
            SettingsGroup(
              title: 'Rappels',
              children: [
                sw(
                  'Rappel proposé à la création d’un projet',
                  null,
                  p.remindersDefault,
                  (x, v) => x.copyWith(remindersDefault: v),
                ),
                sw(
                  'Afficher les montants dans les rappels',
                  'Désactivé par défaut pour plus de discrétion.',
                  p.notificationAmounts,
                  (x, v) => x.copyWith(notificationAmounts: v),
                ),
                ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: const Text('Heure des nouveaux rappels'),
                  trailing: Text(TimeOfDay(hour: p.reminderHour, minute: p.reminderMinute).format(context)),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: p.reminderHour, minute: p.reminderMinute),
                    );
                    if (t != null) await n.update((x) => x.copyWith(reminderHour: t.hour, reminderMinute: t.minute));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Autoriser les notifications'),
                  subtitle: const Text(
                    'Si vous avez refusé, le calendrier reste disponible ; vous pouvez autoriser plus tard dans les paramètres Android de l’application.',
                  ),
                  onTap: () async {
                    final ok = await ref.read(reminderServiceProvider).requestPermission();
                    if (context.mounted) {
                      showAppSnack(context, ok ? 'Notifications autorisées' : 'Notifications non autorisées');
                    }
                    await ref.read(afterCommitProvider)();
                  },
                ),
              ],
            ),
            SettingsGroup(
              title: 'Formulaires',
              children: [
                sw(
                  'Conserver les brouillons',
                  'Proposé lorsque vous quittez un formulaire modifié.',
                  p.draftsEnabled,
                  (x, v) => x.copyWith(draftsEnabled: v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Entrée « Mises à jour » (masquée dans la variante Google Play).
class UpdateTile extends ConsumerWidget {
  const UpdateTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(updateControllerProvider);
    if (s.phase == UpdatePhase.unsupported || s.installed?.supported == false) return const SizedBox.shrink();
    final subtitle = switch (s.phase) {
      UpdatePhase.available || UpdatePhase.downloading => 'Version ${s.manifest!.versionName} disponible',
      UpdatePhase.ready => 'Version ${s.manifest!.versionName} prête à installer',
      UpdatePhase.upToDate => 'Vous avez la dernière version',
      UpdatePhase.checking => 'Recherche en cours…',
      _ => 'Rechercher et installer une nouvelle version',
    };
    return SettingsTile(
      icon: s.hasUpdate ? Icons.system_update_rounded : Icons.system_update_alt_rounded,
      title: 'Mises à jour',
      subtitle: subtitle,
      trailing: s.hasUpdate
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: context.colors.accentLime, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded),
              ],
            )
          : null,
      onTap: () => context.push('/updates'),
    );
  }
}
