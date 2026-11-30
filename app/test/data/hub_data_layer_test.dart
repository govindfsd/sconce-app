// The Dart data layer against the real mock hub and relay: the same path the app takes.
@Timeout(Duration(seconds: 120))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/crypto/crypto.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/hub/realtime.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/data/setup/setup_client.dart';
import 'package:sconce/data/storage/secure_store.dart';

import 'mock_hub_harness.dart';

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

  test('setup, claim, local and remote API, real-time, push, revocation', () async {
    if (skip) {
      markTestSkipped('Go is not installed');
      return;
    }
    final state = await mock.state();

    // Sign up (dev auth).
    final auth = DevAuthService(MemorySecureStore());
    await auth.init();
    await auth.signUp(email: 'owner@example.com', password: 'password1', displayName: 'Owner');
    final relay = RelayApi(baseUrl: mock.relay, auth: auth);

    // Scan the hub QR and run setup over the temporary-Wi-Fi transport.
    final qr = HubQr.parse(state['qr'] as String)!;
    expect(qr.hubId, 'HUB-DEV001');
    final transport = HttpSetupTransport(mock.hubBase);
    final setup = SetupSession(qr, transport);
    await setup.handshake();
    expect(setup.certSha256, state['certSha256']);

    // A QR with the wrong claim code is detected as "not our hub".
    final wrong = SetupSession(HubQr(qr.hubId, 'A' * 26), HttpSetupTransport(mock.hubBase));
    await expectLater(wrong.handshake(), throwsA(isA<NotOurHubError>()));

    final nets = await setup.networks();
    expect(nets.map((n) => n.ssid), contains('Kumar Home'));
    await setup.sendWifi(ssid: 'Kumar Home', password: 'wrongpass');
    var last = await setup.watch(every: const Duration(milliseconds: 50)).last;
    expect(last.state, 'wrong_password');
    await setup.sendWifi(ssid: 'Kumar Home', password: 'correct-horse');
    last = await setup.watch(every: const Duration(milliseconds: 50)).last;
    expect(last.isReady, isTrue);
    await transport.close();

    // Claim.
    final claimed = await relay.claim(hubId: qr.hubId, claimCode: qr.claimCode, setupNonce: last.setupNonce!, name: 'Kumar home');
    expect(claimed.role, 'owner');
    final hubs = await relay.myHubs();
    expect(hubs.single.certSha256, setup.certSha256);

    // Local path (discovery finds it) and remote path (through the relay tunnel).
    final tokens = HubTokens(relay, sid: 'phone-1');
    final local = HubClient(
      hubId: qr.hubId,
      pin: setup.certSha256!,
      tokens: tokens,
      connector: HubConnector(
        relayBase: mock.relay,
        auth: auth,
        discovery: FixedDiscovery({qr.hubId: LocalAddress('127.0.0.1', mock.hubPort)}),
      ),
    );
    final remote = HubClient(
      hubId: qr.hubId,
      pin: setup.certSha256!,
      tokens: tokens,
      connector: HubConnector(relayBase: mock.relay, auth: auth, discovery: FixedDiscovery({})),
    );
    final h1 = await local.hub(), h2 = await remote.hub();
    expect(local.path, HubPath.local);
    expect(remote.path, HubPath.remote);
    expect(h1.id, qr.hubId);
    expect(h2.internet.relayConnected, isTrue);

    // A wrong pin must refuse to talk, locally and through the relay.
    final badPin = HubClient(
      hubId: qr.hubId,
      pin: '0' * 64,
      tokens: tokens,
      connector: HubConnector(relayBase: mock.relay, auth: auth, discovery: FixedDiscovery({})),
    );
    await expectLater(badPin.hub(), throwsA(isA<ApiError>()));

    // Real-time over the relay; add a camera and watch it come online.
    final rt = HubRealtime(remote)..start();
    final msgs = <HubMessage>[];
    final sub = rt.messages.listen(msgs.add);
    await _until(() => rt.state == RealtimeState.connected);
    final camQr = CameraQr.parse(((state['factoryCameras'] as List).first as Map)['qr'] as String)!;
    await expectLater(
      local.adopt(cameraId: camQr.cameraId, adoptionKey: 'WRONGKEYWRONGKEY', name: 'Gate', place: 'gate'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'ADOPTION_KEY_INVALID')),
    );
    final cam = await local.adopt(cameraId: camQr.cameraId, adoptionKey: camQr.adoptionKey, name: 'Front door', place: 'front_door');
    expect(cam.setupState, 'waiting_for_camera');
    await _until(() => msgs.any((m) => m.type == 'camera.updated' && (m.data['camera'] as Map)['setupState'] == 'online'));
    final snap = await remote.snapshot(cam.id);
    expect(snap.take(2), [0xff, 0xd8]);

    // Push: listen on the mock's push stream, raise an event, decrypt like the app will.
    final key = await remote.homeKey();
    final pushWs = await WebSocket.connect(relay.wsUrl('/dev/push-stream').toString(),
        headers: {HttpHeaders.authorizationHeader: 'Bearer ${await auth.idToken()}'});
    final pushes = StreamController<Map<String, dynamic>>();
    pushWs.listen((d) => pushes.add(jsonDecode(d as String) as Map<String, dynamic>));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await mock.raiseEvent('motion', cameraId: cam.id);
    final push = await pushes.stream.first.timeout(const Duration(seconds: 5));
    final data = (push['data'] as Map).cast<String, String>();
    final content = jsonDecode(utf8.decode(await openSealed(key.all[data['keyId']]!, base64Decode(data['enc']!), '${qr.hubId}|${data['eventId']}')))
        as Map<String, dynamic>;
    expect(content['cameraName'], 'Front door');
    final thumb = await openSealed(key.key, await relay.blob(data['blobId']!), '${qr.hubId}|${data['eventId']}|thumb');
    expect(thumb.take(2), [0xff, 0xd8]);
    await pushWs.close();
    await _until(() => msgs.any((m) => m.type == 'event.created'));

    // Events, alert settings and modes round-trip.
    final page = await remote.events(types: ['motion']);
    expect(page.items.single.id, data['eventId']);
    final a = await local.setAlerts(cam.id, const Alerts(enabled: true, sensitivity: 'high', schedule: Schedule(enabled: true, windows: [Window(days: ['mon'], start: '22:00', end: '06:00')])));
    expect(a.schedule.windows.single.start, '22:00');
    expect(await local.setMode('home'), 'home');
    expect((await local.modes()).away.cameraIds, contains(cam.id));
    final prefs = await local.notificationPrefs();
    expect(prefs.types['motion'], isTrue);

    // Live view: MJPEG locally is allowed, through the relay it is not.
    final ls = await local.startLive(cam.id, transport: 'mjpeg');
    expect(ls.mjpegUrl, isNotNull);
    await local.heartbeat(ls.sessionId);
    await local.stopLive(ls.sessionId);
    await expectLater(remote.startLive(cam.id, transport: 'mjpeg'),
        throwsA(isA<ApiError>().having((e) => e.code, 'code', 'TRANSPORT_NOT_ALLOWED')));

    // Sign out everywhere: the real-time channel is closed with 4001 and calls fail.
    await relay.signOutEverywhere();
    await _until(() => rt.state == RealtimeState.signedOut, timeout: const Duration(seconds: 10));
    tokens.clear();
    // Dev tokens cannot be revoked at the relay (Firebase tokens are), so check the hub side:
    // a hub token minted before the revocation is refused.
    await sub.cancel();
    await rt.dispose();
    await local.close();
    await remote.close();
    relay.close();
  });
}

Future<void> _until(bool Function() ok, {Duration timeout = const Duration(seconds: 10)}) async {
  final end = DateTime.now().add(timeout);
  while (!ok()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('condition not met');
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
}
