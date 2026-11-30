// The real onboarding controllers against the Go mock: scan → temporary Wi-Fi → wrong password
// → right password → claim → name → add camera → name it → aim (MJPEG) → allow notifications.
@Timeout(Duration(seconds: 120))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/mjpeg.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/onboarding/camera_setup_controller.dart';
import 'package:sconce/features/onboarding/hub_setup_controller.dart';
import 'package:sconce/features/onboarding/onboarding_providers.dart';
import 'package:sconce/features/onboarding/setup_platform.dart';

import '../fakes.dart';
import 'mock_hub_harness.dart';

Future<void> until(bool Function() ok, {Duration timeout = const Duration(seconds: 20)}) async {
  final end = DateTime.now().add(timeout);
  while (!ok()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('condition not met');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late MockHub mock;
  late bool skip;
  setUpAll(() async {
    skip = !await MockHub.available();
    if (!skip) mock = await MockHub.start();
  });
  tearDownAll(() async {
    if (!skip) await mock.stop();
  });

  test('hub and camera onboarding end to end', () async {
    if (skip) {
      markTestSkipped('Go is not installed');
      return;
    }
    final state = await mock.state();
    final store = MemorySecureStore();
    final auth = DevAuthService(store);
    await auth.init();
    await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
    final gate = FakePermissionGate();

    final container = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(AppConfig(
        relayUrl: mock.relay,
        fixedHubs: {'HUB-DEV001': LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
        setupUrl: mock.hubBase,
        setupBluetooth: false,
      )),
      secureStoreProvider.overrideWithValue(store),
      authServiceProvider.overrideWithValue(auth),
      installIdProvider.overrideWithValue('install-1'),
      permissionGateProvider.overrideWithValue(gate),
      setupTimingsProvider.overrideWithValue(const SetupTimings(
        statusEvery: Duration(milliseconds: 50),
        claimRetryEvery: Duration(milliseconds: 200),
        cameraPollEvery: Duration(milliseconds: 100),
      )),
    ]);
    addTearDown(container.dispose);

    // ---- hub ----
    final hubSub = container.listen(hubSetupProvider, (_, _) {});
    final hub = container.read(hubSetupProvider.notifier);
    HubSetupState s() => container.read(hubSetupProvider);

    hub.scanned('not a code');
    expect(s().failure, HubFailure.invalidCode);
    hub.scanned(state['qr'] as String);
    expect(s().step, HubStep.findHub);

    await hub.findHub(bluetoothAllowed: false);
    expect(s().step, HubStep.tempWifi);
    expect(s().tempSsid, state['softApSsid']);
    expect(s().tempPassword, state['softApPassword']);

    await hub.useTempWifi();
    expect(s().step, HubStep.chooseWifi);
    expect(s().networks.map((n) => n.ssid), contains('Kumar Home'));

    await hub.connect(ssid: 'Kumar Home', password: 'wrongpass');
    expect(s().failure, HubFailure.wrongPassword);
    hub.changeWifi();
    expect(s().step, HubStep.chooseWifi);

    await hub.connect(ssid: 'Kumar Home', password: 'correct-horse');
    expect(s().failure, isNull);
    expect(s().step, HubStep.ready);
    expect(await container.read(pinStoreProvider).get('HUB-DEV001'), state['certSha256']);

    final hubId = await hub.finish('Kumar home');
    expect(hubId, 'HUB-DEV001');
    final hubs = await container.read(myHubsProvider.future);
    expect(hubs.single.name, 'Kumar home');
    expect(hubs.single.role, 'owner');
    hubSub.close();

    // ---- camera ----
    final camSub = container.listen(cameraSetupProvider(hubId), (_, _) {});
    final cam = container.read(cameraSetupProvider(hubId).notifier);
    CameraSetupState c() => container.read(cameraSetupProvider(hubId));
    final factory = (state['factoryCameras'] as List).cast<Map<String, dynamic>>();

    await cam.scanned('sconce://cam?v=1&id=${factory[0]['id']}&k=WRONGWRONGWRONGWRONG');
    expect(c().failure, CameraFailure.wrongCode);

    await cam.scanned(factory[0]['qr'] as String);
    await until(() => c().step == CameraStep.name || c().failure != null);
    expect(c().failure, isNull);
    expect(c().firstCamera, isTrue);
    expect(c().camera!.name, 'Front door'); // suggested for the first camera

    await cam.saveName(name: 'Main gate', place: 'gate');
    expect(c().step, CameraStep.aim);
    expect(c().camera!.name, 'Main gate');

    // Aim: the MJPEG preview path, as LivePreview runs it.
    final client = await container.read(hubClientProvider(hubId).future);
    await client.endpoint();
    expect(client.path, HubPath.local);
    final live = await client.startLive(c().camera!.id, transport: 'mjpeg', quality: 'medium');
    final res = await client.send('GET', live.mjpegUrl!.replaceFirst('/api/v1', ''));
    final frames = await res.transform(const MjpegDecoder()).take(3).toList();
    expect(frames.length, 3);
    expect(frames.first.take(2), [0xff, 0xd8]);
    await client.stopLive(live.sessionId);

    // First camera: asks for notifications, then registers the phone for pushes.
    await cam.aimed();
    expect(c().step, CameraStep.notify);
    await cam.notifications(allow: true);
    expect(gate.requested, contains(AppPermission.notifications));
    expect(c().step, CameraStep.done);
    camSub.close();

    // The phone is registered: an event now produces a push for it.
    await mock.raiseEvent('motion');
    final pushes = await _pushes(mock, auth);
    expect(pushes.any((p) => p['deviceId'] == 'install-1'), isTrue);
  });
}

Future<List<Map<String, dynamic>>> _pushes(MockHub mock, AuthService auth) async {
  final uid = auth.currentUser!.uid;
  final c = HttpClient();
  try {
    for (var i = 0; i < 50; i++) {
      final req = await c.getUrl(mock.debug.resolve('/debug/relay/pushes?uid=$uid'));
      final body = jsonDecode(await utf8.decodeStream(await req.close())) as Map<String, dynamic>;
      final items = (body['items'] as List).cast<Map<String, dynamic>>();
      if (items.isNotEmpty) return items;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return const [];
  } finally {
    c.close(force: true);
  }
}
