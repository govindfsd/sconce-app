// Shared providers: configuration, sign-in, relay, hub clients.
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth/auth_service.dart';
import '../data/hub/discovery.dart';
import '../data/hub/hub_client.dart';
import '../data/hub/hub_connection.dart';
import '../data/hub/realtime.dart';
import '../data/models/models.dart';
import '../data/relay/relay_api.dart';
import '../data/storage/secure_store.dart';

/// Build-time configuration (`--dart-define`).
class AppConfig {
  AppConfig({
    required this.relayUrl,
    required this.fixedHubs,
    required this.devAuth,
    required this.useMdns,
    Uri? setupUrl,
    this.setupBluetooth = true,
    this.devCameraProvisioning = true,
  }) : setupUrl = setupUrl ?? Uri.parse('https://192.168.4.1');

  /// RELAY_URL, e.g. http://10.0.2.2:8080 (Android emulator → this computer).
  final Uri relayUrl;

  /// LOCAL_HUBS, e.g. "HUB-DEV001=10.0.2.2:8443": where to find hubs without mDNS.
  final Map<String, LocalAddress> fixedHubs;

  /// AUTH=dev uses dev sign-in against the mock relay; anything else needs Firebase.
  final bool devAuth;
  final bool useMdns;

  /// SETUP_URL: the hub during setup. Real hub on its temporary Wi-Fi: https://192.168.4.1.
  /// Mock on the Android emulator: https://10.0.2.2:8443.
  final Uri setupUrl;

  /// SETUP_BLUETOOTH: try Bluetooth before the temporary Wi-Fi.
  final bool setupBluetooth;

  /// CAMERA_PROVISIONING=dev: pretend the camera received Wi-Fi details (the mock hub
  /// brings it online). Real provisioning waits on the camera firmware.
  final bool devCameraProvisioning;

  factory AppConfig.fromEnvironment() {
    const relay = String.fromEnvironment('RELAY_URL', defaultValue: 'http://10.0.2.2:8080');
    const hubs = String.fromEnvironment('LOCAL_HUBS', defaultValue: 'HUB-DEV001=10.0.2.2:8443');
    const auth = String.fromEnvironment('AUTH', defaultValue: 'dev');
    const setup = String.fromEnvironment('SETUP_URL', defaultValue: 'https://10.0.2.2:8443');
    const ble = bool.fromEnvironment('SETUP_BLUETOOTH', defaultValue: true);
    const cam = String.fromEnvironment('CAMERA_PROVISIONING', defaultValue: 'dev');
    return AppConfig(
      relayUrl: Uri.parse(relay),
      fixedHubs: parseHubs(hubs),
      devAuth: auth == 'dev',
      useMdns: true,
      setupUrl: Uri.parse(setup),
      setupBluetooth: ble,
      devCameraProvisioning: cam == 'dev',
    );
  }

  static Map<String, LocalAddress> parseHubs(String s) {
    final out = <String, LocalAddress>{};
    for (final part in s.split(',')) {
      final kv = part.split('=');
      if (kv.length != 2) continue;
      final hp = kv[1].split(':');
      final port = hp.length == 2 ? int.tryParse(hp[1]) : null;
      if (port != null) out[kv[0].trim()] = LocalAddress(hp[0].trim(), port);
    }
    return out;
  }
}

/// Overridden in main() and tests.
final appConfigProvider = Provider<AppConfig>((ref) => throw UnimplementedError('override appConfigProvider'));
final secureStoreProvider = Provider<SecureStore>((ref) => throw UnimplementedError('override secureStoreProvider'));
final authServiceProvider = Provider<AuthService>((ref) => throw UnimplementedError('override authServiceProvider'));

/// One ID per app install; the hub uses it to end only this phone's sessions.
final installIdProvider = Provider<String>((ref) => throw UnimplementedError('override installIdProvider'));

/// The signed-in user, or null.
final authUserProvider = StreamProvider<AppUser?>((ref) async* {
  final auth = ref.watch(authServiceProvider);
  yield auth.currentUser;
  yield* auth.changes;
});

final relayApiProvider = Provider<RelayApi>((ref) {
  final api = RelayApi(baseUrl: ref.watch(appConfigProvider).relayUrl, auth: ref.watch(authServiceProvider));
  ref.onDispose(api.close);
  return api;
});

/// Hubs this account belongs to. Refetched when the user changes.
final myHubsProvider = FutureProvider<List<MyHub>>((ref) async {
  final user = await ref.watch(authUserProvider.future);
  if (user == null) return const [];
  return ref.watch(relayApiProvider).myHubs();
});

final hubTokensProvider = Provider<HubTokens>((ref) {
  ref.watch(authUserProvider);
  return HubTokens(ref.watch(relayApiProvider), sid: ref.watch(installIdProvider));
});

final hubConnectorProvider = Provider<HubConnector>((ref) {
  final cfg = ref.watch(appConfigProvider);
  return HubConnector(
    relayBase: cfg.relayUrl,
    auth: ref.watch(authServiceProvider),
    discovery: CombinedDiscovery(cfg.fixedHubs, cfg.useMdns ? MdnsDiscovery() : null),
  );
});

/// Pinned certificate fingerprints, saved at setup (or from an invite link).
class PinStore {
  PinStore(this._store);
  final SecureStore _store;
  Future<String?> get(String hubId) => _store.read('pin.$hubId');
  Future<void> set(String hubId, String sha) => _store.write('pin.$hubId', sha);
  Future<void> clear(String hubId) => _store.delete('pin.$hubId');
}

final pinStoreProvider = Provider<PinStore>((ref) => PinStore(ref.watch(secureStoreProvider)));

/// A client for one hub. The pin saved on this phone wins; otherwise the relay's copy is
/// trusted on first use and saved (contract section 5.2, open item 6).
final hubClientProvider = FutureProvider.family<HubClient, String>((ref, hubId) async {
  final pins = ref.watch(pinStoreProvider);
  var pin = await pins.get(hubId);
  if (pin == null) {
    final hubs = await ref.watch(myHubsProvider.future);
    final h = hubs.where((h) => h.hubId == hubId).firstOrNull;
    if (h == null || h.certSha256.isEmpty) throw StateError('unknown hub $hubId');
    pin = h.certSha256;
    await pins.set(hubId, pin);
  }
  final client = HubClient(hubId: hubId, pin: pin, connector: ref.watch(hubConnectorProvider), tokens: ref.watch(hubTokensProvider));
  ref.onDispose(client.close);
  return client;
});

/// One real-time connection per hub, shared by every screen that listens (home, events).
/// Closes when nothing listens any more.
final hubRealtimeProvider = FutureProvider.autoDispose.family<HubRealtime, String>((ref, hubId) async {
  final client = await ref.watch(hubClientProvider(hubId).future);
  final rt = HubRealtime(client)..start();
  ref.onDispose(rt.dispose);
  return rt;
});

/// The app-wide provider container, for work that must finish even if the screen that started
/// it closes meanwhile (a widget's own `ref` stops working once the widget is gone). Take it
/// before the first `await`.
extension AppContainer on WidgetRef {
  ProviderContainer get app => ProviderScope.containerOf(this as BuildContext, listen: false);
}
