import 'dart:io';

import 'package:drift/native.dart';
import 'package:epargne_plus/core/backup/backup_service.dart';
import 'package:epargne_plus/core/clock.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/core/security/lock_service.dart';
import 'package:epargne_plus/database/app_database.dart';
import 'package:epargne_plus/database/encrypted_database.dart';
import 'package:epargne_plus/features/projects/data/project_repository.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class _FailingStore extends MemorySecretStore {
  @override
  Future<void> write(String key, String value) async => throw StateError('Keystore indisponible');
}

void main() {
  late Directory dir;
  late File file;
  late MemorySecretStore secrets;
  final clock = FixedClock(DateTime(2027, 1, 10, 10));

  setUp(() {
    dir = Directory.systemTemp.createTempSync('epargne_chiffrement');
    file = File('${dir.path}/epargne.sqlite');
    secrets = MemorySecretStore();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> seed(AppDatabase db, {int projects = 2}) async {
    final repo = ProjectRepository(db, clock);
    for (var i = 0; i < projects; i++) {
      final id = repo.newId();
      final start = CivilDate(2027, 1, 1);
      await repo.createProject(
        ProjectDraft(
          id: id,
          name: 'Projet $i',
          category: ProjectCategory.other,
          currency: Currency.xof,
          target: 120000,
          initial: 1000,
          initialDate: start,
        ),
        plan: simulateAmount(
          SimulationInput(
            mode: SimulationMode.amount,
            frequency: Frequency.monthly,
            startDate: start,
            firstDue: CivilDate(2027, 2, 1),
            target: 120000,
            initial: 1000,
            targetDate: CivilDate(2028, 1, 1),
          ),
        ),
      );
      await repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 5000 + i,
        date: CivilDate(2027, 1, 10),
        idempotencyKey: 'k$i',
      );
    }
  }

  Future<List<ProjectSnapshot>> load(DbOpening o) async {
    final db = AppDatabase(openExecutor(file, o));
    try {
      return await ProjectRepository(db, clock).loadAll();
    } finally {
      await db.close();
    }
  }

  test('nouvelle installation : clé créée avant la base, base chiffrée et rouverte', () async {
    final o = await prepareDatabase(file, secrets);
    expect(o.state, DbKeyState.encrypted);
    expect(secrets.data[dbKeyName], o.hexKey);
    expect(o.hexKey, matches(RegExp(r'^[0-9a-f]{64}$')));
    final db = AppDatabase(openExecutor(file, o));
    await seed(db);
    await db.close();
    expect(await isPlaintextDatabase(file), isFalse);
    expect(file.readAsBytesSync().length, greaterThan(4096));

    final raw = sqlite3.open(file.path);
    expect(() => raw.select('SELECT count(*) FROM projects'), throwsA(isA<SqliteException>()), reason: 'sans clé');
    raw.close();

    final again = await prepareDatabase(file, secrets);
    expect(again.state, DbKeyState.encrypted);
    final list = await load(again);
    expect(list.map((s) => s.net).toList()..sort(), [6000, 6001]);
  });

  test('base en clair d’une version précédente : chiffrée sans perte, journal WAL compris', () async {
    final plain = AppDatabase(NativeDatabase(file, setup: (db) => db.execute('PRAGMA journal_mode = WAL')));
    await seed(plain, projects: 3);
    final before = await ProjectRepository(plain, clock).loadAll();
    await plain.close();
    expect(await isPlaintextDatabase(file), isTrue);

    final o = await prepareDatabase(file, secrets);
    expect(o.state, DbKeyState.migrated);
    expect(await isPlaintextDatabase(file), isFalse);
    for (final s in ['-wal', '-shm', '-journal']) {
      expect(File('${file.path}$s').existsSync(), isFalse, reason: 'aucun journal en clair laissé ($s)');
    }
    expect(File('${file.path}.chiffrement').existsSync(), isFalse);
    final after = await load(o);
    expect(after.map((s) => (s.project.name, s.net, s.ledger.chronological.length)).toSet(), {
      for (final s in before) (s.project.name, s.net, s.ledger.chronological.length),
    });
    expect((await prepareDatabase(file, secrets)).state, DbKeyState.encrypted, reason: 'migration faite une fois');
  });

  test('Keystore indisponible : base en clair conservée intacte, appli utilisable, nouvel essai ensuite', () async {
    final plain = AppDatabase(NativeDatabase(file));
    await seed(plain);
    await plain.close();
    final bytes = file.readAsBytesSync();

    final failing = _FailingStore();
    final o = await prepareDatabase(file, failing);
    expect(o.state, DbKeyState.migrationFailed);
    expect(o.hexKey, isNull);
    expect(file.readAsBytesSync(), bytes, reason: 'fichier non modifié');
    expect(await load(o), hasLength(2));

    final retry = await prepareDatabase(file, secrets);
    expect(retry.state, DbKeyState.migrated);
    expect(await load(retry), hasLength(2));
  });

  test('nouvelle installation sans Keystore : aucune clé, base utilisable', () async {
    final o = await prepareDatabase(file, _FailingStore());
    expect(o.state, DbKeyState.migrationFailed);
    expect(o.usable, isTrue);
  });

  test('clé perdue ou refusée : ouverture refusée, effacement explicite puis nouveau départ', () async {
    final o = await prepareDatabase(file, secrets);
    final db = AppDatabase(openExecutor(file, o));
    await seed(db);
    await db.close();

    final lost = await prepareDatabase(file, MemorySecretStore());
    expect(lost.state, DbKeyState.keyLost);
    expect(lost.usable, isFalse);

    final wrong = MemorySecretStore()..data[dbKeyName] = generateHexKey();
    expect((await prepareDatabase(file, wrong)).state, DbKeyState.keyLost);
    expect(file.existsSync(), isTrue, reason: 'rien n’est effacé sans confirmation');

    await discardUnreadableDatabase(file, wrong);
    expect(file.existsSync(), isFalse);
    expect(wrong.data.containsKey(dbKeyName), isFalse);
    final fresh = await prepareDatabase(file, wrong);
    expect(fresh.state, DbKeyState.encrypted);
    expect(await load(fresh), isEmpty);
  });

  test('copie de sécurité avant restauration : chiffrée elle aussi', () async {
    final o = await prepareDatabase(file, secrets);
    final db = AppDatabase(openExecutor(file, o));
    await seed(db);
    final snap = await BackupService(db, clock).snapshotCurrent(dir);
    await db.close();
    expect(snap, isNotNull);
    expect(await isPlaintextDatabase(snap!), isFalse);
    final r = sqlite3.open(snap.path);
    applyKey(r, o.hexKey!);
    expect(r.select('SELECT count(*) AS c FROM projects').first['c'], 2);
    r.close();
  });

  test('copie de chiffrement interrompue : reste supprimé au démarrage suivant', () async {
    File('${file.path}.chiffrement').writeAsStringSync('reste');
    final o = await prepareDatabase(file, secrets);
    expect(o.state, DbKeyState.encrypted);
    expect(File('${file.path}.chiffrement').existsSync(), isFalse);
  });

  test('bibliothèque de chiffrement absente : aucune proposition d’effacement si la base est chiffrée', () async {
    final o = await prepareDatabase(file, secrets);
    final db = AppDatabase(openExecutor(file, o));
    await seed(db);
    await db.close();
    final r = await prepareDatabase(file, secrets, cipher: false);
    expect(r.state, DbKeyState.cipherUnavailable);
    expect(r.usable, isFalse);
    expect(file.existsSync(), isTrue);

    final other = File('${dir.path}/neuve.sqlite');
    final n = await prepareDatabase(other, MemorySecretStore(), cipher: false);
    expect(n.state, DbKeyState.migrationFailed, reason: 'nouvelle base utilisable en clair');
    expect(n.hexKey, isNull);
    expect(cipherAvailable(), isTrue, reason: 'la bibliothèque des tests est la version chiffrante');
  });
}
