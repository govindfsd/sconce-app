// The phone test plan (docs/phone-test-plan.md), run here through the real screens against the
// real Go mock hub and relay over the network. Only the phone's own hardware is stood in for:
// camera scanning, permission dialogs, the microphone, location and the photo library.
@Timeout(Duration(minutes: 8))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/app.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/app/router.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/features/home/shortcuts.dart';
import 'package:sconce/features/live/live_controller.dart' show MediaSaver, mediaSaverProvider, tempDirProvider;
import 'package:sconce/features/settings/messages_screen.dart';
import 'package:sconce/features/settings/presence.dart';

import '../data/mock_hub_harness.dart';
import 'e2e_flow.dart';

class Saver implements MediaSaver {
  final videos = <List<int>>[];
  @override
  Future<void> saveImage(Uint8List jpeg, String name) async {}
  @override
  Future<void> saveVideo(String path) async => videos.add(File(path).readAsBytesSync());
}

class Recorder implements MessageRecorder {
  @override
  Future<void> start() async {}
  @override
  Future<({Uint8List audio, double seconds})?> stop() async => (audio: Uint8List.fromList(List.filled(2000, 7)), seconds: 4.0);
  @override
  Future<void> dispose() async {}
}

class Silent implements AudioPreview {
  @override
  Future<void> play(Uint8List audio) async {}
  @override
  Future<void> stop() async {}
}

/// Location stand-in: says "home"/"away" through the real relay, as the phone would.
class Presence implements PresenceWatcher {
  Presence(this.relay);
  final Future<void> Function(String hubId, String state) relay;
  final on = <String>{};
  @override
  Future<bool> isOn(String hubId) async => on.contains(hubId);
  @override
  Future<void> start(String hubId) async {
    await relay(hubId, 'home');
    on.add(hubId);
  }

