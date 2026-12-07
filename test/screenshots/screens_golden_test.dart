@Tags(['golden'])
library;

import 'package:epargne_plus/app/router.dart';
import 'package:epargne_plus/app/services.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/features/projects/data/project_repository.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:epargne_plus/core/update/update_manifest.dart';
import 'package:epargne_plus/core/update/update_platform.dart';
import 'package:epargne_plus/core/update/update_service.dart';
import 'package:epargne_plus/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

/// Rendus de l'application réelle (polices embarquées) pour la recette visuelle.
/// Données FICTIVES contrôlées, propres aux tests (jamais présentes en production).
/// Régénérer : flutter test --update-goldens --tags golden
Future<void> seedDemo(Harness h) async {
  final repo = h.repo;
  h.clock.set(DateTime(2026, 9, 1, 9));
  final start = h.clock.today();
  Future<String> add(
    String name,
    ProjectCategory cat,
    int target,
    int initial,
    int months, {
    Frequency f = Frequency.monthly,
  }) async {
    final id = repo.newId();
    await repo.createProject(
      ProjectDraft(
        id: id,
        name: name,
        category: cat,
        currency: Currency.xof,
        target: target,
        initial: initial,
        initialDate: start,
      ),
      plan: simulateAmount(
        SimulationInput(
          mode: SimulationMode.amount,
          frequency: f,
          startDate: start,
          firstDue: Schedule.defaultFirstDue(start, f),
          target: target,
          initial: initial,
          targetDate: start.addMonthsAnchored(months),
        ),
      ),
      reminder: const ReminderDraft(enabled: true),
    );
    return id;
  }

  final maison = await add('Ma maison', ProjectCategory.house, 20000000, 3000000, 30);
  final moto = await add('Moto pour livraisons', ProjectCategory.vehicle, 1500000, 200000, 10);
  final etudes = await add('Études de Mariam', ProjectCategory.education, 2400000, 600000, 18);
  await add('Voyage à Bobo-Dioulasso', ProjectCategory.travel, 350000, 0, 6);
  var k = 0;
  for (final (date, id, amount) in [
    ('2026-10-01', maison, 600000),
    ('2026-10-03', moto, 130000),
    ('2026-10-05', etudes, 100000),
    ('2026-11-01', maison, 550000),
    ('2026-11-02', moto, 130000),
    ('2026-12-01', maison, 600000),
    ('2026-12-02', moto, 130000),
    ('2026-12-06', etudes, 100000),
    ('2027-01-02', maison, 400000),
    ('2027-01-03', moto, 130000),
    ('2027-02-01', maison, 650000),
    ('2027-02-02', moto, 130000),
    ('2027-03-01', moto, 130000),
  ]) {
    final dd = CivilDate.parse(date);
    h.clock.set(DateTime(dd.year, dd.month, dd.day, 12));
    await repo.addEntry(
      projectId: id,
      type: LedgerType.deposit,
      amount: amount,
      date: dd,
      idempotencyKey: 'seed${k++}',
    );
  }
  h.clock.set(DateTime(2027, 2, 10, 12));
  await repo.addEntry(
    projectId: etudes,
    type: LedgerType.withdrawal,
    amount: 50000,
    date: CivilDate(2027, 2, 10),
    idempotencyKey: 'seedw',
  );
  h.clock.set(DateTime(2027, 3, 15, 10));
  await h.container.read(inboxRepositoryProvider).sync(await repo.loadAll());
}

Future<Harness> boot(
  WidgetTester tester, {
  ThemeMode theme = ThemeMode.light,
  Size size = const Size(412, 915),
  bool seed = true,
  UpdatePlatform? updatePlatform,
  UpdateService? updateService,
}) async {
  await tester.runAsync(loadAppFonts);
  return pumpApp(
    tester,
    size: size,
    theme: theme,
    updatePlatform: updatePlatform,
    updateService: updateService,
    prefs: const {'onboardingDone': true, 'setupDone': true, 'firstName': 'Awa'},
    seed: seed ? seedDemo : null,
  );
}

Future<void> shot(WidgetTester tester, String name) async {
  await settle(tester, rounds: 8);
  // Laisse les images et SVG se décoder.
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump();
  }
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
}

Future<String> firstId(Harness h, String name) async =>
    (await h.repo.loadAll()).firstWhere((s) => s.project.name == name).id;

