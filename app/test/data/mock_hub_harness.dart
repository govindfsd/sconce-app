// Starts the Go mock hub (../mock_hub) on free ports for data-layer tests.
// Skips the tests when Go is not installed.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/data/setup/setup_client.dart';
import 'package:sconce/data/storage/secure_store.dart';

class MockHub {
  MockHub._(this._proc, this.hubPort, this.relayPort, this.debugPort, this._dir);

  final Process _proc;
  final int hubPort, relayPort, debugPort;
  final Directory _dir;

  Uri get relay => Uri.parse('http://127.0.0.1:$relayPort');
  Uri get hubBase => Uri.parse('https://127.0.0.1:$hubPort');
  Uri get debug => Uri.parse('http://127.0.0.1:$debugPort');

  static String? _binary;

  static Future<bool> available() async {
    try {
      return (await Process.run('go', ['version'])).exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  static Future<int> _freePort() async {
    final s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final p = s.port;
    await s.close();
    return p;
  }

  static Future<MockHub> start() async {
    final dir = await Directory.systemTemp.createTemp('sconce-mock-');
    if (_binary == null) {
      final out = '${Directory.systemTemp.path}/sconce-mockhub-test';
      final build = await Process.run('go', ['build', '-o', out, '.'], workingDirectory: '../mock_hub');
      if (build.exitCode != 0) throw StateError('go build failed: ${build.stderr}');
      _binary = out;
    }
    final hub = await _freePort(), relay = await _freePort(), debug = await _freePort();
    final proc = await Process.start(_binary!, [
      '-data', dir.path,
      '-seed', 'dart-test',
      '-hub-addr', '127.0.0.1:$hub',
      '-relay-addr', '127.0.0.1:$relay',
      '-debug-addr', '127.0.0.1:$debug',
      '-public-host', '127.0.0.1',
      '-mdns=false',
      '-event-interval', '0',
      '-ice', '',
      '-setup-step-delay', '30ms',
      '-adopt-delay', '200ms',
    ]);
    unawaited(proc.stdout.drain<void>());
    unawaited(proc.stderr.drain<void>());
    final m = MockHub._(proc, hub, relay, debug, dir);
    final end = DateTime.now().add(const Duration(seconds: 20));
    while (DateTime.now().isBefore(end)) {
      try {
        await m.state();
        return m;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
    await m.stop();
    throw StateError('mock hub did not start');
  }

  Future<Map<String, dynamic>> _debug(String method, String path, [Object? body]) async {
    final c = HttpClient();
    try {
      final req = await c.openUrl(method, debug.resolve(path));
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(jsonEncode(body)));
      }
      final res = await req.close();
      final text = await utf8.decodeStream(res);
      if (res.statusCode >= 300) throw StateError('$path: ${res.statusCode} $text');
      return text.isEmpty ? {} : jsonDecode(text) as Map<String, dynamic>;
    } finally {
      c.close(force: true);
    }
  }

  Future<Map<String, dynamic>> state() => _debug('GET', '/debug/state');
  Future<Map<String, dynamic>> raiseEvent(String type, {String? cameraId}) =>
      _debug('POST', '/debug/events', {'type': type, 'cameraId': ?cameraId});
  Future<Map<String, dynamic>> setCamera(String id, Map<String, Object?> body) => _debug('POST', '/debug/cameras/$id', body);

  Future<void> stop() async {
    _proc.kill();
    await _proc.exitCode.timeout(const Duration(seconds: 5), onTimeout: () => -1);
    try {
      await _dir.delete(recursive: true);
    } catch (_) {}
  }
}

/// A claimed hub with one online camera, ready for feature tests.
class ClaimedHub {
  ClaimedHub(this.auth, this.store, this.hubId, this.pin, this.cameraId);
  final DevAuthService auth;
  final MemorySecureStore store;
  final String hubId, pin, cameraId;
}

extension MockHubSetup on MockHub {
  Future<ClaimedHub> claimWithCamera({String email = 'owner@example.com'}) async {
    final st = await state();
    final store = MemorySecureStore();
    final auth = DevAuthService(store);
    await auth.init();
    await auth.signUp(email: email, password: 'password1', displayName: 'Owner');
    final relay = RelayApi(baseUrl: this.relay, auth: auth);
    final qr = HubQr.parse(st['qr'] as String)!;
    final t = HttpSetupTransport(hubBase);
    final s = SetupSession(qr, t);
    await s.handshake();
    await s.sendWifi(ssid: 'Kumar Home', password: 'correct-horse');
    final done = await s.watch(every: const Duration(milliseconds: 50)).last;
    await t.close();
    await relay.claim(hubId: qr.hubId, claimCode: qr.claimCode, setupNonce: done.setupNonce!, name: 'Home');
    await store.write('pin.${qr.hubId}', s.certSha256!);
    final client = HubClient(
      hubId: qr.hubId,
      pin: s.certSha256!,
      tokens: HubTokens(relay, sid: 'setup'),
      connector: HubConnector(relayBase: this.relay, auth: auth, discovery: FixedDiscovery({qr.hubId: LocalAddress('127.0.0.1', hubPort)})),
    );
    final camQr = CameraQr.parse(((st['factoryCameras'] as List).first as Map)['qr'] as String)!;
    await client.adopt(cameraId: camQr.cameraId, adoptionKey: camQr.adoptionKey, name: 'Front door', place: 'front_door');
    for (var i = 0; i < 100; i++) {
      if ((await client.camera(camQr.cameraId)).online) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await client.close();
    relay.close();
    return ClaimedHub(auth, store, qr.hubId, s.certSha256!, camQr.cameraId);
  }
}
