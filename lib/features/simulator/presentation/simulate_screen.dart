import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';

/// Choix du simulateur : aucune donnée n'est créée ni modifiée.
class SimulateScreen extends ConsumerWidget {
  const SimulateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final prefs = ref.watch(prefsProvider);
    Widget card(String path, String ill, String title, String body, Color tint) => Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Semantics(
        button: true,
        label: '$title $body',
        excludeSemantics: true,
        child: Material(
          color: tint,
          borderRadius: BorderRadius.circular(Radii.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.card),
            onTap: () {
              ref.read(simulationProvider.notifier).clear();
              context.push(path);
            },
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Row(
                children: [
                  Illustration(ill, size: 84),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.text.titleLarge),
                        const SizedBox(height: 4),
                        Text(body, style: context.text.bodyMedium),
                      ],
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
                    child: Icon(Icons.chevron_right_rounded, color: c.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            BrandHeader(
              unread: ref.watch(unreadCountProvider),
              initial: prefs.firstName,
              onNotifications: () => context.push('/notifications'),
              onProfile: () => context.go('/profile'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screenH),
              child: Column(
                children: [
                  const HeroBanner(
                    title: 'Simulateur',
                    subtitle: 'Estimez votre plan selon votre objectif et vos possibilités, sans rien enregistrer.',
                    illustration: 'sim_banner',
                  ),
                  const SizedBox(height: Space.md),
                  card(
                    '/simulate/amount',
                    'sim_amount',
                    'Combien dois-je épargner par période ?',
                    'Déterminez le montant à mettre de côté chaque jour, semaine ou mois.',
                    c.surfaceTint,
                  ),
                  card(
                    '/simulate/duration',
                    'sim_duration',
                    'Quand pourrai-je réaliser mon projet ?',
                    'Estimez la durée nécessaire et la date d’atteinte.',
                    c.limeContainer,
                  ),
                  card(
                    '/simulate/capital',
                    'sim_capital',
                    'Combien pourrai-je accumuler ?',
                    'Calculez le total de votre épargne initiale et de vos versements, sans rendement.',
                    c.turquoiseContainer,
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
