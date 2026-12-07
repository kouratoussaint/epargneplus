import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/backup/backup_codec.dart';
import '../../../design_system/design_system.dart';
import '../../tracking/presentation/tracking_screen.dart';
import 'profile_screen.dart';

/// Données : sauvegarde manuelle chiffrée, restauration vérifiée et transactionnelle, exports.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});
  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  Future<String?> _password({required bool confirm}) async {
    final a = TextEditingController();
    final b = TextEditingController();
    String? err;
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(confirm ? 'Mot de passe de la sauvegarde' : 'Mot de passe'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (confirm)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Au moins 8 caractères. Il n’est enregistré nulle part : sans lui, la sauvegarde est illisible.',
                  ),
                ),
              TextField(
                controller: a,
                obscureText: true,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
              ),
              if (confirm) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: b,
                  obscureText: true,
                  decoration: InputDecoration(labelText: 'Confirmer', errorText: err),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            FilledButton(
              onPressed: () {
                if (confirm && a.text.length < BackupFormat.minPasswordLength) {
                  setS(() => err = 'Au moins 8 caractères.');
                } else if (confirm && a.text != b.text) {
                  setS(() => err = 'Les mots de passe ne correspondent pas.');
                } else {
                  Navigator.pop(ctx, a.text);
                }
              },
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
    a.dispose();
    b.dispose();
    return r;
  }

  Future<void> _backup() async {
    final pwd = await _password(confirm: true);
    if (pwd == null) return;
    setState(() => _busy = true);
    File? f;
    try {
      final payload = await ref.read(backupServiceProvider).exportPayload();
      final bytes = await ref.read(backupCodecProvider).encrypt(payload, pwd);
      final dir = await getTemporaryDirectory();
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      f = File('${dir.path}/epargne-plus-sauvegarde-$stamp.epbk');
      await f.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(f.path, mimeType: 'application/octet-stream')],
          subject: 'Sauvegarde Épargne+ du $stamp',
          text: 'Sauvegarde chiffrée Épargne+. Conservez-la en lieu sûr.',
        ),
      );
    } on BackupError catch (e) {
      if (mounted) showAppSnack(context, e.message, tone: ChipTone.danger);
    } on Object {
      if (mounted) showAppSnack(context, 'Sauvegarde impossible.', tone: ChipTone.danger);
    } finally {
      try {
        if (f != null && await f.exists()) await f.delete();
      } on Object {
        // ignoré
      }
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final picked = await FilePicker.pickFiles(dialogTitle: 'Choisir une sauvegarde Épargne+');
    if (picked.isEmpty || !mounted) return;
    final file = picked.first;
    final len = await file.length();
    if (len != null && len > BackupFormat.maxBytes) {
      if (mounted) showAppSnack(context, 'Fichier trop volumineux.', tone: ChipTone.danger);
      return;
    }
    final Uint8List bytes = await file.readAsBytes();
    final codec = ref.read(backupCodecProvider);
    final svc = ref.read(backupServiceProvider);
    String? created;
    try {
      created = codec.readHeader(bytes)['createdAt'] as String?;
    } on BackupError catch (e) {
      if (mounted) showAppSnack(context, e.message, tone: ChipTone.danger);
      return;
    }
    final pwd = await _password(confirm: false);
    if (pwd == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final payload = await codec.decrypt(bytes, pwd);
      final preview = svc.validate(payload, createdAt: created);
      if (!mounted) return;
      setState(() => _busy = false);
      final ok = await confirmDialog(
        context,
        title: 'Remplacer les données actuelles ?',
        message:
            'Sauvegarde du ${created?.substring(0, 10) ?? '?'} : ${preview.projects} projet(s), '
            '${preview.operations} opération(s), ${preview.planVersions} version(s) de plan.\n\n'
            'Toutes les données actuelles seront remplacées (aucune fusion). Une copie de sécurité locale est faite avant.',
        confirm: 'Restaurer',
        destructive: true,
      );
      if (!ok || !mounted) return;
      setState(() => _busy = true);
      final dir = await getApplicationSupportDirectory();
      await svc.snapshotCurrent(dir);
      await svc.restore(payload);
      await ref.read(inboxRepositoryProvider).clear();
      await ref.read(afterCommitProvider)();
      if (mounted) showAppSnack(context, 'Restauration terminée', detail: '${preview.projects} projet(s) restauré(s).');
    } on BackupError catch (e) {
      if (mounted) showAppSnack(context, '${e.message} Vos données actuelles sont intactes.', tone: ChipTone.danger);
    } on Object {
      if (mounted) {
        showAppSnack(context, 'Restauration annulée. Vos données actuelles sont intactes.', tone: ChipTone.danger);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(projectsProvider).value ?? const [];
    return Scaffold(
      appBar: const SubPageBar(title: 'Données et sauvegarde'),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(Space.screenH, 0, Space.screenH, Space.xl),
              children: [
                const SizedBox(height: Space.xs),
                const InlineMessage(
                  text:
                      'Vos données restent sur ce téléphone. Aucune sauvegarde n’est envoyée automatiquement : '
                      'pensez à créer une sauvegarde chiffrée et à la conserver ailleurs (clé USB, e-mail à vous-même…).',
                ),
                SettingsGroup(
                  title: 'Sauvegarde',
                  children: [
                    SettingsTile(
                      icon: Icons.enhanced_encryption_outlined,
                      title: 'Créer une sauvegarde chiffrée',
                      subtitle: 'AES-256-GCM, protégée par votre mot de passe',
                      onTap: _busy ? null : _backup,
                    ),
                    SettingsTile(
                      icon: Icons.settings_backup_restore_rounded,
                      title: 'Restaurer une sauvegarde',
                      subtitle: 'Vérification complète avant remplacement',
                      onTap: _busy ? null : _restore,
                    ),
                  ],
                ),
                SettingsGroup(
                  title: 'Exports lisibles',
                  children: [
                    SettingsTile(
                      icon: Icons.table_chart_outlined,
                      title: 'Opérations (CSV)',
                      subtitle: 'Peut contenir des données personnelles',
                      onTap: all.isEmpty ? null : () => exportData(context, ref, all, pdf: false),
                    ),
                    SettingsTile(
                      icon: Icons.picture_as_pdf_outlined,
                      title: 'Rapport (PDF)',
                      subtitle: 'Distingue réel déclaré et prévision',
                      onTap: all.isEmpty ? null : () => exportData(context, ref, all, pdf: true),
                    ),
                  ],
                ),
              ],
            ),
            if (_busy)
              const Positioned.fill(
                child: ColoredBox(
                  color: Color(0x33000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
