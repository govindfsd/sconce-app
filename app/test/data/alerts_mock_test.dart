// "Change alert settings and see them take effect" (brief, Phase 1 done): every setting,
// changed through the app's own controllers, changes which pushes the mock hub sends.
@Timeout(Duration(seconds: 180))
library;

import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/rules/rules.dart' show allDays;
import 'package:sconce/features/alerts/alerts_controller.dart';

import 'mock_hub_harness.dart';

/// "HH:MM" in India time, [minutes] from now.
String indiaClock(int minutes) {
  final t = clock.now().toUtc().add(const Duration(hours: 5, minutes: 30)).add(Duration(minutes: minutes));
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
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

  test('each alert setting changes which pushes arrive', () async {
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
      installIdProvider.overrideWithValue('install-alerts'),
    ]);
    addTearDown(c.dispose);
    await c.read(relayApiProvider).registerDevice(deviceId: 'install-alerts', fcmToken: 'dev-install-alerts', platform: 'android');

    final uid = hub.auth.currentUser!.uid;
    Future<int> pushCount() async {
      final http = HttpClient();
      try {
        final req = await http.getUrl(mock.debug.resolve('/debug/relay/pushes?uid=$uid'));
        return ((jsonDecode(await utf8.decodeStream(await req.close())) as Map)['items'] as List).length;
      } finally {
        http.close(force: true);
      }
    }

    /// Raises [type] and reports whether a push arrived for this account.
    Future<bool> alerts(String type) async {
      final before = await pushCount();
      await mock.raiseEvent(type, cameraId: hub.cameraId);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return await pushCount() > before;
    }

    final notif = notificationsProvider(hub.hubId);
    final cam = cameraAlertsProvider((hub.hubId, hub.cameraId));
    final modes = modesProvider(hub.hubId);
    final subs = [c.listen(notif, (_, _) {}), c.listen(cam, (_, _) {}), c.listen(modes, (_, _) {})];
    addTearDown(() {
      for (final s in subs) {
        s.close();
      }
    });
    await c.read(notif.future);
    await c.read(cam.future);
    await c.read(modes.future);
    AlertStatus status() => c.read(cam).requireValue.status(clock.now());

    // Starting point: Away mode, camera chosen for Away, alerts on.
    expect(status(), isA<AlertsOn>());
    expect(await alerts('motion'), isTrue);

    // Notification types are per person.
    await c.read(notif.notifier).setType('motion', false);
    expect(await alerts('motion'), isFalse);
    expect(await alerts('tamper'), isTrue);
    await c.read(notif.notifier).setType('motion', true);

    // Quiet hours around now: movement is quiet, a camera being covered is not.
    await c.read(notif.notifier).setQuietHours(QuietHours(enabled: true, start: indiaClock(-60), end: indiaClock(60)));
    expect(await alerts('motion'), isFalse);
    expect(await alerts('tamper'), isTrue);
    await c.read(notif.notifier).setQuietHours(const QuietHours(enabled: false));
    expect(await alerts('motion'), isTrue);

    // This camera's alerts off.
    await c.read(cam.notifier).setEnabled(false);
    expect(status(), isA<AlertsSwitchedOff>());
    expect(await alerts('motion'), isFalse);
    await c.read(cam.notifier).setEnabled(true);

    // A schedule that does not include now.
    await c.read(cam.notifier).setSchedule(Schedule(enabled: true, windows: [Window(days: allDays, start: indiaClock(120), end: indiaClock(180))]));
    expect(status(), isA<OutsideSchedule>());
    expect(await alerts('motion'), isFalse);
    await c.read(cam.notifier).setSchedule(const Schedule());

    // Snooze, for this person.
    await c.read(cam.notifier).snooze(30);
    expect(status(), isA<SnoozedUntil>());
    expect(await alerts('motion'), isFalse);
    await c.read(cam.notifier).snooze(0);
    expect(status(), isA<AlertsOn>());

    // Not chosen for the current mode.
    await c.read(modes.notifier).setCamera('away', hub.cameraId, false);
    await Future<void>.delayed(const Duration(milliseconds: 300)); // real-time refresh of the camera screen
    await c.read(cam.future);
    expect(status(), isA<NotInMode>());
    expect(await alerts('motion'), isFalse);
    // Camera offline still alerts: it needs no arming.
    await mock.setCamera(hub.cameraId, {'online': false});
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await mock.setCamera(hub.cameraId, {'online': true});
    await c.read(modes.notifier).setCamera('away', hub.cameraId, true);
    expect(await alerts('motion'), isTrue);

    // What the hub stored matches what the screens show.
    final client = await c.read(hubClientProvider(hub.hubId).future);
    expect((await client.modes()).away.cameraIds, [hub.cameraId]);
    expect((await client.notificationPrefs()).types['motion'], isTrue);
    expect((await client.alerts(hub.cameraId)).schedule.enabled, isFalse);
  });
}
