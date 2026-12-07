import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:epargne_plus/app/providers.dart';
import 'package:epargne_plus/core/clock.dart';
import 'package:epargne_plus/core/prefs/app_prefs.dart';
import 'package:epargne_plus/core/update/update_manifest.dart';
import 'package:epargne_plus/core/update/update_platform.dart';
import 'package:epargne_plus/core/update/update_service.dart';
import 'package:epargne_plus/features/update/update_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/harness.dart';

const _pkg = 'com.fasosoft.epargneplus';
final _sha = 'a' * 64;

Map<String, Object?> manifestJson({
  int versionCode = 4,
  String versionName = '1.2.0',
  List<Map<String, Object?>>? apks,
  Object? schema = 1,
}) => {
  'schema': schema,
  'app': _pkg,
  'versionName': versionName,
  'versionCode': versionCode,
  'minSdk': 24,
  'publishedAt': '2027-03-14T09:30:00Z',
  'notes': '• Nouveauté',
  'apks':
      apks ??
      [
        {
          'abi': 'arm64-v8a',
          'url': 'https://github.com/a/b/releases/download/v1.2.0/a.apk',
          'size': 10,
          'sha256': _sha,
        },
        {
          'abi': 'universal',
          'url': 'https://github.com/a/b/releases/download/v1.2.0/u.apk',
          'size': 30,
          'sha256': _sha,
        },
      ],
};

/// Serveur HTTP local (boucle locale) pour éprouver le client réel sans Internet.
class LocalServer {
  late HttpServer server;
  final routes = <String, FutureOr<void> Function(HttpRequest r)>{};
  int hits = 0;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((r) async {
      hits++;
      final h = routes[r.uri.path];
      if (h == null) {
        r.response.statusCode = 404;
      } else {
        await h(r);
      }
      await r.response.close();
    });
  }

  Uri uri(String path) => Uri.parse('http://127.0.0.1:${server.port}$path');
  Future<void> stop() => server.close(force: true);
}

