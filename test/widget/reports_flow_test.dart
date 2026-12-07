import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/features/reports/presentation/reports_screen.dart';
import 'package:epargne_plus/features/tracking/presentation/tracking_screen.dart';
import 'package:epargne_plus/app/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('rapports : accès depuis Suivi, mois, trimestre, navigation, retour', (tester) async {
    final h = await pumpApp(
      tester,
      size: const Size(412, 1800),
      now: DateTime(2027, 3, 15, 10),
      seed: (h) async {
        final id = await h.addProject('Maison', target: 120000, start: CivilDate(2027, 1, 1));
        h.clock.set(DateTime(2027, 2, 5, 12));
        await h.repo.addEntry(
          projectId: id,
          type: LedgerType.deposit,
          amount: 10000,
          date: CivilDate(2027, 2, 5),
          idempotencyKey: 'a',
        );
        h.clock.set(DateTime(2027, 3, 3, 12));
        await h.repo.addEntry(
          projectId: id,
          type: LedgerType.deposit,
          amount: 6000,
          date: CivilDate(2027, 3, 3),
          idempotencyKey: 'b',
        );
        h.clock.set(DateTime(2027, 3, 15, 10));
      },
    );
    h.container.read(routerProvider).go('/tracking');
    await settle(tester);
    expect(find.byType(TrackingScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Rapports détaillés'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Rapports détaillés'));
    await settle(tester);
    expect(find.byType(ReportsScreen), findsOneWidget);
    expect(find.text('Mars 2027'), findsOneWidget);
    expect(find.text('Prévu et réalisé'), findsOneWidget);
    expect(find.text(MoneyFormat.format(6000, Currency.xof, signed: true)), findsOneWidget);
    expect(find.text('Mois par mois'), findsNothing, reason: 'pas de détail mensuel pour un seul mois');

    await tester.tap(find.byTooltip('Période précédente'));
    await settle(tester);
    expect(find.text('Février 2027'), findsOneWidget);

    await tester.tap(find.text('Trimestre'));
    await settle(tester);
    expect(find.text('1er trimestre 2027'), findsOneWidget);
    expect(find.text('Mois par mois'), findsOneWidget);
    expect(find.text(MoneyFormat.format(16000, Currency.xof, signed: true)), findsOneWidget);

    await tester.tap(find.text('Année'));
    await settle(tester);
    expect(find.text('Année 2027'), findsOneWidget);
    await tester.tap(find.byTooltip('Période précédente'));
    await settle(tester);
    expect(find.text('Année 2026'), findsOneWidget);
    expect(find.textContaining('Aucune épargne déclarée ni prévue'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.picture_as_pdf_outlined)).onPressed,
      isNull,
      reason: 'rien à exporter',
    );

    await systemBack(tester);
    expect(find.byType(TrackingScreen), findsOneWidget);
  });
}
