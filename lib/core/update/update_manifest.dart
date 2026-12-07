/// Manifeste de mise à jour publié avec chaque Release GitHub (`update.json`).
///
/// ```json
/// {"schema": 1, "app": "com.fasosoft.epargneplus", "versionName": "1.1.0", "versionCode": 3,
///  "minSdk": 24, "publishedAt": "2026-12-07T03:00:00Z", "notes": "…",
///  "apks": [{"abi": "arm64-v8a", "url": "https://github.com/…/EpargnePlus-1.1.0-arm64-v8a.apk",
///            "size": 27812701, "sha256": "…"}, …, {"abi": "universal", …}]}
/// ```
library;

class UpdateFormatError implements Exception {
  const UpdateFormatError(this.message);
  final String message;
  @override
  String toString() => 'UpdateFormatError: $message';
}

class UpdateApk {
  const UpdateApk({required this.abi, required this.url, required this.size, required this.sha256});
  final String abi;
  final Uri url;
  final int size;

  /// Empreinte SHA-256 attendue (64 caractères hexadécimaux minuscules).
  final String sha256;
}

class UpdateManifest {
  const UpdateManifest({
    required this.app,
    required this.versionName,
    required this.versionCode,
    required this.minSdk,
    required this.apks,
    this.publishedAt,
    this.notes = '',
  });

  static const schema = 1;

  /// Taille maximale acceptée pour un APK (protection contre un fichier aberrant).
  static const maxApkBytes = 300 * 1024 * 1024;

  final String app;
  final String versionName;
  final int versionCode;
  final int minSdk;
  final DateTime? publishedAt;
  final String notes;
  final List<UpdateApk> apks;

  static final _hex64 = RegExp(r'^[0-9a-f]{64}$');
  static final _version = RegExp(r'^\d{1,3}\.\d{1,3}\.\d{1,3}$');

  /// Analyse et valide strictement ; toute anomalie lève [UpdateFormatError].
  static UpdateManifest parse(Object? json) {
    if (json is! Map<String, dynamic>) throw const UpdateFormatError('Manifeste illisible.');
    T field<T>(String k) {
      final v = json[k];
      if (v is! T) throw UpdateFormatError('Champ « $k » invalide.');
      return v;
    }

    if (field<int>('schema') != schema) throw const UpdateFormatError('Version de manifeste non prise en charge.');
    final versionName = field<String>('versionName');
    if (!_version.hasMatch(versionName)) throw const UpdateFormatError('Numéro de version invalide.');
    final versionCode = field<int>('versionCode');
    if (versionCode < 1) throw const UpdateFormatError('Code de version invalide.');
    final list = field<List<dynamic>>('apks');
    final apks = <UpdateApk>[];
    for (final a in list) {
      if (a is! Map<String, dynamic>) throw const UpdateFormatError('Entrée APK invalide.');
      final abi = a['abi'];
      final url = a['url'];
      final size = a['size'];
      final sha = a['sha256'];
      if (abi is! String || url is! String || size is! int || sha is! String) {
        throw const UpdateFormatError('Entrée APK incomplète.');
      }
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasAbsolutePath) throw const UpdateFormatError('Adresse d’APK invalide.');
      if (size <= 0 || size > maxApkBytes) throw const UpdateFormatError('Taille d’APK invalide.');
      if (!_hex64.hasMatch(sha)) throw const UpdateFormatError('Empreinte SHA-256 invalide.');
      apks.add(UpdateApk(abi: abi, url: uri, size: size, sha256: sha));
    }
    if (apks.isEmpty) throw const UpdateFormatError('Aucun APK dans le manifeste.');
    final published = json['publishedAt'];
    final notes = json['notes'];
    final minSdk = json['minSdk'];
    return UpdateManifest(
      app: field<String>('app'),
      versionName: versionName,
      versionCode: versionCode,
      minSdk: minSdk is int ? minSdk : 24,
      publishedAt: published is String ? DateTime.tryParse(published) : null,
      notes: notes is String ? notes.trim() : '',
      apks: apks,
    );
  }

  /// APK le plus adapté : première ABI de l'appareil disponible, sinon l'APK universel.
  UpdateApk? pickFor(List<String> deviceAbis) {
    for (final abi in deviceAbis) {
      for (final a in apks) {
        if (a.abi == abi) return a;
      }
    }
    for (final a in apks) {
      if (a.abi == 'universal') return a;
    }
    return null;
  }
}