  @override
  Future<void> stop(String hubId) async {
    on.remove(hubId);
    await relay(hubId, 'off');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  late MockHub mock;
  late bool skip;
  setUpAll(() async {
    skip = !await MockHub.available();
    if (!skip) mock = await MockHub.start();
  });
  tearDownAll(() async {
    if (!skip) await mock.stop();
  });

  testWidgets('the phone test plan, sections 1 to 8', (tester) async {
    if (skip) return markTestSkipped('Go is not installed');
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final saver = Saver();
    final shortcuts = AppShortcuts();
    late Presence presence;
    final control = MockControl(mock.debug);
    final step = <String>[];

    // Sections 1-3: account, hub, camera, alert, clip, live view (the end-to-end journey).
    await runE2E(
      tester,
      mock: control,
      config: AppConfig(
        relayUrl: mock.relay,
        fixedHubs: {'HUB-DEV001': LocalAddress('127.0.0.1', mock.hubPort)},
        devAuth: true,
        useMdns: false,
        setupUrl: mock.hubBase,
        setupBluetooth: false,
      ),
      extra: [
        mediaSaverProvider.overrideWithValue(saver),
        tempDirProvider.overrideWithValue(() async => Directory.systemTemp),
        messageRecorderProvider.overrideWithValue(Recorder.new),
        audioPreviewProvider.overrideWithValue(Silent()),
        appShortcutsProvider.overrideWithValue(shortcuts),
        presenceWatcherProvider.overrideWith((ref) => presence = Presence((hub, state) => ref.read(relayApiProvider).setPresence(hub, deviceId: 'e2e-phone', state: state))),
      ],
    );
    step.add('1-3 journey');
    final c = ProviderScope.containerOf(tester.element(find.byType(SconceApp)));
    final router = c.read(routerProvider);
    const hubId = 'HUB-DEV001';
    // Checks read the hub's state through the mock's debug port: the app's own connection must
    // only be driven by the app (it runs in the test's simulated time).
    Future<Map<String, dynamic>> st() async => (await tester.runAsync(control.hubState))!;
    Map<String, dynamic> cam(Map<String, dynamic> s) => ((s['cameras'] as List).first as Map).cast<String, dynamic>();
    final camId = cam(await st())['id'] as String;
    final auth = c.read(authServiceProvider);
    final devToken = 'dev:${auth.currentUser!.uid}:${auth.currentUser!.email}';
    Future<void> relayPut(String path, Map<String, Object?> body) async {
      await tester.runAsync(() async {
        final h = HttpClient();
        try {
          final req = await h.putUrl(mock.relay.resolve('/v1$path'));
          req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $devToken');
          req.headers.contentType = ContentType.json;
          req.write(jsonEncode(body));
          final res = await req.close();
          await res.drain<void>();
          if (res.statusCode >= 300) throw StateError('$path: ${res.statusCode}');
        } finally {
          h.close(force: true);
        }
      });
    }
    String at() => router.routerDelegate.currentConfiguration.last.matchedLocation;
    Future<void> arrive(String path) async {
      for (var i = 0; i < 50 && at() != path; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(at(), path, reason: 'the app did not open $path');
      // Let page transitions finish (the newer Android one takes 800 ms).
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> go(String path) async {
      router.go(path);
      await arrive(path);
    }

    Future<void> push(String path) async {
      // Message bars from the last screen would cover buttons at the bottom of the next one.
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last)).clearSnackBars();
      unawaited(router.push(path));
      await arrive(path);
    }

    Future<void> real(int ms) async => tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));

    Future<void> scrollTap(Finder f) async {
      // Let the screen load; then scroll only if the button is not already built.
      for (var i = 0; i < 50 && f.evaluate().isEmpty && find.byType(Scrollable).evaluate().isEmpty; i++) {
        await real(100);
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (f.evaluate().isEmpty) {
        await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
      } else {
        await tester.ensureVisible(f);
        await tester.pump();
      }
      await tapOn(tester, f);
    }


    /// Lets the app's requests finish (they run on the real network) until [ok] holds.
    Future<void> until(String what, Future<bool> Function() ok, {int tries = 60}) async {
      for (var i = 0; i < tries; i++) {
        var done = false;
        try {
          done = await ok();
        } on TypeError {
          done = false; // the field is not there yet
        }
        if (done) return;
        await real(100);
        await tester.pump(const Duration(milliseconds: 100));
      }
      fail('Timed out: $what. On screen: ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().toList()}');
    }

    /// Live views the hub has open: leaving the live screen must close the one it had.
    Future<void> noLiveLeft(String where) async {
      var n = -1;
      for (var i = 0; i < 30 && n != 0; i++) {
        await real(100);
        await tester.pump(const Duration(milliseconds: 100));
        n = (await tester.runAsync(control.state))!['liveSessions'] as int;
      }
      expect(n, 0, reason: 'live views still open at the hub $where');
    }

    // 3. A vehicle is named; an animal does not alert (off by default).
    await go('/home');
    await noLiveLeft('after leaving live view');
    await tester.runAsync(() => control.raiseEvent('motion', labels: ['vehicle']));
    await waitFor(tester, find.text('Front door · Vehicle'));
    await tapOn(tester, find.byKey(const Key('notice-dismiss')));
    await tester.runAsync(() => control.raiseEvent('motion', labels: ['animal']));
    await real(1500);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('· Animal'), findsNothing);
    step.add('3 labels');

    // 5. Privacy mode: off, home tile says so, live screen offers to turn it on; back on.
    await push('/settings/camera/$hubId/$camId');
    await tapOn(tester, find.byKey(const Key('cam-privacy')));
    await waitFor(tester, find.text('Off: not recording, streaming or alerting'));
    await until('privacy on at the hub', () async => cam(await st())['privacy'] == true);
    await go('/home');
    await waitFor(tester, find.text('Off for privacy'));
    await tapOn(tester, find.text('Off for privacy'));
    await waitFor(tester, find.byKey(const Key('privacy-turn-on')));
    await tapOn(tester, find.byKey(const Key('privacy-turn-on')));
    await waitFor(tester, find.text('On home Wi-Fi'));
    await until('privacy off at the hub', () async => cam(await st())['privacy'] == false);
    step.add('5 privacy');

    // 4. Siren from live view asks first, plays on the hub, stops.
    await scrollTap(find.byKey(const Key('siren')));
    await tapOn(tester, find.byKey(const Key('siren-confirm')));
    await until('the siren plays on the hub', () async => (cam(await st())['sound'] as Map?)?['sound'] == 'siren');
    await waitFor(tester, find.byKey(const Key('sound-stop')));
    await tapOn(tester, find.byKey(const Key('sound-stop')));
    await until('the siren stopped', () async => cam(await st())['sound'] == null);
    step.add('4 siren');

    // 4. Spoken message: hold to record, name, save on the hub.
    await go('/home');
    await push('/settings/messages/$hubId');
    final rec = find.byKey(const Key('record-message'));
    await waitFor(tester, rec);
    for (var i = 0; i < 2; i++) {
      // The first press asks for the microphone; the second records.
      final g = await tester.startGesture(tester.getCenter(rec));
      await real(200);
      await tester.pump(const Duration(milliseconds: 300));
      await g.up();
      await real(200);
      await tester.pump(const Duration(milliseconds: 300));
    }
    await typeInto(tester, 'message-name', 'Parcel at the gate');
    await tapOn(tester, find.byKey(const Key('save-message')));
    await waitFor(tester, find.textContaining('Saved "Parcel at the gate"'));
    await until('the message is on the hub', () async => (((await st())['messages'] as List?) ?? const []).any((m) => (m as Map)['name'] == 'Parcel at the gate'));
    step.add('4 spoken message');

    // 5. Activity zones: add one, save; the hub keeps it.
    await go('/home');
    await push('/settings/camera/$hubId/$camId/zones');
    await tapOn(tester, find.byKey(const Key('zone-add')));
    await tapOn(tester, find.byKey(const Key('zones-save')));
    await until('the zone is saved on the hub', () async => ((cam(await st())['alerts'] as Map)['zones'] as List).length == 1);
    // The screen closes itself once the save is done; let it, before moving on.
    await until('the zones screen closes', () async => find.byKey(const Key('zones-save')).evaluate().isEmpty);
    step.add('5 zones');

    // 6. Activity log shows what just happened, in words.
    await go('/home');
    await push('/settings/activity/$hubId');
    // Names come from the relay's member list; the E2E account is named after its email.
    await waitFor(tester, find.textContaining('sounded the siren on Front door'));
    await tester.scrollUntilVisible(find.textContaining('turned Front door back on'), 200, scrollable: find.byType(Scrollable).last);
    await tester.scrollUntilVisible(find.textContaining('turned Front door off'), 200, scrollable: find.byType(Scrollable).last);
    step.add('6 activity');

    // 6. SIM data: a 1 GB pack, then use crosses 80 %: the warning alert arrives.
    await go('/home');
    await push('/settings/sim/$hubId');
    await waitFor(tester, find.byKey(const Key('sim-used')));
    await scrollTap(find.byKey(const Key('sim-limit-1000000000')));
    await until('the 1 GB pack is saved', () async => ((await st())['simSettings'] as Map)['limitBytes'] == 1000000000);
    await tester.runAsync(() => control.hub({'simBytes': 700000000}));
    await waitFor(tester, find.textContaining('SIM data running out'));
    step.add('6 SIM data');

    // 6. Software update to done.
    await go('/home');
    await push('/settings/updates/$hubId');
    await tapOn(tester, find.byKey(const Key('update-now')));
    await tapOn(tester, find.byKey(const Key('update-confirm')));
    await waitFor(tester, find.byKey(const Key('do-not-unplug')));
    await waitFor(tester, find.text('Done. Everything is up to date.'), timeout: const Duration(seconds: 60));
    step.add('6 updates');

    // 6. Cloud backup: on, mark the event important, save the cloud copy to the phone.
    // The newest event with a clip (the SIM data alert after it has none).
    Map<String, dynamic> clipEvent(Map<String, dynamic> s) =>
        ((s['events'] as List).cast<Map<String, dynamic>>()).lastWhere((e) => (e['clip'] as Map?)?['available'] == true);
    final eventId = clipEvent(await st())['id'] as String;
    await go('/home');
    await push('/event/$hubId/$eventId');
    await until('the event opens', () async => find.text('Loading…').evaluate().isEmpty);
    await scrollTap(find.byKey(const Key('important')));
    await until('marked important', () async => clipEvent(await st())['important'] == true);
    await go('/home');
    await push('/settings/backup/$hubId');
    await tapOn(tester, find.byKey(const Key('backup-enabled')));
    await until('the clip reached the cloud', () async => clipEvent(await st())['backedUp'] == true);
    final saveCopy = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('save-bk_'));
    // The cloud list is read when the screen opens: reopen it until the copy shows.
    for (var i = 0; i < 10 && saveCopy.evaluate().isEmpty; i++) {
      await go('/home');
      await push('/settings/backup/$hubId');
      await until('the cloud list loads', () async => find.byType(CircularProgressIndicator).evaluate().isEmpty);
    }
    if (saveCopy.evaluate().isEmpty) fail('No cloud copy listed. On screen: ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().toList()}');
    await tapOn(tester, saveCopy.first);
    await waitFor(tester, find.text('Saved to your photos'));
    expect(String.fromCharCodes(saver.videos.single.sublist(4, 8)), 'ftyp', reason: 'opened with the home key');
    step.add('6 backup');

