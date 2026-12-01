// The home screen's state follows the hub's real-time channel: camera changes, removals, hub
// status, mode changes, connection state; a refused mode change is put back.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/realtime.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/home/home_controller.dart';

const hubId = 'HUB-1';

class FakeHub extends HubClient {
  FakeHub(RelayApi relay)
      : super(hubId: hubId, pin: 'x', connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})), tokens: HubTokens(relay, sid: 's'));
  bool refuse = false;
  final modeCalls = <String>[];
  @override
  HubPath? get path => HubPath.local;
  @override
  Future<Hub> hub() async => const Hub(id: hubId, name: 'Home', mode: 'away');
  @override
  Future<List<Camera>> cameras() async => const [Camera(id: 'C1', name: 'Front door', online: true)];
  @override
  Future<String> setMode(String mode) async {
    modeCalls.add(mode);
    if (refuse) throw ApiError('FORBIDDEN');
    return mode;
  }
}

class ScriptedRealtime extends HubRealtime {
  ScriptedRealtime(super.client);
  final msgs = StreamController<HubMessage>.broadcast();
  final st = StreamController<RealtimeState>.broadcast();
  @override
  Stream<HubMessage> get messages => msgs.stream;
  @override
  Stream<RealtimeState> get states => st.stream;
  @override
  void start() {}
  @override
  Future<void> dispose() async {}
}

class OneHubRelay extends RelayApi {
  OneHubRelay(AuthService auth) : super(baseUrl: Uri.parse('http://relay.invalid'), auth: auth);
  @override
  Future<List<MyHub>> myHubs() async => const [MyHub(hubId: hubId, name: 'Home', role: 'owner')];
}

void main() {
  late ProviderContainer c;
  late ScriptedRealtime rt;
  late FakeHub hub;

  setUp(() async {
    final store = MemorySecureStore();
    final auth = DevAuthService(store);
    await auth.init();
    await auth.signUp(email: 'p@example.com', password: 'password1', displayName: 'P');
    c = ProviderContainer(overrides: [
      secureStoreProvider.overrideWithValue(store),
      authServiceProvider.overrideWithValue(auth),
      installIdProvider.overrideWithValue('i'),
      relayApiProvider.overrideWith((ref) => OneHubRelay(ref.watch(authServiceProvider))),
      hubClientProvider.overrideWith((ref, id) async => hub = FakeHub(ref.watch(relayApiProvider))),
      hubRealtimeProvider.overrideWith((ref, id) async => rt = ScriptedRealtime(await ref.watch(hubClientProvider(id).future))),
    ]);
    c.listen(homeProvider(hubId), (_, _) {});
    await c.read(homeProvider(hubId).future);
  });
  tearDown(() => c.dispose());

  HomeState s() => c.read(homeProvider(hubId)).requireValue;
  Future<void> send(String type, Map<String, dynamic> data) async {
    rt.msgs.add(HubMessage(type: type, data: data));
    await Future<void>.delayed(Duration.zero);
  }

  test('camera added, changed and removed live', () async {
    await send('camera.updated', {'camera': {'id': 'C2', 'name': 'Gate', 'online': true}});
    expect(s().cameras.map((x) => x.name), ['Front door', 'Gate']);
    await send('camera.updated', {'camera': {'id': 'C1', 'name': 'Front door', 'online': false, 'privacy': true}});
    expect(s().cameras.first.privacy, isTrue);
    expect(s().cameras, hasLength(2), reason: 'an update replaces, not adds');
    await send('camera.removed', {'id': 'C2'});
    expect(s().cameras.map((x) => x.id), ['C1']);
  });

  test('hub status, mode and connection state', () async {
    await send('hub.updated', {'hub': {'id': hubId, 'name': 'Amma house', 'mode': 'away'}});
    expect(s().hub.name, 'Amma house');
    await send('mode.changed', {'mode': 'night'});
    expect(s().hub.mode, 'night');
    rt.st.add(RealtimeState.waiting);
    await Future<void>.delayed(Duration.zero);
    expect(s().live, isFalse, reason: 'shows the data may be stale');
    rt.st.add(RealtimeState.connected);
    await Future<void>.delayed(Duration.zero);
    expect(s().live, isTrue);
  });

  test('mode shows at once; a refused change is put back', () async {
    await c.read(homeProvider(hubId).notifier).setMode('home');
    expect(s().hub.mode, 'home');
    hub.refuse = true;
    await expectLater(c.read(homeProvider(hubId).notifier).setMode('night'), throwsA(isA<ApiError>()));
    expect(s().hub.mode, 'home');
    expect(hub.modeCalls, ['home', 'night']);
    await c.read(homeProvider(hubId).notifier).setMode('home');
    expect(hub.modeCalls, hasLength(2), reason: 'no call when the mode is already set');
  });
}
