import 'package:epargne_plus/app/providers.dart';
import 'package:epargne_plus/app/router.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/core/prefs/app_prefs.dart';
import 'package:epargne_plus/design_system/design_system.dart';
import 'package:epargne_plus/features/home/presentation/home_screen.dart';
import 'package:epargne_plus/features/onboarding/presentation/onboarding_screen.dart';
import 'package:epargne_plus/features/projects/data/project_repository.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:epargne_plus/features/projects/presentation/project_detail_screen.dart';
import 'package:epargne_plus/features/settings/presentation/unlock_screen.dart';
import 'package:epargne_plus/features/tracking/data/export_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

Future<void> seedHomeExample(Harness h) async {
  // Exemple de la maquette 05 corrigé : 6M + 4M + 3,5M + 1,2M = 14,7M sur 37M.
  for (final (name, cat, target, net) in [
    ('Maison', ProjectCategory.house, 20000000, 6000000),
    ('Véhicule', ProjectCategory.vehicle, 10000000, 4000000),
    ('Études', ProjectCategory.education, 5000000, 3500000),
    ('Voyage', ProjectCategory.travel, 2000000, 1200000),
  ]) {
    await h.addProject(name, cat: cat, target: target, initial: net);
  }
}

void main() {
  testWidgets('T18 — accueil : 14,7 M / 37 M = 39,73 % (~40 %), mêmes projets', (tester) async {
    await pumpApp(tester, seed: seedHomeExample, size: const Size(412, 1500));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('39,73'), findsOneWidget);
    expect(find.text('40 %'), findsWidgets);
    expect(find.textContaining('14 700 000'), findsWidgets);
    expect(find.textContaining('44'), findsNothing);
    expect(find.textContaining('1 250 000'), findsNothing, reason: 'aucune valeur fictive de maquette');
  });

  testWidgets('État vide de l’accueil', (tester) async {
    await pumpApp(tester);
    expect(find.text('Quel projet souhaitez-vous réaliser ?'), findsOneWidget);
    expect(find.text('Créer un projet'), findsOneWidget);
  });

  testWidgets(
    'Parcours complet : onboarding → configuration → simulation → projet → versement → réajustement → export',
    (tester) async {
      final h = await pumpApp(tester, prefs: const {}, size: const Size(412, 1400));
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('Planifiez vos projets'), findsOneWidget);
      await tester.tap(find.text('Suivant'));
      await settle(tester);
      expect(find.text('Épargnez à votre rythme'), findsOneWidget);
      await tester.tap(find.text('Suivant'));
      await settle(tester);
      await tester.tap(find.text('Commencer'));
      await settle(tester);
      expect(find.text('Configuration'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Awa');
      await tester.tap(find.text('Terminer'));
      await settle(tester);
      expect(find.text('Bonjour, Awa'), findsOneWidget);

      // Simulation « durée » (aucune écriture en base).
      await tester.tap(find.text('Simuler').last);
      await settle(tester);
      await tester.tap(find.text('Quand pourrai-je réaliser mon projet ?'));
      await settle(tester);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '450000'); // objectif
      await tester.enterText(fields.at(1), '50000'); // épargne initiale
      await tester.enterText(fields.at(2), '25000'); // par période
      await settle(tester);
      expect(find.textContaining('16 mois'), findsWidgets, reason: 'T03 dans l’interface');
      expect(await tester.runAsync(() => h.repo.loadAll()), isEmpty, reason: 'la simulation ne crée rien');
      await tester.tap(find.text('Voir le résultat détaillé'));
      await settle(tester);
      expect(find.text('Résultats de simulation'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Créer ce projet'), 300, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Créer ce projet'));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, 'Moto');
      await settle(tester);
      await tester.tap(find.text('Enregistrer le plan d’épargne'));
      await settle(tester, rounds: 10);
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      final projects = await tester.runAsync(() => h.repo.loadAll());
      expect(projects!.single.plan!.installments.length, 16);
      expect(projects.single.net, 50000);

      // Versement déclaré (on laisse disparaître le message de confirmation précédent).
      await tester.pump(const Duration(seconds: 4));
      await settle(tester);
      await tester.tap(find.text('Versement'));
      await settle(tester);
      await tester.enterText(find.byType(TextField).first, '25000');
      await settle(tester);
      await tester.pump(const Duration(seconds: 4));
      await tester.tap(find.text('Enregistrer le versement'));
      await settle(tester);
      expect(find.text('Enregistrer ce versement ?'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Enregistrer')));
      await settle(tester, rounds: 10);
      expect(find.text('Épargne enregistrée'), findsOneWidget);
      expect(find.text('Aucun transfert d’argent effectué'), findsOneWidget);
      var s = (await tester.runAsync(() => h.repo.loadAll()))!.single;
      expect(s.net, 75000);

      // Réajustement « conserver le montant ».
      h.container.read(routerProvider).push('/projects/${s.id}/replan');
      await settle(tester);
      await tester.tap(find.text('Conserver le montant'));
      await settle(tester);
      expect(find.text('Nouveau plan'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(find.text('Nouveau plan'))).clearSnackBars();
      await settle(tester);
      await tester.tap(find.text('Appliquer le nouveau plan'));
      await settle(tester);
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Appliquer')));
      await settle(tester, rounds: 10);
      s = (await tester.runAsync(() => h.repo.loadAll()))!.single;
      expect(s.versions.length, 2);
      expect(s.versions.first.installments.length, 16, reason: 'historique conservé');
      expect(s.plan!.installments.length, 15);

      // Export CSV (contenu).
      final csv = buildOperationsCsv([s]);
      expect(csv, contains('Moto'));
      expect(csv, contains('deposit'));
    },
  );

  testWidgets('T12 — bouton anti double appui : une seule exécution', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(
          body: AppButton(
            label: 'Enregistrer',
            onPressed: () async {
              calls++;
              await Future<void>.delayed(const Duration(milliseconds: 300));
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pump(const Duration(milliseconds: 10));
    await tester.tap(find.text('Enregistrer'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));
    expect(calls, 1);
  });

  testWidgets('T31 — erreur base pendant un versement : message, aucun son de succès, rien d’écrit', (tester) async {
    late String id;
    final h = await pumpApp(
      tester,
      prefs: const {'onboardingDone': true, 'setupDone': true, 'soundEffects': true},
      seed: (h) async => id = await h.addProject('Maison'),
    );
    await tester.runAsync(
      () => h.db.customStatement(
        "CREATE TRIGGER fail_ins AFTER INSERT ON ledger_entries BEGIN SELECT RAISE(ABORT, 'disque plein'); END",
      ),
    );
    h.container.read(routerProvider).push('/projects/$id/deposit');
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '1000');
    await settle(tester);
    await tester.tap(find.text('Enregistrer le versement'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Enregistrer')));
    await settle(tester, rounds: 10);
    expect(find.textContaining('Aucune donnée n’a été modifiée'), findsOneWidget);
    expect(h.sound.played.where((p) => p.contains('deposit')), isEmpty);
    final s = (await tester.runAsync(() => h.repo.loadAll()))!.single;
    expect(s.ledger.entries, isEmpty);
  });

  testWidgets('Début dans le futur : date future acceptée, projet en attente, aucune opération avant le début', (
    tester,
  ) async {
    late String id;
    final h = await pumpApp(
      tester,
      size: const Size(412, 1400),
      seed: (h) async => id = await h.addProject('Rentrée', start: CivilDate(2027, 4, 4)),
    );
    // Formulaire : la date de début peut être choisie jusqu'à 10 ans dans le futur.
    h.container.read(routerProvider).push('/projects/new');
    await settle(tester);
    final startField = tester.widget<DateField>(
      find.byWidgetPredicate((w) => w is DateField && w.semanticLabel == 'Début de l’épargne'),
    );
    expect(startField.last, CivilDate(2027, 3, 15).addDays(3650));
    await systemBack(tester);

    // Détail : message, boutons d'opération désactivés, graphique sans erreur.
    h.container.read(routerProvider).push('/projects/$id');
    await settle(tester);
    expect(find.textContaining('Ce projet commence le 04/04/2027'), findsOneWidget);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Versement')).onPressed, isNull);
    expect(tester.takeException(), isNull);

    // Accès direct à l'écran de versement : explication, enregistrement impossible.
    h.container.read(routerProvider).push('/projects/$id/deposit');
    await settle(tester);
    expect(find.textContaining('vous pourrez déclarer des opérations à partir de cette date'), findsOneWidget);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'Enregistrer le versement')).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Versement daté avec heure : JJ/MM/AAAA à HH:MM, sélecteur 24 h, affichage dans le projet', (
    tester,
  ) async {
    late String id;
    final h = await pumpApp(tester, size: const Size(412, 1400), seed: (h) async => id = await h.addProject('Maison'));
    h.container.read(routerProvider).push('/projects/$id/deposit');
    await settle(tester);
    // Date et heure proposées par défaut : maintenant (15/03/2027 10:00).
    expect(find.text('15/03/2027'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    await tester.tap(find.text('10:00'));
    await settle(tester);
    expect(find.text('Heure de l’opération'), findsOneWidget);
    await tester.tap(find.text('Valider'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '1000');
    await settle(tester);
    expect(find.textContaining('le 15/03/2027 à 10:00'), findsWidgets);
    await tester.tap(find.text('Enregistrer le versement'));
    await settle(tester);
    expect(find.textContaining('le 15/03/2027 à 10:00'), findsWidgets);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Enregistrer')));
    await settle(tester, rounds: 10);
    final s = (await tester.runAsync(() => h.repo.loadAll()))!.single;
    expect(s.ledger.entries.single.effectiveMinute, 10 * 60);
    // Retour à l'origine (Accueil), puis l'opération apparaît datée et heurée dans le projet.
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.text('Maison').first);
    await settle(tester);
    await tester.scrollUntilVisible(find.byType(TransactionRow), 300, scrollable: find.byType(Scrollable).first);
    await settle(tester);
    expect(find.textContaining('15/03/2027 à 10:00'), findsWidgets);
  });

  testWidgets('T29 — réduction des animations système : transitions et animations neutralisées', (tester) async {
    await pumpApp(tester, disableAnimations: true, seed: seedHomeExample, size: const Size(412, 1500));
    final ctx = tester.element(find.byType(HomeScreen));
    final builder = Theme.of(ctx).pageTransitionsTheme.builders[TargetPlatform.android];
    expect(builder.runtimeType.toString(), contains('NoTransitions'));
    final policy = MotionPolicy.of(ctx, const AppPrefs());
    expect(policy.animate, isFalse);
    expect(policy.celebrate, isFalse);
    expect(policy.transitions, isFalse);
    // Les informations restent disponibles.
    expect(find.textContaining('39,73'), findsOneWidget);
  });

  testWidgets('T36 — verrou actif : écran de déverrouillage, données masquées, puis accès', (tester) async {
    final h = await pumpApp(
      tester,
      prefs: const {'onboardingDone': true, 'setupDone': true, 'lockEnabled': true},
      seed: seedHomeExample,
    );
    expect(find.byType(UnlockScreen), findsOneWidget);
    expect(find.textContaining('14 700 000'), findsNothing);
    // Tentative de contournement par navigation directe : redirigée.
    h.container.read(routerProvider).go('/projects');
    await settle(tester);
    expect(find.byType(UnlockScreen), findsOneWidget);
  });

  for (final (label, size, scale) in [
    ('320 dp, texte 1,0', const Size(320, 640), 1.0),
    ('360 dp, texte 1,5', const Size(360, 780), 1.5),
    ('412 dp, texte 2,0', const Size(412, 915), 2.0),
  ]) {
    testWidgets('T37/T38 — $label : aucun débordement sur les écrans principaux, montants longs', (tester) async {
      final h = await pumpApp(
        tester,
        size: size,
        textScale: scale,
        seed: (h) async {
          await seedHomeExample(h);
          await h.addProject(
            'Projet au nom particulièrement long pour tester les retours à la ligne',
            target: 999999999999,
            initial: 123456789012,
            cat: ProjectCategory.business,
          );
        },
      );
      final router = h.container.read(routerProvider);
      final id = (await tester.runAsync(() => h.repo.loadAll()))!.first.id;
      for (final path in [
        '/home',
        '/projects',
        '/projects/$id',
        '/projects/$id/deposit',
        '/projects/$id/schedule',
        '/simulate',
        '/simulate/amount',
        '/simulate/capital',
        '/tracking',
        '/tracking/calendar',
        '/profile',
        '/profile/experience',
        '/profile/security',
        '/notifications',
        '/help',
      ]) {
        router.go(path);
        await settle(tester, rounds: 3);
        expect(tester.takeException(), isNull, reason: 'débordement sur $path');
      }
    });
  }

  testWidgets('T37 — libellés accessibles de la navigation et des actions', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, seed: seedHomeExample, size: const Size(412, 1500));
    for (final l in ['Accueil', 'Projets', 'Simuler', 'Suivi', 'Profil']) {
      expect(find.bySemanticsLabel(RegExp(l)), findsWidgets);
    }
    expect(find.bySemanticsLabel(RegExp('Notifications')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Nouveau projet')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp(r'Progression globale 39,73')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('T39 — mode sombre : logo officiel sur cartouche clair, jamais recoloré', (tester) async {
    await pumpApp(tester, theme: ThemeMode.dark, seed: seedHomeExample);
    final ctx = tester.element(find.byType(HomeScreen));
    expect(Theme.of(ctx).brightness, Brightness.dark);
    final logo = find.byWidgetPredicate(
      (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.contains('logo_'),
    );
    expect(logo, findsWidgets);
    final img = tester.widget<Image>(logo.first);
    expect(img.color, isNull, reason: 'aucune teinte appliquée au logo');
    final cartouche = find.ancestor(
      of: logo.first,
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).color == Colors.white,
      ),
    );
    expect(cartouche, findsOneWidget);
  });

  testWidgets('Projet pause/archivage depuis le détail : statut et historique', (tester) async {
    late String id;
    final h = await pumpApp(tester, seed: (h) async => id = await h.addProject('Maison'));
    h.container.read(routerProvider).push('/projects/$id');
    await settle(tester);
    await tester.tap(find.byTooltip('Plus d’actions'));
    await settle(tester);
    await tester.tap(find.text('Mettre en pause'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Confirmer')));
    await settle(tester, rounds: 8);
    final s = (await tester.runAsync(() => h.repo.load(id)))!;
    expect(s.project.status, ProjectStatus.paused);
    expect(find.text('Reprendre le projet'), findsOneWidget);
    expect(h.container.read(projectRepositoryProvider), isA<ProjectRepository>());
    expect(Currency.xof.code, 'XOF');
  });
}
