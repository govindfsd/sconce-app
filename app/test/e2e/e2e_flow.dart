// The Phase 1 end-to-end run (project brief): sign up, add hub, add camera, receive an event
// notification, open the clip, open live view. Drives the real app through its screens against
// the real mock hub and relay. Two runners use it:
//   test/e2e/e2e_mock_test.dart        - here, with `flutter test` (starts the Go mock itself)
//   integration_test/e2e_test.dart     - on a phone or emulator (tool/e2e_device.sh)
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/app.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/events/event_detail_screen.dart';
import 'package:sconce/features/lock/app_lock.dart';
import 'package:sconce/features/onboarding/onboarding_providers.dart';
import 'package:sconce/features/onboarding/setup_platform.dart';

/// Talks to the mock's debug port (QR codes, raising events).
class MockControl {
  MockControl(this.debug);
  final Uri debug;

  Future<Map<String, dynamic>> _call(String method, String path, [Object? body]) async {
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

  Future<Map<String, dynamic>> state() => _call('GET', '/debug/state');
  Future<void> raiseEvent(String type, {List<String>? labels}) => _call('POST', '/debug/events', {'type': type, 'labels': ?labels});
  Future<void> hub(Map<String, Object?> body) => _call('POST', '/debug/hub', body);

  /// Everything the hub keeps (for checking what the app changed).
  Future<Map<String, dynamic>> hubState() => _call('GET', '/debug/hub-state');
}

/// Grants every permission: the run checks the app, not the phone's permission dialogs.
class GrantAll implements PermissionGate {
  final asked = <AppPermission>[];
  @override
  Future<PermissionResult> status(AppPermission p) async => asked.contains(p) ? PermissionResult.granted : PermissionResult.denied;
  @override
  Future<PermissionResult> request(AppPermission p) async {
    asked.add(p);
    return PermissionResult.granted;
  }

  @override
  Future<void> openSettings() async {}
}

class NoBiometrics implements Biometrics {
  @override
  Future<bool> available() async => false;
  @override
  Future<bool> authenticate(String reason) async => false;
}

/// Stands in for the camera: "scans" whichever code the run puts in front of it.
class ScriptedScanner {
  String? next;
  Widget build(BuildContext context, void Function(String raw) onCode) => _AutoScan(code: next, onCode: onCode);
}

class _AutoScan extends StatefulWidget {
  const _AutoScan({required this.code, required this.onCode});
  final String? code;
  final void Function(String) onCode;
  @override
  State<_AutoScan> createState() => _AutoScanState();
}

class _AutoScanState extends State<_AutoScan> {
  @override
  void initState() {
    super.initState();
    final c = widget.code;
    if (c != null) WidgetsBinding.instance.addPostFrameCallback((_) => widget.onCode(c));
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.black);
}

/// Fetches the clip through the app's clip gateway (exactly what the phone's video player
/// requests) and shows what came back.
class ClipProbe extends StatefulWidget {
  const ClipProbe({super.key, required this.url});
  final Uri url;
  @override
  State<ClipProbe> createState() => _ClipProbeState();
}

class _ClipProbeState extends State<ClipProbe> {
  String _text = 'clip: loading';
  @override
  void initState() {
    super.initState();
    unawaited(() async {
      final c = HttpClient();
      try {
        final req = await c.getUrl(widget.url);
        req.headers.set(HttpHeaders.rangeHeader, 'bytes=0-1023');
        final res = await req.close();
        final b = await res.fold<List<int>>(<int>[], (a, x) => a..addAll(x));
        final mp4 = b.length > 8 && utf8.decode(b.sublist(4, 8), allowMalformed: true) == 'ftyp';
        if (mounted) setState(() => _text = mp4 && res.statusCode == 206 ? 'clip: mp4 playable' : 'clip: bad ${res.statusCode}');
      } catch (e) {
        if (mounted) setState(() => _text = 'clip: error $e');
      } finally {
        c.close(force: true);
      }
    }());
  }

  @override
  Widget build(BuildContext context) => Center(child: Text(_text, key: const Key('clip-probe'), style: const TextStyle(color: Colors.white)));
}

/// Waits (real time and frames) until [finder] shows, or fails saying what is on screen.
Future<void> waitFor(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 30)}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().toList();
  throw TestFailure('Timed out waiting for $finder\nOn screen: $texts');
}

Future<void> tapOn(WidgetTester tester, Finder f) async {
  await waitFor(tester, f);
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 400)); // let any page transition finish
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> typeInto(WidgetTester tester, String key, String text) async {
  final f = find.byKey(Key(key));
  await waitFor(tester, f);
  await tester.enterText(f, text);
  await tester.pump();
}

/// Runs the whole journey. [config] points the app at the mock.
/// Wraps the app so [ScreenRecorder] can capture it.
const e2eAppKey = Key('e2e-app');

/// Called at each named step of the journey (screenshots); does nothing by default.
typedef StepHook = Future<void> Function(String step);

