import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'update_manifest.dart';

/// Source des mises à jour : les Releases du dépôt public GitHub.
abstract final class UpdateSource {
  static const repository = 'kouratoussaint/epargneplus';
  static final manifestUri = Uri.parse('https://github.com/$repository/releases/latest/download/update.json');
  static final releasesPage = Uri.parse('https://github.com/$repository/releases/latest');

  /// Hôtes autorisés (GitHub et son stockage des fichiers de Release), HTTPS uniquement.
  static const hosts = {
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
    'github-releases.githubusercontent.com',
  };

  static bool allowed(Uri u) => u.scheme == 'https' && hosts.contains(u.host);
}

class UpdateNetworkError implements Exception {
  const UpdateNetworkError(this.message);
  final String message;
  @override
  String toString() => 'UpdateNetworkError: $message';
}

/// Aucune version publiée (dépôt sans Release).
class UpdateNotPublished implements Exception {
  const UpdateNotPublished();
}

class UpdateIntegrityError implements Exception {
  const UpdateIntegrityError(this.message);
  final String message;
  @override
  String toString() => 'UpdateIntegrityError: $message';
}

class UpdateCancelled implements Exception {
  const UpdateCancelled();
}

/// Jeton d'annulation d'un téléchargement.
class UpdateCancelToken {
  bool _cancelled = false;
  bool get cancelled => _cancelled;
  void cancel() => _cancelled = true;
}

/// Seul code réseau de l'application : il lit le manifeste public et télécharge l'APK.
/// Aucune donnée personnelle n'est envoyée (requêtes GET anonymes, sans cookie ni identifiant).
class UpdateService {
  UpdateService({
    HttpClient Function()? clientFactory,
    Uri? manifestUri,
    bool Function(Uri)? isAllowed,
    this.timeout = const Duration(seconds: 15),
  }) : _clientFactory = clientFactory ?? HttpClient.new,
       manifestUri = manifestUri ?? UpdateSource.manifestUri,
       _isAllowed = isAllowed ?? UpdateSource.allowed;

  final HttpClient Function() _clientFactory;
  final Uri manifestUri;
  final bool Function(Uri) _isAllowed;
  final Duration timeout;

  static const _maxManifestBytes = 64 * 1024;
  static const _maxRedirects = 5;

  /// Ouvre une requête GET en suivant au plus 5 redirections, chacune contrôlée.
  Future<HttpClientResponse> _open(HttpClient client, Uri uri) async {
    var current = uri;
    for (var hop = 0; hop <= _maxRedirects; hop++) {
      if (!_isAllowed(current)) throw const UpdateIntegrityError('Adresse de mise à jour non autorisée.');
      final req = await client.getUrl(current).timeout(timeout);
      req.followRedirects = false;
      req.headers.set(HttpHeaders.userAgentHeader, 'EpargnePlus-Update');
      final res = await req.close().timeout(timeout);
      if (res.isRedirect) {
        final location = res.headers.value(HttpHeaders.locationHeader);
        await res.drain<void>();
        if (location == null) throw const UpdateNetworkError('Redirection invalide.');
        current = current.resolve(location);
        continue;
      }
      return res;
    }
    throw const UpdateNetworkError('Trop de redirections.');
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on SocketException {
      throw const UpdateNetworkError('Pas de connexion Internet.');
    } on HandshakeException {
      throw const UpdateNetworkError('Connexion sécurisée impossible.');
    } on TimeoutException {
      throw const UpdateNetworkError('Le serveur ne répond pas.');
    } on HttpException {
      throw const UpdateNetworkError('Échange interrompu.');
    }
  }

  Future<UpdateManifest> fetchManifest() => _guard(() async {
    final client = _clientFactory();
    try {
      final res = await _open(client, manifestUri);
      if (res.statusCode == HttpStatus.notFound) {
        await res.drain<void>();
        throw const UpdateNotPublished();
      }
      if (res.statusCode != HttpStatus.ok) {
        await res.drain<void>();
        throw UpdateNetworkError('Réponse inattendue du serveur (${res.statusCode}).');
      }
      final bytes = <int>[];
      await for (final chunk in res.timeout(timeout)) {
        bytes.addAll(chunk);
        if (bytes.length > _maxManifestBytes) throw const UpdateFormatError('Manifeste trop volumineux.');
      }
      final Object? json;
      try {
        json = jsonDecode(utf8.decode(bytes));
      } on FormatException {
        throw const UpdateFormatError('Manifeste illisible.');
      }
      return UpdateManifest.parse(json);
    } finally {
      client.close(force: true);
    }
  });

  /// Télécharge [apk] vers [target] (fichier temporaire `.part` renommé à la fin) et vérifie
  /// la taille et l'empreinte SHA-256 annoncées. En cas d'échec, aucun fichier n'est laissé.
  Future<File> download(
    UpdateApk apk,
    File target, {
    void Function(int received, int total)? onProgress,
    UpdateCancelToken? cancel,
  }) => _guard(() async {
    final part = File('${target.path}.part');
    final client = _clientFactory();
    IOSink? sink;
    try {
      await target.parent.create(recursive: true);
      final res = await _open(client, apk.url);
      if (res.statusCode != HttpStatus.ok) {
        await res.drain<void>();
        throw UpdateNetworkError('Téléchargement refusé par le serveur (${res.statusCode}).');
      }
      sink = part.openWrite();
      final digestOut = _DigestSink();
      final hasher = sha256.startChunkedConversion(digestOut);
      var received = 0;
      await for (final chunk in res.timeout(const Duration(seconds: 60))) {
        if (cancel?.cancelled ?? false) throw const UpdateCancelled();
        received += chunk.length;
        if (received > apk.size) throw const UpdateIntegrityError('Fichier plus volumineux qu’annoncé.');
        hasher.add(chunk);
        sink.add(chunk);
        onProgress?.call(received, apk.size);
      }
      await sink.flush();
      await sink.close();
      sink = null;
      hasher.close();
      if (cancel?.cancelled ?? false) throw const UpdateCancelled();
      if (received != apk.size) throw const UpdateIntegrityError('Téléchargement incomplet.');
      if (digestOut.value.toString() != apk.sha256) {
        throw const UpdateIntegrityError('Empreinte du fichier différente de celle publiée.');
      }
      if (await target.exists()) await target.delete();
      return await part.rename(target.path);
    } catch (_) {
      await sink?.close();
      if (await part.exists()) await part.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }
  });
}

class _DigestSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}
