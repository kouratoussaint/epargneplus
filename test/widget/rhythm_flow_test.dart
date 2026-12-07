import 'package:epargne_plus/app/router.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/design_system/design_system.dart';
import 'package:epargne_plus/features/projects/presentation/project_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

/// Saisie d'une date dans le sélecteur système (mode clavier).
Future<void> pickDate(WidgetTester tester, String semanticLabel, String ddmmyyyy) async {
  await tester.tap(find.byWidgetPredicate((w) => w is DateField && w.semanticLabel == semanticLabel));
  await settle(tester);
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await settle(tester);
  await tester.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)), ddmmyyyy);
  await tester.tap(find.text('Valider'));
  await settle(tester);
}

void main() {
  testWidgets('nouveau projet au rythme saisonnier : aperçu en fourchette, calendrier sans versement en pause', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final h = await pumpApp(tester, size: const Size(412, 2400));
    await tester.tap(find.text('Créer un projet').last);
    await settle(tester);
    final f = find.byType(TextField);
    await tester.enterText(f.at(0), 'Boutique');
    await tester.enterText(f.at(1), '600000');
    await settle(tester);
    await tester.tap(find.text('Continuer'));
    await settle(tester);
    await pickDate(tester, 'Date objectif', '15/03/2028');
    await tester.tap(find.text('Saisonnier'));
    await settle(tester);
    expect(find.text('Choisissez au moins un mois fort ou un mois creux.'), findsOneWidget);
    for (final m in ['octobre', 'novembre', 'décembre']) {
      await tester.tap(find.bySemanticsLabel('Mois forts : $m'));
      await settle(tester);
    }
    await tester.tap(find.bySemanticsLabel('Mois creux : juillet'));
    await settle(tester);
    await tester.tap(find.text('Pause'));
    await settle(tester);
    expect(find.textContaining('par versement (×2 en oct., nov., déc. ; pause en juil.)'), findsOneWidget);
    await tester.tap(find.text('Enregistrer le projet'));
    await settle(tester, rounds: 10);
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(find.textContaining('Rythme saisonnier : ×2 en oct., nov., déc. ; pause en juil.'), findsOneWidget);

    final s = (await tester.runAsync(() => h.repo.loadAll()))!.single;
    final plan = s.plan!;
    expect(plan.rhythm.kind, RhythmKind.seasonal);
    expect(plan.installments.where((i) => i.dueDate.month == 7), isEmpty);
    final oct = plan.installments.firstWhere((i) => i.dueDate.month == 10).planned;
    final may = plan.installments.firstWhere((i) => i.dueDate.month == 5).planned;
    expect((oct - may * 2).abs(), lessThanOrEqualTo(200), reason: '×2 au pas de 100 FCFA près');
    expect(plan.installments.fold<int>(0, (a, i) => a + i.planned), 600000);
    semantics.dispose();
  });

  testWidgets('simulateur « selon mes revenus » : part des revenus, date calculée, rythme affiché', (tester) async {
    final h = await pumpApp(tester, size: const Size(412, 2400));
    h.container.read(routerProvider).push('/simulate/duration');
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '300000');
    await settle(tester);
    await tester.tap(find.text('Selon mes revenus'));
    await settle(tester);
    expect(find.text('Montant à épargner par période'), findsNothing);
    expect(find.text('Indiquez vos revenus (au moins un mois supérieur à zéro).'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is MoneyField && w.semanticLabel == 'Revenu habituel par mois'),
        matching: find.byType(TextField),
      ),
      '100000',
    );
    await settle(tester);
    // 20 % de 100 000 = 20 000 par mois : 300 000 atteints en 15 versements.
    expect(find.textContaining('soit 15 mois'), findsOneWidget);
    await tester.tap(find.text('30 %'));
    await settle(tester);
    expect(find.textContaining('soit 10 mois'), findsOneWidget);
  });
}