Future<void> runE2E(WidgetTester tester, {required AppConfig config, required MockControl mock, List<Override> extra = const [], StepHook? onStep}) async {
  Future<void> step(String name) async => onStep?.call(name);
  final scanner = ScriptedScanner();
  final store = MemorySecureStore();
  final auth = DevAuthService(store);
  await tester.runAsync(auth.init);
  final state = (await tester.runAsync(mock.state))!;
  final email = 'e2e-${DateTime.now().millisecondsSinceEpoch}@example.com';

  await tester.pumpWidget(ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(config),
      secureStoreProvider.overrideWithValue(store),
      authServiceProvider.overrideWithValue(auth),
      installIdProvider.overrideWithValue('e2e-phone'),
      permissionGateProvider.overrideWithValue(GrantAll()),
      biometricsProvider.overrideWithValue(NoBiometrics()),
      qrScannerBuilderProvider.overrideWithValue(scanner.build),
      clipPlayerBuilderProvider.overrideWithValue((context, url) => ClipProbe(url: url)),
      ...extra,
    ],
    child: const RepaintBoundary(key: e2eAppKey, child: SconceApp()),
  ));

  // 1. Sign up.
  await waitFor(tester, find.text('Create account'));
  await step('01-welcome');
  await tapOn(tester, find.text('Create account'));
  await typeInto(tester, 'name', 'Priya');
  await typeInto(tester, 'email', email);
  await typeInto(tester, 'password', 'correct horse');
  await step('02-create-account');
  await tapOn(tester, find.byKey(const Key('submit')));
  await waitFor(tester, find.byKey(const Key('lock-not-now')));
  await step('03-app-lock-offer');
  await tapOn(tester, find.byKey(const Key('lock-not-now'))); // app lock is covered by its own tests

  // 2. Add the hub: scan its sticker, hub's temporary Wi-Fi, home Wi-Fi, claim, name.
  scanner.next = state['qr'] as String;
  await waitFor(tester, find.text('Add hub'));
  await step('04-home-empty');
  await tapOn(tester, find.text('Add hub'));
  await waitFor(tester, find.byKey(const Key('allow-camera')));
  await step('05-camera-permission-reason');
  await tapOn(tester, find.byKey(const Key('allow-camera'))); // the reason is shown first, then the ask
  await waitFor(tester, find.byKey(const Key('join-temp-wifi')));
  await step('06-join-hub-wifi');
  await tapOn(tester, find.byKey(const Key('join-temp-wifi')));
  await waitFor(tester, find.byKey(const Key('net-Kumar Home')));
  await step('07-choose-home-wifi');
  await tapOn(tester, find.byKey(const Key('net-Kumar Home')));
  await typeInto(tester, 'wifi-password', 'correct-horse');
  await step('08-wifi-password');
  await tapOn(tester, find.byKey(const Key('connect')));
  await typeInto(tester, 'home-name', 'Kumar home');
  await step('09-name-home');
  await tapOn(tester, find.byKey(const Key('add-camera')));
  await step('10-hub-ready');

  // 3. Add a camera: scan, wait for it, name, aim with live video, allow alerts.
  final cams = (state['factoryCameras'] as List).cast<Map<String, dynamic>>();
  final camera = cams.firstWhere((c) => c['adopted'] != true);
  scanner.next = camera['qr'] as String; // camera access was allowed at the hub step, so it scans at once
  await waitFor(tester, find.text('Name this camera'));
  await step('11-name-camera');
  await tapOn(tester, find.byKey(const Key('name-continue')));
  await waitFor(tester, find.text('Check the view'));
  await waitFor(tester, find.byType(Image)); // live MJPEG frames from the hub
  await step('12-aim-camera');
  await tapOn(tester, find.byKey(const Key('aim-done')));
  await waitFor(tester, find.byKey(const Key('allow-notifications')));
  await step('13-get-alerts');
  await tapOn(tester, find.byKey(const Key('allow-notifications')));
  await waitFor(tester, find.byKey(const Key('go-home')));
  await step('14-camera-done');
  await tapOn(tester, find.byKey(const Key('go-home')));
  await waitFor(tester, find.text('Online'));
  expect(find.text('Alerts on'), findsOneWidget);
  await step('15-home-with-camera');

  // 4. Something moves at the front door: the alert arrives with its picture.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500))); // push channel connected
  await tester.runAsync(() => mock.raiseEvent('motion'));
  await waitFor(tester, find.text('Front door · Movement'));
  expect(find.descendant(of: find.byKey(const Key('notice')), matching: find.byType(Image)), findsOneWidget);
  await step('16-alert-banner');

  // 5. Tap it: the event opens and its clip plays from the hub.
  await tapOn(tester, find.byKey(const Key('notice')));
  await waitFor(tester, find.text('clip: mp4 playable'));
  expect(find.text('Movement'), findsWidgets);
  await step('17-event-and-clip');

  // 6. Watch live from the event.
  await tapOn(tester, find.byKey(const Key('watch-live')));
  await waitFor(tester, find.text('On home Wi-Fi'));
  await waitFor(tester, find.byType(Image));
  expect(find.text('Connecting to the camera…'), findsNothing);
  await step('18-live-view');
}
