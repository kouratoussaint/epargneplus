import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:epargne_plus/app/app.dart';
import 'package:epargne_plus/app/providers.dart';
import 'package:epargne_plus/app/services.dart';
import 'package:epargne_plus/app/shell.dart';
import 'package:epargne_plus/core/clock.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/core/feedback/feedback_service.dart';
import 'package:epargne_plus/core/prefs/app_prefs.dart';
import 'package:epargne_plus/core/security/lock_service.dart';
import 'package:epargne_plus/database/app_database.dart';
import 'package:epargne_plus/features/projects/data/project_repository.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:epargne_plus/core/update/update_platform.dart';
import 'package:epargne_plus/core/update/update_service.dart';
import 'package:epargne_plus/features/update/update_controller.dart';
import 'package:crypto/crypto.dart';
import 'package:epargne_plus/core/update/update_manifest.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:epargne_plus/database/encrypted_database.dart';

class FakeSoundPlayer implements SoundPlayer {
  final List<String> played = [];
  @override
  Future<void> play(String asset, double volume) async => played.add(asset);
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

class FakeHaptics implements Haptics {
  int count = 0;
  @override
  Future<void> confirm() async => count++;
  @override
  Future<void> light() async => count++;
  @override
  Future<void> selection() async => count++;
}

class Harness {
  Harness({required this.db, required this.clock, required this.container, required this.exits, required this.sound});
  final AppDatabase db;
  final FixedClock clock;
  final ProviderContainer container;
  final List<int> exits;
  final FakeSoundPlayer sound;

  ProjectRepository get repo => container.read(projectRepositoryProvider);

  Future<String> addProject(
    String name, {
    int target = 600000,
    int initial = 0,
    ProjectCategory cat = ProjectCategory.house,
    CivilDate? start,
  }) async {
    final id = repo.newId();
    final today = start ?? clock.today();
    await repo.createProject(
      ProjectDraft(
        id: id,
        name: name,
        category: cat,
        currency: Currency.xof,
        target: target,
        initial: initial,
        initialDate: today,
      ),
      plan: simulateAmount(
        SimulationInput(
          mode: SimulationMode.amount,
          frequency: Frequency.monthly,
          startDate: today,
          firstDue: Schedule.defaultFirstDue(today, Frequency.monthly),
          target: target,
          initial: initial,
          targetDate: today.addMonthsAnchored(12),
        ),
      ),
    );
    return id;
  }
}

Future<void> loadAppFonts() async {
  final loader = FontLoader('PlusJakartaSans');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
  }
  await loader.load();
  final icons = FontLoader('MaterialIcons');
  icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  try {
    await icons.load();
  } on Object {
    // Police d'icônes non disponible : sans incidence sur les tests fonctionnels.
  }
}

Future<Harness> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {'onboardingDone': true, 'setupDone': true},
  DateTime? now,
  Future<void> Function(Harness h)? seed,
  Size size = const Size(412, 915),
  double textScale = 1.0,
  bool disableAnimations = false,
  ThemeMode? theme,
  bool settleAtEnd = true,
  UpdatePlatform? updatePlatform,
  UpdateService? updateService,
  DbKeyState dbKeyState = DbKeyState.encrypted,
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  SharedPreferences.setMockInitialValues({...prefs, if (theme != null) 'themeMode': theme.name});
  final sp = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  final clock = FixedClock(now ?? DateTime(2027, 3, 15, 10));
  final exits = <int>[];
  final sound = FakeSoundPlayer();
  final container = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(sp),
      databaseProvider.overrideWithValue(db),
      dbKeyStateProvider.overrideWithValue(dbKeyState),
      clockProvider.overrideWithValue(clock),
      secretStoreProvider.overrideWithValue(MemorySecretStore()),
      systemExitProvider.overrideWithValue(() async => exits.add(1)),
      updatePlatformProvider.overrideWithValue(updatePlatform ?? FakeUpdatePlatform()),
      if (updateService != null) updateServiceProvider.overrideWithValue(updateService),
      feedbackProvider.overrideWith((ref) {
        final f = FeedbackService(clock: clock, player: sound, haptics: FakeHaptics());
        f.updatePrefs(ref.read(prefsProvider));
        ref.listen<AppPrefs>(prefsProvider, (_, n) => f.updatePrefs(n));
        return f;
      }),
    ],
  );
  final h = Harness(db: db, clock: clock, container: container, exits: exits, sound: sound);
  if (seed != null) await tester.runAsync(() => seed(h));
  tester.view.physicalSize = size * 2.625;
  tester.view.devicePixelRatio = 2.625;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (disableAnimations) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  }
  addTearDown(() async {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
    container.dispose();
    await db.close();
  });
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const EpargneApp()));
  if (settleAtEnd) await settle(tester);
  return h;
}

