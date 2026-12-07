import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../core/update/update_service.dart';
import '../../../design_system/design_system.dart';
import '../update_controller.dart';

/// 27,8 Mo
String formatMegabytes(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',')} Mo';

class UpdateScreen extends ConsumerStatefulWidget {
  const UpdateScreen({super.key});
  @override
  ConsumerState<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends ConsumerState<UpdateScreen> {
  @override
  void initState() {
    super.initState();
    // Affiche la version installée sans lancer de requête.
    Future.microtask(() async {
      final c = ref.read(updateControllerProvider.notifier);
      final app = await c.installed();
      if (!mounted) return;
      if (!app.supported) await c.check(manual: true);
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(updateControllerProvider);
    final c = ref.read(updateControllerProvider.notifier);
    final prefs = ref.watch(prefsProvider);
    final installed = s.installed;
    final busy = s.phase == UpdatePhase.checking || s.phase == UpdatePhase.downloading;

    return Scaffold(
      appBar: const SubPageBar(title: 'Mises à jour'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.sm, Space.screenH, Space.xxl),
          children: [
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Version installée', style: context.text.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    installed == null || installed.versionName.isEmpty
                        ? '—'
                        : '${installed.versionName} (${installed.versionCode})',
                    style: context.text.titleLarge,
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    s.lastCheck == null
                        ? 'Aucune vérification pour l’instant.'
                        : 'Dernière vérification le ${DateFormatFr.instant(s.lastCheck!)}.',
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.md),
            ..._stateSection(context, s, c),
            if (s.phase != UpdatePhase.unsupported) ...[
              const SizedBox(height: Space.md),
              if (!s.hasUpdate)
                AppButton(
                  label: 'Rechercher une mise à jour',
                  icon: Icons.refresh_rounded,
                  kind: ButtonKind.secondary,
                  loading: s.phase == UpdatePhase.checking,
                  onPressed: busy ? null : () => c.check(manual: true),
                ),
              const SizedBox(height: Space.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: prefs.autoUpdateCheck,
                title: const Text('Vérifier à chaque ouverture'),
                subtitle: const Text(
                  'Lecture anonyme de la liste des versions sur github.com, au plus toutes les 15 minutes. '
                  'Aucune donnée personnelle n’est envoyée.',
                ),
                onChanged: (v) => ref.read(prefsProvider.notifier).update((p) => p.copyWith(autoUpdateCheck: v)),
              ),
              const SizedBox(height: Space.sm),
              InlineMessage(
                text:
                    'Les mises à jour viennent uniquement des versions publiées sur '
                    'github.com/${UpdateSource.repository}. Chaque fichier est vérifié (taille, empreinte SHA-256, '
                    'signature) avant d’être confié à Android, qui demande votre confirmation. Vos projets sont conservés.',
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _stateSection(BuildContext context, UpdateState s, UpdateController c) {
    final m = s.manifest;
    final apk = s.apk;
    switch (s.phase) {
      case UpdatePhase.unsupported:
        return const [
          InlineMessage(text: 'Cette version d’Épargne+ est mise à jour par Google Play.', icon: Icons.shop_outlined),
        ];
      case UpdatePhase.idle:
        return const [];
      case UpdatePhase.checking:
        return [
          Row(
            children: [
              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4)),
              const SizedBox(width: Space.sm),
              Expanded(child: Text('Recherche d’une mise à jour…', style: context.text.bodyMedium)),
            ],
          ),
        ];
      case UpdatePhase.upToDate:
        return [
          InlineMessage(
            text: s.message ?? 'Vous avez la dernière version.',
            tone: s.message == null ? ChipTone.success : ChipTone.warning,
            icon: s.message == null ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded,
          ),
        ];
      case UpdatePhase.error:
        return [
          InlineMessage(
            text: s.message ?? 'La vérification a échoué.',
            tone: ChipTone.danger,
            icon: Icons.wifi_off_rounded,
          ),
        ];
      case UpdatePhase.available:
      case UpdatePhase.downloading:
      case UpdatePhase.ready:
        if (m == null || apk == null) return const [];
        final published = m.publishedAt == null
            ? null
            : DateFormatFr.dmy(CivilDate.fromDateTime(m.publishedAt!.toLocal()));
        return [
          SectionCard(
            color: context.colors.limeContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text('Version ${m.versionName} disponible', style: context.text.titleLarge),
                ),
                const SizedBox(height: 2),
                Text(
                  [if (published != null) 'Publiée le $published', formatMegabytes(apk.size)].join(' · '),
                  style: context.text.bodySmall,
                ),
                if (m.notes.isNotEmpty) ...[
                  const SizedBox(height: Space.sm),
                  Text('Nouveautés', style: context.text.titleSmall),
                  const SizedBox(height: 4),
                  Text(m.notes, style: context.text.bodyMedium),
                ],
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          if (s.message != null) ...[
            InlineMessage(text: s.message!, tone: ChipTone.warning, icon: Icons.error_outline_rounded),
            const SizedBox(height: Space.sm),
          ],
          if (s.phase == UpdatePhase.available) ...[
            AppButton(
              label: 'Télécharger (${formatMegabytes(apk.size)})',
              icon: Icons.download_rounded,
              onPressed: c.download,
            ),
            const SizedBox(height: Space.xs),
            Text(
              'Hors Wi-Fi, le téléchargement utilise vos données mobiles.',
              style: context.text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
          if (s.phase == UpdatePhase.downloading) ...[
            Semantics(
              label: 'Téléchargement',
              value: '${((s.progress ?? 0) * 100).round()} %',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: s.progress,
                  minHeight: 10,
                  backgroundColor: context.colors.progressTrack,
                  color: context.colors.primary,
                ),
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              '${formatMegabytes(s.received)} sur ${formatMegabytes(apk.size)}',
              style: context.text.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Space.sm),
            AppButton(label: 'Annuler le téléchargement', kind: ButtonKind.subtle, onPressed: c.cancelDownload),
          ],
          if (s.phase == UpdatePhase.ready) ...[
            const InlineMessage(
              text: 'Fichier téléchargé et vérifié (empreinte et signature).',
              tone: ChipTone.success,
              icon: Icons.verified_outlined,
            ),
            const SizedBox(height: Space.sm),
            if (s.needsPermission) ...[
              const InlineMessage(
                text:
                    'Pour installer, autorisez une fois Épargne+ à installer des applications, '
                    'puis revenez ici et touchez « Installer la mise à jour ».',
                tone: ChipTone.warning,
                icon: Icons.admin_panel_settings_outlined,
              ),
              const SizedBox(height: Space.sm),
              AppButton(
                label: 'Ouvrir le réglage Android',
                icon: Icons.settings_outlined,
                kind: ButtonKind.secondary,
                onPressed: c.openInstallSettings,
              ),
              const SizedBox(height: Space.sm),
            ],
            AppButton(
              label: 'Installer la mise à jour',
              icon: Icons.system_update_rounded,
              kind: ButtonKind.lime,
              onPressed: c.install,
            ),
          ],
        ];
    }
  }
}

/// Bannière d'accueil discrète quand une version plus récente est disponible.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(updateControllerProvider);
    if (!s.showBanner) return const SizedBox.shrink();
    final m = s.manifest!;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: SectionCard(
        color: c.limeContainer,
        onTap: () => context.push('/updates'),
        padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.xs, Space.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.system_update_rounded, color: c.primary),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mise à jour disponible', style: context.text.titleSmall),
                  Text(
                    s.phase == UpdatePhase.ready
                        ? 'Version ${m.versionName} prête à installer'
                        : 'Version ${m.versionName} · voir les nouveautés',
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Masquer',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => ref.read(updateControllerProvider.notifier).dismissBanner(),
            ),
          ],
        ),
      ),
    );
  }
}
