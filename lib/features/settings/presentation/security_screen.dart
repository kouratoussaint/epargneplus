import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../core/security/lock_service.dart';
import '../../../database/encrypted_database.dart';
import '../../../design_system/design_system.dart';
import 'profile_screen.dart';

/// Sécurité : verrou par code (4 à 8 chiffres), biométrie système, délai d'inactivité,
/// masquage dans l'aperçu des tâches. Les secrets restent dans le Keystore.
class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  Future<String?> _askPin(BuildContext context, String title) async {
    final a = TextEditingController();
    final b = TextEditingController();
    String? err;
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: a,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                decoration: const InputDecoration(labelText: 'Code (4 à 8 chiffres)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: b,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                decoration: InputDecoration(labelText: 'Confirmer le code', errorText: err),
              ),
              const SizedBox(height: 12),
              const Text(
                'Sans ce code, l’accès n’est possible qu’en effaçant les données de l’application. '
                'Faites une sauvegarde chiffrée au préalable.',
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            FilledButton(
              onPressed: () {
                if (!LockService.validPin(a.text)) {
                  setS(() => err = 'Le code doit contenir 4 à 8 chiffres.');
                } else if (a.text != b.text) {
                  setS(() => err = 'Les codes ne correspondent pas.');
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(prefsProvider);
    final n = ref.read(prefsProvider.notifier);
    final lock = ref.read(lockServiceProvider);
    final encrypted = ref.watch(dbKeyStateProvider) != DbKeyState.migrationFailed;
    return Scaffold(
      appBar: const SubPageBar(title: 'Sécurité'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, 0, Space.screenH, Space.xl),
          children: [
            SettingsGroup(
              title: 'Verrouillage',
              children: [
                SwitchListTile(
                  value: p.lockEnabled,
                  title: const Text('Verrouiller l’application'),
                  subtitle: const Text('Code demandé à l’ouverture et après inactivité.'),
                  onChanged: (v) async {
                    if (v) {
                      final pin = await _askPin(context, 'Créer un code');
                      if (pin == null) return;
                      await lock.setPin(pin);
                      await n.update((x) => x.copyWith(lockEnabled: true));
                      if (context.mounted) showAppSnack(context, 'Verrou activé');
                    } else {
                      final ok = await confirmDialog(
                        context,
                        title: 'Désactiver le verrou ?',
                        message: 'Vos données ne seront plus protégées par un code.',
                      );
                      if (!ok) return;
                      await lock.clearPin();
                      await n.update((x) => x.copyWith(lockEnabled: false, biometric: false));
                    }
                  },
                ),
                if (p.lockEnabled) ...[
                  SettingsTile(
                    icon: Icons.password_rounded,
                    title: 'Changer le code',
                    onTap: () async {
                      final pin = await _askPin(context, 'Nouveau code');
                      if (pin == null) return;
                      await lock.setPin(pin);
                      if (context.mounted) showAppSnack(context, 'Code modifié');
                    },
                  ),
                  SwitchListTile(
                    value: p.biometric,
                    title: const Text('Déverrouiller par biométrie'),
                    subtitle: const Text('Empreinte ou visage via le système Android. Le code reste disponible.'),
                    onChanged: (v) async {
                      if (v) {
                        final bio = ref.read(biometricProvider);
                        if (!await bio.available()) {
                          if (context.mounted) showAppSnack(context, 'Biométrie indisponible sur cet appareil.');
                          return;
                        }
                        if (!await bio.authenticate('Confirmer l’activation de la biométrie')) return;
                      }
                      await n.update((x) => x.copyWith(biometric: v));
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.timer_outlined),
                    title: const Text('Verrouiller après inactivité'),
                    trailing: DropdownButton<int>(
                      value: p.lockTimeoutSec,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Immédiat')),
                        DropdownMenuItem(value: 30, child: Text('30 s')),
                        DropdownMenuItem(value: 60, child: Text('1 min')),
                        DropdownMenuItem(value: 300, child: Text('5 min')),
                        DropdownMenuItem(value: 900, child: Text('15 min')),
                      ],
                      onChanged: (v) => n.update((x) => x.copyWith(lockTimeoutSec: v)),
                    ),
                  ),
                ],
              ],
            ),
            SettingsGroup(
              title: 'Confidentialité de l’écran',
              children: [
                SwitchListTile(
                  value: p.secureScreen,
                  title: const Text('Masquer dans l’aperçu des tâches'),
                  subtitle: const Text('Empêche aussi les captures d’écran de l’application.'),
                  onChanged: (v) async {
                    await n.update((x) => x.copyWith(secureScreen: v));
                    await SecureScreen.set(v);
                  },
                ),
              ],
            ),
            SettingsGroup(
              title: 'Données sur l’appareil',
              children: [
                ListTile(
                  leading: Icon(encrypted ? Icons.lock_rounded : Icons.lock_open_rounded),
                  title: Text(encrypted ? 'Base de données chiffrée' : 'Base de données non chiffrée'),
                  subtitle: Text(
                    encrypted
                        ? 'Chiffrement ChaCha20-Poly1305, clé conservée dans le Keystore Android de cet appareil.'
                        : 'Le chiffrement n’a pas pu être mis en place ; il sera retenté au prochain démarrage. '
                              'Vos données sont intactes.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            const InlineMessage(
              text:
                  'Les données restent dans l’espace privé de l’application Android, chiffrées, et sont exclues des '
                  'sauvegardes automatiques. La clé ne quitte jamais l’appareil : pour changer de téléphone, utilisez une '
                  'sauvegarde exportée (chiffrée par votre mot de passe). Le verrou protège l’accès à l’interface.',
            ),
          ],
        ),
      ),
    );
  }
}
