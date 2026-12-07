import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../clock.dart';

/// Stockage des secrets (Keystore Android via flutter_secure_storage).
abstract class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureSecretStore implements SecretStore {
  const SecureSecretStore();
  static const _s = FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _s.read(key: key);
  @override
  Future<void> write(String key, String value) => _s.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _s.delete(key: key);
}

class MemorySecretStore implements SecretStore {
  final Map<String, String> data = {};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> delete(String key) async => data.remove(key);
}

abstract class BiometricAuth {
  Future<bool> available();
  Future<bool> authenticate(String reason);
}

class SystemBiometricAuth implements BiometricAuth {
  final _auth = LocalAuthentication();
  @override
  Future<bool> available() async {
    try {
      return await _auth.isDeviceSupported() && await _auth.canCheckBiometrics;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true);
    } on Object {
      return false;
    }
  }
}

sealed class UnlockResult {
  const UnlockResult();
}

class UnlockOk extends UnlockResult {
  const UnlockOk();
}

class UnlockWrong extends UnlockResult {
  const UnlockWrong(this.remainingBeforeDelay);
  final int remainingBeforeDelay;
}

class UnlockLockedOut extends UnlockResult {
  const UnlockLockedOut(this.retryIn);
  final Duration retryIn;
}

/// Verrou local par PIN : dérivation lente et salée (PBKDF2-HMAC-SHA256),
/// comparaison à temps constant, limitation progressive des essais.
/// Aucun PIN ni dérivé n'est journalisé ou écrit dans les préférences.
class LockService {
  LockService({required this.store, required this.clock, this.iterations = 120000});

  final SecretStore store;
  final Clock clock;
  final int iterations;

  static const _kPin = 'pin.v1';
  static const _kFails = 'pin.fails';
  static const _kUntil = 'pin.lockedUntil';
  static const freeAttempts = 5;

  static Future<List<int>> _derive(String pin, List<int> salt, int iterations) async {
    // Calcul hors du fil d'interface.
    return Isolate.run(() async {
      final kdf = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256);
      final key = await kdf.deriveKeyFromPassword(password: pin, nonce: salt);
      return key.extractBytes();
    });
  }

  static bool validPin(String pin) => RegExp(r'^\d{4,8}$').hasMatch(pin);

  Future<bool> hasPin() async => (await store.read(_kPin)) != null;

  Future<void> setPin(String pin) async {
    if (!validPin(pin)) throw ArgumentError('Le code doit contenir 4 à 8 chiffres.');
    final rnd = Random.secure();
    final salt = List<int>.generate(16, (_) => rnd.nextInt(256));
    final hash = await _derive(pin, salt, iterations);
    await store.write(
      _kPin,
      jsonEncode({
        'algo': 'pbkdf2-hmac-sha256',
        'it': iterations,
        'salt': base64Encode(salt),
        'hash': base64Encode(hash),
      }),
    );
    await store.delete(_kFails);
    await store.delete(_kUntil);
  }

  Future<void> clearPin() async {
    await store.delete(_kPin);
    await store.delete(_kFails);
    await store.delete(_kUntil);
  }

  Duration _delayFor(int fails) {
    if (fails < freeAttempts) return Duration.zero;
    final step = fails - freeAttempts; // 30 s, 60 s, 120 s… plafonné à 15 min
    final secs = min(900, 30 * pow(2, step).toInt());
    return Duration(seconds: secs);
  }

  Future<Duration?> lockedOutFor() async {
    final until = int.tryParse(await store.read(_kUntil) ?? '');
    if (until == null) return null;
    final now = clock.now().millisecondsSinceEpoch;
    if (now >= until) return null;
    return Duration(milliseconds: until - now);
  }

  Future<UnlockResult> verify(String pin) async {
    final out = await lockedOutFor();
    if (out != null) return UnlockLockedOut(out);
    final raw = await store.read(_kPin);
    if (raw == null) return const UnlockOk();
    final rec = jsonDecode(raw) as Map<String, dynamic>;
    final salt = base64Decode(rec['salt'] as String);
    final expected = base64Decode(rec['hash'] as String);
    final got = await _derive(pin, salt, rec['it'] as int);
    var diff = expected.length ^ got.length;
    for (var i = 0; i < min(expected.length, got.length); i++) {
      diff |= expected[i] ^ got[i];
    }
    if (diff == 0) {
      await store.delete(_kFails);
      await store.delete(_kUntil);
      return const UnlockOk();
    }
    final fails = (int.tryParse(await store.read(_kFails) ?? '') ?? 0) + 1;
    await store.write(_kFails, '$fails');
    final delay = _delayFor(fails);
    if (delay > Duration.zero) {
      await store.write(_kUntil, '${clock.now().add(delay).millisecondsSinceEpoch}');
      return UnlockLockedOut(delay);
    }
    return UnlockWrong(freeAttempts - fails);
  }
}

/// Verrouillage après inactivité (temps passé en arrière-plan).
class InactivityTracker {
  InactivityTracker(this.clock);
  final Clock clock;
  int? _pausedAt;

  void paused() => _pausedAt = clock.monotonicMs();

  /// Vrai si le délai est dépassé au retour.
  bool resumedShouldLock(Duration timeout) {
    final p = _pausedAt;
    _pausedAt = null;
    if (p == null) return false;
    return clock.monotonicMs() - p >= timeout.inMilliseconds;
  }
}