void main() {
  testWidgets('02–04 onboarding', (tester) async {
    final h = await boot(tester, seed: false);
    h.container.read(routerProvider).go('/onboarding?replay=1');
    await shot(tester, '02_onboarding_planifier');
    await tester.tap(find.text('Suivant'));
    await shot(tester, '03_onboarding_epargner');
    await tester.tap(find.text('Suivant'));
    await shot(tester, '04_onboarding_suivre');
  });

  testWidgets('05 accueil vide et rempli', (tester) async {
    await boot(tester, seed: false);
    await shot(tester, '01_accueil_vide');
  });

  testWidgets('05 accueil, projets, détail, versement, réajustement, échéancier', (tester) async {
    final h = await boot(tester);
    await shot(tester, '05_accueil');
    final r = h.container.read(routerProvider);
    r.go('/projects');
    await shot(tester, '06_projets');
    final id = (await tester.runAsync(() => firstId(h, 'Ma maison')))!;
    r.push('/projects/$id');
    await shot(tester, '11_detail_projet');
    r.push('/projects/$id/deposit');
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '600000');
    await shot(tester, '12_versement');
    r.pop();
    await settle(tester);
    r.push('/projects/$id/replan');
    await shot(tester, '13_reajustement');
    r.pop();
    await settle(tester);
    r.push('/projects/$id/schedule');
    await shot(tester, '11b_echeancier');
  });

  testWidgets('06 nouveau projet (2 étapes)', (tester) async {
    final h = await boot(tester, seed: false);
    h.container.read(routerProvider).push('/projects/new');
    await settle(tester);
    final f = find.byType(TextField);
    await tester.enterText(f.at(0), 'Ma maison');
    await tester.enterText(f.at(1), '20000000');
    await tester.enterText(f.at(2), '1000000');
    await shot(tester, '06b_nouveau_projet_etape1');
    await tester.tap(find.text('Continuer'));
    await settle(tester);
    await tester.tap(find.text('Fixer un montant'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '500000');
    await shot(tester, '06c_nouveau_projet_etape2');
  });

  testWidgets('07–12 simulateur', (tester) async {
    final h = await boot(tester, seed: false);
    final r = h.container.read(routerProvider);
    r.go('/simulate');
    await shot(tester, '07_simulateur');
    r.push('/simulate/duration');
    await settle(tester);
    final f = find.byType(TextField);
    await tester.enterText(f.at(0), '5000000');
    await tester.enterText(f.at(1), '0');
    await tester.enterText(f.at(2), '250000');
    await shot(tester, '09_simulation_duree');
    await tester.tap(find.text('Voir le résultat détaillé'));
    await shot(tester, '11_resultats');
    await tester.scrollUntilVisible(find.text('Créer ce projet'), 400, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Créer ce projet'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Achat de véhicule');
    await tester.tap(find.text('Véhicule'));
    await shot(tester, '12_validation');
    r.go('/simulate');
    await settle(tester);
    r.push('/simulate/capital');
    await settle(tester);
    final g = find.byType(TextField);
    await tester.enterText(g.at(0), '100000');
    await tester.enterText(g.at(1), '75000');
    await tester.enterText(g.at(2), '24');
    await shot(tester, '10_simulation_capital');
  });

  testWidgets('14–16 suivi, notifications, profil', (tester) async {
    final h = await boot(tester);
    final r = h.container.read(routerProvider);
    r.go('/tracking');
    await shot(tester, '14_suivi');
    r.push('/tracking/calendar');
    await shot(tester, '14b_calendrier');
    r.go('/profile');
    await shot(tester, '16_profil');
    r.push('/profile/security');
    await shot(tester, '16b_securite');
    r.push('/notifications');
    await shot(tester, '15_notifications');
  });

  testWidgets('mode sombre', (tester) async {
    final h = await boot(tester, theme: ThemeMode.dark);
    await shot(tester, '20_sombre_accueil');
    final id = (await tester.runAsync(() => firstId(h, 'Moto pour livraisons')))!;
    h.container.read(routerProvider).push('/projects/$id');
    await shot(tester, '21_sombre_detail');
    h.container.read(routerProvider).go('/simulate');
    await shot(tester, '22_sombre_simulateur');
  });

  testWidgets('petit écran 320 dp, texte agrandi', (tester) async {
    await tester.runAsync(loadAppFonts);
    await pumpApp(
      tester,
      size: const Size(320, 640),
      textScale: 1.3,
      prefs: const {'onboardingDone': true, 'setupDone': true, 'firstName': 'Awa'},
      seed: seedDemo,
    );
    await shot(tester, '30_petit_ecran_accueil');
  });

  testWidgets('17 mise à jour intégrée', (tester) async {
    const pkg = 'com.fasosoft.epargneplus';
    final h = await boot(
      tester,
      updatePlatform: FakeUpdatePlatform(
        app: const InstalledApp(
          supported: true,
          packageName: pkg,
          versionCode: 3,
          versionName: '1.1.0',
          sdk: 34,
          abis: ['arm64-v8a'],
          canInstall: true,
          signers: ['cle'],
        ),
        apkInfo: const ApkInfo(packageName: pkg, versionCode: 4, signers: ['cle']),
      ),
      updateService: FakeUpdateService(
        UpdateManifest.parse({
          'schema': 1,
          'app': pkg,
          'versionName': '1.2.0',
          'versionCode': 4,
          'minSdk': 24,
          'publishedAt': '2027-03-14T09:30:00Z',
          'notes': '• Nouvelle barre de navigation\n• Dates au format JJ/MM/AAAA avec heure',
          'apks': [
            {'abi': 'arm64-v8a', 'url': 'https://github.com/a/b/a.apk', 'size': 1, 'sha256': 'a' * 64},
          ],
        }),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await shot(tester, '17_maj_accueil');
    h.container.read(routerProvider).push('/updates');
    await shot(tester, '17b_maj_disponible');
    await tester.tap(find.textContaining('Télécharger ('));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await shot(tester, '17c_maj_prete');
  });

  testWidgets('18 budget du mois', (tester) async {
    final h = await boot(tester, size: const Size(412, 1100));
    await shot(tester, '18_budget_accueil');
    h.container.read(routerProvider).push('/budget/edit/2027-03');
    await settle(tester);
    await tester.enterText(
      find.byWidgetPredicate((w) => w is MoneyField && w.semanticLabel == 'Disponible pour épargner'),
      '120000',
    );
    await settle(tester);
    await tester.tap(find.text('Proposer'));
    await shot(tester, '18b_budget_saisie');
    await tester.tap(find.text('Enregistrer le budget'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Enregistrer')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await settle(tester);
    h.container.read(routerProvider).push('/budget');
    await shot(tester, '18c_budget');
  });

  testWidgets('19 rythmes de versements', (tester) async {
    final semantics = tester.ensureSemantics();
    final h = await boot(tester, size: const Size(412, 1900), seed: false);
    h.container.read(routerProvider).push('/projects/new');
    await settle(tester);
    final f = find.byType(TextField);
    await tester.enterText(f.at(0), 'Boutique');
    await tester.enterText(f.at(1), '600000');
    await settle(tester);
    await tester.tap(find.text('Continuer'));
    await settle(tester);
    await tester.tap(find.byWidgetPredicate((w) => w is DateField && w.semanticLabel == 'Date objectif'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await settle(tester);
    await tester.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)), '15/03/2028');
    await tester.tap(find.text('Valider'));
    await settle(tester);
    await tester.tap(find.text('Saisonnier'));
    await settle(tester);
    for (final m in ['octobre', 'novembre', 'décembre']) {
      await tester.tap(find.bySemanticsLabel('Mois forts : $m'));
      await settle(tester);
    }
    await tester.tap(find.bySemanticsLabel('Mois creux : juillet'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Mois creux : août'));
    await settle(tester);
    await shot(tester, '19_rythme_saisonnier');
    await tester.tap(find.text('Progressif'));
    await shot(tester, '19b_rythme_progressif');
    semantics.dispose();
  });

  testWidgets('23 rapports étendus', (tester) async {
    final h = await boot(tester, size: const Size(412, 1500));
    final r = h.container.read(routerProvider);
    r.go('/tracking');
    await settle(tester);
    r.push('/reports');
    await shot(tester, '23_rapport_mois');
    await tester.tap(find.text('Trimestre'));
    await settle(tester);
    await tester.tap(find.byTooltip('Période précédente'));
    await shot(tester, '23b_rapport_trimestre');
  });
}