    // 7. Arm by location: turn on, this phone takes part, everyone leaves: asked, Switch to Away.
    await go('/home');
    await tapOn(tester, find.descendant(of: find.byKey(const Key('mode-selector')), matching: find.text('Home')));
    await until('Home mode', () async => (await st())['mode'] == 'home');
    await push('/settings/auto-arm/$hubId');
    await tapOn(tester, find.byKey(const Key('auto-enabled')));
    await tapOn(tester, find.byKey(const Key('auto-this-phone')));
    await tapOn(tester, find.byKey(const Key('location-continue')));
    await waitFor(tester, find.text('1 phone takes part'));
    await relayPut('/hubs/$hubId/presence', {'deviceId': 'e2e-phone', 'state': 'away'});
    await waitFor(tester, find.byKey(const Key('notice-away')));
    await tapOn(tester, find.byKey(const Key('notice-away')));
    await until('the hub is in Away', () async => (await st())['mode'] == 'away');
    expect(presence.on, contains(hubId));
    step.add('7 location');

    // 8. Quick action: Switch to Home.
    shortcuts.add(const ShortcutRequest('mode', mode: 'home'));
    await until('the quick action switched to Home', () async => (await st())['mode'] == 'home');
    // It then opens the Home tab; let that happen before going elsewhere.
    await until('the quick action opened Home', () async => at() == '/home' && find.byKey(const Key('auto-enabled')).evaluate().isEmpty);
    step.add('8 quick action');

