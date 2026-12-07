import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/prefs/app_prefs.dart';
import '../../core/update/update_manifest.dart';
import '../../core/update/update_platform.dart';
import '../../core/update/update_service.dart';

enum UpdatePhase { idle, unsupported, checking, upToDate, available, downloading, ready, error }

@immutable
class UpdateState {
  const UpdateState({
    this.phase = UpdatePhase.idle,
    this.installed,
    this.manifest,
    this.apk,
    this.received = 0,
    this.file,
    this.message,
    this.lastCheck,
    this.needsPermission = false,
    this.dismissedVersion,
  });

  final UpdatePhase phase;
  final InstalledApp? installed;
  final UpdateManifest? manifest;
  final UpdateApk? apk;
  final int received;
  final File? file;

  /// Message d'erreur ou d'information à afficher.
  final String? message;
  final DateTime? lastCheck;

  /// L'installation attend l'autorisation « Installer des applis inconnues ».
  final bool needsPermission;

  /// Version dont l'utilisateur a masqué la bannière d'accueil.
  final int? dismissedVersion;

  /// Une version plus récente est connue (disponible, en téléchargement ou prête).
  bool get hasUpdate =>
      manifest != null &&
      (phase == UpdatePhase.available || phase == UpdatePhase.downloading || phase == UpdatePhase.ready);

  bool get showBanner => hasUpdate && dismissedVersion != manifest!.versionCode;

  double? get progress => apk == null || apk!.size == 0 ? null : (received / apk!.size).clamp(0, 1).toDouble();

  UpdateState copyWith({
    UpdatePhase? phase,
    InstalledApp? installed,
    UpdateManifest? manifest,
    UpdateApk? apk,
    int? received,
    File? file,
    String? message,
    bool clearMessage = false,
    bool clearFile = false,
    DateTime? lastCheck,
    bool? needsPermission,
    int? dismissedVersion,
  }) => UpdateState(
    phase: phase ?? this.phase,
    installed: installed ?? this.installed,
    manifest: manifest ?? this.manifest,
    apk: apk ?? this.apk,
    received: received ?? this.received,
    file: clearFile ? null : (file ?? this.file),
    message: clearMessage ? null : (message ?? this.message),
    lastCheck: lastCheck ?? this.lastCheck,
    needsPermission: needsPermission ?? this.needsPermission,
    dismissedVersion: dismissedVersion ?? this.dismissedVersion,
  );
}

final updatePlatformProvider = Provider<UpdatePlatform>((ref) => const ChannelUpdatePlatform());
final updateServiceProvider = Provider<UpdateService>((ref) => UpdateService());
final updateControllerProvider = NotifierProvider<UpdateController, UpdateState>(UpdateController.new);

/// Mise à jour intégrée (variante APK direct) : vérification à chaque ouverture (au plus
/// toutes les 15 minutes), téléchargement sur confirmation, contrôles, puis installateur système.
class UpdateController extends Notifier<UpdateState> {
  static const autoInterval = Duration(minutes: 15);
  static const _kLastCheck = 'updateLastCheck';
  static const _kDismissed = 'updateDismissed';

  DateTime? _lastAuto;
  UpdateCancelToken? _cancel;
  InstalledApp? _app;

