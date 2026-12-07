import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import '../core/security/lock_service.dart';

/// Base locale chiffrée (décision S7) : SQLite3MultipleCiphers, ChaCha20-Poly1305, clé aléatoire de
/// 256 bits conservée dans le Keystore Android (via [SecretStore]), jamais affichée ni exportée.
///
/// États possibles au démarrage :
/// - pas de base : clé créée et confirmée AVANT toute écriture, base créée chiffrée ;
/// - base en clair (versions ≤ 1.4.0) : chiffrée sur une copie, vérifiée (intégrité + nombre de lignes
///   de chaque table), puis substituée par renommage atomique ; en cas d'échec, la base en clair est
///   conservée intacte et l'opération retentée au démarrage suivant ;
/// - base chiffrée : ouverte avec la clé ; clé absente ou refusée → [DbKeyState.keyLost].
enum DbKeyState {
  encrypted,
  migrated,
  migrationFailed,
  keyLost,

  /// Bibliothèque de chiffrement non chargée alors que la base est chiffrée : données intactes,
  /// aucun effacement proposé (corriger l'installation).
  cipherUnavailable,
}

class DbOpening {
  const DbOpening(this.state, {this.hexKey, this.error});
  final DbKeyState state;

  /// Clé (64 caractères hexadécimaux) à passer à [openExecutor] ; nulle si la base reste en clair.
  final String? hexKey;
  final Object? error;
  bool get usable => state != DbKeyState.keyLost && state != DbKeyState.cipherUnavailable;
}

const dbKeyName = 'db.key.v1';
const _plainHeader = 'SQLite format 3\u0000';

