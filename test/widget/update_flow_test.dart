import 'package:epargne_plus/core/update/update_manifest.dart';
import 'package:epargne_plus/core/update/update_platform.dart';
import 'package:epargne_plus/design_system/design_system.dart';
import 'package:epargne_plus/features/home/presentation/home_screen.dart';
import 'package:epargne_plus/features/settings/presentation/profile_screen.dart';
import 'package:epargne_plus/features/update/presentation/update_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

const _pkg = 'com.fasosoft.epargneplus';

FakeUpdatePlatform _platform({bool canInstall = true}) => FakeUpdatePlatform(
  app: InstalledApp(
    supported: true,
    packageName: _pkg,
    versionCode: 3,
    versionName: '1.1.0',
    sdk: 34,
    abis: const ['arm64-v8a'],
    canInstall: canInstall,
    signers: const ['cle'],
  ),
  apkInfo: const ApkInfo(packageName: _pkg, versionCode: 4, signers: ['cle']),
);

FakeUpdateService _service({int versionCode = 4}) => FakeUpdateService(
  UpdateManifest.parse({
    'schema': 1,
    'app': _pkg,
    'versionName': versionCode == 4 ? '1.2.0' : '1.1.0',
    'versionCode': versionCode,
    'minSdk': 24,
    'publishedAt': '2027-03-14T09:30:00Z',
    'notes': '• Barre de navigation modernisée',
    'apks': [
      {
        'abi': 'arm64-v8a',
        'url': 'https://github.com/a/b/releases/download/v1.2.0/a.apk',
        'size': 1,
        'sha256': 'a' * 64,
      },
    ],
  }),
);

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.descendant(of: find.byType(CapsuleNavBar), matching: find.text('Profil')));
  await settle(tester);
}

void main() {
  testWidgets('variante Play (ou hors Android) : ni bannière ni entrée « Mises à jour », aucune requête', (
    tester,
  ) async {
    final svc = _service();
    await pumpApp(tester, size: const Size(412, 1400), updateService: svc);
    expect(find.text('Mise à jour disponible'), findsNothing);
    await _openProfile(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Mises à jour'), findsNothing);
    expect(svc.fetches, 0);
  });

  testWidgets('à l’ouverture : bannière, nouveautés, téléchargement vérifié, installation, retour à l’accueil', (
    tester,
  ) async {
    final platform = _platform();
    await pumpApp(tester, size: const Size(412, 1400), updatePlatform: platform, updateService: _service());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(tester);
    expect(find.text('Mise à jour disponible'), findsOneWidget);
    expect(find.textContaining('Version 1.2.0'), findsOneWidget);

    await tester.tap(find.text('Mise à jour disponible'));
    await settle(tester);
    expect(find.byType(UpdateScreen), findsOneWidget);
    expect(find.text('Version 1.2.0 disponible'), findsOneWidget);
    expect(find.textContaining('Publiée le 14/03/2027'), findsOneWidget);
    expect(find.text('• Barre de navigation modernisée'), findsOneWidget);
    expect(find.text('1.1.0 (3)'), findsOneWidget);

    await tester.tap(find.textContaining('Télécharger ('));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);
    expect(find.text('Fichier téléchargé et vérifié (empreinte et signature).'), findsOneWidget);

    await tester.tap(find.text('Installer la mise à jour'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(tester);
    expect(platform.installs, hasLength(1));

    await systemBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('installation non autorisée : explication et bouton vers le réglage Android', (tester) async {
    final platform = _platform(canInstall: false);
    await pumpApp(tester, size: const Size(412, 1400), updatePlatform: platform, updateService: _service());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(tester);
    await tester.tap(find.text('Mise à jour disponible'));
    await settle(tester);
    await tester.tap(find.textContaining('Télécharger ('));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await settle(tester);
    await tester.tap(find.text('Installer la mise à jour'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(tester);
    expect(find.textContaining('autorisez une fois Épargne+'), findsOneWidget);
    expect(platform.installs, isEmpty);
    await tester.tap(find.text('Ouvrir le réglage Android'));
    await settle(tester);
    expect(platform.settingsOpened, 1);
  });

  testWidgets('Profil : à jour, vérification manuelle, réglage « à chaque ouverture », bannière masquable', (
    tester,
  ) async {
    final svc = _service(versionCode: 3);
    await pumpApp(tester, size: const Size(412, 1400), updatePlatform: _platform(), updateService: svc);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(tester);
    expect(find.text('Mise à jour disponible'), findsNothing);
    await _openProfile(tester);
    expect(find.text('Vous avez la dernière version'), findsOneWidget);
    await tester.tap(find.text('Mises à jour'));
    await settle(tester);
    expect(find.text('Vous avez la dernière version.'), findsOneWidget);
    expect(find.textContaining('Dernière vérification le 15/03/2027 à 10:00'), findsOneWidget);
    await tester.tap(find.text('Rechercher une mise à jour'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settle(tester);
    expect(svc.fetches, 2);
    await tester.tap(find.text('Vérifier à chaque ouverture'));
    await settle(tester);
    expect(
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Vérifier à chaque ouverture')).value,
      isFalse,
    );
  });
}
