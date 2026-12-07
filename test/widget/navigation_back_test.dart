import 'package:epargne_plus/app/back_handling.dart';
import 'package:epargne_plus/app/router.dart';
import 'package:epargne_plus/app/services.dart';
import 'package:epargne_plus/core/clock.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:epargne_plus/features/home/presentation/home_screen.dart';
import 'package:epargne_plus/features/projects/presentation/project_detail_screen.dart';
import 'package:epargne_plus/features/projects/presentation/project_form_screen.dart';
import 'package:epargne_plus/features/projects/presentation/projects_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

void main() {
  group('DoubleBackExitGuard (unitaire)', () {
    test('T25 — second appui à 1,9 s : sortie', () {
      final c = FixedClock(DateTime(2027));
      final g = DoubleBackExitGuard(c);
      expect(g.onBack(), isFalse);
      c.advance(const Duration(milliseconds: 1900));
      expect(g.onBack(), isTrue);
    });
    test('T26 — second appui à 2,1 s : nouveau premier appui', () {
      final c = FixedClock(DateTime(2027));
      final g = DoubleBackExitGuard(c);
      expect(g.onBack(), isFalse);
      c.advance(const Duration(milliseconds: 2100));
      expect(g.onBack(), isFalse);
      c.advance(const Duration(milliseconds: 500));
      expect(g.onBack(), isTrue);
    });
    test('T28 — réinitialisation', () {
      final c = FixedClock(DateTime(2027));
      final g = DoubleBackExitGuard(c)..onBack();
      g.reset();
      c.advance(const Duration(milliseconds: 100));
      expect(g.onBack(), isFalse);
    });
  });

  testWidgets('T25 — accueil : premier retour = snackbar, second à 1,9 s = sortie système', (tester) async {
    final h = await pumpApp(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    await systemBack(tester);
    expect(find.text('Appuyez encore pour quitter'), findsOneWidget);
    expect(h.exits, isEmpty);
    h.clock.advance(const Duration(milliseconds: 1900));
    await systemBack(tester);
    expect(h.exits.length, 1);
  });

  testWidgets('T26 — second appui après 2,1 s : reste ouvert', (tester) async {
    final h = await pumpApp(tester);
    await systemBack(tester);
    h.clock.advance(const Duration(milliseconds: 2100));
    await systemBack(tester);
    expect(h.exits, isEmpty);
    expect(find.text('Appuyez encore pour quitter'), findsOneWidget);
  });

  testWidgets('T24 — retour sur la racine d’un autre onglet : accueil', (tester) async {
    final h = await pumpApp(tester);
    await tester.tap(find.text('Projets').last);
    await settle(tester);
    expect(find.byType(ProjectsScreen), findsOneWidget);
    await systemBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(h.exits, isEmpty);
    expect(find.text('Appuyez encore pour quitter'), findsNothing);
  });

  testWidgets('T28 — changement d’onglet : compteur remis à zéro', (tester) async {
    final h = await pumpApp(tester);
    await systemBack(tester);
    await tester.tap(find.text('Suivi').last);
    await settle(tester);
    await tester.tap(find.text('Accueil').last);
    await settle(tester);
    h.clock.advance(const Duration(milliseconds: 300));
    await systemBack(tester);
    expect(h.exits, isEmpty, reason: 'le premier appui après navigation ne ferme pas');
  });

  testWidgets('T21 — retour sous-route : écran précédent, état conservé (recherche)', (tester) async {
    final h = await pumpApp(
      tester,
      seed: (h) async {
        await h.addProject('Maison');
        await h.addProject('Voyage', cat: ProjectCategory.travel);
      },
    );
    await tester.tap(find.text('Projets').last);
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Mai');
    await settle(tester);
    expect(find.text('Voyage'), findsNothing);
    await tester.tap(find.text('Maison').first);
    await settle(tester);
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    await systemBack(tester);
    expect(find.byType(ProjectsScreen), findsOneWidget);
    expect(find.text('Mai'), findsOneWidget, reason: 'la recherche est conservée');
    expect(h.exits, isEmpty);
  });

  testWidgets('T22 — retour avec une modale ouverte : ferme seulement la modale', (tester) async {
    await pumpApp(tester, seed: (h) async => h.addProject('Maison'));
    await tester.tap(find.text('Projets').last);
    await settle(tester);
    await tester.tap(find.text('Maison').first);
    await settle(tester);
    await tester.tap(find.byTooltip('Plus d’actions'));
    await settle(tester);
    await tester.tap(find.text('Archiver'));
    await settle(tester);
    expect(find.text('Archiver ce projet ?'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('Archiver ce projet ?'), findsNothing);
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
  });

  testWidgets('T23 — formulaire modifié : choix explicite, aucune perte silencieuse', (tester) async {
    final h = await pumpApp(tester);
    h.container.read(routerProvider).push('/projects/new');
    await settle(tester);
    expect(find.byType(ProjectFormScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Ma boutique');
    await settle(tester);
    await systemBack(tester);
    expect(find.text('Quitter le formulaire ?'), findsOneWidget);
    expect(find.text('Enregistrer le brouillon'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Continuer')));
    await settle(tester);
    expect(find.byType(ProjectFormScreen), findsOneWidget);
    expect(find.text('Ma boutique'), findsOneWidget);
    await systemBack(tester);
    await tester.tap(find.text('Enregistrer le brouillon'));
    await settle(tester);
    expect(find.byType(ProjectFormScreen), findsNothing);
    final draft = await tester.runAsync(() => h.container.read(draftStoreProvider).read('new_project'));
    expect(draft?['name'], 'Ma boutique');
  });

  testWidgets('T27 — geste prédictif annulé : aucune navigation ni compteur', (tester) async {
    final h = await pumpApp(tester);
    // Geste prédictif simulé par le canal système flutter/backgesture : début, progression, annulation.
    Future<void> send(String method, [Map<String, Object?>? args]) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.backGesture.name,
        SystemChannels.backGesture.codec.encodeMethodCall(MethodCall(method, args)),
        (_) {},
      );
    }

    await send('startBackGesture', {
      'touchOffset': [5.0, 400.0],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await send('updateBackGestureProgress', {
      'touchOffset': [80.0, 400.0],
      'progress': 0.4,
      'swipeEdge': 0,
    });
    await send('cancelBackGesture');
    await settle(tester);
    expect(find.text('Appuyez encore pour quitter'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    // Le retour suivant est bien un « premier » appui.
    await systemBack(tester);
    expect(h.exits, isEmpty);
    expect(find.text('Appuyez encore pour quitter'), findsOneWidget);
  });
}