    // 6. Text messages: a number, turned on, a test text; then no internet: the alert is texted.
    await go('/home');
    await push('/settings/sms/$hubId');
    await until('the text settings load', () async => find.byKey(const Key('sms-enabled')).evaluate().isNotEmpty);
    await scrollTap(find.byKey(const Key('sms-add-other')));
    await typeInto(tester, 'sms-name', 'Arun');
    await typeInto(tester, 'sms-phone', '98123 45678');
    await tapOn(tester, find.byKey(const Key('sms-add-save')));
    await waitFor(tester, find.byKey(const Key('sms-number-+919812345678')));
    await scrollTap(find.byKey(const Key('sms-enabled')));
    await until('texts turned on at the hub', () async => ((await st())['sms'] as Map?)?['enabled'] == true);
    await scrollTap(find.byKey(const Key('sms-test')));
    await waitFor(tester, find.text('Test sent to 1 number'));
    await go('/home');
    await tapOn(tester, find.descendant(of: find.byKey(const Key('mode-selector')), matching: find.text('Away')));
    await until('Away mode', () async => (await st())['mode'] == 'away');
    await tester.runAsync(() => control.hub({'internetPath': 'none'}));
    await real(500);
    await tester.runAsync(() => control.raiseEvent('motion'));
    final outbox = (((await tester.runAsync(control.state))!)['smsOutbox'] as List).cast<Map<String, dynamic>>();
    expect(outbox.last['text'], contains('movement at Front door'));
    step.add('6 SMS');

    debugPrint('Plan steps passed: ${step.join(', ')}');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(minutes: 1));
  });
}