void main() {
  group('Manifeste', () {
    test('analyse valide et choix de l’APK selon l’ABI de l’appareil', () {
      final m = UpdateManifest.parse(manifestJson());
      expect(m.versionCode, 4);
      expect(m.versionName, '1.2.0');
      expect(m.publishedAt, DateTime.utc(2027, 3, 14, 9, 30));
      expect(m.pickFor(['arm64-v8a', 'armeabi-v7a'])!.abi, 'arm64-v8a');
      expect(m.pickFor(['x86_64'])!.abi, 'universal', reason: 'repli sur l’APK universel');
    });

    test('anomalies refusées', () {
      void bad(Map<String, Object?> j) => expect(() => UpdateManifest.parse(j), throwsA(isA<UpdateFormatError>()));
      bad(manifestJson(schema: 2));
      bad(manifestJson(versionName: '1.2'));
      bad(manifestJson(versionCode: 0));
      bad(manifestJson(apks: []));
      bad(
        manifestJson(
          apks: [
            {'abi': 'universal', 'url': 'https://github.com/x.apk', 'size': 10, 'sha256': 'XYZ'},
          ],
        ),
      );
      bad(
        manifestJson(
          apks: [
            {'abi': 'universal', 'url': 'https://github.com/x.apk', 'size': 400 * 1024 * 1024, 'sha256': _sha},
          ],
        ),
      );
      expect(() => UpdateManifest.parse('[]'), throwsA(isA<UpdateFormatError>()));
    });
  });

  group('Service réseau (serveur local)', () {
    late LocalServer srv;
    late Directory tmp;
    setUp(() async {
      srv = LocalServer();
      await srv.start();
      tmp = await Directory.systemTemp.createTemp('maj');
    });
    tearDown(() async {
      await srv.stop();
      await tmp.delete(recursive: true);
    });

    UpdateService service({Uri? manifest, bool Function(Uri)? allowed}) => UpdateService(
      manifestUri: manifest ?? srv.uri('/latest/update.json'),
      isAllowed: allowed ?? (u) => u.host == '127.0.0.1',
      timeout: const Duration(seconds: 3),
    );

    test('manifeste lu après redirection ; absence de version = non publiée', () async {
      srv.routes['/latest/update.json'] = (r) {
        r.response.statusCode = 302;
        r.response.headers.set('location', '/v1.2.0/update.json');
      };
      srv.routes['/v1.2.0/update.json'] = (r) => r.response.write(jsonEncode(manifestJson()));
      final m = await service().fetchManifest();
      expect(m.versionName, '1.2.0');
      await expectLater(service(manifest: srv.uri('/absent.json')).fetchManifest(), throwsA(isA<UpdateNotPublished>()));
    });

    test('redirection vers un hôte non autorisé refusée', () async {
      srv.routes['/latest/update.json'] = (r) {
        r.response.statusCode = 302;
        r.response.headers.set('location', 'https://exemple.com/update.json');
      };
      await expectLater(service().fetchManifest(), throwsA(isA<UpdateIntegrityError>()));
    });

    test('manifeste trop volumineux ou illisible refusé', () async {
      srv.routes['/latest/update.json'] = (r) => r.response.write('x' * (70 * 1024));
      await expectLater(service().fetchManifest(), throwsA(isA<UpdateFormatError>()));
      srv.routes['/latest/update.json'] = (r) => r.response.write('{pas du json');
      await expectLater(service().fetchManifest(), throwsA(isA<UpdateFormatError>()));
    });

    test('hors connexion : erreur réseau explicite', () async {
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = closed.port;
      await closed.close();
      final s = UpdateService(
        manifestUri: Uri.parse('http://127.0.0.1:$port/update.json'),
        isAllowed: (_) => true,
        timeout: const Duration(seconds: 2),
      );
      await expectLater(s.fetchManifest(), throwsA(isA<UpdateNetworkError>()));
    });

    test('téléchargement : progression, taille et SHA-256 vérifiées', () async {
      final bytes = List<int>.generate(200000, (i) => i % 251);
      srv.routes['/a.apk'] = (r) => r.response.add(bytes);
      final apk = UpdateApk(
        abi: 'arm64-v8a',
        url: srv.uri('/a.apk'),
        size: bytes.length,
        sha256: sha256.convert(bytes).toString(),
      );
      final progress = <int>[];
      final f = await service().download(apk, File('${tmp.path}/u/a.apk'), onProgress: (r, _) => progress.add(r));
      expect(await f.readAsBytes(), bytes);
      expect(progress.last, bytes.length);
      expect(File('${tmp.path}/u/a.apk.part').existsSync(), isFalse);
    });

    test('empreinte ou taille fausses : erreur d’intégrité, aucun fichier laissé', () async {
      final bytes = List<int>.filled(1000, 7);
      srv.routes['/a.apk'] = (r) => r.response.add(bytes);
      final target = File('${tmp.path}/a.apk');
      await expectLater(
        service().download(UpdateApk(abi: 'x', url: srv.uri('/a.apk'), size: 1000, sha256: _sha), target),
        throwsA(isA<UpdateIntegrityError>()),
      );
      await expectLater(
        service().download(
          UpdateApk(abi: 'x', url: srv.uri('/a.apk'), size: 999, sha256: sha256.convert(bytes).toString()),
          target,
        ),
        throwsA(isA<UpdateIntegrityError>()),
      );
      expect(tmp.listSync(), isEmpty);
    });

    test('annulation : arrêt propre, fichier partiel supprimé', () async {
      srv.routes['/a.apk'] = (r) async {
        for (var i = 0; i < 50; i++) {
          r.response.add(List<int>.filled(4096, 1));
          await r.response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      };
      final token = UpdateCancelToken();
      await expectLater(
        service().download(
          UpdateApk(abi: 'x', url: srv.uri('/a.apk'), size: 50 * 4096, sha256: _sha),
          File('${tmp.path}/a.apk'),
          cancel: token,
          onProgress: (r, _) {
            if (r > 8192) token.cancel();
          },
        ),
        throwsA(isA<UpdateCancelled>()),
      );
      expect(tmp.listSync(), isEmpty);
    });
  });

  group('Contrôleur', () {
    late FixedClock clock;
    late FakeUpdatePlatform platform;
    late FakeUpdateService svc;
    late ProviderContainer c;

    Future<void> make({Map<String, Object> prefs = const {}, InstalledApp? app, Directory? dir}) async {
      SharedPreferences.setMockInitialValues(prefs);
      final sp = await SharedPreferences.getInstance();
      clock = FixedClock(DateTime(2027, 3, 15, 10));
      platform = FakeUpdatePlatform(
        app:
            app ??
            const InstalledApp(
              supported: true,
              packageName: _pkg,
              versionCode: 3,
              versionName: '1.1.0',
              sdk: 34,
              abis: ['arm64-v8a', 'armeabi-v7a'],
              canInstall: true,
              signers: ['cle-officielle'],
            ),
        apkInfo: const ApkInfo(packageName: _pkg, versionCode: 4, signers: ['cle-officielle']),
        dir: dir,
      );
      svc = FakeUpdateService(UpdateManifest.parse(manifestJson()));
      c = ProviderContainer(
        overrides: [
          sharedPrefsProvider.overrideWithValue(sp),
          clockProvider.overrideWithValue(clock),
          updatePlatformProvider.overrideWithValue(platform),
          updateServiceProvider.overrideWithValue(svc),
        ],
      );
      addTearDown(c.dispose);
    }

    UpdateController ctl() => c.read(updateControllerProvider.notifier);
    UpdateState st() => c.read(updateControllerProvider);

    test('version plus récente : disponible, APK de l’ABI de l’appareil, date de vérification gardée', () async {
      await make();
      await ctl().check();
      expect(st().phase, UpdatePhase.available);
      expect(st().apk!.abi, 'arm64-v8a');
      expect(st().showBanner, isTrue);
      expect(st().lastCheck, clock.now());
      expect(c.read(sharedPrefsProvider).getInt('updateLastCheck'), clock.now().millisecondsSinceEpoch);
    });

    test('même version : à jour ; variante Play : non prise en charge, aucune requête', () async {
      await make();
      svc.manifest = UpdateManifest.parse(manifestJson(versionCode: 3, versionName: '1.1.0'));
      await ctl().check();
      expect(st().phase, UpdatePhase.upToDate);

      await make(app: InstalledApp.unsupported);
      await ctl().check();
      expect(st().phase, UpdatePhase.unsupported);
      expect(svc.fetches, 0);
    });

    test('à chaque ouverture : au plus toutes les 15 minutes, désactivable, échec silencieux', () async {
      await make();
      await ctl().autoCheck();
      await ctl().autoCheck();
      expect(svc.fetches, 1);
      clock.advance(const Duration(minutes: 16));
      await ctl().autoCheck();
      expect(svc.fetches, 2);

      await make(prefs: {'autoUpdateCheck': false});
      await ctl().autoCheck();
      expect(svc.fetches, 0);

      await make();
      svc.error = const UpdateNetworkError('Pas de connexion Internet.');
      await ctl().autoCheck();
      expect(st().phase, UpdatePhase.idle, reason: 'pas d’erreur affichée pour une vérification automatique');
      await ctl().check();
      expect(st().phase, UpdatePhase.error);
      expect(st().message, contains('Pas de connexion'));
    });

    test('téléchargement vérifié puis installation confiée au système', () async {
      await make();
      await ctl().check();
      await ctl().download();
      expect(st().phase, UpdatePhase.ready);
      expect(st().file!.existsSync(), isTrue);
      await ctl().install();
      expect(platform.installs, [st().file!.path]);
    });

    test('fichier déjà complet et vérifié : pas de second téléchargement (données mobiles)', () async {
      final dir = Directory.systemTemp.createTempSync('maj_reprise');
      await make(dir: dir);
      await ctl().check();
      await ctl().download();
      expect(svc.downloads, 1);
      await make(dir: dir);
      await ctl().check();
      await ctl().download();
      expect(st().phase, UpdatePhase.ready);
      expect(svc.downloads, 0);
    });

    test('signature ou paquet différents : refus, fichier supprimé', () async {
      await make();
      platform.apkInfo = const ApkInfo(packageName: _pkg, versionCode: 4, signers: ['autre-cle']);
      await ctl().check();
      await ctl().download();
      expect(st().phase, UpdatePhase.available);
      expect(st().message, contains('Signature différente'));
      expect((await platform.downloadDir()).listSync(), isEmpty);

      platform.apkInfo = const ApkInfo(packageName: 'com.autre.app', versionCode: 4, signers: ['cle-officielle']);
      await ctl().download();
      expect(st().message, contains('ne correspond pas'));
    });

    test('installation non autorisée : explication et ouverture du réglage, sans installer', () async {
      await make();
      await ctl().check();
      await ctl().download();
      platform.app = InstalledApp(
        supported: true,
        packageName: _pkg,
        versionCode: 3,
        versionName: '1.1.0',
        sdk: 34,
        abis: const ['arm64-v8a'],
        canInstall: false,
        signers: const ['cle-officielle'],
      );
      await ctl().install();
      expect(st().needsPermission, isTrue);
      expect(platform.installs, isEmpty);
      await ctl().openInstallSettings();
      expect(platform.settingsOpened, 1);
    });

    test('bannière masquée pour cette version seulement', () async {
      await make();
      await ctl().check();
      await ctl().dismissBanner();
      expect(st().showBanner, isFalse);
      expect(st().hasUpdate, isTrue);
      await make(prefs: {'updateDismissed': 4});
      svc.manifest = UpdateManifest.parse(manifestJson(versionCode: 5, versionName: '1.3.0'));
      await ctl().check();
      expect(st().showBanner, isTrue);
    });
  });
}
