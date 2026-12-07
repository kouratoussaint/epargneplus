import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';

const appVersion = '1.2.0 (5)';

/// Aide, confidentialité et à propos.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key, this.section});
  final String? section;

  @override
  Widget build(BuildContext context) {
    final title = switch (section) {
      'privacy' => 'Confidentialité',
      'about' => 'À propos',
      _ => 'Aide',
    };
    return Scaffold(
      appBar: SubPageBar(title: title),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.xs, Space.screenH, Space.xl),
          children: switch (section) {
            'privacy' => _privacy(context),
            'about' => _about(context),
            _ => _help(context),
          },
        ),
      ),
    );
  }

  Widget _block(BuildContext context, String title, String body, {IconData icon = Icons.info_outline_rounded}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: Space.sm),
        child: SectionCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: context.colors.primary),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(title, style: context.text.titleMedium)),
                    const SizedBox(height: 4),
                    Text(body, style: context.text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  List<Widget> _help(BuildContext context) => [
    _block(
      context,
      'Trois façons de simuler',
      '« Montant » : vous fixez l’objectif et la date, l’application calcule combien mettre de côté à chaque versement prévu.\n'
          '« Durée » : vous fixez ce que vous pouvez épargner par période, l’application calcule la date d’atteinte.\n'
          '« Capital » : vous fixez le montant et la durée, l’application calcule le total (épargne initiale + versements), sans rendement.',
      icon: Icons.calculate_outlined,
    ),
    _block(
      context,
      'Prévu ou réel ?',
      'Les versements prévus sont des objectifs. Seuls les versements et retraits que vous déclarez constituent votre épargne réelle. '
          'Ce que vous déclarez couvre les versements prévus dans l’ordre ; un retard se mesure au montant cumulé, pas à l’absence de clic.',
      icon: Icons.compare_arrows_rounded,
    ),
    _block(
      context,
      'Aucun argent n’est déplacé',
      'Épargne+ ne détient ni ne transfère d’argent et ne se connecte à aucune banque. Vous gardez votre épargne où vous le souhaitez.',
      icon: Icons.account_balance_wallet_outlined,
    ),
    _block(
      context,
      'Réajuster sans pression',
      'En cas d’avance ou de retard, vous pouvez conserver la date (le montant change), conserver le montant (la date change) '
          'ou personnaliser. Rien n’est modifié sans votre confirmation, et l’historique est conservé.',
      icon: Icons.tune_rounded,
    ),
    _block(
      context,
      'Sauvegarde',
      'Vos données restent sur ce téléphone. Créez régulièrement une sauvegarde chiffrée (Profil > Données) et gardez-la ailleurs. '
          'Sans le mot de passe, elle ne peut pas être lue.',
      icon: Icons.backup_outlined,
    ),
    _block(
      context,
      'Limites',
      'Les calculs n’incluent ni intérêts, ni frais, ni inflation. Les rappels peuvent arriver avec un léger décalage selon les réglages '
          'de batterie. Une désinstallation efface les données non sauvegardées.',
      icon: Icons.warning_amber_rounded,
    ),
    const SizedBox(height: Space.sm),
    AppButton(
      label: 'Revoir la présentation',
      icon: Icons.slideshow_outlined,
      kind: ButtonKind.secondary,
      onPressed: () => context.push('/onboarding?replay=1'),
    ),
  ];

  List<Widget> _privacy(BuildContext context) => [
    _block(
      context,
      'Aucun compte, aucune télémétrie',
      'Épargne+ fonctionne sans inscription et hors ligne. Aucune donnée n’est collectée, aucune publicité, aucun traceur. '
          'Vos projets et montants ne quittent jamais le téléphone.',
      icon: Icons.privacy_tip_outlined,
    ),
    _block(
      context,
      'Permissions minimales',
      'Notifications (uniquement si vous activez un rappel), biométrie (si vous l’activez), démarrage du téléphone (pour '
          'reprogrammer les rappels). Aucun accès aux contacts, SMS, localisation ou comptes bancaires.',
      icon: Icons.verified_user_outlined,
    ),
    _block(
      context,
      'Mises à jour (version téléchargée depuis GitHub)',
      'Cette version utilise Internet pour une seule chose : vérifier à chaque ouverture s’il existe une nouvelle version, '
          'en lisant la liste publique des versions sur github.com (au plus toutes les 15 minutes, désactivable dans Profil > '
          'Mises à jour). Aucune donnée personnelle n’est envoyée ; comme pour toute connexion, GitHub voit l’adresse IP. '
          'Le téléchargement n’a lieu qu’après votre accord et l’installation passe par l’écran de confirmation d’Android. '
          'La version Google Play n’a aucune permission Internet : le Store gère les mises à jour.',
      icon: Icons.system_update_outlined,
    ),
    _block(
      context,
      'Où sont vos données ?',
      'Dans l’espace privé de l’application, exclu des sauvegardes automatiques Android. Les exports et sauvegardes ne quittent '
          'le téléphone que lorsque vous les partagez vous-même. Les fichiers exportés peuvent contenir des données personnelles.',
      icon: Icons.phone_android_rounded,
    ),
    _block(
      context,
      'Rappels discrets',
      'Par défaut, les notifications n’affichent aucun montant et leur contenu est masqué sur l’écran verrouillé.',
      icon: Icons.notifications_off_outlined,
    ),
  ];

  List<Widget> _about(BuildContext context) => [
    const SizedBox(height: Space.md),
    const Center(child: AppLogo(variant: LogoVariant.lockup, height: 180)),
    const SizedBox(height: Space.md),
    Center(child: Text('Version $appVersion', style: context.text.titleSmall)),
    const SizedBox(height: Space.md),
    _block(
      context,
      'Épargne+',
      'Planification et suivi d’épargne par projet, hors ligne, en français, FCFA (XOF) par défaut. '
          'Les montants sont déclarés par l’utilisateur ; aucun rendement n’est promis.',
    ),
    _block(
      context,
      'Ressources',
      'Police Plus Jakarta Sans (SIL Open Font License 1.1). Illustrations et sons originaux créés pour Épargne+. '
          'Icônes Material (Apache 2.0).',
      icon: Icons.copyright_rounded,
    ),
    AppButton(
      label: 'Licences des bibliothèques',
      kind: ButtonKind.secondary,
      onPressed: () => showLicensePage(context: context, applicationName: 'Épargne+', applicationVersion: appVersion),
    ),
  ];
}
