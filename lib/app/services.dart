import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backup/backup_codec.dart';
import '../core/backup/backup_service.dart';
import '../core/engine/engine.dart';
import '../core/notifications/reminder_service.dart';
import '../core/prefs/app_prefs.dart';
import '../core/security/lock_service.dart';
import '../database/encrypted_database.dart';
import '../features/notifications/data/inbox_repository.dart';
import '../features/projects/domain/project.dart';
import 'providers.dart';

final secretStoreProvider = Provider<SecretStore>((ref) => const SecureSecretStore());

/// État du chiffrement de la base locale, établi au démarrage (voir `database/encrypted_database.dart`).
final dbKeyStateProvider = Provider<DbKeyState>((ref) => DbKeyState.encrypted);
final biometricProvider = Provider<BiometricAuth>((ref) => SystemBiometricAuth());
final lockServiceProvider = Provider<LockService>(
  (ref) => LockService(store: ref.watch(secretStoreProvider), clock: ref.watch(clockProvider)),
);
final inactivityProvider = Provider<InactivityTracker>((ref) => InactivityTracker(ref.watch(clockProvider)));

/// État de verrouillage : verrouillé au démarrage si le verrou est actif.
class LockController extends Notifier<bool> {
  @override
  bool build() => ref.read(prefsProvider).lockEnabled;
  void lock() {
    if (ref.read(prefsProvider).lockEnabled) state = true;
  }

  void unlock() => state = false;
}

final lockedProvider = NotifierProvider<LockController, bool>(LockController.new);

/// Masquage dans l'aperçu des tâches (FLAG_SECURE) via le canal natif.
class SecureScreen {
  static const _ch = MethodChannel('com.fasosoft.epargneplus/secure');
  static Future<void> set(bool enabled) async {
    try {
      await _ch.invokeMethod('setSecure', enabled);
    } on Object {
      // Plateforme non Android (tests) : ignoré.
    }
  }
}

final reminderServiceProvider = Provider<ReminderService>((ref) => ReminderService());
final inboxRepositoryProvider = Provider<InboxRepository>(
  (ref) => InboxRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);
final draftStoreProvider = Provider<DraftStore>((ref) => DraftStore(ref.watch(databaseProvider)));
final inboxProvider = StreamProvider<List<InboxItem>>((ref) => ref.watch(inboxRepositoryProvider).watch());
final unreadCountProvider = Provider<int>((ref) => ref.watch(inboxProvider).value?.where((i) => !i.read).length ?? 0);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider), ref.watch(clockProvider)),
);
final backupCodecProvider = Provider<BackupCodec>((ref) => const BackupCodec());

/// Session de simulation : état local typé (jamais dans l'URL), aucune écriture en base.
class SimulationSession {
  const SimulationSession({required this.input, this.result, this.projectName, this.category});
  final SimulationInput input;
  final SimulationResult? result;
  final String? projectName;
  final ProjectCategory? category;

  SimulationSession copyWith({
    SimulationInput? input,
    SimulationResult? result,
    bool clearResult = false,
    String? projectName,
    ProjectCategory? category,
  }) => SimulationSession(
    input: input ?? this.input,
    result: clearResult ? null : (result ?? this.result),
    projectName: projectName ?? this.projectName,
    category: category ?? this.category,
  );
}

class SimulationController extends Notifier<SimulationSession?> {
  @override
  SimulationSession? build() => null;
  void set(SimulationSession s) => state = s;
  void clear() => state = null;
}

final simulationProvider = NotifierProvider<SimulationController, SimulationSession?>(SimulationController.new);

/// Après chaque commit : réconcilier rappels et boîte de réception (jamais avant).
Future<void> afterCommit(Ref ref) async {
  final projects = await ref.read(projectRepositoryProvider).loadAll();
  await ref.read(inboxRepositoryProvider).sync(projects);
  await ref.read(reminderServiceProvider).reconcile(projects, showAmounts: ref.read(prefsProvider).notificationAmounts);
}

final afterCommitProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => afterCommit(ref),
);

/// Projet à ouvrir après le démarrage (notification touchée app fermée).
class LaunchLink {
  String? projectId;
}

final launchLinkProvider = Provider<LaunchLink>((ref) => LaunchLink());
