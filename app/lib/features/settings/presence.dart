// Arming by location, the phone's part (contract 7.12). The home's position is kept on this
// phone only; the operating system watches a circle around it, even when the app is closed,
// and the phone tells the relay "away" or "home". Nothing else leaves the phone.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:native_geofence/native_geofence.dart';

import '../../app/providers.dart';
import '../../data/auth/auth_service.dart';
import '../../data/auth/firebase_auth_service.dart';
import '../../data/auth/firebase_config.dart';
import '../../data/relay/relay_api.dart';
import '../../data/storage/secure_store.dart';

const homeRadiusMeters = 150.0;

String _fenceId(String hubId) => 'home-$hubId';
String _homeKey(String hubId) => 'presence.home.$hubId';

/// Watches this phone leaving and arriving home for one hub.
abstract class PresenceWatcher {
  /// Remembers the current position as home and starts watching. Call while at home, after the
  /// location permissions were granted.
  Future<void> start(String hubId);
  Future<void> stop(String hubId);
  Future<bool> isOn(String hubId);
}

class PlatformPresenceWatcher implements PresenceWatcher {
  PlatformPresenceWatcher(this._store, this._relay, this._deviceId);
  final SecureStore _store;
  final RelayApi _relay;
  final String _deviceId;

  @override
  Future<bool> isOn(String hubId) async => await _store.read(_homeKey(hubId)) != null;

  @override
  Future<void> start(String hubId) async {
    final here = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
    try {
      await _watch(hubId, here);
    } catch (_) {
      // Half set up is worse than off: undo, so the switch shows the truth.
      try {
        await NativeGeofenceManager.instance.removeGeofenceById(_fenceId(hubId));
      } catch (_) {}
      await _store.delete(_homeKey(hubId));
      rethrow;
    }
  }

  Future<void> _watch(String hubId, Position here) async {
    await NativeGeofenceManager.instance.initialize();
    await NativeGeofenceManager.instance.createGeofence(
      Geofence(
        id: _fenceId(hubId),
        location: Location(latitude: here.latitude, longitude: here.longitude),
        radiusMeters: homeRadiusMeters,
        triggers: {GeofenceEvent.enter, GeofenceEvent.exit},
        iosSettings: const IosGeofenceSettings(initialTrigger: false),
        androidSettings: const AndroidGeofenceSettings(initialTriggers: {}, loiteringDelay: Duration(minutes: 1)),
      ),
      presenceCallback,
    );
    await _relay.setPresence(hubId, deviceId: _deviceId, state: 'home');
    // Remembered only once everything worked (isOn reads this).
    await _store.write(_homeKey(hubId), jsonEncode({'lat': here.latitude, 'lng': here.longitude}));
  }

  @override
  Future<void> stop(String hubId) async {
    try {
      await NativeGeofenceManager.instance.removeGeofenceById(_fenceId(hubId));
    } catch (_) {}
    await _store.delete(_homeKey(hubId));
    try {
      await _relay.setPresence(hubId, deviceId: _deviceId, state: 'off');
    } catch (_) {
      // The hub ignores a phone it does not hear from again only after "off"; retried next time.
    }
  }
}

final presenceWatcherProvider = Provider<PresenceWatcher>(
  (ref) => PlatformPresenceWatcher(ref.watch(secureStoreProvider), ref.watch(relayApiProvider), ref.watch(installIdProvider)),
);

/// Runs in the background when the phone crosses the circle (the app may be closed).
@pragma('vm:entry-point')
Future<void> presenceCallback(GeofenceCallbackParams params) async {
  final state = switch (params.event) { GeofenceEvent.exit => 'away', GeofenceEvent.enter => 'home', _ => null };
  if (state == null) return;
  final config = AppConfig.fromEnvironment();
  final store = DeviceSecureStore();
  final deviceId = await store.read('install_id');
  if (deviceId == null) return;
  final AuthService auth;
  if (config.devAuth) {
    final dev = DevAuthService(store);
    await dev.init();
    auth = dev;
  } else {
    await FirebaseConfig.init();
    auth = FirebaseAuthService();
  }
  if (auth.currentUser == null) return; // signed out: say nothing
  final relay = RelayApi(baseUrl: config.relayUrl, auth: auth);
  try {
    for (final f in params.geofences) {
      if (!f.id.startsWith('home-')) continue;
      await relay.setPresence(f.id.substring(5), deviceId: deviceId, state: state).timeout(const Duration(seconds: 20));
    }
  } catch (_) {
    // No connection right now: the next crossing reports again.
  } finally {
    relay.close();
  }
}