String generateHexKey([Random? rng]) {
  final r = rng ?? Random.secure();
  return List.generate(32, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

bool _validHex(String? k) => k != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(k);

/// En-tête « SQLite format 3 » : base non chiffrée.
Future<bool> isPlaintextDatabase(File f) async {
  if (!await f.exists() || await f.length() < 16) return false;
  final raf = await f.open();
  try {
    return latin1.decode(await raf.read(16)) == _plainHeader;
  } finally {
    await raf.close();
  }
}

/// Vérifie que la bibliothèque chargée est bien la version chiffrante (sinon `PRAGMA key` serait
/// ignoré en silence et la base resterait en clair).
void assertCipherLibrary(Database db) {
  final v = db.select('SELECT sqlite3mc_version() AS v').first['v'] as String;
  if (!v.startsWith('SQLite3 Multiple Ciphers')) throw StateError('Bibliothèque de chiffrement absente');
}

/// Clé d'abord (sur une base chiffrée, toute requête échoue avant), puis contrôle de la bibliothèque :
/// sans la version chiffrante, `sqlite3mc_version()` n'existe pas et l'ouverture échoue.
void applyKey(Database db, String hexKey) {
  db.execute("PRAGMA hexkey = '$hexKey'");
  assertCipherLibrary(db);
}

/// Vrai si la bibliothèque SQLite chargée sait chiffrer.
bool cipherAvailable() {
  try {
    final m = sqlite3.openInMemory();
    try {
      assertCipherLibrary(m);
      return true;
    } finally {
      m.close();
    }
  } on Object {
    return false;
  }
}

Future<DbOpening> prepareDatabase(File file, SecretStore secrets, {Random? rng, bool? cipher}) async {
  final path = file.path;
  final stale = File('$path.chiffrement');
  if (await stale.exists()) await stale.delete();
  var key = await secrets.read(dbKeyName);
  if (key != null && !_validHex(key)) key = null;
  final exists = await file.exists() && await file.length() > 0;
  if (!(cipher ?? cipherAvailable())) {
    final readable = !exists || await isPlaintextDatabase(file);
    return DbOpening(
      readable ? DbKeyState.migrationFailed : DbKeyState.cipherUnavailable,
      error: StateError('Bibliothèque de chiffrement absente'),
    );
  }

  Future<String> createKey() async {
    final k = generateHexKey(rng);
    await secrets.write(dbKeyName, k);
    if (await secrets.read(dbKeyName) != k) throw StateError('Clé non enregistrée');
    return k;
  }

  if (!exists) {
    // Fichier vide éventuel (création interrompue) : sans contenu, on repart d'une base neuve.
    if (await file.exists()) await file.delete();
    try {
      return DbOpening(DbKeyState.encrypted, hexKey: key ?? await createKey());
    } on Object catch (e) {
      // Keystore indisponible : l'application reste utilisable, chiffrement retenté au prochain démarrage.
      return DbOpening(DbKeyState.migrationFailed, error: e);
    }
  }

  if (await isPlaintextDatabase(file)) {
    try {
      final k = key ?? await createKey();
      await Isolate.run(() => encryptInPlace(path, k));
      return DbOpening(DbKeyState.migrated, hexKey: k);
    } on Object catch (e) {
      return DbOpening(DbKeyState.migrationFailed, error: e);
    }
  }

  if (key == null) return const DbOpening(DbKeyState.keyLost);
  final k = key;
  try {
    await Isolate.run(() => _probe(path, k));
    return DbOpening(DbKeyState.encrypted, hexKey: k);
  } on Object catch (e) {
    return DbOpening(DbKeyState.keyLost, error: e);
  }
}

void _probe(String path, String hexKey) {
  final db = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    applyKey(db, hexKey);
    db.select('SELECT count(*) FROM sqlite_master');
  } finally {
    db.close();
  }
}

Map<String, int> _counts(Database db) => {
  for (final r in db.select("SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name"))
    r['name'] as String: db.select('SELECT count(*) AS c FROM "${r['name']}"').first['c'] as int,
};

/// Chiffre une base en clair : copie → `PRAGMA hexrekey` → contrôle → renommage atomique.
/// La base d'origine n'est jamais modifiée tant que la copie chiffrée n'a pas été vérifiée.
void encryptInPlace(String path, String hexKey) {
  final tmp = '$path.chiffrement';
  for (final f in [tmp, '$tmp-journal', '$tmp-wal', '$tmp-shm']) {
    if (File(f).existsSync()) File(f).deleteSync();
  }
  // 1. Intègre le journal éventuel puis relève le contenu de référence.
  final src = sqlite3.open(path);
  late final Map<String, int> expected;
  try {
    assertCipherLibrary(src);
    src.execute('PRAGMA wal_checkpoint(TRUNCATE)');
    src.execute('PRAGMA journal_mode = DELETE');
    expected = _counts(src);
  } finally {
    src.close();
  }
  File(path).copySync(tmp);
  try {
    // 2. Chiffrement de la copie.
    final w = sqlite3.open(tmp);
    try {
      assertCipherLibrary(w);
      w.execute("PRAGMA hexrekey = '$hexKey'");
    } finally {
      w.close();
    }
    // 3. Vérification : illisible sans clé, intègre et complète avec la clé.
    if (_plainHeader == latin1.decode(File(tmp).openSync().readSync(16))) {
      throw StateError('Copie non chiffrée');
    }
    final r = sqlite3.open(tmp, mode: OpenMode.readOnly);
    try {
      applyKey(r, hexKey);
      final ok = r.select('PRAGMA integrity_check').first.values.first;
      if (ok != 'ok') throw StateError('Intégrité : $ok');
      final got = _counts(r);
      if (got.length != expected.length || expected.entries.any((e) => got[e.key] != e.value)) {
        throw StateError('Contenu différent après chiffrement');
      }
    } finally {
      r.close();
    }
    // 4. Substitution atomique (même dossier) ; fichiers de journal en clair supprimés.
    File(tmp).renameSync(path);
    for (final f in ['$path-journal', '$path-wal', '$path-shm']) {
      if (File(f).existsSync()) File(f).deleteSync();
    }
  } catch (_) {
    if (File(tmp).existsSync()) File(tmp).deleteSync();
    rethrow;
  }
}

/// Exécuteur drift : la clé est appliquée en tout premier sur chaque connexion.
QueryExecutor openExecutor(File file, DbOpening opening) {
  final key = opening.hexKey;
  return NativeDatabase.createInBackground(file, setup: key == null ? null : (db) => applyKey(db, key));
}

/// Effacement explicite d'une base illisible (clé perdue) : la base et ses journaux sont supprimés,
/// une nouvelle clé sera créée au démarrage suivant. Aucune autre donnée n'est touchée.
Future<void> discardUnreadableDatabase(File file, SecretStore secrets) async {
  for (final f in [file.path, '${file.path}-journal', '${file.path}-wal', '${file.path}-shm']) {
    final x = File(f);
    if (await x.exists()) await x.delete();
  }
  await secrets.delete(dbKeyName);
}
