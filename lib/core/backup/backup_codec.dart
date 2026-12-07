import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Format d'archive : enveloppe JSON versionnée, contenu chiffré et authentifié
/// (AES-256-GCM, clé dérivée du mot de passe par PBKDF2-HMAC-SHA256, sel aléatoire),
/// somme de contrôle SHA-256 du contenu en clair. Aucun PIN ni clé n'est exporté.
abstract final class BackupFormat {
  static const magic = 'EPARGNEPLUS-BACKUP';
  static const envelopeVersion = 1;
  static const payloadVersion = 1;
  static const maxBytes = 25 * 1024 * 1024;
  static const iterations = 210000;
  static const minPasswordLength = 8;
}

sealed class BackupError implements Exception {
  const BackupError(this.message);
  final String message;
  @override
  String toString() => message;
}

class BackupFormatError extends BackupError {
  const BackupFormatError(super.message);
}

class BackupVersionError extends BackupError {
  const BackupVersionError(super.message);
}

class BackupPasswordError extends BackupError {
  const BackupPasswordError() : super('Mot de passe incorrect ou fichier altéré.');
}

class BackupIntegrityError extends BackupError {
  const BackupIntegrityError(super.message);
}

class BackupCodec {
  const BackupCodec({this.iterations = BackupFormat.iterations});
  final int iterations;

  static Future<SecretKey> _key(String password, List<int> salt, int it) async {
    final bytes = await Isolate.run(() async {
      final kdf = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: it, bits: 256);
      final k = await kdf.deriveKeyFromPassword(password: password, nonce: salt);
      return k.extractBytes();
    });
    return SecretKey(bytes);
  }

  Future<Uint8List> encrypt(Map<String, dynamic> payload, String password, {DateTime? createdAt}) async {
    if (password.length < BackupFormat.minPasswordLength) {
      throw const BackupFormatError('Le mot de passe doit contenir au moins 8 caractères.');
    }
    final plain = utf8.encode(jsonEncode(payload));
    final checksum = await Sha256().hash(plain);
    final rnd = Random.secure();
    final salt = List<int>.generate(16, (_) => rnd.nextInt(256));
    final key = await _key(password, salt, iterations);
    final aes = AesGcm.with256bits();
    final nonce = aes.newNonce();
    final created = (createdAt ?? DateTime.now()).toUtc().toIso8601String();
    // L'en-tête est authentifié (données associées) : toute modification est détectée.
    final header = {
      'magic': BackupFormat.magic,
      'version': BackupFormat.envelopeVersion,
      'createdAt': created,
      'kdf': {'algo': 'pbkdf2-hmac-sha256', 'iterations': iterations, 'salt': base64Encode(salt)},
      'cipher': 'aes-256-gcm',
    };
    final aad = utf8.encode(jsonEncode(header));
    final box = await aes.encrypt(
      [...utf8.encode(base64Encode(checksum.bytes)), 0x0A, ...plain],
      secretKey: key,
      nonce: nonce,
      aad: aad,
    );
    final env = {
      ...header,
      'nonce': base64Encode(box.nonce),
      'mac': base64Encode(box.mac.bytes),
      'data': base64Encode(box.cipherText),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(env)));
  }

  /// Lit l'en-tête sans mot de passe (date, version) pour l'aperçu.
  Map<String, dynamic> readHeader(Uint8List bytes) {
    if (bytes.length > BackupFormat.maxBytes) throw const BackupFormatError('Fichier trop volumineux.');
    Object? env;
    try {
      env = jsonDecode(utf8.decode(bytes));
    } on Object {
      throw const BackupFormatError('Fichier illisible : ce n’est pas une sauvegarde Épargne+.');
    }
    if (env is! Map<String, dynamic> || env['magic'] != BackupFormat.magic) {
      throw const BackupFormatError('Ce fichier n’est pas une sauvegarde Épargne+.');
    }
    final v = env['version'];
    if (v is! int || v > BackupFormat.envelopeVersion || v < 1) {
      throw BackupVersionError('Version de sauvegarde inconnue ($v).');
    }
    return env;
  }

  Future<Map<String, dynamic>> decrypt(Uint8List bytes, String password) async {
    final env = readHeader(bytes);
    try {
      final kdf = env['kdf'] as Map<String, dynamic>;
      final it = kdf['iterations'] as int;
      if (kdf['algo'] != 'pbkdf2-hmac-sha256' || it < 10000 || it > 5000000) {
        throw const BackupFormatError('Paramètres de chiffrement non pris en charge.');
      }
      final header = {
        'magic': env['magic'],
        'version': env['version'],
        'createdAt': env['createdAt'],
        'kdf': {'algo': kdf['algo'], 'iterations': it, 'salt': kdf['salt']},
        'cipher': env['cipher'],
      };
      final key = await _key(password, base64Decode(kdf['salt'] as String), it);
      final box = SecretBox(
        base64Decode(env['data'] as String),
        nonce: base64Decode(env['nonce'] as String),
        mac: Mac(base64Decode(env['mac'] as String)),
      );
      final List<int> clear;
      try {
        clear = await AesGcm.with256bits().decrypt(box, secretKey: key, aad: utf8.encode(jsonEncode(header)));
      } on SecretBoxAuthenticationError {
        throw const BackupPasswordError();
      }
      final nl = clear.indexOf(0x0A);
      if (nl < 0) throw const BackupIntegrityError('Contenu corrompu.');
      final expected = utf8.decode(clear.sublist(0, nl));
      final plain = clear.sublist(nl + 1);
      final actual = base64Encode((await Sha256().hash(plain)).bytes);
      if (expected != actual) throw const BackupIntegrityError('Somme de contrôle invalide.');
      final payload = jsonDecode(utf8.decode(plain));
      if (payload is! Map<String, dynamic>) throw const BackupIntegrityError('Contenu inattendu.');
      final pv = payload['payloadVersion'];
      if (pv is! int || pv > BackupFormat.payloadVersion) {
        throw BackupVersionError('Sauvegarde créée par une version plus récente ($pv).');
      }
      return payload;
    } on BackupError {
      rethrow;
    } on Object {
      throw const BackupFormatError('Sauvegarde corrompue ou incomplète.');
    }
  }
}
