// App lock: fingerprint or face, with a 4-digit PIN as fallback. On by default after the first
// sign-in (the person can say "Not now"). The PIN is stored only as a salted PBKDF2 hash in
// the Keychain / Keystore. 5 wrong PINs: wait 30 s. 10 wrong PINs: sign in again.
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/providers.dart';
import '../../data/crypto/crypto.dart';
import '../../data/storage/secure_store.dart';

/// Fingerprint / face. Tests replace it.
abstract class Biometrics {
  Future<bool> available();
  Future<bool> authenticate(String reason);
}

class DeviceBiometrics implements Biometrics {
  final _auth = LocalAuthentication();
  @override
  Future<bool> available() async {
    try {
      return await _auth.isDeviceSupported() && await _auth.canCheckBiometrics && (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true);
    } catch (_) {
      return false;
    }
  }
}

final biometricsProvider = Provider<Biometrics>((ref) => DeviceBiometrics());

/// What a PIN attempt led to.
enum PinResult { ok, wrong, wait, signOut }

class AppLockSettings {
  const AppLockSettings({required this.asked, required this.enabled, required this.biometrics});

  /// The person has seen the "lock the app" screen (and chose either way).
  final bool asked;
  final bool enabled;
  final bool biometrics;
}

class AppLockStore {
  AppLockStore(this._s);
  final SecureStore _s;

  static const _kAsked = 'lock.asked', _kEnabled = 'lock.enabled', _kBio = 'lock.biometrics';
  static const _kHash = 'lock.pin', _kFails = 'lock.fails', _kUntil = 'lock.until';
  static const pinLength = 4;
  static const waitAfter = 5, signOutAfter = 10;
  static const waitFor = Duration(seconds: 30);

  Future<AppLockSettings> settings() async => AppLockSettings(
        asked: await _s.read(_kAsked) == '1',
        enabled: await _s.read(_kEnabled) == '1',
        biometrics: await _s.read(_kBio) == '1',
      );

  Future<void> markAsked() => _s.write(_kAsked, '1');

  static Future<String> _hash(String pin, List<int> salt) async {
    final k = await Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 60000, bits: 256).deriveKey(secretKey: SecretKey(utf8.encode(pin)), nonce: salt);
    return base64Encode(await k.extractBytes());
  }

  /// Turns the lock on with [pin] (and biometrics if available and chosen).
  Future<void> enable(String pin, {required bool biometrics}) async {
    final salt = randomBytes(16);
    await _s.write(_kHash, '${base64Encode(salt)}:${await _hash(pin, salt)}');
    await _s.write(_kBio, biometrics ? '1' : '0');
    await _s.write(_kEnabled, '1');
    await _s.write(_kAsked, '1');
    await _s.delete(_kFails);
    await _s.delete(_kUntil);
  }

  Future<void> disable() async {
    await _s.write(_kEnabled, '0');
    await _s.delete(_kHash);
    await _s.delete(_kFails);
    await _s.delete(_kUntil);
  }

  Future<void> setBiometrics(bool on) => _s.write(_kBio, on ? '1' : '0');

  /// Seconds still to wait before another PIN may be tried, or 0.
  Future<int> waitSeconds() async {
    final until = int.tryParse(await _s.read(_kUntil) ?? '');
    if (until == null) return 0;
    final left = DateTime.fromMillisecondsSinceEpoch(until).difference(clock.now()).inSeconds;
    return left > 0 ? left + 1 : 0;
  }

  Future<PinResult> checkPin(String pin) async {
    if (await waitSeconds() > 0) return PinResult.wait;
    final stored = await _s.read(_kHash);
    if (stored == null) return PinResult.signOut;
    final parts = stored.split(':');
    final ok = bytesEqual(utf8.encode(await _hash(pin, base64Decode(parts[0]))), utf8.encode(parts[1]));
    if (ok) {
      await _s.delete(_kFails);
      await _s.delete(_kUntil);
      return PinResult.ok;
    }
    final fails = (int.tryParse(await _s.read(_kFails) ?? '') ?? 0) + 1;
    await _s.write(_kFails, '$fails');
    if (fails >= signOutAfter) return PinResult.signOut;
    if (fails % waitAfter == 0) {
      await _s.write(_kUntil, '${clock.now().add(waitFor).millisecondsSinceEpoch}');
      return PinResult.wait;
    }
    return PinResult.wrong;
  }

  /// Forget everything (signing out, deleting the account).
  Future<void> clear() async {
    for (final k in [_kAsked, _kEnabled, _kBio, _kHash, _kFails, _kUntil]) {
      await _s.delete(k);
    }
  }
}

final appLockStoreProvider = Provider<AppLockStore>((ref) => AppLockStore(ref.watch(secureStoreProvider)));

/// Whether the lock screen covers the app right now.
class LockState {
  const LockState({required this.settings, required this.locked});
  final AppLockSettings settings;
  final bool locked;
}

class AppLockController extends AsyncNotifier<LockState> {
  DateTime? _hiddenAt;

  /// Locks again after this long in the background.
  static const relockAfter = Duration(minutes: 2);

  @override
  Future<LockState> build() async {
    final user = await ref.watch(authUserProvider.future);
    final s = await ref.read(appLockStoreProvider).settings();
    // Cold start: locked if the lock is on.
    return LockState(settings: s, locked: user != null && s.enabled);
  }

  Future<void> reload({bool? locked}) async {
    final s = await ref.read(appLockStoreProvider).settings();
    state = AsyncData(LockState(settings: s, locked: locked ?? state.value?.locked ?? false));
  }

  void unlock() {
    final cur = state.value;
    if (cur != null) state = AsyncData(LockState(settings: cur.settings, locked: false));
  }

  void appHidden() => _hiddenAt ??= clock.now();

  void appShown() {
    final at = _hiddenAt;
    _hiddenAt = null;
    final cur = state.value;
    if (at == null || cur == null || !cur.settings.enabled) return;
    if (clock.now().difference(at) >= relockAfter) state = AsyncData(LockState(settings: cur.settings, locked: true));
  }
}

final appLockProvider = AsyncNotifierProvider<AppLockController, LockState>(AppLockController.new);
