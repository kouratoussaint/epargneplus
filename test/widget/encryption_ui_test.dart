import 'package:epargne_plus/app/router.dart';
import 'package:epargne_plus/database/encrypted_database.dart';
import 'package:epargne_plus/features/settings/presentation/database_recovery_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('Sécurité : base chiffrée annoncée', (tester) async {
    final h = await pumpApp(tester, size: const Size(412, 1400));
    h.container.read(routerProvider).push('/profile/security');
    await settle(tester);
    expect(find.text('Base de données chiffrée'), findsOneWidget);
    expect(find.textContaining('Keystore Android'), findsOneWidget);
  });

  testWidgets('Sécurité : échec du chiffrement signalé sans alarmer', (tester) async {
    final h = await pumpApp(tester, size: const Size(412, 1400), dbKeyState: DbKeyState.migrationFailed);
    h.container.read(routerProvider).push('/profile/security');
    await settle(tester);
    expect(find.text('Base de données non chiffrée'), findsOneWidget);
    expect(find.textContaining('retenté au prochain démarrage'), findsOneWidget);
  });

  testWidgets('clé perdue : effacement seulement après saisie de EFFACER', (tester) async {
    await tester.runAsync(loadAppFonts);
    var erased = 0;
    await tester.pumpWidget(DatabaseRecoveryApp(onErase: () async => erased++));
    await tester.pumpAndSettle();
    expect(find.text('Vos données ne peuvent pas être ouvertes'), findsOneWidget);
    final button = find.widgetWithText(FilledButton, 'Effacer et repartir');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'effacer');
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNull, reason: 'saisie exacte exigée');
    await tester.enterText(find.byType(TextField), 'EFFACER');
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    expect(erased, 1);
    expect(find.text('Effacement…'), findsOneWidget);
  });
}
