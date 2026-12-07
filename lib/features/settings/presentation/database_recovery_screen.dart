import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

/// Démarrage impossible : la base est chiffrée mais la clé du Keystore est introuvable ou refusée
/// (Keystore réinitialisé par le système, par exemple). Aucun contournement : l'utilisateur peut
/// effacer explicitement les données (saisie « EFFACER ») puis restaurer une sauvegarde exportée.
class DatabaseRecoveryApp extends StatelessWidget {
  const DatabaseRecoveryApp({super.key, required this.onErase, this.canErase = true});
  final Future<void> Function() onErase;
  final bool canErase;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Épargne+',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light, transitions: false),
    darkTheme: buildTheme(Brightness.dark, transitions: false),
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: canErase ? DatabaseRecoveryScreen(onErase: onErase) : const _CipherUnavailableScreen(),
  );
}

class DatabaseRecoveryScreen extends StatefulWidget {
  const DatabaseRecoveryScreen({super.key, required this.onErase});
  final Future<void> Function() onErase;
  @override
  State<DatabaseRecoveryScreen> createState() => _DatabaseRecoveryScreenState();
}

class _DatabaseRecoveryScreenState extends State<DatabaseRecoveryScreen> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _ctrl.text.trim() == 'EFFACER' && !_busy;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Space.screenH),
          children: [
            const SizedBox(height: Space.lg),
            const Center(child: AppLogo(height: 48)),
            const SizedBox(height: Space.lg),
            Semantics(
              header: true,
              child: Text('Vos données ne peuvent pas être ouvertes', style: context.text.headlineSmall),
            ),
            const SizedBox(height: Space.sm),
            Text(
              'Les données d’Épargne+ sont chiffrées avec une clé conservée par Android sur cet appareil. '
              'Cette clé est introuvable : le système l’a probablement réinitialisée. Sans elle, personne ne peut '
              'lire ces données, pas même Épargne+.',
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: Space.sm),
            Text(
              'Vous pouvez effacer les données illisibles et repartir de zéro, puis restaurer une sauvegarde '
              'exportée (Profil → Sauvegarde) si vous en avez une. Pour confirmer, saisissez EFFACER.',
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: Space.md),
            TextField(
              controller: _ctrl,
              enabled: !_busy,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(hintText: 'EFFACER', labelText: 'Confirmation'),
            ),
            const SizedBox(height: Space.md),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: context.colors.error),
              onPressed: ready
                  ? () async {
                      setState(() => _busy = true);
                      await widget.onErase();
                    }
                  : null,
              child: Text(_busy ? 'Effacement…' : 'Effacer et repartir'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bibliothèque de chiffrement non chargée : les données sont intactes, rien n'est effacé.
class _CipherUnavailableScreen extends StatelessWidget {
  const _CipherUnavailableScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Space.screenH),
        children: [
          const SizedBox(height: Space.lg),
          const Center(child: AppLogo(height: 48)),
          const SizedBox(height: Space.lg),
          Semantics(header: true, child: Text('Installation incomplète', style: context.text.headlineSmall)),
          const SizedBox(height: Space.sm),
          Text(
            'Le composant de chiffrement d’Épargne+ n’a pas pu être chargé. Vos données sont intactes et restent '
            'chiffrées. Réinstallez la dernière version depuis la page des versions d’Épargne+ (sans désinstaller '
            'l’application), puis rouvrez-la.',
            style: context.text.bodyMedium,
          ),
        ],
      ),
    ),
  );
}