  @override
  UpdateState build() {
    final p = ref.read(sharedPrefsProvider);
    final last = p.getInt(_kLastCheck);
    return UpdateState(
      lastCheck: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last),
      dismissedVersion: p.getInt(_kDismissed),
    );
  }

  UpdatePlatform get _platform => ref.read(updatePlatformProvider);

  Future<InstalledApp> installed() async => _app ??= await _platform.info();

  /// Vérification automatique à l'ouverture (si activée), silencieuse en cas d'échec.
  Future<void> autoCheck() async {
    if (!ref.read(prefsProvider).autoUpdateCheck) return;
    final now = ref.read(clockProvider).now();
    if (_lastAuto != null && now.difference(_lastAuto!) < autoInterval) return;
    _lastAuto = now;
    await check(manual: false);
  }

  Future<void> check({bool manual = true}) async {
    final busy = {UpdatePhase.checking, UpdatePhase.downloading, UpdatePhase.ready};
    if (busy.contains(state.phase)) return;
    final app = await installed();
    if (!app.supported) {
      state = state.copyWith(phase: UpdatePhase.unsupported, installed: app);
      return;
    }
    final before = state;
    state = state.copyWith(phase: UpdatePhase.checking, installed: app, clearMessage: true);
    try {
      final m = await ref.read(updateServiceProvider).fetchManifest();
      final now = ref.read(clockProvider).now();
      await ref.read(sharedPrefsProvider).setInt(_kLastCheck, now.millisecondsSinceEpoch);
      if (m.app != app.packageName) throw const UpdateFormatError('Manifeste d’une autre application.');
      if (m.versionCode <= app.versionCode) {
        state = UpdateState(
          phase: UpdatePhase.upToDate,
          installed: app,
          lastCheck: now,
          dismissedVersion: state.dismissedVersion,
        );
        unawaited(_purge());
        return;
      }
      if (m.minSdk > app.sdk) {
        state = UpdateState(
          phase: UpdatePhase.upToDate,
          installed: app,
          lastCheck: now,
          dismissedVersion: state.dismissedVersion,
          message: 'La version ${m.versionName} nécessite une version d’Android plus récente.',
        );
        return;
      }
      final apk = m.pickFor(app.abis);
      if (apk == null) throw const UpdateFormatError('Aucun fichier compatible avec cet appareil.');
      state = UpdateState(
        phase: UpdatePhase.available,
        installed: app,
        manifest: m,
        apk: apk,
        lastCheck: now,
        dismissedVersion: state.dismissedVersion,
      );
    } on UpdateNotPublished {
      final now = ref.read(clockProvider).now();
      state = UpdateState(
        phase: UpdatePhase.upToDate,
        installed: app,
        lastCheck: now,
        dismissedVersion: state.dismissedVersion,
      );
    } on Exception catch (e) {
      state = manual
          ? state.copyWith(phase: UpdatePhase.error, message: describe(e))
          : before.copyWith(phase: before.phase == UpdatePhase.checking ? UpdatePhase.idle : before.phase);
    }
  }

  /// Télécharge l'APK annoncé (réutilise un fichier déjà complet et vérifié) puis le contrôle.
  Future<void> download() async {
    final m = state.manifest;
    final apk = state.apk;
    if (m == null || apk == null || state.phase == UpdatePhase.downloading) return;
    final app = await installed();
    final cancel = _cancel = UpdateCancelToken();
    state = state.copyWith(phase: UpdatePhase.downloading, received: 0, clearMessage: true, clearFile: true);
    File? file;
    try {
      final dir = await _platform.downloadDir();
      final target = File('${dir.path}/epargneplus-${m.versionCode}-${apk.abi}.apk');
      if (await _alreadyVerified(target, apk)) {
        file = target;
      } else {
        var lastPct = -1;
        file = await ref
            .read(updateServiceProvider)
            .download(
              apk,
              target,
              cancel: cancel,
              onProgress: (r, t) {
                final pct = t == 0 ? 0 : (r * 100) ~/ t;
                if (pct != lastPct) {
                  lastPct = pct;
                  state = state.copyWith(received: r);
                }
              },
            );
      }
      final info = await _platform.inspect(file.path);
      if (info == null) throw const UpdateIntegrityError('Fichier APK illisible.');
      if (info.packageName != app.packageName) {
        throw const UpdateIntegrityError('Le fichier ne correspond pas à Épargne+.');
      }
      if (info.versionCode != m.versionCode) {
        throw const UpdateIntegrityError('La version du fichier diffère de celle annoncée.');
      }
      if (info.signers.isNotEmpty && app.signers.isNotEmpty && !info.signers.any(app.signers.contains)) {
        throw const UpdateIntegrityError('Signature différente de l’application installée : installation refusée.');
      }
      state = state.copyWith(phase: UpdatePhase.ready, received: apk.size, file: file);
    } on UpdateCancelled {
      state = state.copyWith(phase: UpdatePhase.available, received: 0, clearFile: true);
    } on Exception catch (e) {
      if (file != null && await file.exists()) await file.delete();
      state = state.copyWith(phase: UpdatePhase.available, message: describe(e), received: 0, clearFile: true);
    } finally {
      _cancel = null;
    }
  }

  void cancelDownload() => _cancel?.cancel();

  /// Remet l'APK vérifié à l'installateur Android (l'utilisateur confirme à l'écran système).
  Future<void> install() async {
    final file = state.file;
    if (file == null || state.phase != UpdatePhase.ready) return;
    final app = _app = await _platform.info();
    if (!app.canInstall) {
      state = state.copyWith(needsPermission: true, clearMessage: true);
      return;
    }
    try {
      final ok = await _platform.install(file.path);
      state = state.copyWith(
        needsPermission: false,
        message: ok ? null : 'L’installateur n’a pas pu être ouvert.',
        clearMessage: ok,
      );
    } on PlatformException {
      state = state.copyWith(message: 'Le système a refusé d’ouvrir l’installateur.');
    }
  }

  Future<void> openInstallSettings() => _platform.openInstallSettings();

  /// Masque la bannière d'accueil pour cette version (la mise à jour reste dans Profil).
  Future<void> dismissBanner() async {
    final v = state.manifest?.versionCode;
    if (v == null) return;
    await ref.read(sharedPrefsProvider).setInt(_kDismissed, v);
    state = state.copyWith(dismissedVersion: v);
  }

  Future<bool> _alreadyVerified(File f, UpdateApk apk) async {
    if (!await f.exists() || await f.length() != apk.size) return false;
    final digest = await sha256.bind(f.openRead()).first;
    return digest.toString() == apk.sha256;
  }

  /// Supprime les APK téléchargés devenus inutiles (version installée ou dépassée).
  Future<void> _purge() async {
    try {
      final dir = await _platform.downloadDir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } on FileSystemException {
      // Nettoyage opportuniste : sans conséquence s'il échoue.
    }
  }

  static String describe(Object e) => switch (e) {
    UpdateNetworkError(:final message) => '$message Vérifiez votre connexion puis réessayez.',
    UpdateFormatError(:final message) => 'La mise à jour publiée est invalide : $message',
    UpdateIntegrityError(:final message) => '$message Le fichier a été supprimé.',
    PlatformException() => 'Le système a refusé l’opération.',
    FileSystemException() => 'Espace de stockage insuffisant ou inaccessible.',
    _ => 'La vérification a échoué. Réessayez plus tard.',
  };
}