/// Laisse les flux Drift (asynchrones réels) s'exécuter puis stabilise l'interface.
Future<void> settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle(
    const Duration(milliseconds: 50),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 5),
  );
}

Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester, rounds: 3);
}

/// Geste « retour » tel qu'Android 13+ l'envoie (retour prédictif) : début, progression, validation.
Future<void> gestureBack(WidgetTester tester) async {
  Future<void> send(String method, [Map<String, Object?>? args]) =>
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.backGesture.name,
        SystemChannels.backGesture.codec.encodeMethodCall(MethodCall(method, args)),
        (_) {},
      );
  await send('startBackGesture', {
    'touchOffset': [4.0, 500.0],
    'progress': 0.0,
    'swipeEdge': 0,
  });
  await tester.pump(const Duration(milliseconds: 16));
  await send('updateBackGestureProgress', {
    'touchOffset': [180.0, 500.0],
    'progress': 0.6,
    'swipeEdge': 0,
  });
  await tester.pump(const Duration(milliseconds: 16));
  await send('commitBackGesture');
  await settle(tester, rounds: 3);
}

/// Plate-forme de mise à jour factice : non prise en charge par défaut (aucun réseau en test).
class FakeUpdatePlatform implements UpdatePlatform {
  FakeUpdatePlatform({this.app = InstalledApp.unsupported, this.apkInfo, Directory? dir})
    : _dir = dir ?? Directory.systemTemp.createTempSync('epargne_maj');
  InstalledApp app;
  ApkInfo? apkInfo;
  final Directory _dir;
  final installs = <String>[];
  int settingsOpened = 0;

  @override
  Future<InstalledApp> info() async => app;
  @override
  Future<ApkInfo?> inspect(String path) async => apkInfo;
  @override
  Future<void> openInstallSettings() async => settingsOpened++;
  @override
  Future<bool> install(String path) async {
    installs.add(path);
    return true;
  }

  @override
  Future<Directory> downloadDir() async => Directory('${_dir.path}/updates');
}

/// Service factice : manifeste fixe, téléchargement écrit des octets dont l'empreinte est publiée.
class FakeUpdateService extends UpdateService {
  FakeUpdateService(UpdateManifest m) : manifest = _withRealHash(m);

  static final payload = utf8.encode('APK factice');

  static UpdateManifest _withRealHash(UpdateManifest m) => UpdateManifest(
    app: m.app,
    versionName: m.versionName,
    versionCode: m.versionCode,
    minSdk: m.minSdk,
    publishedAt: m.publishedAt,
    notes: m.notes,
    apks: [
      for (final a in m.apks)
        UpdateApk(abi: a.abi, url: a.url, size: payload.length, sha256: sha256.convert(payload).toString()),
    ],
  );

  UpdateManifest manifest;
  Exception? error;
  int fetches = 0;
  int downloads = 0;

  @override
  Future<UpdateManifest> fetchManifest() async {
    fetches++;
    if (error != null) throw error!;
    return _withRealHash(manifest);
  }

  @override
  Future<File> download(
    UpdateApk apk,
    File target, {
    void Function(int received, int total)? onProgress,
    UpdateCancelToken? cancel,
  }) async {
    downloads++;
    await target.parent.create(recursive: true);
    await target.writeAsBytes(payload);
    onProgress?.call(payload.length, payload.length);
    return target;
  }
}
