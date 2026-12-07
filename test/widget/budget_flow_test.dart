import 'package:epargne_plus/app/router.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/design_system/design_system.dart';
import 'package:epargne_plus/features/budget/budget_data.dart';
import 'package:epargne_plus/features/budget/presentation/budget_edit_screen.dart';
import 'package:epargne_plus/features/budget/presentation/budget_screen.dart';
import 'package:epargne_plus/features/home/presentation/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

Finder _field(String label) => find.byWidgetPredicate((w) => w is MoneyField && w.semanticLabel == label);

void main() {
  testWidgets('budget : définition, répartition proposée, confirmation, versement prérempli, suivi du mois', (
    tester,
  ) async {
    late String maison, moto;
    final h = await pumpApp(
      tester,
      size: const Size(412, 1600),
      seed: (h) async {
        maison = await h.addProject('Maison', target: 600000);
        moto = await h.addProject('Moto', target: 300000);
      },
    );
    expect(find.text('Budget de mars 2027'), findsOneWidget);
    expect(find.textContaining('Définissez ce que vous pouvez épargner'), findsOneWidget);
    await tester.tap(find.text('Budget de mars 2027'));
    await settle(tester);
    expect(find.byType(BudgetScreen), findsOneWidget);
    expect(find.text('Pas encore de budget ce mois-ci'), findsOneWidget);

    await tester.tap(find.text('Définir mon budget'));
    await settle(tester);
    expect(find.byType(BudgetEditScreen), findsOneWidget);
    await tester.enterText(_field('Disponible pour épargner'), '100000');
    await settle(tester);
    await tester.tap(find.text('Proposer'));
    await settle(tester);
    final split = {
      for (final n in ['Maison', 'Moto'])
        n: MoneyFormat.parse(tester.widget<MoneyField>(_field('Part pour $n')).controller.text, Currency.xof) ?? 0,
    };
    expect(split.values.fold<int>(0, (a, b) => a + b), 100000, reason: 'tout le disponible est proposé');
    expect(find.textContaining('Réparti 100'), findsOneWidget);

    await tester.tap(find.text('Enregistrer le budget'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('Aucun argent n’est déplacé'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Enregistrer')));
    await settle(tester, rounds: 10);
    expect(find.byType(BudgetScreen), findsOneWidget);
    final saved = (await tester.runAsync(() => h.container.read(budgetRepositoryProvider).load('2027-03')))!;
    expect(saved.allocations, {maison: split['Maison'], moto: split['Moto']});

    // « Verser » ouvre le versement prérempli avec la part restante du mois.
    final motoShare = split['Moto']!;
    await tester.tap(
      find.descendant(
        of: find.ancestor(of: find.text('Moto'), matching: find.byType(SectionCard)),
        matching: find.text('Verser ${MoneyFormat.format(motoShare, Currency.xof)}'),
      ),
    );
    await settle(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      MoneyField.textFor(motoShare, Currency.xof),
    );
    await tester.tap(find.text('Enregistrer le versement'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Enregistrer')));
    await settle(tester, rounds: 10);
    expect(find.byType(BudgetScreen), findsOneWidget, reason: 'retour à l’écran d’origine');
    expect(find.text('Part du mois versée ✓'), findsOneWidget);

    await systemBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('Versé ${MoneyFormat.format(motoShare, Currency.xof)}'), findsOneWidget);
  });

  testWidgets('budget : dépassement signalé et refusé ; calcul revenus − dépenses', (tester) async {
    final h = await pumpApp(
      tester,
      size: const Size(412, 1600),
      seed: (h) async {
        await h.addProject('Maison', target: 600000);
      },
    );
    h.container.read(routerProvider).push('/budget/edit/2027-03');
    await settle(tester);
    await tester.tap(find.text('Revenus − dépenses'));
    await settle(tester);
    await tester.enterText(_field('Revenus du mois'), '150000');
    await tester.enterText(_field('Dépenses essentielles'), '110000');
    await settle(tester);
    expect(find.text('Disponible pour épargner : ${MoneyFormat.format(40000, Currency.xof)}'), findsOneWidget);
    await tester.enterText(_field('Part pour Maison'), '50000');
    await settle(tester);
    expect(find.textContaining('de plus que le disponible'), findsOneWidget);
    await tester.tap(find.text('Enregistrer le budget'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('La répartition dépasse le budget disponible.'), findsOneWidget);
    final saved = await tester.runAsync(() => h.container.read(budgetRepositoryProvider).load('2027-03'));
    expect(saved, isNull);
  });
}
