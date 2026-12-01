// The live view controller against the Go mock: MJPEG at home, snapshots through the relay
// (no WebRTC plugin in tests), fallback when WebRTC fails, quality, data, snapshot, record,
// pause, the stream limit, and stopping the hub session when the screen goes away.
@Timeout(Duration(seconds: 180))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/features/live/live_controller.dart';
import 'package:sconce/features/live/live_sources.dart';

import 'mock_hub_harness.dart';

class RecordingSaver implements MediaSaver {
  final images = <Uint8List>[];
  final videos = <List<int>>[];
  @override
  Future<void> saveImage(Uint8List jpeg, String name) async => images.add(jpeg);
  @override
  Future<void> saveVideo(String path) async => videos.add(await File(path).readAsBytes());
}

/// Stands in for WebRTC, which needs the phone's native plugin.
class BrokenWebRtc implements LiveSource {
  @override
  String get transport => 'webrtc';
  @override
  Stream<LivePicture> get pictures => const Stream.empty();
  @override
  int get bytesReceived => 0;
  @override
  Future<LiveSession?> start(String quality) => Future.error(StateError('no WebRTC in tests'));
  @override
  Future<void> setMic(bool on) async {}
  @override
  Future<void> setQuality(String quality) async {}
  @override
  Future<void> stop() async {}
}

Future<void> until(bool Function() ok, {Duration timeout = const Duration(seconds: 15)}) async {
  final end = DateTime.now().add(timeout);
  while (!ok()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('condition not met');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late MockHub mock;
  late bool skip;
  late ClaimedHub hub;
  setUpAll(() async {
    skip = !await MockHub.available();
    if (skip) return;
    mock = await MockHub.start();
    hub = await mock.claimWithCamera();
  });
  tearDownAll(() async {
    if (!skip) await mock.stop();
  });

  ProviderContainer container({required bool remote, NetworkKind net = NetworkKind.wifi, RecordingSaver? saver, LiveSourceFactory? factory}) {
    final c = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(AppConfig(
        relayUrl: mock.relay,
        fixedHubs: remote ? {} : {hub.hubId: LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
      )),
      secureStoreProvider.overrideWithValue(hub.store),
      authServiceProvider.overrideWithValue(hub.auth),
      installIdProvider.overrideWithValue('install-live'),
      networkKindProvider.overrideWith((ref) => Stream.value(net)),
      mediaSaverProvider.overrideWithValue(saver ?? RecordingSaver()),
      tempDirProvider.overrideWithValue(() async => Directory.systemTemp),
      liveTimingsProvider.overrideWithValue(const LiveTimings(meterEvery: Duration(milliseconds: 500), clipPollEvery: Duration(milliseconds: 100))),
      liveSourceFactoryProvider.overrideWith((ref) => factory ??
          (client, cameraId, {required remote, required fallback, audio = false}) =>
              fallback || remote ? SnapshotSource(client, cameraId, every: const Duration(milliseconds: 300)) : MjpegSource(client, cameraId)),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  Future<int> liveSessions() async => ((await mock.state())['liveSessions'] as num).toInt();

  test('at home: MJPEG plays, quality, data meter, snapshot, record, pause, stop on leave', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final saver = RecordingSaver();
    final c = container(remote: false, saver: saver);
    final key = (hub.hubId, hub.cameraId);
    final sub = c.listen(liveProvider(key), (_, _) {});
    unawaited(c.read(liveProvider(key).notifier).start());
    LiveViewState s() => c.read(liveProvider(key));

    final started = DateTime.now();
    await until(() => s().status == LiveStatus.playing);
    // Well inside the brief's "about three seconds on Wi-Fi".
    expect(DateTime.now().difference(started), lessThan(const Duration(seconds: 3)));
    expect(s().transport, 'mjpeg');
    expect(s().path, HubPath.local);
    expect(s().quality, 'medium'); // home Wi-Fi default
    expect(s().picture, isA<FramePicture>());
    expect(await liveSessions(), 1);

    await c.read(liveProvider(key).notifier).setQuality('high');
    expect(s().quality, 'high');
    expect(await hub.store.read('live.quality.wifi'), 'high');
    await until(() => (s().measuredKbps ?? 0) > 0);
    expect(s().bytesUsed, greaterThan(0));

    await c.read(liveProvider(key).notifier).saveSnapshot();
    expect(saver.images.single.take(2), [0xff, 0xd8]);

    await c.read(liveProvider(key).notifier).recordClip(seconds: 5);
    expect(utf8.decode(saver.videos.single.sublist(4, 8), allowMalformed: true), 'ftyp');
    expect(s().recording, isFalse);

    await c.read(liveProvider(key).notifier).pause();
    expect(s().status, LiveStatus.paused);
    await until(() => true);
    expect(await liveSessions(), 0);
    await c.read(liveProvider(key).notifier).resume();
    await until(() => s().status == LiveStatus.playing);

    sub.close(); // leaving the screen
    await until(() => false, timeout: const Duration(milliseconds: 300)).catchError((Object _) {});
    expect(await liveSessions(), 0);
    await hub.store.delete('live.quality.wifi');
  });

  test('on mobile data through the relay: starts low; WebRTC failure falls back to pictures', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final c = container(
      remote: true,
      net: NetworkKind.mobile,
      factory: (client, cameraId, {required remote, required fallback, audio = false}) =>
          fallback ? SnapshotSource(client, cameraId, every: const Duration(milliseconds: 300)) : BrokenWebRtc(),
    );
    final key = (hub.hubId, hub.cameraId);
    final sub = c.listen(liveProvider(key), (_, _) {});
    unawaited(c.read(liveProvider(key).notifier).start());
    LiveViewState s() => c.read(liveProvider(key));
    await until(() => s().status == LiveStatus.playing);
    expect(s().transport, 'snapshots');
    expect(s().isSnapshots, isTrue);
    expect(s().path, HubPath.remote);
    expect(s().onMobileData, isTrue);
    expect(s().quality, 'low');
    sub.close();
  });

  test('two views already open: STREAM_BUSY is shown, retry works once one closes', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final c = container(remote: false);
    final client = await c.read(hubClientProvider(hub.hubId).future);
    final a = await client.startLive(hub.cameraId, transport: 'mjpeg');
    final b = await client.startLive(hub.cameraId, transport: 'mjpeg');
    final key = (hub.hubId, hub.cameraId);
    final sub = c.listen(liveProvider(key), (_, _) {});
    unawaited(c.read(liveProvider(key).notifier).start());
    LiveViewState s() => c.read(liveProvider(key));
    await until(() => s().status == LiveStatus.error);
    expect((s().error as dynamic).code, 'STREAM_BUSY');
    await client.stopLive(a.sessionId);
    await c.read(liveProvider(key).notifier).retry();
    await until(() => s().status == LiveStatus.playing);
    await client.stopLive(b.sessionId);
    sub.close();
  });

  test('camera goes offline: the view reports it', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final c = container(remote: false);
    final key = (hub.hubId, hub.cameraId);
    final sub = c.listen(liveProvider(key), (_, _) {});
    unawaited(c.read(liveProvider(key).notifier).start());
    LiveViewState s() => c.read(liveProvider(key));
    await until(() => s().status == LiveStatus.playing);
    await mock.setCamera(hub.cameraId, {'online': false});
    // The hub ends the session; reconnects fail with CAMERA_OFFLINE.
    await until(() => s().status == LiveStatus.error, timeout: const Duration(seconds: 30));
    expect((s().error as dynamic).code, 'CAMERA_OFFLINE');
    await mock.setCamera(hub.cameraId, {'online': true});
    sub.close();
  });
}

