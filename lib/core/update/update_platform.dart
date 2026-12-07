import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Application installée, vue par le système.
class InstalledApp {
  const InstalledApp({
    required this.supported,
    this.packageName = '',
    this.versionCode = 0,
    this.versionName = '',
    this.sdk = 0,
    this.abis = const [],
    this.canInstall = false,
    this.signers = const [],
  });

  /// Faux pour la variante Google Play (ou hors Android) : aucune mise à jour intégrée.
  final bool supported;
  final String packageName;
  final int versionCode;
  final String versionName;
  final int sdk;
  final List<String> abis;

  /// L'utilisateur a autorisé Épargne+ à installer des applications (Android 8+).
  final bool canInstall;

  /// Empreintes SHA-256 des certificats signataires.
  final List<String> signers;

  static const unsupported = InstalledApp(supported: false);
}

/// APK téléchargé, analysé par le système avant installation.
class ApkInfo {
  const ApkInfo({required this.packageName, required this.versionCode, required this.signers});
  final String packageName;
  final int versionCode;
  final List<String> signers;
}

/// Accès système nécessaire à la mise à jour (remplaçable en test).
abstract class UpdatePlatform {
  Future<InstalledApp> info();
  Future<ApkInfo?> inspect(String path);
  Future<void> openInstallSettings();
  Future<bool> install(String path);

  /// Dossier privé des téléchargements (cache de l'application, exposé seul à l'installateur).
  Future<Directory> downloadDir();
}

class ChannelUpdatePlatform implements UpdatePlatform {
  const ChannelUpdatePlatform();
  static const _channel = MethodChannel('com.fasosoft.epargneplus/update');

  @override
  Future<InstalledApp> info() async {
    if (!Platform.isAndroid) return InstalledApp.unsupported;
    try {
      final m = await _channel.invokeMapMethod<String, Object?>('info');
      if (m == null || m['supported'] != true) return InstalledApp.unsupported;
      return InstalledApp(
        supported: true,
        packageName: m['packageName'] as String? ?? '',
        versionCode: (m['versionCode'] as num?)?.toInt() ?? 0,
        versionName: m['versionName'] as String? ?? '',
        sdk: (m['sdk'] as num?)?.toInt() ?? 0,
        abis: [...?(m['abis'] as List?)?.cast<String>()],
        canInstall: m['canInstall'] == true,
        signers: [...?(m['signers'] as List?)?.cast<String>()],
      );
    } on MissingPluginException {
      return InstalledApp.unsupported;
    } on PlatformException {
      return InstalledApp.unsupported;
    }
  }

  @override
  Future<ApkInfo?> inspect(String path) async {
    final m = await _channel.invokeMapMethod<String, Object?>('inspectApk', {'path': path});
    if (m == null) return null;
    return ApkInfo(
      packageName: m['packageName'] as String? ?? '',
      versionCode: (m['versionCode'] as num?)?.toInt() ?? 0,
      signers: [...?(m['signers'] as List?)?.cast<String>()],
    );
  }

  @override
  Future<void> openInstallSettings() => _channel.invokeMethod<void>('openInstallSettings');

  @override
  Future<bool> install(String path) async => await _channel.invokeMethod<bool>('install', {'path': path}) ?? false;

  @override
  Future<Directory> downloadDir() async => Directory('${(await getTemporaryDirectory()).path}/updates');
}
