import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:epargne_plus/core/backup/backup_codec.dart';
import 'package:epargne_plus/core/backup/backup_service.dart';
import 'package:epargne_plus/core/clock.dart';
import 'package:epargne_plus/core/engine/engine.dart';
import 'package:epargne_plus/core/feedback/feedback_service.dart';
import 'package:epargne_plus/core/notifications/reminder_planner.dart';
import 'package:epargne_plus/core/prefs/app_prefs.dart';
import 'package:epargne_plus/core/security/lock_service.dart';
import 'package:epargne_plus/core/update/update_service.dart';
import 'package:epargne_plus/database/app_database.dart';
import 'package:epargne_plus/features/projects/data/project_repository.dart';
import 'package:epargne_plus/features/projects/domain/project.dart';
import 'package:epargne_plus/features/tracking/data/export_service.dart';
import 'package:epargne_plus/features/budget/budget_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/harness.dart';

CivilDate d(String s) => CivilDate.parse(s);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FixedClock clock;
  late ProjectRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime(2027, 1, 1, 10));
    repo = ProjectRepository(db, clock);
  });
  tearDown(() => db.close());

  Future<String> seed({bool reminder = true, int target = 600000}) async {
    final id = repo.newId();
    await repo.createProject(
      ProjectDraft(
        id: id,
        name: 'Maison',
        category: ProjectCategory.house,
        currency: Currency.xof,
        target: target,
        initial: 0,
        initialDate: d('2027-01-01'),
      ),
      plan: simulateAmount(
        SimulationInput(
          mode: SimulationMode.amount,
          frequency: Frequency.monthly,
          startDate: d('2027-01-01'),
          firstDue: d('2027-02-01'),
          target: target,
          targetDate: d('2028-01-01'),
        ),
      ),
      reminder: ReminderDraft(enabled: reminder, hour: 9),
    );
    return id;
  }

  group('Sauvegarde chiffrée (T34, T35)', () {
    const codec = BackupCodec(iterations: 20000);

    test('T34 — aller-retour chiffré, mauvais mot de passe refusé sans perte', () async {
      final id = await seed();
      clock.set(DateTime(2027, 2, 2));
      final o = await repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 50000,
        date: d('2027-02-01'),
        idempotencyKey: 'a',
      );
      await repo.reverseEntry(projectId: id, entryId: o.entryId, idempotencyKey: 'b');
      await repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 40000,
        date: d('2027-02-02'),
        idempotencyKey: 'c',
      );
      final svc = BackupService(db, clock);
      final bytes = await codec.encrypt(await svc.exportPayload(), 'motdepasse-solide');
      expect(utf8.decode(bytes).contains('Maison'), isFalse, reason: 'contenu chiffré');
      await expectLater(codec.decrypt(bytes, 'mauvais-mot-de-passe'), throwsA(isA<BackupPasswordError>()));

      // Restauration dans une autre base (remplacement complet).
      final db2 = AppDatabase(NativeDatabase.memory());
      final repo2 = ProjectRepository(db2, clock);
      await repo2.createProject(
        ProjectDraft(
          id: 'autre',
          name: 'Autre',
          category: ProjectCategory.other,
          currency: Currency.xof,
          target: 1,
          initial: 0,
          initialDate: d('2027-01-01'),
        ),
        plan: null,
      );
      final payload = await codec.decrypt(bytes, 'motdepasse-solide');
      final svc2 = BackupService(db2, clock);
      final preview = svc2.validate(payload);
      expect(preview.projects, 1);
      expect(preview.operations, 3);
      await svc2.restore(payload);
      final all = await repo2.loadAll();
      expect(all.single.project.name, 'Maison');
      expect(all.single.net, 40000);
      expect(all.single.ledger.isReversed(o.entryId), isTrue);
      expect(all.single.plan!.installments.length, 12);
      expect(await db2.integrityProblems(), isEmpty);
      await db2.close();
    });

    test('T35 — fichier corrompu, altéré ou version inconnue : base actuelle intacte', () async {
      await seed();
      final svc = BackupService(db, clock);
      final good = await codec.encrypt(await svc.exportPayload(), 'motdepasse-solide');
      // Corruption : octets aléatoires, JSON non conforme, en-tête modifié, version future.
      expect(() => codec.readHeader(Uint8List.fromList([1, 2, 3, 4])), throwsA(isA<BackupFormatError>()));
      expect(
        () => codec.readHeader(Uint8List.fromList(utf8.encode('{"magic":"AUTRE"}'))),
        throwsA(isA<BackupFormatError>()),
      );
      final env = jsonDecode(utf8.decode(good)) as Map<String, dynamic>;
      final future = {...env, 'version': 99};
      expect(
        () => codec.readHeader(Uint8List.fromList(utf8.encode(jsonEncode(future)))),
        throwsA(isA<BackupVersionError>()),
      );
      final tampered = {...env, 'createdAt': '2001-01-01T00:00:00Z'};
      await expectLater(
        codec.decrypt(Uint8List.fromList(utf8.encode(jsonEncode(tampered))), 'motdepasse-solide'),
        throwsA(isA<BackupPasswordError>()),
        reason: 'en-tête authentifié',
      );
      final data = base64Decode(env['data'] as String);
      data[data.length ~/ 2] ^= 0xFF;
      final flipped = {...env, 'data': base64Encode(data)};
      await expectLater(
        codec.decrypt(Uint8List.fromList(utf8.encode(jsonEncode(flipped))), 'motdepasse-solide'),
        throwsA(isA<BackupPasswordError>()),
      );
      // Contenu valide mais incohérent : solde négatif -> refus avant écriture.
      final payload = await codec.decrypt(good, 'motdepasse-solide');
      final tables = payload['tables'] as Map<String, dynamic>;
      tables['ledger_entries'] = [
        {
          'id': 'w1',
          'projectId': (tables['projects'] as List).first['id'],
          'type': 'withdrawal',
          'amountMinor': 999,
          'effectiveDate': '2027-01-02',
          'createdAt': 0,
          'note': null,
          'reversesId': null,
          'idempotencyKey': 'w1',
        },
      ];
      final before = await repo.loadAll();
      await expectLater(svc.restore(payload), throwsA(isA<BackupIntegrityError>()));
      final after = await repo.loadAll();
      expect(after.length, before.length);
      expect(after.single.ledger.entries, isEmpty);
      final unknownSchema = {...payload, 'schemaVersion': 42};
      expect(() => svc.validate(unknownSchema), throwsA(isA<BackupVersionError>()));
    });

    test('sauvegarde d’une version antérieure (sans heure) restaurée', () async {
      final id = await seed();
      clock.set(DateTime(2027, 2, 2, 11, 20));
      await repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 40000,
        date: d('2027-02-02'),
        idempotencyKey: 'v1',
      );
      final svc = BackupService(db, clock);
      final current = await svc.exportPayload();
      final tables = Map<String, dynamic>.from(current['tables'] as Map);
      final old = {
        ...current,
        'schemaVersion': 1,
        'tables': {
          ...tables,
          'ledger_entries': [
            for (final r in tables['ledger_entries'] as List)
              Map<String, dynamic>.from(r as Map)..remove('effectiveTime'),
          ],
        },
      };
      final db2 = AppDatabase(NativeDatabase.memory());
      final svc2 = BackupService(db2, clock);
      expect(svc2.validate(old).projects, 1);
      await svc2.restore(old);
      final restored = await ProjectRepository(db2, clock).load(id);
      expect(restored!.net, 40000);
      expect(restored.ledger.entries.single.effectiveMinute, 0);
      await db2.close();
    });

    test('sauvegarde : budgets et répartitions exportés puis restaurés ; incohérences refusées', () async {
      final id = await seed();
      final budgets = BudgetRepository(db, clock);
      await budgets.save(
        MonthBudget(month: '2027-02', currency: Currency.xof, available: 60000, allocations: {id: 45000}),
      );
      final svc = BackupService(db, clock);
      final payload = await svc.exportPayload();
      expect((payload['tables'] as Map)['budgets'], hasLength(1));
      final db2 = AppDatabase(NativeDatabase.memory());
      await BackupService(db2, clock).restore(payload);
      expect((await BudgetRepository(db2, clock).load('2027-02'))!.allocations, {id: 45000});
      await db2.close();

      Map<String, dynamic> tamper(void Function(Map<String, dynamic> t) f) {
        final copy = jsonDecode(jsonEncode(payload)) as Map<String, dynamic>;
        f(copy['tables'] as Map<String, dynamic>);
        return copy;
      }

      expect(
        () => svc.validate(tamper((t) => ((t['budget_allocations'] as List).first as Map)['amountMinor'] = 70000)),
        throwsA(isA<BackupIntegrityError>()),
      );
      expect(
        () => svc.validate(tamper((t) => ((t['budget_allocations'] as List).first as Map)['projectId'] = 'inconnu')),
        throwsA(isA<BackupIntegrityError>()),
      );
    });

    test('mot de passe trop court refusé', () async {
      expect(() => codec.encrypt({'a': 1}, 'court'), throwsA(isA<BackupFormatError>()));
    });
  });

  group('Rappels (T17, T33)', () {
    test('T33 — réconciliation idempotente, sans doublon, réajustement et pause pris en compte', () async {
      final id = await seed();
      var all = await repo.loadAll();
      final plan1 = planReminders(all, now: DateTime(2027, 1, 1, 10), showAmounts: false);
      expect(plan1.length, slotsPerProject);
      expect(plan1.map((r) => r.id).toSet().length, plan1.length);
      expect(plan1.first.date, d('2027-02-01'));
      expect(plan1.first.body.contains('FCFA'), isFalse, reason: 'contenu discret par défaut');
      // Deuxième passe (ex. redémarrage) : rien à annuler, mêmes identifiants.
      final diff = diffReminders(plan1.map((r) => r.id), plan1);
      expect(diff.toCancel, isEmpty);
      final again = planReminders(all, now: DateTime(2027, 1, 1, 10), showAmounts: false);
      expect(again.map((r) => r.id), plan1.map((r) => r.id));
      // Versement couvrant deux échéances : rappels décalés, identifiants stables.
      clock.set(DateTime(2027, 1, 20));
      await repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 100000,
        date: d('2027-01-20'),
        idempotencyKey: 'x',
      );
      all = await repo.loadAll();
      final plan2 = planReminders(all, now: DateTime(2027, 1, 20, 10), showAmounts: true);
      expect(plan2.first.date, d('2027-04-01'));
      expect(plan2.first.body.contains('FCFA'), isTrue);
      // Pause : plus aucun rappel, les identifiants en attente sont annulés.
      await repo.pause(id);
      all = await repo.loadAll();
      final plan3 = planReminders(all, now: DateTime(2027, 1, 20, 10), showAmounts: false);
      expect(plan3, isEmpty);
      expect(diffReminders(plan2.map((r) => r.id), plan3).toCancel.length, plan2.length);
    });

    test('rappel désactivé ou objectif atteint : aucun rappel', () async {
      await seed(reminder: false);
      expect(planReminders(await repo.loadAll(), now: DateTime(2027, 1, 1), showAmounts: false), isEmpty);
    });

    test('T32 — notifications refusées : calendrier et échéances inchangés', () async {
      await seed(reminder: false);
      final s = (await repo.loadAll()).single;
      expect(s.metrics.installments.length, 12);
      expect(s.metrics.nextDue!.installment.dueDate, d('2027-02-01'));
    });
  });

  group('Verrou (T36)', () {
    test('PIN dérivé, erreurs comptées, attente progressive, aucun PIN en clair', () async {
      final store = MemorySecretStore();
      final c = FixedClock(DateTime(2027));
      final lock = LockService(store: store, clock: c, iterations: 2000);
      await lock.setPin('2468');
      expect(store.data.values.join().contains('2468'), isFalse);
      expect(await lock.verify('2468'), isA<UnlockOk>());
      for (var i = 0; i < LockService.freeAttempts - 1; i++) {
        expect(await lock.verify('0000'), isA<UnlockWrong>());
      }
      final r = await lock.verify('0000');
      expect(r, isA<UnlockLockedOut>());
      expect(await lock.verify('2468'), isA<UnlockLockedOut>(), reason: 'même le bon code attend');
      c.advance(const Duration(seconds: 31));
      expect(await lock.verify('2468'), isA<UnlockOk>());
      expect(LockService.validPin('12a4'), isFalse);
    });

    test('inactivité : verrouillage après le délai seulement', () {
      final c = FixedClock(DateTime(2027));
      final t = InactivityTracker(c)..paused();
      c.advance(const Duration(seconds: 30));
      expect(t.resumedShouldLock(const Duration(seconds: 60)), isFalse);
      t.paused();
      c.advance(const Duration(seconds: 61));
      expect(t.resumedShouldLock(const Duration(seconds: 60)), isTrue);
    });
  });

  group('Sons et vibrations (T30)', () {
    test('sons désactivés par défaut ; activés : un seul son par événement, anti-rebond', () async {
      final c = FixedClock(DateTime(2027));
      final player = FakeSoundPlayer();
      final haptics = FakeHaptics();
      final f = FeedbackService(clock: c, player: player, haptics: haptics);
      await f.emit(FeedbackEvent.deposit);
      expect(player.played, isEmpty, reason: 'effets sonores désactivés par défaut');
      f.updatePrefs(const AppPrefs(soundEffects: true));
      c.advance(const Duration(seconds: 1));
      await f.emit(FeedbackEvent.deposit);
      await f.emit(FeedbackEvent.deposit); // double appui
      expect(player.played, ['sounds/deposit.ogg']);
      c.advance(const Duration(milliseconds: 100));
      await f.emit(FeedbackEvent.tap); // moins prioritaire juste après
      expect(player.played.length, 1);
      f.updatePrefs(const AppPrefs(soundEffects: false, haptics: false));
      c.advance(const Duration(seconds: 1));
      final before = haptics.count;
      await f.emit(FeedbackEvent.goalReached);
      expect(player.played.length, 1);
      expect(haptics.count, before, reason: 'vibrations désactivées');
    });
  });

  group('Exports', () {
    test('CSV : BOM, dates JJ/MM/AAAA avec heure, protection contre l’injection de formule', () async {
      final id = await seed();
      clock.set(DateTime(2027, 2, 1, 18, 42));
      await repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 1000,
        date: d('2027-02-01'),
        idempotencyKey: 'n',
        note: '=HYPERLINK("x")',
      );
      await repo.updateDetails(id, name: '+Maison; "test"');
      final csv = buildOperationsCsv(await repo.loadAll());
      expect(csv.startsWith('﻿'), isTrue);
      expect(csv.split('\n').first, contains('date;heure;projet'));
      expect(csv, contains('01/02/2027;18:42;'));
      expect(csv, isNot(contains('2027-02-01')));
      expect(csv, contains('"\'=HYPERLINK(""x"")"'));
      expect(csv, contains('"\'+Maison; ""test"""'));
      expect(csvCell('-5'), "'-5");
      expect(csvCell('@SUM(A1)'), "'@SUM(A1)");
    });

    test('PDF généré (réel et prévision séparés)', () async {
      final id = await seed();
      clock.set(DateTime(2027, 2, 1));
      await repo.addEntry(
        projectId: id,
        type: LedgerType.deposit,
        amount: 50000,
        date: d('2027-02-01'),
        idempotencyKey: 'p',
      );
      final reg = File('assets/fonts/PlusJakartaSans-Regular.ttf').readAsBytesSync();
      final bold = File('assets/fonts/PlusJakartaSans-Bold.ttf').readAsBytesSync();
      final bytes = await buildReportPdf(
        await repo.loadAll(),
        regular: ByteData.sublistView(reg),
        bold: ByteData.sublistView(bold),
        generatedAt: DateTime(2027, 2, 1),
      );
      expect(utf8.decode(bytes.sublist(0, 5), allowMalformed: true), '%PDF-');
      expect(bytes.length, greaterThan(5000));
    });
  });

  group('Marque', () {
    test('logo master conservé à l’identique (SHA-256)', () {
      final bytes = File('brand/master/logo-officiel-original.png').readAsBytesSync();
      expect(hash.sha256.convert(bytes).toString(), '0556cfa59c286dbd524a797dc02048278f84132291146260754bd68a881a0a56');
    });
  });

  group('Hors ligne (T19)', () {
    test('seul le service de mise à jour contient du code réseau, limité à GitHub en HTTPS', () {
      const allowed = 'lib/core/update/update_service.dart';
      final offenders = <String>[];
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        final path = f.path.replaceAll(r'\', '/');
        final src = f.readAsStringSync();
        if (path != allowed && RegExp(r"HttpClient|package:http/|Socket|WebSocket|Uri\.https\(").hasMatch(src)) {
          offenders.add(path);
        }
      }
      expect(offenders, isEmpty);
      expect(UpdateSource.allowed(Uri.parse('https://github.com/kouratoussaint/epargneplus/releases')), isTrue);
      expect(UpdateSource.allowed(Uri.parse('http://github.com/x')), isFalse);
      expect(UpdateSource.allowed(Uri.parse('https://exemple.com/x.apk')), isFalse);
      expect(UpdateSource.manifestUri.host, 'github.com');
    });

    test('variante play sans permission Internet ni installation ; variante github explicite', () {
      final main = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      final play = File('android/app/src/play/AndroidManifest.xml').readAsStringSync();
      final github = File('android/app/src/github/AndroidManifest.xml').readAsStringSync();
      expect(main.contains('<uses-permission android:name="android.permission.INTERNET" />'), isFalse);
      expect(play, contains('android.permission.INTERNET" tools:node="remove"'));
      expect(play, contains('android.permission.REQUEST_INSTALL_PACKAGES" tools:node="remove"'));
      expect(github, contains('android.permission.INTERNET'));
      expect(github, contains('android.permission.REQUEST_INSTALL_PACKAGES'));
    });
  });
}
