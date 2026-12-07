import 'package:epargne_plus/design_system/design_system.dart';
import 'package:epargne_plus/features/home/presentation/home_screen.dart';
import 'package:epargne_plus/features/ledger/presentation/operation_screen.dart';
import 'package:epargne_plus/features/notifications/presentation/notifications_screen.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:epargne_plus/features/projects/presentation/project_detail_screen.dart';
import 'package:epargne_plus/features/projects/presentation/project_form_screen.dart';
import 'package:epargne_plus/features/projects/presentation/projects_screen.dart';
import 'package:epargne_plus/features/projects/presentation/replan_screen.dart';
import 'package:epargne_plus/features/simulator/presentation/simulate_screen.dart';
import 'package:epargne_plus/features/simulator/presentation/simulation_form_screen.dart';
import 'package:epargne_plus/features/tracking/presentation/tracking_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

/// Audit du bouton retour : chaque chemin réel de l'utilisateur (touchers, pas de navigation programmée)
/// doit ramener exactement à l'écran précédent.
void main() {
  for (final mode in ['bouton', 'geste prédictif']) {
    group('Retour ($mode)', () {
      Future<void> systemBack(WidgetTester tester) => mode == 'bouton' ? back(tester) : gestureBack(tester);

      Future<Harness> twoProjects(WidgetTester tester) => pumpApp(
        tester,
        size: const Size(412, 1400),
        seed: (h) async {
          await h.addProject('Maison', cat: ProjectCategory.house);
          await h.addProject('Moto', cat: ProjectCategory.vehicle, target: 900000);
        },
      );

      Future<void> tapTab(WidgetTester tester, String label) async {
        await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
        await settle(tester);
      }

      testWidgets('Projets → projet → Versement → retour = projet → retour = Projets', (tester) async {
        await twoProjects(tester);
        await tapTab(tester, 'Projets');
        await tester.tap(find.text('Maison').first);
        await settle(tester);
        expect(find.byType(ProjectDetailScreen), findsOneWidget);
        await tester.tap(find.text('Versement'));
        await settle(tester);
        expect(find.byType(OperationScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(OperationScreen), findsNothing);
        expect(find.byType(ProjectDetailScreen), findsOneWidget, reason: 'retour depuis Versement = projet');
        await systemBack(tester);
        expect(find.byType(ProjectsScreen), findsOneWidget);
      });

      testWidgets('Accueil → projet → Versement → retour = projet → retour = Accueil', (tester) async {
        await twoProjects(tester);
        await tester.tap(find.text('Moto').first);
        await settle(tester);
        expect(find.byType(ProjectDetailScreen), findsOneWidget);
        await tester.tap(find.text('Versement'));
        await settle(tester);
        await systemBack(tester);
        expect(find.byType(ProjectDetailScreen), findsOneWidget, reason: 'retour depuis Versement = projet');
        await systemBack(tester);
        expect(find.byType(HomeScreen), findsOneWidget, reason: 'retour depuis le projet = Accueil');
      });

      testWidgets('Flèche « retour » de l’en-tête : même comportement que le retour système', (tester) async {
        await twoProjects(tester);
        await tester.tap(find.text('Moto').first);
        await settle(tester);
        await tester.tap(find.text('Retrait'), warnIfMissed: false);
        await settle(tester);
        await tester.tap(find.text('Versement'));
        await settle(tester);
        await tester.tap(find.bySemanticsLabel('Retour').last);
        await settle(tester);
        expect(find.byType(ProjectDetailScreen), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Retour').last);
        await settle(tester);
        expect(find.byType(HomeScreen), findsOneWidget);
      });

      testWidgets('Accueil → « Ajouter un versement » → retour = Accueil', (tester) async {
        await pumpApp(tester, size: const Size(412, 1400), seed: (h) async => h.addProject('Maison'));
        await tester.tap(find.text('Ajouter un versement'));
        await settle(tester);
        expect(find.byType(OperationScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(HomeScreen), findsOneWidget);
      });

      testWidgets('Projet → Réajuster / Modifier → retour = projet', (tester) async {
        await twoProjects(tester);
        await tapTab(tester, 'Projets');
        await tester.tap(find.text('Maison').first);
        await settle(tester);
        await tester.tap(find.text('Réajuster le plan'));
        await settle(tester);
        expect(find.byType(ReplanScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(ProjectDetailScreen), findsOneWidget);
        await tester.tap(find.byTooltip('Plus d’actions'));
        await settle(tester);
        await tester.tap(find.text('Modifier'));
        await settle(tester);
        expect(find.byType(ProjectFormScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(ProjectDetailScreen), findsOneWidget);
      });

      testWidgets('Suivi → projet → retour = Suivi', (tester) async {
        await twoProjects(tester);
        await tapTab(tester, 'Suivi');
        await tester.tap(find.descendant(of: find.byType(AmountListRow), matching: find.text('Moto')).first);
        await settle(tester);
        expect(find.byType(ProjectDetailScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(TrackingScreen), findsOneWidget);
      });

      testWidgets('Notifications → retour = écran d’origine', (tester) async {
        await twoProjects(tester);
        await tapTab(tester, 'Projets');
        await tester.tap(find.bySemanticsLabel(RegExp('^Notifications')).first);
        await settle(tester);
        expect(find.byType(NotificationsScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(ProjectsScreen), findsOneWidget);
      });

      testWidgets('Simuler → formulaire → retour = Simuler ; Nouveau projet (vide) → retour = Projets', (tester) async {
        await twoProjects(tester);
        await tapTab(tester, 'Simuler');
        await tester.tap(find.text('Combien dois-je épargner par période ?'));
        await settle(tester);
        expect(find.byType(SimulationFormScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(SimulateScreen), findsOneWidget);
        await tapTab(tester, 'Projets');
        await tester.tap(find.text('Nouveau projet').last);
        await settle(tester);
        expect(find.byType(ProjectFormScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(ProjectsScreen), findsOneWidget);
      });

      testWidgets('Après enregistrement d’un versement : retour = projet puis liste', (tester) async {
        await twoProjects(tester);
        await tapTab(tester, 'Projets');
        await tester.tap(find.text('Maison').first);
        await settle(tester);
        await tester.tap(find.text('Versement'));
        await settle(tester);
        await tester.enterText(find.byType(TextField).first, '1000');
        await settle(tester);
        await tester.tap(find.text('Enregistrer le versement'));
        await settle(tester);
        await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Enregistrer')));
        await settle(tester, rounds: 10);
        expect(find.byType(ProjectDetailScreen), findsOneWidget);
        await systemBack(tester);
        expect(find.byType(ProjectsScreen), findsOneWidget);
      });

      for (final origin in ['Accueil', 'Projets']) {
        testWidgets('$origin → Nouveau projet → enregistrer → projet → retour = $origin', (tester) async {
          await pumpApp(tester, size: const Size(412, 1400));
          if (origin == 'Projets') await tapTab(tester, 'Projets');
          await tester.tap(find.text(origin == 'Accueil' ? 'Créer un projet' : 'Nouveau projet').last);
          await settle(tester);
          final f = find.byType(TextField);
          await tester.enterText(f.at(0), 'Boutique');
          await tester.enterText(f.at(1), '300000');
          await settle(tester);
          await tester.tap(find.text('Continuer'));
          await settle(tester);
          await tester.tap(find.text('Épargne libre'));
          await settle(tester);
          await tester.tap(find.text('Enregistrer le projet'));
          await settle(tester, rounds: 10);
          expect(find.byType(ProjectDetailScreen), findsOneWidget);
          await systemBack(tester);
          expect(find.byType(origin == 'Accueil' ? HomeScreen : ProjectsScreen), findsOneWidget);
        });
      }

      testWidgets('Nouveau projet, étape 2 → retour = étape 1 (sans quitter)', (tester) async {
        await pumpApp(tester, size: const Size(412, 1400));
        await tester.tap(find.text('Créer un projet').last);
        await settle(tester);
        await tester.enterText(find.byType(TextField).at(0), 'Boutique');
        await tester.enterText(find.byType(TextField).at(1), '300000');
        await tester.tap(find.text('Continuer'));
        await settle(tester);
        expect(find.text('Étape 2/2'), findsOneWidget);
        await systemBack(tester);
        expect(find.text('Étape 1/2'), findsOneWidget);
        expect(find.text('Quitter le formulaire ?'), findsNothing);
        await systemBack(tester);
        expect(find.text('Quitter le formulaire ?'), findsOneWidget);
      });
    });
  }
}

Future<void> back(WidgetTester tester) => systemBack(tester);
