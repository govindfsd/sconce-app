// Events against the Go mock: paging, filters, live inserts, important, delete, the clip
// gateway the video player uses (with seeking), and storage.
@Timeout(Duration(seconds: 180))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/features/events/events_controller.dart';

import 'mock_hub_harness.dart';

Future<void> until(bool Function() ok, {Duration timeout = const Duration(seconds: 15)}) async {
  final end = DateTime.now().add(timeout);
  while (!ok()) {
    if (DateTime.now().isAfter(end)) throw TimeoutException('condition not met');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

Future<({int status, List<int> body, HttpHeaders headers})> get(Uri url, {String? range}) async {
  final c = HttpClient();
  try {
    final req = await c.getUrl(url);
    if (range != null) req.headers.set(HttpHeaders.rangeHeader, range);
    final res = await req.close();
    final body = await res.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
    return (status: res.statusCode, body: body, headers: res.headers);
  } finally {
    c.close(force: true);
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
    // 40 movements, then the hub on backup power (and back), then one recording.
    for (var i = 0; i < 40; i++) {
      await mock.raiseEvent('motion', cameraId: hub.cameraId);
    }
    await mock.raiseEvent('hub_on_battery');
    await mock.raiseEvent('tamper', cameraId: hub.cameraId);
  });
  tearDownAll(() async {
    if (!skip) await mock.stop();
  });

  test('paging, filters, live inserts, important, delete, clip gateway, storage', () async {
    if (skip) return markTestSkipped('Go is not installed');
    final c = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(AppConfig(
        relayUrl: mock.relay,
        fixedHubs: {hub.hubId: LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
      )),
      secureStoreProvider.overrideWithValue(hub.store),
      authServiceProvider.overrideWithValue(hub.auth),
      installIdProvider.overrideWithValue('install-events'),
    ]);
    addTearDown(c.dispose);
    final p = eventsProvider(hub.hubId);
    final sub = c.listen(p, (_, _) {});
    addTearDown(sub.close);
    EventsState s() => c.read(p).requireValue;
    await c.read(p.future);

    // First page, newest first; then the rest without duplicates.
    expect(s().items.length, EventsController.pageSize);
    expect(s().hasMore, isTrue);
    expect(s().items.first.type, 'tamper');
    expect(s().cameras[hub.cameraId], 'Front door');
    expect(s().role, 'owner');
    for (var i = 1; i < s().items.length; i++) {
      expect(s().items[i - 1].seq, greaterThan(s().items[i].seq));
    }
    await c.read(p.notifier).loadMore();
    expect(s().items.length, 42);
    expect(s().items.map((e) => e.id).toSet().length, 42);
    expect(s().hasMore, isFalse);

    // Filters, all applied by the hub.
    await c.read(p.notifier).setFilter(const EventFilter(group: TypeGroup.hub));
    expect(s().items.map((e) => e.type), ['hub_on_battery']);
    await c.read(p.notifier).setFilter(const EventFilter(group: TypeGroup.camera));
    expect(s().items.map((e) => e.type), ['tamper']);
    await c.read(p.notifier).setFilter(const EventFilter(range: DayRange.yesterday));
    expect(s().items, isEmpty);
    await c.read(p.notifier).setFilter(const EventFilter(range: DayRange.today));
    expect(s().items.length, EventsController.pageSize);

    // A new event arrives over the real-time channel: it appears at the top if it matches.
    await c.read(p.notifier).setFilter(EventFilter(cameraId: hub.cameraId, group: TypeGroup.motion));
    final before = s().items.first.id;
    await mock.raiseEvent('motion', cameraId: hub.cameraId);
    await until(() => s().items.first.id != before);
    expect(s().items.first.type, 'motion');
    await mock.raiseEvent('hub_on_battery'); // does not match this filter
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(s().items.where((e) => e.type == 'hub_on_battery'), isEmpty);

    // Important: shows at once, is kept by the hub, and the "important" filter finds it.
    final target = s().items.first.id;
    await c.read(p.notifier).setImportant(target, true);
    expect(s().items.first.important, isTrue);
    await c.read(p.notifier).setFilter(const EventFilter(importantOnly: true));
    expect(s().items.map((e) => e.id), [target]);

    // Delete: gone from the list and from the hub.
    await c.read(p.notifier).delete(target);
    expect(s().items, isEmpty);
    final client = await c.read(hubClientProvider(hub.hubId).future);
    await expectLater(client.event(target), throwsA(isA<ApiError>().having((e) => e.code, 'code', 'NOT_FOUND')));

    // The clip gateway: what the phone's video player fetches, with seeking.
    await c.read(p.notifier).setFilter(const EventFilter());
    final withClip = s().items.firstWhere((e) => e.clip.available);
    // Kept alive while something listens, as the clip screen does.
    final gwSub = c.listen(clipGatewayProvider(hub.hubId), (_, _) {});
    addTearDown(gwSub.close);
    final gw = await c.read(clipGatewayProvider(hub.hubId).future);
    final full = await get(gw.clipUrl(withClip.id));
    expect(full.status, 200);
    expect(utf8.decode(full.body.sublist(4, 8)), 'ftyp');
    expect(full.headers.contentType?.mimeType, 'video/mp4');
    final part = await get(gw.clipUrl(withClip.id), range: 'bytes=100-199');
    expect(part.status, 206);
    expect(part.body, full.body.sublist(100, 200));
    expect(part.headers.value(HttpHeaders.contentRangeHeader), startsWith('bytes 100-199/'));
    // Other apps on the phone cannot use the port without the secret.
    final wrong = gw.clipUrl(withClip.id).replace(path: '/nope/clip/${withClip.id}');
    expect((await get(wrong)).status, 404);

    // Thumbnails and storage.
    final thumb = await c.read(thumbnailProvider((hub.hubId, withClip.id)).future);
    expect(thumb.take(2), [0xff, 0xd8]);
    final storage = await c.read(storageProvider(hub.hubId).future);
    expect(storage.retention.estimatedDays, isNotNull);
    expect(storage.policy.cleanupAtPercent, 90);
    expect(storage.usedBytes, greaterThan(0));
  });
}
