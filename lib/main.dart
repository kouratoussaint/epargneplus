import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'app/services.dart';
import 'core/notifications/reminder_service.dart';
import 'core/prefs/app_prefs.dart';
import 'core/security/lock_service.dart';
import 'database/app_database.dart';
import 'database/encrypted_database.dart';
import 'features/settings/presentation/database_recovery_screen.dart';

/// Démarrage : initialisation locale uniquement (aucun appel réseau, aucune télémétrie). La seule
/// connexion de l'application est la vérification des mises à jour (variante github), après le démarrage.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/licenses/PlusJakartaSans-OFL.txt');
    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans'], ofl);
    final mc = await rootBundle.loadString('assets/licenses/SQLite3MultipleCiphers-MIT.txt');
    yield LicenseEntryWithLineBreaks(['SQLite3 Multiple Ciphers'], mc);
  });
  final prefs = await SharedPreferences.getInstance();
  final support = await getApplicationSupportDirectory();
  // Base dans l'espace privé (exclue des sauvegardes Android par backup_rules / data_extraction_rules),
  // chiffrée avec une clé du Keystore (décision S7).
  final file = File(p.join(support.path, 'epargne.sqlite'));
  const secrets = SecureSecretStore();
  final opening = await prepareDatabase(file, secrets);
  if (!opening.usable) {
    runApp(
      DatabaseRecoveryApp(
        canErase: opening.state == DbKeyState.keyLost,
        onErase: () async {
          await discardUnreadableDatabase(file, secrets);
          await main();
        },
      ),
    );
    return;
  }
  final db = AppDatabase(openExecutor(file, opening));
  final reminders = ReminderService();
  String? launchPayload;
  try {
    launchPayload = await reminders.init();
  } on Object {
    // Notifications indisponibles : l'application reste pleinement utilisable.
  }
  final appPrefs = AppPrefs.read(prefs);
  await SecureScreen.set(appPrefs.secureScreen);

  final container = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(db),
      dbKeyStateProvider.overrideWithValue(opening.state),
      reminderServiceProvider.overrideWithValue(reminders),
    ],
  );
  runApp(UncontrolledProviderScope(container: container, child: const EpargneApp()));
  // Réconciliation des rappels au lancement (après le premier rendu).
  unawaited(Future<void>.delayed(const Duration(milliseconds: 600), () => container.read(afterCommitProvider)()));
  // Ouverture depuis un rappel : traitée par le splash après déverrouillage éventuel.
  container.read(launchLinkProvider).projectId = launchPayload;
}
